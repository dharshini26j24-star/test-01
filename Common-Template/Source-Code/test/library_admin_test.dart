import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:licensia/data/learning_content.dart';
import 'package:licensia/data/quiz_content.dart';
import 'package:licensia/main.dart';
import 'package:licensia/models/feedback.dart';
import 'package:licensia/services/assessment_service.dart';
import 'package:licensia/services/auth_service.dart';
import 'package:licensia/services/content_service.dart';
import 'package:licensia/services/feedback_service.dart';
import 'package:licensia/services/library_service.dart';
import 'package:licensia/services/locale_controller.dart';
import 'package:licensia/services/progress_service.dart';

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

Future<void> _pumpApp(
  WidgetTester tester, {
  required AuthService auth,
  required LocaleController locale,
  required AssessmentService assessment,
  required ProgressService progress,
  required LibraryService library,
  required FeedbackService feedback,
  required ContentService content,
}) async {
  await tester.pumpWidget(
    LicensiaApp(
      authService: auth,
      localeController: locale,
      assessmentService: assessment,
      progressService: progress,
      libraryService: library,
      feedbackService: feedback,
      contentService: content,
    ),
  );
  await tester.pumpAndSettle();
  final getStarted = find.byType(FilledButton).first;
  await tester.ensureVisible(getStarted);
  await tester.tap(getStarted);
  await tester.pumpAndSettle();
}

Future<void> _tapBottom(WidgetTester tester, Finder finder) async {
  final scrollable = find.ancestor(
    of: finder,
    matching: find.byType(Scrollable),
  );
  if (scrollable.evaluate().isNotEmpty) {
    await tester.scrollUntilVisible(finder, 240, scrollable: scrollable.first);
    await tester.pumpAndSettle();
  }
  await _tapVisible(tester, finder);
}

Future<void> _tapTab(WidgetTester tester, String keyName) async {
  final finder = find.byKey(ValueKey(keyName));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}

Future<void> _confirmDelete(WidgetTester tester) async {
  final dialogDelete = find.descendant(
    of: find.byType(AlertDialog),
    matching: find.text('Delete'),
  );
  await tester.tap(dialogDelete);
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    resetLearningContent();
    resetQuizContent();
  });

  testWidgets(
    'lesson bookmarks, offline reading, progress and library flow work',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime(2026, 12, 24, 9);
      final auth = AuthService(prefs, iterations: 500);
      final locale = LocaleController(prefs);
      final assessment = AssessmentService(prefs);
      final progress = ProgressService(prefs, () => now);
      final library = LibraryService(prefs, () => now);
      final feedback = FeedbackService(prefs);
      final content = ContentService(prefs);

      await _pumpApp(
        tester,
        auth: auth,
        locale: locale,
        assessment: assessment,
        progress: progress,
        library: library,
        feedback: feedback,
        content: content,
      );

      await tester.tap(find.text('Learn'));
      await tester.pumpAndSettle();

      final firstLesson = kAllLessons.first;
      final lessonFinder = find.text(firstLesson.title.en);
      await _tapVisible(tester, lessonFinder);
      expect(find.text('Lesson 1 of 11'), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(const ValueKey('lesson-bookmark-action')),
      );
      expect(find.text('Remove bookmark'), findsWidgets);
      expect(library.isBookmarked(firstLesson.id), isTrue);

      await _tapVisible(
        tester,
        find.byKey(const ValueKey('lesson-offline-action')),
      );
      expect(find.text('Saved offline'), findsOneWidget);
      expect(library.isSavedOffline(firstLesson.id), isTrue);

      await tester.drag(find.byType(ListView).first, const Offset(0, -420));
      await tester.pumpAndSettle();
      expect(library.readingProgressFor(firstLesson.id), greaterThan(0));

      await _tapVisible(tester, find.text('Mark lesson complete'));
      expect(progress.isLessonCompleted(firstLesson.id), isTrue);
      expect(progress.lessonCompletedAt(firstLesson.id), now);
      expect(find.textContaining('Completed on'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      await _tapVisible(tester, find.text('Open library'));
      expect(find.text('My library'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('library-continue-card')),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('library-offline-${firstLesson.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('library-bookmark-${firstLesson.id}')),
        findsOneWidget,
      );
      expect(find.textContaining('Reading progress:'), findsWidgets);
      expect(find.textContaining('Completed on'), findsNothing);

      await _tapVisible(
        tester,
        find.byKey(ValueKey('library-bookmark-remove-${firstLesson.id}')),
      );
      expect(library.isBookmarked(firstLesson.id), isFalse);
      expect(
        find.byKey(ValueKey('library-bookmark-${firstLesson.id}')),
        findsNothing,
      );

      await _tapVisible(
        tester,
        find.byKey(ValueKey('library-offline-remove-${firstLesson.id}')),
      );
      expect(library.isSavedOffline(firstLesson.id), isFalse);
      expect(
        find.byKey(const ValueKey('library-offline-empty')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('library-bookmarks-empty')),
        findsOneWidget,
      );

      // Reopen from the continue card and confirm reading progress persisted.
      await _tapVisible(
        tester,
        find.byKey(const ValueKey('library-continue-card')),
      );
      expect(find.text('Lesson 1 of 11'), findsOneWidget);
      expect(find.text('Lesson completed'), findsWidgets);
    },
  );

  testWidgets('learner feedback and complete admin panel CRUD flow work', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final auth = AuthService(prefs, iterations: 500);
    await auth.register(
      email: 'admin@example.com',
      password: 'Str0ng!Pass',
      confirmPassword: 'Str0ng!Pass',
    );
    await auth.register(
      email: 'learner@example.com',
      password: 'Str0ng!Pass',
      confirmPassword: 'Str0ng!Pass',
    );
    await auth.login(email: 'admin@example.com', password: 'Str0ng!Pass');
    expect(auth.isAdmin, isTrue);

    final locale = LocaleController(prefs);
    final assessment = AssessmentService(prefs);
    final progress = ProgressService(prefs);
    final library = LibraryService(prefs);
    final feedback = FeedbackService(prefs);
    final content = ContentService(prefs);
    final seededFeedback = await feedback.submit(
      category: FeedbackCategory.bug,
      message: 'Offline lesson button overlaps',
      authorEmail: 'learner@example.com',
    );

    await _pumpApp(
      tester,
      auth: auth,
      locale: locale,
      assessment: assessment,
      progress: progress,
      library: library,
      feedback: feedback,
      content: content,
    );

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const ValueKey('account-admin-tile')));
    expect(find.text('Admin panel'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('admin-overview-lessons')),
      findsOneWidget,
    );

    // Users: promote, demote and delete a local account.
    await _tapTab(tester, 'admin-tab-users');
    expect(find.text('learner@example.com'), findsOneWidget);
    await _tapVisible(
      tester,
      find.byKey(const ValueKey('admin-user-role-learner@example.com')),
    );
    expect(auth.roleFor('learner@example.com'), UserRole.admin);
    await _tapVisible(
      tester,
      find.byKey(const ValueKey('admin-user-role-learner@example.com')),
    );
    expect(auth.roleFor('learner@example.com'), UserRole.learner);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey('admin-user-delete-learner@example.com')),
    );
    await _confirmDelete(tester);
    expect(auth.users, hasLength(1));
    expect(
      find.byKey(const ValueKey('admin-user-learner@example.com')),
      findsNothing,
    );

    // Lessons: create, edit and delete.
    await _tapTab(tester, 'admin-tab-lessons');
    await _tapVisible(tester, find.byKey(const ValueKey('admin-add-lesson')));
    await tester.enterText(
      find.byKey(const ValueKey('lesson-title-en')),
      'Admin Test Lesson',
    );
    await tester.enterText(
      find.byKey(const ValueKey('lesson-title-ta')),
      'நிர்வாக பாடம்',
    );
    await tester.enterText(
      find.byKey(const ValueKey('lesson-summary-en')),
      'A short lesson created from the admin panel.',
    );
    await tester.enterText(
      find.byKey(const ValueKey('lesson-section-heading-en-0')),
      'Overview',
    );
    await tester.enterText(
      find.byKey(const ValueKey('lesson-section-paragraphs-en-0')),
      'First paragraph.\nSecond paragraph.',
    );
    await tester.enterText(
      find.byKey(const ValueKey('lesson-takeaways-en')),
      'Remember this point.',
    );
    await tester.enterText(
      find.byKey(const ValueKey('lesson-example-en')),
      'An example from daily life.',
    );
    await _tapBottom(tester, find.byKey(const ValueKey('admin-save-lesson')));
    expect(content.lessonCount, 12);
    final addedLesson = content.modules.first.lessons.last;
    expect(addedLesson.title.en, 'Admin Test Lesson');
    expect(addedLesson.title.ta, 'நிர்வாக பாடம்');
    expect(addedLesson.sections.single.paragraphs, hasLength(2));
    expect(find.text('Admin Test Lesson'), findsOneWidget);

    await _tapVisible(
      tester,
      find.byKey(ValueKey('admin-edit-lesson-${addedLesson.id}')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('lesson-title-en')),
      'Admin Edited Lesson',
    );
    await _tapBottom(tester, find.byKey(const ValueKey('admin-save-lesson')));
    expect(content.lessonById(addedLesson.id)!.title.en, 'Admin Edited Lesson');
    expect(content.lessonCount, 12);
    expect(find.text('Admin Edited Lesson'), findsOneWidget);

    await _tapVisible(
      tester,
      find.byKey(ValueKey('admin-delete-lesson-${addedLesson.id}')),
    );
    await _confirmDelete(tester);
    expect(content.lessonById(addedLesson.id), isNull);
    expect(content.lessonCount, 11);

    // Quizzes and questions: create with a question, then delete.
    await _tapTab(tester, 'admin-tab-quizzes');
    await _tapVisible(tester, find.byKey(const ValueKey('admin-add-quiz')));
    await tester.enterText(
      find.byKey(const ValueKey('quiz-title-en')),
      'Admin Quiz Title',
    );
    await tester.enterText(
      find.byKey(const ValueKey('quiz-title-ta')),
      'நிர்வாக வினாவிடை',
    );
    await tester.enterText(
      find.byKey(const ValueKey('quiz-description-en')),
      'A quiz created locally by an administrator.',
    );
    await _tapVisible(tester, find.byKey(const ValueKey('admin-add-question')));
    await tester.enterText(
      find.byKey(const ValueKey('question-prompt-en')),
      'Which option is correct?',
    );
    for (var i = 0; i < 4; i++) {
      await tester.enterText(
        find.byKey(ValueKey('question-option-$i-en')),
        'Option ${String.fromCharCode(65 + i)}',
      );
    }
    await tester.enterText(
      find.byKey(const ValueKey('question-explanation-en')),
      'Option C is the right answer.',
    );
    await _tapVisible(tester, find.byKey(const ValueKey('question-correct-2')));
    await _tapBottom(tester, find.byKey(const ValueKey('admin-save-question')));
    expect(find.text('Which option is correct?'), findsOneWidget);
    await _tapBottom(tester, find.byKey(const ValueKey('admin-save-quiz')));
    final addedQuiz = kQuizzes.firstWhere(
      (quiz) => quiz.title.en == 'Admin Quiz Title',
    );
    expect(addedQuiz.questions, hasLength(1));
    expect(addedQuiz.questions.single.correctIndex, 2);
    expect(addedQuiz.questions.single.options[2].en, 'Option C');
    expect(find.text('Admin Quiz Title'), findsOneWidget);

    await _tapVisible(
      tester,
      find.byKey(ValueKey('admin-delete-quiz-${addedQuiz.id}')),
    );
    await _confirmDelete(tester);
    expect(content.quizById(addedQuiz.id), isNull);
    expect(content.quizCount, 6);

    // Feedback: advance status, add a note and delete.
    await _tapTab(tester, 'admin-tab-feedback');
    final feedbackId = seededFeedback!.id;
    expect(find.text('Offline lesson button overlaps'), findsOneWidget);
    await _tapVisible(
      tester,
      find.byKey(ValueKey('admin-feedback-advance-$feedbackId')),
    );
    expect(feedback.entries.single.status, FeedbackStatus.reviewing);

    await _tapVisible(
      tester,
      find.byKey(ValueKey('admin-feedback-note-$feedbackId')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('admin-note-field')),
      'Fixed in the next update',
    );
    await tester.tap(find.byKey(const ValueKey('admin-note-save')));
    await tester.pumpAndSettle();
    expect(feedback.entries.single.adminNote, 'Fixed in the next update');
    expect(find.textContaining('Fixed in the next update'), findsOneWidget);

    await _tapVisible(
      tester,
      find.byKey(ValueKey('admin-feedback-advance-$feedbackId')),
    );
    expect(feedback.entries.single.status, FeedbackStatus.resolved);
    expect(find.text('Reopen'), findsOneWidget);

    await _tapVisible(
      tester,
      find.byKey(ValueKey('admin-feedback-delete-$feedbackId')),
    );
    await _confirmDelete(tester);
    expect(feedback.count, 0);
    expect(find.byKey(const ValueKey('admin-feedback-empty')), findsOneWidget);
  });

  testWidgets('library, feedback and admin fit a narrow phone in Tamil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('licensia.locale', 'ta');
    final auth = AuthService(prefs, iterations: 500);
    await auth.register(
      email: 'admin@example.com',
      password: 'Str0ng!Pass',
      confirmPassword: 'Str0ng!Pass',
    );
    final locale = LocaleController(prefs);
    final assessment = AssessmentService(prefs);
    final progress = ProgressService(prefs);
    final library = LibraryService(prefs);
    final feedback = FeedbackService(prefs);
    final content = ContentService(prefs);
    final lessonId = kAllLessons.first.id;
    await library.setBookmarked(lessonId, true);
    await library.setSavedOffline(lessonId, true);
    await library.markOpened(lessonId);
    await feedback.submit(
      category: FeedbackCategory.general,
      message: 'தமிழ் கருத்து சோதனை',
      authorEmail: 'admin@example.com',
    );

    await _pumpApp(
      tester,
      auth: auth,
      locale: locale,
      assessment: assessment,
      progress: progress,
      library: library,
      feedback: feedback,
      content: content,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('கணக்கு'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await _tapVisible(tester, find.byKey(const ValueKey('account-admin-tile')));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();

    for (final tab in [
      'admin-tab-users',
      'admin-tab-lessons',
      'admin-tab-quizzes',
      'admin-tab-feedback',
      'admin-tab-overview',
    ]) {
      await _tapTab(tester, tab);
      expect(tester.takeException(), isNull);
    }

    await _tapTab(tester, 'admin-tab-lessons');
    await _tapVisible(tester, find.byKey(const ValueKey('admin-add-lesson')));
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('lesson-title-en')), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await _tapTab(tester, 'admin-tab-quizzes');
    await _tapVisible(tester, find.byKey(const ValueKey('admin-add-quiz')));
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('quiz-title-en')), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await _tapVisible(
      tester,
      find.byKey(const ValueKey('account-library-tile')),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await _tapVisible(
      tester,
      find.byKey(const ValueKey('account-feedback-tile')),
    );
    expect(tester.takeException(), isNull);
  });
}
