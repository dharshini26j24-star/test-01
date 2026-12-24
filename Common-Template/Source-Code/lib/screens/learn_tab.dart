import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/assessment.dart';
import '../services/assessment_scope.dart';
import '../services/progress_scope.dart';
import '../services/progress_service.dart';
import 'assessment_screen.dart';

class LearnTab extends StatelessWidget {
  const LearnTab({super.key});

  @override
  Widget build(BuildContext context) {
    final service = AssessmentScope.of(context);
    final progress = ProgressScope.of(context);
    final result = service.result;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: result == null
                ? const _AssessmentIntro()
                : _PersonalizedPath(result: result, progress: progress),
          ),
        ),
      ],
    );
  }
}

class _AssessmentIntro extends StatelessWidget {
  const _AssessmentIntro();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 16),
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.6),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.quiz_rounded,
            size: 48,
            color: scheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          strings.assessmentTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          strings.assessmentIntro,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          strings.assessmentCovers,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const AssessmentScreen()),
          ),
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(strings.startAssessment),
        ),
      ],
    );
  }
}

class _PersonalizedPath extends StatelessWidget {
  const _PersonalizedPath({
    required this.result,
    required this.progress,
  });

  final AssessmentResult result;
  final ProgressService progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final allCorrect = result.incorrectTopics.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: scheme.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.yourAwarenessScore,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '${result.score} / ${result.total}',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          strings.assessmentLevel(result.level),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: result.ratio,
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  strings.assessmentLevelDescription(result.level),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          strings.personalizedLearningTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          allCorrect
              ? strings.allCorrectMessage
              : strings.personalizedLearningIntro,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 14),
        for (final topic in result.recommendedTopics)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _TopicCard(
              topic: topic,
              completed: progress.isTopicCompleted(topic),
              onToggle: () => progress.setTopicCompleted(
                topic,
                !progress.isTopicCompleted(topic),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AssessmentScreen()),
            ),
            icon: const Icon(Icons.refresh_rounded),
            label: Text(strings.retakeAssessment),
          ),
        ),
      ],
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.topic,
    required this.completed,
    required this.onToggle,
  });

  final AssessmentTopic topic;
  final bool completed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);

    return Card(
      color: scheme.surfaceContainerLow,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 6,
        ),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.school_outlined,
            color: scheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          strings.assessmentTopic(topic),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: completed ? scheme.onSurfaceVariant : null,
            decoration: completed ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          strings.assessmentTopicDescription(topic),
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.35,
          ),
        ),
        trailing: completed
            ? IconButton.filled(
                tooltip: strings.topicCompleted,
                onPressed: onToggle,
                icon: const Icon(Icons.check_rounded),
              )
            : IconButton.outlined(
                tooltip: strings.markTopicCompleted,
                onPressed: onToggle,
                icon: const Icon(Icons.check_rounded),
              ),
      ),
    );
  }
}
