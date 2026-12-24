import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../data/quiz_content.dart';
import '../l10n/app_strings.dart';
import '../models/quiz.dart';
import '../services/assessment_scope.dart';
import '../services/content_scope.dart';
import '../theme/app_theme.dart';
import '../utils/learning_visuals.dart';
import 'quiz_screen.dart';

/// Lists the practice quizzes and opens the selected quiz.
class QuizHubScreen extends StatelessWidget {
  const QuizHubScreen({super.key});

  void _openQuiz(BuildContext context, Quiz quiz) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => QuizScreen(quiz: quiz)));
  }

  Quiz? _quizForAttempt(QuizAttempt attempt) {
    for (final quiz in kQuizzes) {
      if (quiz.id == attempt.quizId && quiz.questions.isNotEmpty) return quiz;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    ContentScope.of(context);
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final assessment = AssessmentScope.of(context);
    final weakTopics = assessment.weakTopics;
    final activeQuizzes = kQuizzes
        .where((quiz) => quiz.questions.isNotEmpty)
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          strings.quizHubScreenTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppTheme.teal.withValues(alpha: 0.2),
                            theme.colorScheme.surfaceContainerLow,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: AppTheme.teal.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.quiz_rounded,
                              color: AppTheme.teal,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            strings.quizHubHeadline,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.18,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            strings.quizHubIntro,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (weakTopics.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      _WeakTopicsPanel(
                        attempts: weakTopics,
                        quizForAttempt: _quizForAttempt,
                        onStart: (quiz) => _openQuiz(context, quiz),
                      ),
                    ],
                    const SizedBox(height: 22),
                    for (final quiz in activeQuizzes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _QuizCard(
                          quiz: quiz,
                          latestAttempt: assessment.latestQuizAttempt(quiz.id),
                          bestScore: assessment.bestQuizScore(quiz.id),
                          onStart: () => _openQuiz(context, quiz),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeakTopicsPanel extends StatelessWidget {
  const _WeakTopicsPanel({
    required this.attempts,
    required this.quizForAttempt,
    required this.onStart,
  });

  final List<QuizAttempt> attempts;
  final Quiz? Function(QuizAttempt attempt) quizForAttempt;
  final void Function(Quiz quiz) onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer.withValues(alpha: 0.38),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: scheme.tertiary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: scheme.tertiary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.tips_and_updates_rounded,
                  color: scheme.tertiary,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.quizWeakTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      strings.quizWeakHubIntro,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          for (final attempt in attempts)
            if (quizForAttempt(attempt) case final quiz?)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.surface.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        moduleForId(attempt.moduleId).title
                            .resolve(languageCode),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        strings.quizWeakScore(
                          attempt.score,
                          attempt.total,
                          (attempt.ratio * 100).round(),
                        ),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: () => onStart(quiz),
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(strings.quizWeakRetake),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _QuizCard extends StatelessWidget {
  const _QuizCard({
    required this.quiz,
    required this.latestAttempt,
    required this.bestScore,
    required this.onStart,
  });

  final Quiz quiz;
  final QuizAttempt? latestAttempt;
  final int bestScore;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final color = moduleColor(quiz.moduleId);

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    moduleIcon(quiz.moduleId),
                    color: color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quiz.title.resolve(languageCode),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        quiz.description.resolve(languageCode),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  latestAttempt == null
                      ? Icons.radio_button_unchecked_rounded
                      : Icons.insights_rounded,
                  size: 17,
                  color: latestAttempt == null
                      ? scheme.onSurfaceVariant
                      : color,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    latestAttempt == null
                        ? strings.quizNotAttempted
                        : strings.quizBestScore(
                            bestScore,
                            quiz.questions.length,
                          ),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.format_list_bulleted_rounded,
                        size: 15,
                        color: color,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        strings.quizQuestionCount(quiz.questions.length),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: onStart,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(strings.quizStartButton),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
