import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:licensia/data/learning_content.dart';
import 'package:licensia/data/quiz_content.dart';
import 'package:licensia/models/assessment.dart';
import 'package:licensia/models/feedback.dart';
import 'package:licensia/models/learning.dart';
import 'package:licensia/models/quiz.dart';
import 'package:licensia/services/auth_service.dart';
import 'package:licensia/services/content_service.dart';
import 'package:licensia/services/feedback_service.dart';
import 'package:licensia/services/library_service.dart';
import 'package:licensia/services/progress_service.dart';

Lesson _lesson(String id, String title) => Lesson(
  id: id,
  title: LocalizedText(title, '$title TA'),
  summary: LocalizedText('Summary', 'சுருக்கம்'),
  minutes: 4,
  sections: const [
    LessonSection(
      heading: LocalizedText('Heading', 'தலைப்பு'),
      paragraphs: [LocalizedText('Paragraph', 'பத்தி')],
    ),
  ],
  takeaways: const [LocalizedText('Takeaway', 'குறிப்பு')],
);

QuizQuestion _question(String id, {int correctIndex = 1}) => QuizQuestion(
  id: id,
  prompt: const LocalizedText('Prompt', 'வினா'),
  options: const [
    LocalizedText('A', 'அ'),
    LocalizedText('B', 'ஆ'),
    LocalizedText('C', 'இ'),
    LocalizedText('D', 'ஈ'),
  ],
  correctIndex: correctIndex,
  explanation: const LocalizedText('Because', 'ஏனெனில்'),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    resetLearningContent();
    resetQuizContent();
  });

  group('LibraryService', () {
    test('stores bookmarks, offline lessons and reading progress', () async {
      final prefs = await SharedPreferences.getInstance();
      var now = DateTime(2026, 12, 24, 9);
      final service = LibraryService(prefs, () => now);
      final first = kAllLessons.first.id;
      final second = kAllLessons[1].id;

      expect(service.bookmarkCount, 0);
      expect(service.offlineCount, 0);
      expect(service.lastReadLessonId, isNull);

      await service.setBookmarked(first, true);
      expect(service.isBookmarked(first), isTrue);
      expect(service.bookmarkCount, 1);
      await service.toggleBookmark(first);
      expect(service.isBookmarked(first), isFalse);
      await service.setBookmarked(first, true);

      await service.setSavedOffline(second, true);
      expect(service.isSavedOffline(second), isTrue);
      expect(service.offlineLessonsSorted, [second]);

      now = now.add(const Duration(hours: 1));
      await service.markOpened(first);
      expect(service.lastReadLessonId, first);
      expect(service.bookmarkCount, 1);

      now = now.add(const Duration(minutes: 20));
      await service.saveReadingProgress(first, 0.42);
      expect(service.readingProgressFor(first), closeTo(0.42, 0.0001));
      expect(service.hasReadingProgress(first), isTrue);

      now = now.add(const Duration(minutes: 5));
      await service.saveReadingProgress(second, 1.8);
      expect(service.readingProgressFor(second), 1.0);
      expect(service.offlineLessonsSorted, [second]);

      // Unknown lesson ids are ignored.
      await service.setBookmarked('missing-lesson', true);
      await service.setSavedOffline('missing-lesson', true);
      await service.saveReadingProgress('missing-lesson', 0.5);
      expect(service.bookmarkCount, 1);
      expect(service.offlineCount, 1);

      final restored = LibraryService(prefs, () => now);
      expect(restored.isBookmarked(first), isTrue);
      expect(restored.isSavedOffline(second), isTrue);
      expect(restored.readingProgressFor(first), closeTo(0.42, 0.0001));
      expect(restored.readingProgressFor(second), 1.0);
      expect(restored.lastReadLessonId, second);
      expect(restored.offlineLessonsSorted, [second]);
      expect(restored.bookmarkedLessonsSorted, [first]);

      await restored.removeLessonData(first);
      expect(restored.isBookmarked(first), isFalse);
      expect(restored.hasReadingProgress(first), isFalse);
      expect(restored.lastReadLessonId, second);
    });

    test('ignores corrupt stored library data and supports reset', () async {
      SharedPreferences.setMockInitialValues({
        LibraryService.storageKey: '{not valid json',
      });
      final prefs = await SharedPreferences.getInstance();
      final service = LibraryService(prefs);
      expect(service.bookmarkCount, 0);
      expect(service.offlineCount, 0);

      await service.setBookmarked(kAllLessons.first.id, true);
      await service.reset();
      expect(service.bookmarkCount, 0);
      expect(LibraryService(prefs).bookmarkCount, 0);
    });
  });

  group('FeedbackService', () {
    test('submits, triages and persists feedback', () async {
      final prefs = await SharedPreferences.getInstance();
      var now = DateTime(2026, 12, 24, 10);
      final service = FeedbackService(prefs, () => now);

      expect(
        await service.submit(category: FeedbackCategory.bug, message: '   '),
        isNull,
      );
      final entry = await service.submit(
        category: FeedbackCategory.bug,
        message: '  Offline lesson button overlaps  ',
        authorEmail: ' learner@example.com ',
      );
      expect(entry, isNotNull);
      expect(entry!.message, 'Offline lesson button overlaps');
      expect(entry.authorEmail, 'learner@example.com');
      expect(entry.status, FeedbackStatus.newFeedback);
      expect(service.newCount, 1);

      now = now.add(const Duration(minutes: 5));
      final second = await service.submit(
        category: FeedbackCategory.feature,
        message: 'Add a dark theme preview',
      );
      expect(second, isNotNull);
      expect(second!.authorEmail, isNull);
      expect(service.entries.first.id, second.id);
      expect(service.count, 2);

      expect(
        await service.updateStatus(entry.id, FeedbackStatus.reviewing),
        isTrue,
      );
      expect(service.newCount, 1);
      expect(service.countForStatus(FeedbackStatus.reviewing), 1);
      expect(
        await service.updateNote(entry.id, '  Fixed in next build  '),
        isTrue,
      );
      expect(service.entries.last.adminNote, 'Fixed in next build');

      final restored = FeedbackService(prefs, () => now);
      expect(restored.count, 2);
      expect(restored.newCount, 1);
      final restoredEntry = restored.entries.last;
      expect(restoredEntry.status, FeedbackStatus.reviewing);
      expect(restoredEntry.adminNote, 'Fixed in next build');
      expect(restored.byStatus(FeedbackStatus.reviewing), hasLength(1));

      expect(await restored.updateNote(entry.id, '   '), isTrue);
      expect(restored.entries.last.adminNote, isNull);
      expect(await restored.delete(second.id), isTrue);
      expect(restored.count, 1);
      expect(await restored.delete('missing'), isFalse);
    });

    test('ignores corrupt stored feedback', () async {
      SharedPreferences.setMockInitialValues({
        FeedbackService.storageKey: jsonEncode([
          'not a map',
          {'id': 'bad', 'category': 'bug', 'message': ''},
        ]),
      });
      final prefs = await SharedPreferences.getInstance();
      expect(FeedbackService(prefs).count, 0);
    });
  });

  group('ProgressService lesson completion details', () {
    test('records completion timestamps and recent completions', () async {
      final prefs = await SharedPreferences.getInstance();
      var now = DateTime(2026, 12, 24, 9);
      final service = ProgressService(prefs, () => now);
      final module = moduleForTopic(AssessmentTopic.publicDomain);
      final first = module.lessons.first;
      final second = module.lessons.last;

      await service.setLessonCompleted(first.id, true);
      expect(service.lessonCompletedAt(first.id), now);

      now = now.add(const Duration(hours: 2));
      await service.setLessonCompleted(second.id, true);
      expect(service.lessonCompletedAt(second.id), now);
      expect(service.recentlyCompletedLessons(limit: 1), [second.id]);
      expect(service.recentlyCompletedLessons(), [second.id, first.id]);
      expect(service.lessonCompletionRatio, closeTo(2 / 11, 0.0001));

      final restored = ProgressService(prefs, () => now);
      expect(restored.isLessonCompleted(first.id), isTrue);
      expect(restored.lessonCompletedAt(second.id), now);

      await restored.setLessonCompleted(first.id, false);
      expect(restored.lessonCompletedAt(first.id), isNull);
      expect(restored.recentlyCompletedLessons(), [second.id]);
    });
  });

  group('ContentService', () {
    test('manages lessons, quizzes and questions offline', () async {
      final prefs = await SharedPreferences.getInstance();
      final content = ContentService(prefs, () => DateTime(2026, 12, 24));

      expect(content.modules, hasLength(6));
      expect(content.lessonCount, 11);
      expect(content.quizCount, 6);
      expect(content.questionCount, 24);
      expect(content.isCustomized, isFalse);

      final newLesson = _lesson(content.newLessonId(), 'Admin Added Lesson');
      expect(
        await content.saveLesson(LearningModuleId.copyrightBasics, newLesson),
        isTrue,
      );
      expect(content.lessonCount, 12);
      expect(content.isCustomized, isTrue);
      expect(findLessonById(newLesson.id), isNotNull);
      expect(
        moduleForLesson(newLesson.id)!.id,
        LearningModuleId.copyrightBasics,
      );
      expect(kAllLessons.any((lesson) => lesson.id == newLesson.id), isTrue);

      final moved = _lesson(newLesson.id, 'Admin Updated Lesson');
      expect(await content.saveLesson(LearningModuleId.fairUse, moved), isTrue);
      expect(moduleForLesson(newLesson.id)!.id, LearningModuleId.fairUse);
      expect(findLessonById(newLesson.id)!.title.en, 'Admin Updated Lesson');
      expect(
        content.modules
            .firstWhere((item) => item.id == LearningModuleId.copyrightBasics)
            .lessons
            .any((lesson) => lesson.id == newLesson.id),
        isFalse,
      );

      final quiz = Quiz(
        id: content.newQuizId(),
        moduleId: LearningModuleId.fairUse,
        title: const LocalizedText('Admin Quiz', 'நிர்வாக வினாவிடை'),
        description: const LocalizedText(
          'Created locally',
          'உள்ளூரில் உருவாக்கப்பட்டது',
        ),
        questions: const [],
      );
      expect(await content.saveQuiz(quiz), isTrue);
      expect(content.quizCount, 7);
      expect(content.quizById(quiz.id), isNotNull);

      final badQuestion = QuizQuestion(
        id: 'bad',
        prompt: const LocalizedText('Prompt', 'வினா'),
        options: const [LocalizedText('A', 'அ'), LocalizedText('B', 'ஆ')],
        correctIndex: 5,
        explanation: const LocalizedText('Because', 'ஏனெனில்'),
      );
      expect(await content.saveQuestion(quiz.id, badQuestion), isFalse);

      final question = _question(
        content.newQuestionId(quiz.id),
        correctIndex: 2,
      );
      expect(await content.saveQuestion(quiz.id, question), isTrue);
      expect(content.questionCount, 25);
      expect(content.quizById(quiz.id)!.questions.single.correctIndex, 2);

      final restored = ContentService(prefs);
      expect(restored.isCustomized, isTrue);
      expect(
        restored.lessonById(newLesson.id)!.title.en,
        'Admin Updated Lesson',
      );
      expect(restored.quizById(quiz.id)!.questions.single.id, question.id);
      expect(kQuizzes.any((item) => item.id == quiz.id), isTrue);

      final secondQuestion = _question(
        content.newQuestionId(quiz.id),
        correctIndex: 0,
      );
      expect(await restored.saveQuestion(quiz.id, secondQuestion), isTrue);
      expect(restored.quizById(quiz.id)!.questions, hasLength(2));

      expect(await restored.deleteQuestion(quiz.id, question.id), isTrue);
      expect(
        restored.quizById(quiz.id)!.questions.single.id,
        secondQuestion.id,
      );
      expect(await restored.deleteQuiz(quiz.id), isTrue);
      expect(restored.quizById(quiz.id), isNull);
      expect(await restored.deleteLesson(newLesson.id), isTrue);
      expect(restored.lessonById(newLesson.id), isNull);
      expect(restored.lessonCount, 11);

      await restored.resetToDefaults();
      expect(restored.isCustomized, isFalse);
      expect(restored.quizCount, 6);
      expect(restored.lessonCount, 11);
      expect(kQuizzes, hasLength(6));
    });

    test(
      'falls back to bundled content when stored overrides are corrupt',
      () async {
        SharedPreferences.setMockInitialValues({
          ContentService.storageKey: '{broken',
        });
        final prefs = await SharedPreferences.getInstance();
        final content = ContentService(prefs);
        expect(content.isCustomized, isFalse);
        expect(content.lessonCount, 11);
        expect(content.quizCount, 6);
        expect(kAllLessons, hasLength(11));
      },
    );
  });

  group('AuthService local roles', () {
    test('first account becomes admin and admin actions are guarded', () async {
      final prefs = await SharedPreferences.getInstance();
      final auth = AuthService(prefs, iterations: 500);

      final first = await auth.register(
        email: 'admin@example.com',
        password: 'Str0ng!Pass',
        confirmPassword: 'Str0ng!Pass',
      );
      expect(first.ok, isTrue);
      expect(auth.isAdmin, isTrue);
      expect(auth.currentRole, UserRole.admin);
      expect(auth.adminCount, 1);

      await auth.logout();
      final second = await auth.register(
        email: 'learner@example.com',
        password: 'Str0ng!Pass',
        confirmPassword: 'Str0ng!Pass',
      );
      expect(second.ok, isTrue);
      expect(auth.isAdmin, isFalse);
      expect(auth.users, hasLength(2));
      expect(auth.roleFor('admin@example.com'), UserRole.admin);

      await auth.logout();
      await auth.login(email: 'admin@example.com', password: 'Str0ng!Pass');
      expect(auth.isAdmin, isTrue);

      expect(
        await auth.setUserRole('learner@example.com', UserRole.admin),
        isTrue,
      );
      expect(auth.adminCount, 2);
      expect(
        await auth.setUserRole('learner@example.com', UserRole.learner),
        isTrue,
      );
      expect(auth.adminCount, 1);

      // The signed-in account cannot be deleted and the last admin is kept.
      expect(await auth.deleteUser('admin@example.com'), isFalse);
      expect(
        await auth.setUserRole('admin@example.com', UserRole.learner),
        isFalse,
      );
      expect(await auth.deleteUser('learner@example.com'), isTrue);
      expect(auth.users, hasLength(1));
      expect(await auth.deleteUser('missing@example.com'), isFalse);

      final restored = AuthService(prefs, iterations: 500);
      expect(restored.isAdmin, isTrue);
      expect(restored.users.single.email, 'admin@example.com');
    });

    test(
      'existing installs without roles migrate first account to admin',
      () async {
        final users = {
          'first@example.com': {
            'salt': 'c2FsdA==',
            'hash': 'aGFzaA==',
            'iterations': 500,
            'recoverySalt': 'c2FsdA==',
            'recoveryHash': 'aGFzaA==',
            'createdAt': DateTime.utc(2026, 1, 1).toIso8601String(),
          },
          'second@example.com': {
            'salt': 'c2FsdA==',
            'hash': 'aGFzaA==',
            'iterations': 500,
            'recoverySalt': 'c2FsdA==',
            'recoveryHash': 'aGFzaA==',
            'createdAt': DateTime.utc(2026, 1, 2).toIso8601String(),
          },
        };
        SharedPreferences.setMockInitialValues({
          'licensia.auth.users': jsonEncode(users),
        });
        final prefs = await SharedPreferences.getInstance();
        final auth = AuthService(prefs, iterations: 500);
        await Future<void>.delayed(Duration.zero);
        expect(auth.roleFor('first@example.com'), UserRole.admin);
        expect(auth.roleFor('second@example.com'), UserRole.learner);
        expect(auth.adminCount, 1);
      },
    );
  });
}
