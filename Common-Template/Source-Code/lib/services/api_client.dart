import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Error raised for failed REST API calls.
///
/// [statusCode] is `0` for connectivity failures (no response from the
/// server). [code] is the machine-readable error code returned by the API.
class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.code,
    required this.message,
    this.details,
  });

  const ApiException.network(this.message)
    : statusCode = 0,
      code = 'NETWORK_ERROR',
      details = null;

  final int statusCode;
  final String code;
  final String message;
  final Object? details;

  bool get isNetwork => statusCode == 0;
  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;

  @override
  String toString() => 'ApiException($statusCode $code): $message';
}

/// Base URL used when no compile-time `LICENSIA_API_URL` is provided.
///
/// Android emulators reach the host machine through `10.0.2.2`; web, desktop
/// and iOS simulators can use `localhost` directly. Physical devices should
/// pass `--dart-define=LICENSIA_API_URL=http://<host>:4000/api/v1`.
String defaultApiBaseUrl() {
  if (kIsWeb) return 'http://localhost:4000/api/v1';
  if (defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:4000/api/v1';
  }
  return 'http://localhost:4000/api/v1';
}

/// Resolves the API base URL from `--dart-define=LICENSIA_API_URL=...`.
///
/// Returns `null` when cloud mode is explicitly disabled with the value `off`.
String? resolveApiBaseUrl() {
  const configured = String.fromEnvironment('LICENSIA_API_URL');
  final value = configured.trim();
  if (value.isEmpty) return defaultApiBaseUrl();
  if (value.toLowerCase() == 'off' || value.toLowerCase() == 'none') {
    return null;
  }
  return value.endsWith('/') ? value.substring(0, value.length - 1) : value;
}

/// Small JSON REST client for the LICENSIA backend.
///
/// It persists the short-lived access token and rotating refresh token in
/// [SharedPreferences], attaches `Authorization: Bearer ...` headers, retries
/// once after refreshing an expired access token, and converts every failure
/// into an [ApiException].
class ApiClient {
  ApiClient({
    required String baseUrl,
    required SharedPreferences prefs,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 8),
  }) : assert(baseUrl.isNotEmpty),
       _baseUrl = baseUrl.endsWith('/')
           ? baseUrl.substring(0, baseUrl.length - 1)
           : baseUrl,
       _prefs = prefs,
       _http = httpClient ?? http.Client(),
       _ownsHttpClient = httpClient == null {
    _accessToken = prefs.getString(accessTokenKey);
    _refreshToken = prefs.getString(refreshTokenKey);
  }

  static const String accessTokenKey = 'licensia.api.accessToken';
  static const String refreshTokenKey = 'licensia.api.refreshToken';

  final String _baseUrl;
  final SharedPreferences _prefs;
  final http.Client _http;
  final bool _ownsHttpClient;

  /// Maximum time to wait for each HTTP request before reporting a network
  /// failure.
  final Duration timeout;

  String? _accessToken;
  String? _refreshToken;
  Future<bool>? _refreshing;

  String get baseUrl => _baseUrl;

  String? get accessToken => _accessToken;

  String? get refreshToken => _refreshToken;

  /// Whether any token is stored, meaning requests can authenticate.
  bool get hasSession => _accessToken != null || _refreshToken != null;

  /// Stores tokens returned by register/login/refresh/change-password calls.
  Future<void> setTokens({String? accessToken, String? refreshToken}) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    if (accessToken == null) {
      await _prefs.remove(accessTokenKey);
    } else {
      await _prefs.setString(accessTokenKey, accessToken);
    }
    if (refreshToken == null) {
      await _prefs.remove(refreshTokenKey);
    } else {
      await _prefs.setString(refreshTokenKey, refreshToken);
    }
  }

  Future<void> clearTokens() => setTokens();

  Future<dynamic> get(
    String path, {
    Map<String, String>? query,
    bool authenticated = true,
  }) => _send('GET', path, query: query, authenticated: authenticated);

  Future<dynamic> post(
    String path, {
    Object? body,
    bool authenticated = true,
  }) => _send('POST', path, body: body, authenticated: authenticated);

  Future<dynamic> put(String path, {Object? body, bool authenticated = true}) =>
      _send('PUT', path, body: body, authenticated: authenticated);

  Future<dynamic> patch(
    String path, {
    Object? body,
    bool authenticated = true,
  }) => _send('PATCH', path, body: body, authenticated: authenticated);

  Future<dynamic> delete(String path, {bool authenticated = true}) =>
      _send('DELETE', path, authenticated: authenticated);

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, String>? query,
    bool authenticated = true,
    bool retryOnUnauthorized = true,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl$path',
    ).replace(queryParameters: query == null || query.isEmpty ? null : query);
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) headers['Content-Type'] = 'application/json';
    final token = _accessToken;
    if (authenticated && token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    http.Response response;
    try {
      response = await _dispatch(
        method,
        uri,
        headers,
        body == null ? null : jsonEncode(body),
      );
    } on TimeoutException {
      throw const ApiException.network('The server did not respond in time.');
    } on http.ClientException catch (error) {
      throw ApiException.network(error.message);
    } catch (_) {
      throw const ApiException.network('Could not reach the server.');
    }

    Map<String, dynamic>? payload;
    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) payload = decoded;
      } catch (_) {
        payload = null;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return payload?['data'];
    }

    final error = payload?['error'];
    final code = error is Map && error['code'] is String
        ? error['code'] as String
        : 'HTTP_${response.statusCode}';
    final message = error is Map && error['message'] is String
        ? error['message'] as String
        : 'Request failed with status ${response.statusCode}.';

    if (response.statusCode == 401 &&
        authenticated &&
        retryOnUnauthorized &&
        _refreshToken != null) {
      final refreshed = await _ensureRefreshed();
      if (refreshed) {
        return _send(
          method,
          path,
          body: body,
          query: query,
          authenticated: authenticated,
          retryOnUnauthorized: false,
        );
      }
    }

    throw ApiException(
      statusCode: response.statusCode,
      code: code,
      message: message,
      details: error is Map ? error['details'] : null,
    );
  }

  Future<http.Response> _dispatch(
    String method,
    Uri uri,
    Map<String, String> headers,
    String? body,
  ) {
    final future = switch (method) {
      'GET' => _http.get(uri, headers: headers),
      'POST' => _http.post(uri, headers: headers, body: body),
      'PUT' => _http.put(uri, headers: headers, body: body),
      'PATCH' => _http.patch(uri, headers: headers, body: body),
      'DELETE' => _http.delete(uri, headers: headers, body: body),
      _ => throw ArgumentError.value(method, 'method', 'Unsupported method'),
    };
    return future.timeout(timeout);
  }

  Future<bool> _ensureRefreshed() {
    final inFlight = _refreshing;
    if (inFlight != null) return inFlight;
    final future = _refresh().whenComplete(() => _refreshing = null);
    _refreshing = future;
    return future;
  }

  Future<bool> _refresh() async {
    final token = _refreshToken;
    if (token == null) return false;
    try {
      final data = await _send(
        'POST',
        '/auth/refresh',
        body: {'refreshToken': token},
        authenticated: false,
        retryOnUnauthorized: false,
      );
      if (data is Map && data['accessToken'] is String) {
        await setTokens(
          accessToken: data['accessToken'] as String,
          refreshToken: data['refreshToken'] as String?,
        );
        return _accessToken != null;
      }
      await clearTokens();
      return false;
    } on ApiException {
      await clearTokens();
      return false;
    }
  }

  void dispose() {
    if (_ownsHttpClient) _http.close();
  }
}
