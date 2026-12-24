import 'package:material_ui/material_ui.dart';

import '../data/certification_content.dart';
import '../data/learning_content.dart';
import '../data/quiz_content.dart';
import '../l10n/app_strings.dart';
import '../models/assessment.dart';
import '../models/learning.dart';
import '../models/quiz.dart';
import '../services/assessment_scope.dart';
import '../services/content_scope.dart';
import '../services/progress_scope.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import 'certificate_screen.dart';
import 'certification_hub_screen.dart';
import 'quiz_screen.dart';

/// Personalized learning dashboard shown on the Home tab.
class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key, required this.onOpenLearn});

  final VoidCallback onOpenLearn;

  @override
  Widget build(BuildContext context) {
    ContentScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final assessment = AssessmentScope.of(context);
    final progress = ProgressScope.of(context);
    final result = assessment.result;
    final recommendations =
        result?.nextTopics(progress.completedTopics) ??
        const <AssessmentTopic>[];
    final weakTopics = assessment.weakTopics;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  result == null ? strings.homeTitle : strings.dashboardTitle,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  strings.dashboardSubtitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 22),
                _StatsGrid(
                  result: result,
                  bestScore: assessment.bestScore,
                  attempts: assessment.attemptCount,
                  progress: progress,
                ),
                const SizedBox(height: 22),
                _LevelCard(
                  result: result,
                  progress: progress,
                  onOpenLearn: onOpenLearn,
                ),
                const SizedBox(height: 22),
                const _CertificationSummaryCard(),
                const SizedBox(height: 28),
                _RecommendationsSection(
                  result: result,
                  recommendations: recommendations,
                  onOpenLearn: onOpenLearn,
                ),
                if (weakTopics.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  _WeakTopicsSection(
                    attempts: weakTopics,
                    onOpenLearn: onOpenLearn,
                  ),
                ],
                if (assessment.history.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  _QuizHistorySection(history: assessment.history),
                ],
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.result,
    required this.bestScore,
    required this.attempts,
    required this.progress,
  });

  final AssessmentResult? result;
  final int bestScore;
  final int attempts;
  final ProgressService progress;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final result = this.result;

    final cards = <Widget>[
      _StatCard(
        icon: Icons.track_changes_rounded,
        color: AppTheme.teal,
        label: strings.dashboardProgress,
        value: '${progress.completedCount} / ${progress.totalTopics}',
        caption: strings.dashboardTopicsCompleted,
        progressValue: progress.totalTopics == 0
            ? 0
            : progress.completedCount / progress.totalTopics,
        footnote: strings.dashboardLessonsCompleted(
          progress.completedLessonCount,
          progress.totalLessons,
        ),
      ),
      _StatCard(
        icon: Icons.local_fire_department_rounded,
        color: AppTheme.amber,
        label: strings.dashboardStreak,
        value: strings.dashboardDays(progress.currentStreak),
        caption: progress.activeToday
            ? strings.streakActiveToday
            : (progress.currentStreak > 0
                  ? strings.streakKeepGoing
                  : strings.streakStartToday),
        footnote: strings.dashboardLongestStreak(progress.longestStreak),
      ),
      _StatCard(
        icon: Icons.quiz_rounded,
        color: AppTheme.indigo,
        label: strings.dashboardQuizScore,
        value: result == null ? '—' : '${result.score} / ${result.total}',
        caption: result == null
            ? strings.dashboardNotTaken
            : strings.dashboardBestScore(bestScore, result.total),
        footnote: result == null ? null : strings.dashboardAttempts(attempts),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 760 ? 3 : (width >= 460 ? 2 : 1);
        const spacing = 12.0;
        final cardWidth = (width - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final card in cards) SizedBox(width: cardWidth, child: card),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.caption,
    this.footnote,
    this.progressValue,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String caption;
  final String? footnote;
  final double? progressValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _IconBadge(icon: icon, color: color, size: 40),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              caption,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.35,
              ),
            ),
            if (progressValue != null) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progressValue,
                  minHeight: 6,
                  color: color,
                  backgroundColor: color.withValues(alpha: 0.16),
                ),
              ),
            ],
            if (footnote != null) ...[
              const SizedBox(height: 8),
              Text(
                footnote!,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.result,
    required this.progress,
    required this.onOpenLearn,
  });

  final AssessmentResult? result;
  final ProgressService progress;
  final VoidCallback onOpenLearn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final result = this.result;

    if (result == null) {
      return Card(
        color: scheme.surfaceContainerLow,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _IconBadge(
                    icon: Icons.quiz_rounded,
                    color: scheme.primary,
                    size: 52,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.dashboardCheckTitle,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          strings.dashboardCheckMessage,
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
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  onPressed: onOpenLearn,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(strings.dashboardStartCheck),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final level = result.level;
    final ratio = progress.totalTopics == 0
        ? 0.0
        : progress.completedCount / progress.totalTopics;
    final percent = (ratio * 100).round();

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _IconBadge(
                  icon: _levelIcon(level),
                  color: scheme.primary,
                  size: 52,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.dashboardYourLevel,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        strings.assessmentLevel(level),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              strings.assessmentLevelDescription(level),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    strings.dashboardPathProgress(
                      progress.completedCount,
                      progress.totalTopics,
                    ),
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$percent%',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(value: ratio, minHeight: 8),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: onOpenLearn,
                icon: const Icon(Icons.menu_book_rounded),
                label: Text(strings.dashboardOpenLearningPath),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CertificationSummaryCard extends StatelessWidget {
  const _CertificationSummaryCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final assessment = AssessmentScope.of(context);
    final total = kCertificationAssessments.length;
    final earned = assessment.certifiedCount;
    final certificates = assessment.certificates;
    final latestCertificate = certificates.isEmpty ? null : certificates.last;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _IconBadge(
                  icon: Icons.workspace_premium_rounded,
                  color: AppTheme.amber,
                  size: 52,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.certDashboardTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        strings.certDashboardMessage,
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
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    strings.certEarnedCount(earned, total),
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$earned / $total',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppTheme.amber,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : earned / total,
                minHeight: 8,
                color: AppTheme.amber,
                backgroundColor: AppTheme.amber.withValues(alpha: 0.16),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CertificationHubScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.emoji_events_rounded),
                  label: Text(strings.certDashboardOpen),
                ),
                if (latestCertificate != null)
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            CertificateScreen(certificate: latestCertificate),
                      ),
                    ),
                    icon: const Icon(Icons.workspace_premium_rounded),
                    label: Text(strings.certViewCertificate),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RecommendationsSection extends StatelessWidget {
  const _RecommendationsSection({
    required this.result,
    required this.recommendations,
    required this.onOpenLearn,
  });

  final AssessmentResult? result;
  final List<AssessmentTopic> recommendations;
  final VoidCallback onOpenLearn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final result = this.result;
    final shown = recommendations.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.dashboardRecommendations,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          result == null
              ? strings.dashboardRecommendationsNoAssessment
              : strings.dashboardRecommendationsSubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        if (result != null && recommendations.isEmpty) ...[
          const SizedBox(height: 14),
          Card(
            color: scheme.primaryContainer.withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _IconBadge(
                        icon: Icons.emoji_events_rounded,
                        color: AppTheme.amber,
                        size: 44,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          strings.dashboardAllComplete,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.4,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: onOpenLearn,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(strings.retakeAssessment),
                  ),
                ],
              ),
            ),
          ),
        ] else if (result != null) ...[
          const SizedBox(height: 14),
          for (final topic in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _RecommendationCard(topic: topic, onTap: onOpenLearn),
            ),
          if (recommendations.length > shown.length)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onOpenLearn,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: Text(strings.dashboardViewAll),
              ),
            ),
        ],
      ],
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.topic, required this.onTap});

  final AssessmentTopic topic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);

    return Card(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _IconBadge(
                icon: Icons.school_outlined,
                color: scheme.primary,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.assessmentTopic(topic),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      strings.assessmentTopicDescription(topic),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, color: scheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeakTopicsSection extends StatelessWidget {
  const _WeakTopicsSection({required this.attempts, required this.onOpenLearn});

  final List<QuizAttempt> attempts;
  final VoidCallback onOpenLearn;

  Quiz? _quizForModule(LearningModuleId moduleId) {
    for (final quiz in kQuizzes) {
      if (quiz.moduleId == moduleId && quiz.questions.isNotEmpty) return quiz;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final shown = attempts.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.quizWeakTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          strings.quizWeakSubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 14),
        for (final attempt in shown)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _WeakTopicCard(
              attempt: attempt,
              quiz: _quizForModule(attempt.moduleId),
              onOpenLearn: onOpenLearn,
            ),
          ),
      ],
    );
  }
}

class _WeakTopicCard extends StatelessWidget {
  const _WeakTopicCard({
    required this.attempt,
    required this.quiz,
    required this.onOpenLearn,
  });

  final QuizAttempt attempt;
  final Quiz? quiz;
  final VoidCallback onOpenLearn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final module = moduleForId(attempt.moduleId);
    final percent = (attempt.ratio * 100).round();
    final quiz = this.quiz;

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
                _IconBadge(
                  icon: Icons.tips_and_updates_rounded,
                  color: scheme.tertiary,
                  size: 44,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        module.title.resolve(languageCode),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.tertiaryContainer.withValues(
                                alpha: 0.7,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              strings.quizWeakBadge,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onTertiaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            strings.quizWeakScore(
                              attempt.score,
                              attempt.total,
                              percent,
                            ),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: attempt.ratio,
                minHeight: 6,
                color: scheme.tertiary,
                backgroundColor: scheme.tertiary.withValues(alpha: 0.16),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                if (quiz != null)
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => QuizScreen(quiz: quiz),
                      ),
                    ),
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(strings.quizWeakRetake),
                  ),
                OutlinedButton.icon(
                  onPressed: onOpenLearn,
                  icon: const Icon(Icons.menu_book_rounded),
                  label: Text(strings.quizWeakReviewTopic),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizHistorySection extends StatelessWidget {
  const _QuizHistorySection({required this.history});

  final List<AssessmentResult> history;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final start = history.length > 3 ? history.length - 3 : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.quizHistoryTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: scheme.surfaceContainerLow,
          child: Column(
            children: [
              for (var i = history.length - 1; i >= start; i--) ...[
                if (i != history.length - 1) const Divider(height: 1),
                _QuizHistoryRow(number: i + 1, attempt: history[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _QuizHistoryRow extends StatelessWidget {
  const _QuizHistoryRow({required this.number, required this.attempt});

  final int number;
  final AssessmentResult attempt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: scheme.primaryContainer,
        child: Text(
          '$number',
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.onPrimaryContainer,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      title: Text(
        strings.attemptNumber(number),
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        strings.assessmentLevel(attempt.level),
        style: theme.textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      trailing: Text(
        '${attempt.score} / ${attempt.total}',
        style: theme.textTheme.titleMedium?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon, required this.color, this.size = 44});

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, color: color, size: size * 0.55),
    );
  }
}

IconData _levelIcon(AssessmentLevel level) {
  switch (level) {
    case AssessmentLevel.beginner:
      return Icons.school_outlined;
    case AssessmentLevel.intermediate:
      return Icons.auto_stories_rounded;
    case AssessmentLevel.advanced:
      return Icons.workspace_premium_rounded;
  }
}
