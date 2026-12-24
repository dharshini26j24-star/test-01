import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:licensia/data/learning_content.dart';
import 'package:licensia/data/quiz_content.dart';
import 'package:licensia/models/feedback.dart';
import 'package:licensia/services/api_client.dart';
import 'package:licensia/services/auth_service.dart';
import 'package:licensia/services/cloud_sync.dart';
import 'package:licensia/services/content_service.dart';
import 'package:licensia/services/feedback_service.dart';
import 'package:licensia/services/library_service.dart';
import 'package:licensia/services/progress_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _strongPassword = 'Str0ng!Passw0rd';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

http.Response _error(int status, String code, String message) => _json({
  'error': {'code': code, 'message': message},
}, status);

Map<String, dynamic> _user({
  required String id,
  required String email,
  required String role,
}) => {
  'id': id,
  'email': email,
  'role': role,
  'createdAt': '2026-12-20T10:00:00.000Z',
};

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('AuthService with the REST API', () {
    test(
      'registers on the server, caches offline sign-in and logs out',
      () async {
        final prefs = await SharedPreferences.getInstance();
        var offline = false;
        final requests = <String>[];
        final api = ApiClient(
          baseUrl: 'https://api.example.test/api/v1',
          prefs: prefs,
          httpClient: MockClient((request) async {
            requests.add('${request.method} ${request.url.path}');
            if (offline) throw http.ClientException('offline');
            if (request.url.path == '/api/v1/auth/register') {
              expect(jsonDecode(request.body), {
                'email': 'admin@example.com',
                'password': _strongPassword,
                'confirmPassword': _strongPassword,
              });
              return _json({
                'data': {
                  'user': _user(
                    id: '64b7f0c2a1b2c3d4e5f60701',
                    email: 'admin@example.com',
                    role: 'admin',
                  ),
                  'accessToken': 'access-1',
                  'refreshToken': 'refresh-1',
                  'recoveryCode': 'ABCD-EFGH-JKLM',
                },
              }, 201);
            }
            if (request.url.path == '/api/v1/auth/logout') {
              expect(jsonDecode(request.body), {'refreshToken': 'refresh-1'});
              return http.Response('', 204);
            }
            return _error(404, 'NOT_FOUND', 'Not found.');
          }),
        );
        final auth = AuthService(prefs, iterations: 50, api: api);

        final registered = await auth.register(
          email: 'Admin@Example.com',
          password: _strongPassword,
          confirmPassword: _strongPassword,
        );

        expect(registered.ok, isTrue);
        expect(registered.recoveryCode, 'ABCD-EFGH-JKLM');
        expect(auth.isLoggedIn, isTrue);
        expect(auth.currentEmail, 'admin@example.com');
        expect(auth.isAdmin, isTrue);
        expect(api.accessToken, 'access-1');
        expect(api.refreshToken, 'refresh-1');

        // Logout still works when the server is unreachable.
        offline = true;
        await auth.logout();
        expect(auth.isLoggedIn, isFalse);
        expect(api.hasSession, isFalse);

        // The account was cached, so signing in offline still works.
        final offlineLogin = await auth.login(
          email: 'admin@example.com',
          password: _strongPassword,
        );
        expect(offlineLogin.ok, isTrue);
        expect(auth.isAdmin, isTrue);

        final wrongPassword = await auth.login(
          email: 'admin@example.com',
          password: 'Wr0ng!Passw0rd',
        );
        expect(wrongPassword.ok, isFalse);
        expect(wrongPassword.error, AuthError.invalidCredentials);
        expect(requests, [
          'POST /api/v1/auth/register',
          'POST /api/v1/auth/logout',
          'POST /api/v1/auth/login',
          'POST /api/v1/auth/login',
        ]);
      },
    );

    test(
      'does not fall back to a local account when the server rejects input',
      () async {
        final prefs = await SharedPreferences.getInstance();
        final api = ApiClient(
          baseUrl: 'https://api.example.test/api/v1',
          prefs: prefs,
          httpClient: MockClient((request) async {
            if (request.url.path == '/api/v1/auth/register') {
              return _error(
                409,
                'EMAIL_IN_USE',
                'An account with this email already exists.',
              );
            }
            return _error(
              401,
              'INVALID_CREDENTIALS',
              'Invalid email or password.',
            );
          }),
        );
        final auth = AuthService(prefs, iterations: 50, api: api);

        final result = await auth.register(
          email: 'taken@example.com',
          password: _strongPassword,
          confirmPassword: _strongPassword,
        );

        expect(result.ok, isFalse);
        expect(result.error, AuthError.emailInUse);
        expect(auth.isLoggedIn, isFalse);
        expect(auth.users, isEmpty);

        final unavailable = await auth.login(
          email: 'taken@example.com',
          password: _strongPassword,
        );
        expect(unavailable.ok, isFalse);
        expect(unavailable.error, AuthError.invalidCredentials);
        expect(auth.users, isEmpty);
      },
    );

    test('maps server failures to AuthError and falls back offline when unreachable', () async {
      final prefs = await SharedPreferences.getInstance();
      var mode = 'error';
      final api = ApiClient(
        baseUrl: 'https://api.example.test/api/v1',
        prefs: prefs,
        httpClient: MockClient((request) async {
          if (mode == 'offline') throw http.ClientException('offline');
          return _error(500, 'INTERNAL_ERROR', 'Something went wrong.');
        }),
      );
      final auth = AuthService(prefs, iterations: 50, api: api);

      final failed = await auth.login(
        email: 'nobody@example.com',
        password: _strongPassword,
      );
      expect(failed.ok, isFalse);
      expect(failed.error, AuthError.serverUnavailable);

      mode = 'offline';
      final result = await auth.register(
        email: 'offline@example.com',
        password: _strongPassword,
        confirmPassword: _strongPassword,
      );
      expect(result.ok, isTrue);
      expect(result.recoveryCode, isNotNull);
      expect(auth.isLoggedIn, isTrue);
      expect(auth.isAdmin, isTrue);
    });

    test(
      'resets the password on the server and rotates the recovery code',
      () async {
        final prefs = await SharedPreferences.getInstance();
        var offline = false;
        var resetSeen = false;
        final api = ApiClient(
          baseUrl: 'https://api.example.test/api/v1',
          prefs: prefs,
          httpClient: MockClient((request) async {
            if (offline) throw http.ClientException('offline');
            if (request.url.path == '/api/v1/auth/register') {
              return _json({
                'data': {
                  'user': _user(
                    id: '64b7f0c2a1b2c3d4e5f60701',
                    email: 'reset@example.com',
                    role: 'learner',
                  ),
                  'accessToken': 'access-1',
                  'refreshToken': 'refresh-1',
                  'recoveryCode': 'ABCD-EFGH-JKLM',
                },
              }, 201);
            }
            if (request.url.path == '/api/v1/auth/logout') {
              return http.Response('', 204);
            }
            if (request.url.path == '/api/v1/auth/reset-password') {
              resetSeen = true;
              expect(jsonDecode(request.body), {
                'email': 'reset@example.com',
                'recoveryCode': 'ABCD-EFGH-JKLM',
                'newPassword': 'NewStr0ng!Pass1',
                'confirmNewPassword': 'NewStr0ng!Pass1',
              });
              return _json({
                'data': {'recoveryCode': 'WXYZ-2345-6789'},
              });
            }
            return _error(404, 'NOT_FOUND', 'Not found.');
          }),
        );
        final auth = AuthService(prefs, iterations: 50, api: api);

        await auth.register(
          email: 'reset@example.com',
          password: _strongPassword,
          confirmPassword: _strongPassword,
        );
        await auth.logout();

        final reset = await auth.resetPassword(
          email: 'reset@example.com',
          recoveryCode: 'ABCD-EFGH-JKLM',
          newPassword: 'NewStr0ng!Pass1',
          confirmNewPassword: 'NewStr0ng!Pass1',
        );
        expect(resetSeen, isTrue);
        expect(reset.ok, isTrue);
        expect(reset.recoveryCode, 'WXYZ-2345-6789');

        // After the server-side reset, the new password also works offline and
        // the old one no longer does.
        offline = true;
        final oldLogin = await auth.login(
          email: 'reset@example.com',
          password: _strongPassword,
        );
        expect(oldLogin.error, AuthError.invalidCredentials);
        final newLogin = await auth.login(
          email: 'reset@example.com',
          password: 'NewStr0ng!Pass1',
        );
        expect(newLogin.ok, isTrue);
      },
    );

    test('administers server accounts through the admin endpoints', () async {
      final prefs = await SharedPreferences.getInstance();
      final requests = <String>[];
      var rejectDemotion = false;
      final api = ApiClient(
        baseUrl: 'https://api.example.test/api/v1',
        prefs: prefs,
        httpClient: MockClient((request) async {
          requests.add(
            '${request.method} ${request.url.path} '
            '${request.headers['Authorization'] ?? 'anonymous'}',
          );
          final path = request.url.path;
          if (path == '/api/v1/auth/login') {
            return _json({
              'data': {
                'user': _user(
                  id: '64b7f0c2a1b2c3d4e5f60701',
                  email: 'admin@example.com',
                  role: 'admin',
                ),
                'accessToken': 'access-1',
                'refreshToken': 'refresh-1',
              },
            });
          }
          if (path == '/api/v1/users' && request.method == 'GET') {
            expect(request.headers['Authorization'], 'Bearer access-1');
            return _json({
              'data': {
                'users': [
                  _user(
                    id: '64b7f0c2a1b2c3d4e5f60701',
                    email: 'admin@example.com',
                    role: 'admin',
                  ),
                  _user(
                    id: '64b7f0c2a1b2c3d4e5f60702',
                    email: 'learner@example.com',
                    role: 'learner',
                  ),
                ],
              },
            });
          }
          if (path == '/api/v1/users/64b7f0c2a1b2c3d4e5f60702/role') {
            if (rejectDemotion) {
              return _error(
                409,
                'LAST_ADMIN',
                'At least one administrator must remain.',
              );
            }
            expect(request.method, 'PATCH');
            expect(jsonDecode(request.body), {'role': 'admin'});
            return _json({
              'data': {
                'user': _user(
                  id: '64b7f0c2a1b2c3d4e5f60702',
                  email: 'learner@example.com',
                  role: 'admin',
                ),
              },
            });
          }
          if (path == '/api/v1/users/64b7f0c2a1b2c3d4e5f60702' &&
              request.method == 'DELETE') {
            return http.Response('', 204);
          }
          return _error(404, 'NOT_FOUND', 'Not found.');
        }),
      );
      final auth = AuthService(prefs, iterations: 50, api: api);
      final login = await auth.login(
        email: 'admin@example.com',
        password: _strongPassword,
      );
      expect(login.ok, isTrue);

      expect(await auth.refreshUsers(), isTrue);
      expect(auth.users.map((user) => user.email), [
        'admin@example.com',
        'learner@example.com',
      ]);
      expect(
        auth.users.firstWhere((u) => u.email == 'learner@example.com').id,
        '64b7f0c2a1b2c3d4e5f60702',
      );

      expect(
        await auth.setUserRole('learner@example.com', UserRole.admin),
        isTrue,
      );
      expect(auth.roleFor('learner@example.com'), UserRole.admin);
      expect(
        auth.users.firstWhere((u) => u.email == 'learner@example.com').role,
        UserRole.admin,
      );

      // The server's last-admin safeguard is respected without local changes.
      rejectDemotion = true;
      expect(
        await auth.setUserRole('learner@example.com', UserRole.learner),
        isFalse,
      );
      expect(auth.roleFor('learner@example.com'), UserRole.admin);
      rejectDemotion = false;

      // The signed-in administrator cannot delete their own account.
      final requestsBeforeSelfDelete = requests.length;
      expect(await auth.deleteUser('admin@example.com'), isFalse);
      expect(requests.length, requestsBeforeSelfDelete);

      expect(await auth.deleteUser('learner@example.com'), isTrue);
      expect(auth.users.map((user) => user.email), ['admin@example.com']);

      expect(
        await auth.setUserRole('missing@example.com', UserRole.admin),
        isFalse,
      );
    });
  });

  group('CloudSync and REST persistence', () {
    late SharedPreferences prefs;
    late List<String> requests;
    late Map<String, dynamic> serverLibrary;
    late Map<String, dynamic> serverProgress;
    late List<Map<String, dynamic>> serverFeedback;
    late Map<String, dynamic>? pushedContent;
    late bool serveCustomizedContent;
    var feedbackCounter = 0x19;
    late ApiClient api;
    late AuthService auth;
    late ContentService content;
    late LibraryService library;
    late ProgressService progress;
    late FeedbackService feedback;
    late CloudSync sync;

    String iso() => DateTime.now().toUtc().toIso8601String();

    Map<String, dynamic> feedbackJson(
      String id,
      String message, {
      String status = 'newFeedback',
      String? adminNote,
    }) => {
      'id': id,
      'category': 'general',
      'message': message,
      'createdAt': '2026-12-25T08:00:00.000Z',
      'authorEmail': 'admin@example.com',
      'status': status,
      'adminNote': adminNote,
    };

    setUp(() async {
      prefs = await SharedPreferences.getInstance();
      requests = <String>[];
      final lessonIds = kAllLessons.take(3).map((lesson) => lesson.id).toList();
      serverLibrary = {
        'bookmarks': [lessonIds[0]],
        'offline': [lessonIds[1]],
        'readingProgress': {lessonIds[0]: 0.5},
        'lastOpened': {lessonIds[0]: '2026-12-25T08:30:00.000Z'},
        'lastReadLessonId': lessonIds[0],
      };
      serverProgress = {
        'completedTopics': <String>[],
        'completedLessons': [lessonIds[0]],
        'completedLessonDates': {lessonIds[0]: '2026-12-25T09:00:00.000Z'},
        'activeDates': ['2026-12-25'],
      };
      serverFeedback = [
        feedbackJson('64b7f0c2a1b2c3d4e5f60718', 'Remote feedback'),
      ];
      pushedContent = null;
      serveCustomizedContent = false;

      api = ApiClient(
        baseUrl: 'https://api.example.test/api/v1',
        prefs: prefs,
        httpClient: MockClient((request) async {
          final path = request.url.path;
          requests.add('${request.method} $path');
          Map<String, dynamic> body() =>
              jsonDecode(request.body) as Map<String, dynamic>;

          if (path == '/api/v1/auth/login') {
            return _json({
              'data': {
                'user': _user(
                  id: '64b7f0c2a1b2c3d4e5f60701',
                  email: 'admin@example.com',
                  role: 'admin',
                ),
                'accessToken': 'access-1',
                'refreshToken': 'refresh-1',
              },
            });
          }
          if (path == '/api/v1/auth/logout') {
            expect(jsonDecode(request.body), {'refreshToken': 'refresh-1'});
            return http.Response('', 204);
          }
          if (path == '/api/v1/content' && request.method == 'GET') {
            if (serveCustomizedContent) {
              return _json({
                'data': {
                  'customized': true,
                  'modules': kBundledLearningModules
                      .map((module) => module.toJson())
                      .toList(),
                  'quizzes': <Object>[],
                  'updatedAt': '2026-12-25T10:00:00.000Z',
                },
              });
            }
            return _json({
              'data': {
                'customized': false,
                'modules': <Object>[],
                'quizzes': <Object>[],
                'updatedAt': null,
              },
            });
          }
          if (path == '/api/v1/content' && request.method == 'PUT') {
            pushedContent = body();
            return _json({
              'data': {
                'customized': true,
                ...pushedContent!,
                'updatedAt': '2026-12-25T10:00:00.000Z',
              },
            });
          }
          if (path == '/api/v1/library' && request.method == 'GET') {
            expect(request.headers['Authorization'], 'Bearer access-1');
            return _json({
              'data': {...serverLibrary, 'updatedAt': iso()},
            });
          }
          if (path == '/api/v1/library' && request.method == 'PUT') {
            expect(request.headers['Authorization'], 'Bearer access-1');
            serverLibrary = body();
            return _json({
              'data': {...serverLibrary, 'updatedAt': iso()},
            });
          }
          if (path == '/api/v1/progress' && request.method == 'GET') {
            expect(request.headers['Authorization'], 'Bearer access-1');
            return _json({
              'data': {...serverProgress, 'updatedAt': iso()},
            });
          }
          if (path == '/api/v1/progress' && request.method == 'PUT') {
            expect(request.headers['Authorization'], 'Bearer access-1');
            serverProgress = body();
            return _json({
              'data': {...serverProgress, 'updatedAt': iso()},
            });
          }
          if (path == '/api/v1/feedback' && request.method == 'GET') {
            expect(request.headers['Authorization'], 'Bearer access-1');
            return _json({
              'data': {'entries': serverFeedback},
            });
          }
          if (path == '/api/v1/feedback' && request.method == 'POST') {
            expect(request.headers['Authorization'], 'Bearer access-1');
            final payload = body();
            final suffix = (feedbackCounter++)
                .toRadixString(16)
                .padLeft(2, '0');
            final created = feedbackJson(
              '64b7f0c2a1b2c3d4e5f607$suffix',
              payload['message'] as String,
            )..['category'] = payload['category'];
            serverFeedback.add(created);
            return _json({'data': created}, 201);
          }
          if (path.startsWith('/api/v1/feedback/')) {
            final id = path.split('/').last;
            final index = serverFeedback.indexWhere(
              (entry) => entry['id'] == id,
            );
            if (request.method == 'PATCH') {
              final payload = body();
              if (index >= 0) {
                serverFeedback[index] = {
                  ...serverFeedback[index],
                  if (payload['status'] != null) 'status': payload['status'],
                  if (payload['adminNote'] != null)
                    'adminNote': payload['adminNote'],
                };
              }
              return _json({'data': serverFeedback[index]});
            }
            if (request.method == 'DELETE') {
              if (index >= 0) serverFeedback.removeAt(index);
              return http.Response('', 204);
            }
          }
          if (path == '/api/v1/users' && request.method == 'GET') {
            return _json({
              'data': {
                'users': [
                  _user(
                    id: '64b7f0c2a1b2c3d4e5f60701',
                    email: 'admin@example.com',
                    role: 'admin',
                  ),
                  _user(
                    id: '64b7f0c2a1b2c3d4e5f60702',
                    email: 'learner@example.com',
                    role: 'learner',
                  ),
                ],
              },
            });
          }
          return _error(404, 'NOT_FOUND', 'Unexpected ${request.method} $path');
        }),
      );

      auth = AuthService(prefs, iterations: 50, api: api);
      content = ContentService(prefs, null, api);
      library = LibraryService(prefs, null, api);
      progress = ProgressService(prefs, null, api);
      feedback = FeedbackService(prefs, null, api);
      sync = CloudSync(
        auth: auth,
        content: content,
        library: library,
        progress: progress,
        feedback: feedback,
        api: api,
      );
      sync.start();
      addTearDown(() {
        sync.dispose();
        syncLearningContent(kBundledLearningModules);
        syncQuizContent(kBundledQuizzes);
      });
    });

    test('pulls public content at start-up without signing in', () async {
      await pumpEventQueue();
      expect(requests, contains('GET /api/v1/content'));
      expect(content.isCustomized, isFalse);
      expect(auth.isLoggedIn, isFalse);
    });

    test(
      'syncs learner data, pushes offline edits and resets on logout',
      () async {
        await pumpEventQueue();
        final lessonIds = kAllLessons
            .take(3)
            .map((lesson) => lesson.id)
            .toList();

        // Feedback written before signing in is uploaded first and then
        // appears alongside server feedback after the pull.
        final offlineFeedback = await feedback.submit(
          category: FeedbackCategory.general,
          message: 'Written while offline',
          authorEmail: 'admin@example.com',
        );
        expect(offlineFeedback, isNotNull);
        expect(offlineFeedback!.id.startsWith('fb-'), isTrue);

        final login = await auth.login(
          email: 'admin@example.com',
          password: _strongPassword,
        );
        expect(login.ok, isTrue);
        await sync.syncNow();
        await pumpEventQueue();

        // Remote library and progress were pulled for the signed-in account.
        expect(library.isBookmarked(lessonIds[0]), isTrue);
        expect(library.isSavedOffline(lessonIds[1]), isTrue);
        expect(library.readingProgressFor(lessonIds[0]), 0.5);
        expect(library.lastReadLessonId, lessonIds[0]);
        expect(library.hasPendingCloudChanges, isFalse);

        expect(progress.isLessonCompleted(lessonIds[0]), isTrue);
        expect(progress.hasPendingCloudChanges, isFalse);

        final messages = feedback.entries.map((entry) => entry.message).toSet();
        expect(
          messages,
          containsAll(['Remote feedback', 'Written while offline']),
        );
        expect(
          feedback.entries.any((entry) => entry.id.startsWith('fb-')),
          isFalse,
        );
        expect(
          requests.indexOf('POST /api/v1/feedback') <
              requests.lastIndexOf('GET /api/v1/feedback'),
          isTrue,
        );

        // The admin account list is refreshed on sign-in.
        expect(auth.users.map((user) => user.email), [
          'admin@example.com',
          'learner@example.com',
        ]);

        // Changes after sign-in are pushed immediately.
        await library.setBookmarked(lessonIds[2], true);
        for (var i = 0; i < 50; i++) {
          if (!library.hasPendingCloudChanges) break;
          await Future<void>.delayed(Duration.zero);
        }
        expect(library.hasPendingCloudChanges, isFalse);
        expect(requests, contains('PUT /api/v1/library'));
        expect((serverLibrary['bookmarks'] as List).toSet(), {
          lessonIds[0],
          lessonIds[2],
        });
        expect(library.isBookmarked(lessonIds[2]), isTrue);

        await progress.setLessonCompleted(lessonIds[2], true);
        for (var i = 0; i < 50; i++) {
          if (!progress.hasPendingCloudChanges) break;
          await Future<void>.delayed(Duration.zero);
        }
        expect(progress.hasPendingCloudChanges, isFalse);
        expect(requests, contains('PUT /api/v1/progress'));
        expect((serverProgress['completedLessons'] as List).toSet(), {
          lessonIds[0],
          lessonIds[2],
        });
        expect(progress.isLessonCompleted(lessonIds[2]), isTrue);

        final newFeedback = await feedback.submit(
          category: FeedbackCategory.bug,
          message: 'Offline button sticks',
        );
        expect(newFeedback, isNotNull);
        final newId = newFeedback!.id;
        expect(newId.startsWith('fb-'), isFalse);
        expect(
          await feedback.updateStatus(newId, FeedbackStatus.reviewing),
          isTrue,
        );
        expect(await feedback.updateNote(newId, 'Investigating'), isTrue);
        final updated = feedback.entries.firstWhere(
          (entry) => entry.id == newId,
        );
        expect(updated.status, FeedbackStatus.reviewing);
        expect(updated.adminNote, 'Investigating');
        expect(await feedback.delete(newId), isTrue);
        expect(feedback.entries.any((entry) => entry.id == newId), isFalse);
        expect(requests, contains('PATCH /api/v1/feedback/$newId'));
        expect(requests, contains('DELETE /api/v1/feedback/$newId'));

        // Local content edits are queued and published as a full snapshot.
        await content.resetToDefaults();
        for (var i = 0; i < 50; i++) {
          if (!content.hasPendingCloudPush && pushedContent != null) break;
          await Future<void>.delayed(Duration.zero);
        }
        expect(content.hasPendingCloudPush, isFalse);
        expect(pushedContent, isNotNull);
        expect((pushedContent!['modules'] as List).length, 6);
        expect((pushedContent!['quizzes'] as List), isNotEmpty);

        // Published custom content can be pulled back.
        serveCustomizedContent = true;
        expect(await content.syncFromCloud(), isTrue);
        expect(content.isCustomized, isTrue);
        expect(content.quizzes, isEmpty);

        // Signing out clears cached per-user data but keeps public content.
        await auth.logout();
        await pumpEventQueue();
        expect(library.bookmarkCount, 0);
        expect(library.offlineCount, 0);
        expect(progress.completedLessonCount, 0);
        expect(feedback.count, 0);
        expect(content.isCustomized, isTrue);

        // Edits made while signed out are remembered and pushed before the
        // next pull, so local work is never overwritten on sign-in.
        await library.setBookmarked(lessonIds[1], true);
        await progress.setLessonCompleted(lessonIds[2], true);
        expect(library.hasPendingCloudChanges, isTrue);
        expect(progress.hasPendingCloudChanges, isTrue);
        expect(
          requests.where((item) => item == 'PUT /api/v1/library'),
          hasLength(1),
        );

        final secondLogin = await auth.login(
          email: 'admin@example.com',
          password: _strongPassword,
        );
        expect(secondLogin.ok, isTrue);
        await sync.syncNow();
        await pumpEventQueue();

        final libraryPutIndex = requests.lastIndexOf('PUT /api/v1/library');
        final libraryGetIndex = requests.lastIndexOf('GET /api/v1/library');
        expect(libraryPutIndex, greaterThan(0));
        expect(libraryPutIndex, lessThan(libraryGetIndex));
        expect(library.bookmarkedLessonIds, {lessonIds[1]});
        expect((serverLibrary['bookmarks'] as List), [lessonIds[1]]);
        expect(library.hasPendingCloudChanges, isFalse);

        final progressPutIndex = requests.lastIndexOf('PUT /api/v1/progress');
        final progressGetIndex = requests.lastIndexOf('GET /api/v1/progress');
        expect(progressPutIndex, greaterThan(0));
        expect(progressPutIndex, lessThan(progressGetIndex));
        expect(progress.completedLessons, {lessonIds[2]});
        expect((serverProgress['completedLessons'] as List), [lessonIds[2]]);
        expect(progress.hasPendingCloudChanges, isFalse);
      },
    );
  });
}
