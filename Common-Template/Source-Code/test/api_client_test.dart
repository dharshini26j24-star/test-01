import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:licensia/services/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Future<SharedPreferences> prefs() => SharedPreferences.getInstance();

  test(
    'attaches the bearer token, encodes the query and unwraps data',
    () async {
      final preferences = await prefs();
      late http.Request captured;
      final client = ApiClient(
        baseUrl: 'https://api.example.test/api/v1/',
        prefs: preferences,
        httpClient: MockClient((request) async {
          captured = request;
          return http.Response(
            jsonEncode({
              'data': {'customized': true},
            }),
            200,
          );
        }),
      );
      await client.setTokens(
        accessToken: 'access-1',
        refreshToken: 'refresh-1',
      );

      final data = await client.get('/content', query: {'status': 'published'});

      expect(client.baseUrl, 'https://api.example.test/api/v1');
      expect(captured.method, 'GET');
      expect(
        captured.url.toString(),
        'https://api.example.test/api/v1/content?status=published',
      );
      expect(captured.headers['Authorization'], 'Bearer access-1');
      expect(captured.headers['Accept'], 'application/json');
      expect(data, {'customized': true});
    },
  );

  test(
    'sends JSON bodies for mutations and returns null for 204 responses',
    () async {
      final preferences = await prefs();
      final requests = <http.Request>[];
      final client = ApiClient(
        baseUrl: 'https://api.example.test/api/v1',
        prefs: preferences,
        httpClient: MockClient((request) async {
          requests.add(request);
          if (request.method == 'DELETE') return http.Response('', 204);
          return http.Response(
            jsonEncode({
              'data': {'ok': true},
            }),
            200,
          );
        }),
      );

      await client.put(
        '/library',
        body: {
          'bookmarks': ['fair-use'],
        },
      );
      await client.patch('/feedback/abc', body: {'status': 'resolved'});
      final deleted = await client.delete('/feedback/abc');

      expect(requests[0].method, 'PUT');
      expect(requests[0].headers['Content-Type'], 'application/json');
      expect(jsonDecode(requests[0].body), {
        'bookmarks': ['fair-use'],
      });
      expect(requests[1].method, 'PATCH');
      expect(jsonDecode(requests[1].body), {'status': 'resolved'});
      expect(requests[2].method, 'DELETE');
      expect(deleted, isNull);
    },
  );

  test('converts error envelopes into ApiException', () async {
    final preferences = await prefs();
    final client = ApiClient(
      baseUrl: 'https://api.example.test/api/v1',
      prefs: preferences,
      httpClient: MockClient(
        (request) async => http.Response(
          jsonEncode({
            'error': {
              'code': 'FORBIDDEN',
              'message': 'Administrator access is required.',
              'details': {'reason': 'role'},
            },
          }),
          403,
        ),
      ),
    );

    await expectLater(
      client.get('/users'),
      throwsA(
        isA<ApiException>()
            .having((error) => error.statusCode, 'statusCode', 403)
            .having((error) => error.code, 'code', 'FORBIDDEN')
            .having(
              (error) => error.message,
              'message',
              'Administrator access is required.',
            )
            .having((error) => error.details, 'details', {'reason': 'role'})
            .having((error) => error.isForbidden, 'isForbidden', true),
      ),
    );
  });

  test(
    'reports connectivity failures as network errors without dropping tokens',
    () async {
      final preferences = await prefs();
      final client = ApiClient(
        baseUrl: 'https://api.example.test/api/v1',
        prefs: preferences,
        httpClient: MockClient((request) async {
          throw http.ClientException('Connection refused');
        }),
      );
      await client.setTokens(
        accessToken: 'access-1',
        refreshToken: 'refresh-1',
      );

      await expectLater(
        client.get('/library'),
        throwsA(
          isA<ApiException>()
              .having((error) => error.isNetwork, 'isNetwork', true)
              .having((error) => error.statusCode, 'statusCode', 0)
              .having((error) => error.code, 'code', 'NETWORK_ERROR'),
        ),
      );
      expect(client.hasSession, isTrue);
      expect(preferences.getString(ApiClient.accessTokenKey), 'access-1');
      expect(preferences.getString(ApiClient.refreshTokenKey), 'refresh-1');
    },
  );

  test(
    'refreshes an expired access token once and retries the request',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        ApiClient.accessTokenKey: 'old-access',
        ApiClient.refreshTokenKey: 'old-refresh',
      });
      final preferences = await prefs();
      var refreshCalls = 0;
      var libraryCalls = 0;
      final client = ApiClient(
        baseUrl: 'https://api.example.test/api/v1',
        prefs: preferences,
        httpClient: MockClient((request) async {
          if (request.url.path.endsWith('/auth/refresh')) {
            refreshCalls++;
            expect(request.headers.containsKey('Authorization'), isFalse);
            expect(jsonDecode(request.body), {'refreshToken': 'old-refresh'});
            return http.Response(
              jsonEncode({
                'data': {
                  'accessToken': 'new-access',
                  'refreshToken': 'new-refresh',
                },
              }),
              200,
            );
          }
          if (request.url.path.endsWith('/library')) {
            libraryCalls++;
            if (request.headers['Authorization'] == 'Bearer old-access') {
              return http.Response(
                jsonEncode({
                  'error': {
                    'code': 'TOKEN_EXPIRED',
                    'message': 'Access token has expired.',
                  },
                }),
                401,
              );
            }
            expect(request.headers['Authorization'], 'Bearer new-access');
            return http.Response(
              jsonEncode({
                'data': {
                  'bookmarks': ['fair-use'],
                },
              }),
              200,
            );
          }
          return http.Response('Not found', 404);
        }),
      );

      final data = await client.get('/library');

      expect(data, {
        'bookmarks': ['fair-use'],
      });
      expect(refreshCalls, 1);
      expect(libraryCalls, 2);
      expect(client.accessToken, 'new-access');
      expect(client.refreshToken, 'new-refresh');
      expect(preferences.getString(ApiClient.accessTokenKey), 'new-access');
      expect(preferences.getString(ApiClient.refreshTokenKey), 'new-refresh');
    },
  );

  test('shares one refresh between concurrent 401 responses', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      ApiClient.accessTokenKey: 'old-access',
      ApiClient.refreshTokenKey: 'old-refresh',
    });
    final preferences = await prefs();
    final gate = Completer<void>();
    var refreshCalls = 0;
    final client = ApiClient(
      baseUrl: 'https://api.example.test/api/v1',
      prefs: preferences,
      httpClient: MockClient((request) async {
        if (request.url.path.endsWith('/auth/refresh')) {
          refreshCalls++;
          await gate.future;
          return http.Response(
            jsonEncode({
              'data': {
                'accessToken': 'new-access',
                'refreshToken': 'new-refresh',
              },
            }),
            200,
          );
        }
        if (request.headers['Authorization'] == 'Bearer old-access') {
          return http.Response(
            jsonEncode({
              'error': {
                'code': 'TOKEN_EXPIRED',
                'message': 'Access token has expired.',
              },
            }),
            401,
          );
        }
        return http.Response(
          jsonEncode({
            'data': {'ok': true},
          }),
          200,
        );
      }),
    );

    final library = client.get('/library');
    final progress = client.get('/progress');
    while (refreshCalls == 0) {
      await Future<void>.delayed(Duration.zero);
    }
    gate.complete();
    final results = await Future.wait([library, progress]);

    expect(refreshCalls, 1);
    expect(results, [
      {'ok': true},
      {'ok': true},
    ]);
  });

  test('clears stored tokens when refreshing fails', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      ApiClient.accessTokenKey: 'old-access',
      ApiClient.refreshTokenKey: 'old-refresh',
    });
    final preferences = await prefs();
    final client = ApiClient(
      baseUrl: 'https://api.example.test/api/v1',
      prefs: preferences,
      httpClient: MockClient((request) async {
        if (request.url.path.endsWith('/auth/refresh')) {
          return http.Response(
            jsonEncode({
              'error': {
                'code': 'INVALID_REFRESH_TOKEN',
                'message': 'Refresh token is invalid or expired.',
              },
            }),
            401,
          );
        }
        return http.Response(
          jsonEncode({
            'error': {
              'code': 'TOKEN_EXPIRED',
              'message': 'Access token has expired.',
            },
          }),
          401,
        );
      }),
    );

    await expectLater(
      client.get('/library'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.code,
          'code',
          'TOKEN_EXPIRED',
        ),
      ),
    );
    expect(client.hasSession, isFalse);
    expect(preferences.getString(ApiClient.accessTokenKey), isNull);
    expect(preferences.getString(ApiClient.refreshTokenKey), isNull);
  });
}
