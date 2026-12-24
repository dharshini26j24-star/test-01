import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../l10n/app_strings.dart';
import '../models/learning.dart';
import '../services/progress_scope.dart';
import '../utils/learning_visuals.dart';

/// Full lesson reader with completion tracking and previous/next navigation.
class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key, required this.module, required this.lesson});

  final LearningModule module;
  final Lesson lesson;

  void _openLesson(BuildContext context, Lesson target) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => LessonScreen(module: module, lesson: target),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final progress = ProgressScope.of(context);
    final languageCode = strings.locale.languageCode;
    final index = kAllLessons.indexWhere((item) => item.id == lesson.id);
    final previous = index > 0 ? kAllLessons[index - 1] : null;
    final next = index >= 0 && index < kAllLessons.length - 1
        ? kAllLessons[index + 1]
        : null;
    final completed = progress.isLessonCompleted(lesson.id);
    final accent = moduleColor(module.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          module.title.resolve(languageCode),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 780),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MetaPill(
                          icon: Icons.menu_book_rounded,
                          label: strings.lessonOf(
                            index + 1,
                            kAllLessons.length,
                          ),
                          color: accent,
                        ),
                        _MetaPill(
                          icon: Icons.schedule_rounded,
                          label: strings.lessonMinutes(lesson.minutes),
                          color: accent,
                        ),
                        if (completed)
                          _MetaPill(
                            icon: Icons.check_circle_rounded,
                            label: strings.lessonCompleted,
                            color: scheme.primary,
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      lesson.title.resolve(languageCode),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.18,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      lesson.summary.resolve(languageCode),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 22),
                    for (final section in lesson.sections) ...[
                      Text(
                        section.heading.resolve(languageCode),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (final paragraph in section.paragraphs) ...[
                        Text(
                          paragraph.resolve(languageCode),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.65,
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      const SizedBox(height: 10),
                    ],
                    if (lesson.example != null) ...[
                      _CalloutCard(
                        icon: Icons.lightbulb_outline_rounded,
                        color: accent,
                        title: strings.lessonExample,
                        child: Text(
                          lesson.example!.resolve(languageCode),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.55,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                    _CalloutCard(
                      icon: Icons.fact_check_outlined,
                      color: accent,
                      title: strings.lessonTakeaways,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final takeaway in lesson.takeaways)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 3),
                                    child: Icon(
                                      Icons.check_circle_rounded,
                                      size: 18,
                                      color: accent,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      takeaway.resolve(languageCode),
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(height: 1.5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    if (completed)
                      OutlinedButton.icon(
                        onPressed: () =>
                            progress.setLessonCompleted(lesson.id, false),
                        icon: const Icon(Icons.check_circle_rounded),
                        label: Text(strings.lessonCompleted),
                      )
                    else
                      FilledButton.icon(
                        onPressed: () =>
                            progress.setLessonCompleted(lesson.id, true),
                        icon: const Icon(Icons.check_rounded),
                        label: Text(strings.lessonMarkComplete),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      strings.lessonFooterNote,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _LessonNavigation(
                      onPrevious: previous == null
                          ? null
                          : () => _openLesson(context, previous),
                      onNext: next == null
                          ? null
                          : () => _openLesson(context, next),
                      onBack: () => Navigator.of(context).maybePop(),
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

class _LessonNavigation extends StatelessWidget {
  const _LessonNavigation({
    required this.onPrevious,
    required this.onNext,
    required this.onBack,
  });

  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final previousButton = OutlinedButton.icon(
      onPressed: onPrevious,
      icon: const Icon(Icons.arrow_back_rounded),
      label: Text(strings.previousLesson),
    );
    final nextButton = FilledButton.icon(
      onPressed: onNext,
      icon: const Icon(Icons.arrow_forward_rounded),
      label: Text(strings.nextLesson),
    );
    final backButton = TextButton.icon(
      onPressed: onBack,
      icon: const Icon(Icons.grid_view_rounded),
      label: Text(strings.backToModules),
    );

    if (onPrevious == null && onNext == null) {
      return Center(child: backButton);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 520) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (onPrevious != null) previousButton,
              if (onPrevious != null && onNext != null)
                const SizedBox(height: 10),
              if (onNext != null) nextButton,
              if (onNext == null) ...[
                const SizedBox(height: 10),
                Center(child: backButton),
              ],
            ],
          );
        }

        return Row(
          children: [
            if (onPrevious != null)
              Expanded(child: previousButton)
            else
              const Spacer(),
            const SizedBox(width: 12),
            if (onNext != null)
              Expanded(child: nextButton)
            else
              Expanded(child: Center(child: backButton)),
          ],
        );
      },
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CalloutCard extends StatelessWidget {
  const _CalloutCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final Color color;
  final String title;
  final Widget child;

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
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 21),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
