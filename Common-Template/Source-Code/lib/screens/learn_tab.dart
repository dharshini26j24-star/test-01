import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../l10n/app_strings.dart';
import '../models/assessment.dart';
import '../models/learning.dart';
import '../services/assessment_scope.dart';
import '../services/content_scope.dart';
import '../services/progress_scope.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../utils/learning_visuals.dart';
import 'assessment_screen.dart';
import 'certification_hub_screen.dart';
import 'copyright_basics_screen.dart';
import 'creative_commons_screen.dart';
import 'faq_screen.dart';
import 'glossary_screen.dart';
import 'learning_assistant_screen.dart';
import 'lesson_screen.dart';
import 'library_screen.dart';
import 'public_domain_guide_screen.dart';
import 'quiz_hub_screen.dart';
import 'search_screen.dart';
import 'tasl_guide_screen.dart';

class LearnTab extends StatelessWidget {
  const LearnTab({super.key});

  @override
  Widget build(BuildContext context) {
    ContentScope.of(context);
    final assessment = AssessmentScope.of(context);
    final result = assessment.result;
    final progress = ProgressScope.of(context);
    final weakModuleIds = assessment.weakTopics
        .map((attempt) => attempt.moduleId)
        .toList(growable: false);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SearchBanner(),
                const SizedBox(height: 20),
                if (result == null)
                  const _AssessmentIntro()
                else
                  _PathSummary(result: result),
                const SizedBox(height: 20),
                const _GuideBanner(kind: _GuideKind.myLibrary),
                const SizedBox(height: 12),
                const _GuideBanner(kind: _GuideKind.learningAssistant),
                const SizedBox(height: 12),
                const _GuideBanner(kind: _GuideKind.copyrightBasics),
                const SizedBox(height: 12),
                const _GuideBanner(kind: _GuideKind.glossary),
                const SizedBox(height: 12),
                const _GuideBanner(kind: _GuideKind.creativeCommons),
                const SizedBox(height: 12),
                const _GuideBanner(kind: _GuideKind.publicDomain),
                const SizedBox(height: 12),
                const _GuideBanner(kind: _GuideKind.taslAttribution),
                const SizedBox(height: 12),
                const _GuideBanner(kind: _GuideKind.practiceQuizzes),
                const SizedBox(height: 12),
                const _GuideBanner(kind: _GuideKind.certification),
                const SizedBox(height: 12),
                const _GuideBanner(kind: _GuideKind.faq),
                const SizedBox(height: 24),
                _ModulesHeader(
                  modules: kLearningModules.length,
                  lessons: kAllLessons.length,
                ),
                const SizedBox(height: 14),
                for (final module in _orderedModules(result, weakModuleIds))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _ModuleCard(
                      module: module,
                      result: result,
                      progress: progress,
                      isWeak: weakModuleIds.contains(module.id),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

List<LearningModule> _orderedModules(
  AssessmentResult? result,
  List<LearningModuleId> weakModuleIds,
) {
  final ordered = <LearningModule>[];
  for (final id in weakModuleIds) {
    ordered.add(moduleForId(id));
  }
  if (result != null) {
    for (final topic in result.recommendedTopics) {
      final module = moduleForTopic(topic);
      if (!ordered.contains(module)) ordered.add(module);
    }
  }
  for (final module in kLearningModules) {
    if (!ordered.contains(module)) ordered.add(module);
  }
  return ordered;
}

class _SearchBanner extends StatelessWidget {
  const _SearchBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);

    return Card(
      color: scheme.secondaryContainer.withValues(alpha: 0.55),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const SearchScreen())),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.search_rounded,
                  color: scheme.onSecondaryContainer,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.searchCtaTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      strings.searchCtaSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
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
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.6),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.quiz_rounded,
            size: 44,
            color: scheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 18),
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
        const SizedBox(height: 22),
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

class _PathSummary extends StatelessWidget {
  const _PathSummary({required this.result});

  final AssessmentResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final allCorrect = result.incorrectTopics.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
      ],
    );
  }
}

enum _GuideKind {
  myLibrary,
  learningAssistant,
  copyrightBasics,
  glossary,
  creativeCommons,
  publicDomain,
  taslAttribution,
  practiceQuizzes,
  certification,
  faq,
}

class _GuideBanner extends StatelessWidget {
  const _GuideBanner({required this.kind});

  final _GuideKind kind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);

    final IconData iconData;
    final String title;
    final String subtitle;
    final String buttonLabel;
    final IconData buttonIcon;
    final Color accent;
    final Color cardColor;
    final WidgetBuilder pageBuilder;

    switch (kind) {
      case _GuideKind.myLibrary:
        iconData = Icons.collections_bookmark_rounded;
        title = strings.libraryBannerTitle;
        subtitle = strings.libraryBannerSubtitle;
        buttonLabel = strings.libraryBannerButton;
        buttonIcon = Icons.bookmarks_rounded;
        accent = scheme.primary;
        cardColor = scheme.primaryContainer.withValues(alpha: 0.4);
        pageBuilder = (_) => const LibraryScreen();
      case _GuideKind.learningAssistant:
        iconData = Icons.auto_awesome_rounded;
        title = strings.assistantBannerTitle;
        subtitle = strings.assistantBannerSubtitle;
        buttonLabel = strings.assistantBannerButton;
        buttonIcon = Icons.chat_bubble_outline_rounded;
        accent = AppTheme.teal;
        cardColor = AppTheme.teal.withValues(alpha: 0.1);
        pageBuilder = (_) => const LearningAssistantScreen();
      case _GuideKind.copyrightBasics:
        iconData = Icons.auto_stories_rounded;
        title = strings.copyrightBasicsGuideTitle;
        subtitle = strings.copyrightBasicsGuideSubtitle;
        buttonLabel = strings.copyrightBasicsGuideButton;
        buttonIcon = Icons.menu_book_rounded;
        accent = scheme.primary;
        cardColor = scheme.primaryContainer.withValues(alpha: 0.45);
        pageBuilder = (_) => const CopyrightBasicsScreen();
      case _GuideKind.glossary:
        iconData = Icons.menu_book_rounded;
        title = strings.glossaryBannerTitle;
        subtitle = strings.glossaryBannerSubtitle;
        buttonLabel = strings.glossaryBannerButton;
        buttonIcon = Icons.library_books_rounded;
        accent = scheme.secondary;
        cardColor = scheme.secondaryContainer.withValues(alpha: 0.5);
        pageBuilder = (_) => const GlossaryScreen();
      case _GuideKind.creativeCommons:
        iconData = Icons.public_rounded;
        title = strings.ccGuideTitle;
        subtitle = strings.ccGuideSubtitle;
        buttonLabel = strings.ccGuideButton;
        buttonIcon = Icons.compare_arrows_rounded;
        accent = AppTheme.amber;
        cardColor = AppTheme.amber.withValues(alpha: 0.12);
        pageBuilder = (_) => const CreativeCommonsGuideScreen();
      case _GuideKind.publicDomain:
        iconData = Icons.lock_open_rounded;
        title = strings.pdGuideTitle;
        subtitle = strings.pdGuideSubtitle;
        buttonLabel = strings.pdGuideButton;
        buttonIcon = Icons.menu_book_rounded;
        accent = AppTheme.indigo;
        cardColor = AppTheme.indigo.withValues(alpha: 0.1);
        pageBuilder = (_) => const PublicDomainGuideScreen();
      case _GuideKind.taslAttribution:
        iconData = Icons.assignment_ind_rounded;
        title = strings.taslGuideTitle;
        subtitle = strings.taslGuideSubtitle;
        buttonLabel = strings.taslGuideButton;
        buttonIcon = Icons.badge_outlined;
        accent = AppTheme.teal;
        cardColor = AppTheme.teal.withValues(alpha: 0.1);
        pageBuilder = (_) => const TaslGuideScreen();
      case _GuideKind.practiceQuizzes:
        iconData = Icons.quiz_rounded;
        title = strings.quizBannerTitle;
        subtitle = strings.quizBannerSubtitle;
        buttonLabel = strings.quizBannerButton;
        buttonIcon = Icons.play_arrow_rounded;
        accent = scheme.primary;
        cardColor = scheme.primaryContainer.withValues(alpha: 0.35);
        pageBuilder = (_) => const QuizHubScreen();
      case _GuideKind.certification:
        iconData = Icons.workspace_premium_rounded;
        title = strings.certBannerTitle;
        subtitle = strings.certBannerSubtitle;
        buttonLabel = strings.certBannerButton;
        buttonIcon = Icons.emoji_events_rounded;
        accent = AppTheme.amber;
        cardColor = AppTheme.amber.withValues(alpha: 0.12);
        pageBuilder = (_) => const CertificationHubScreen();
      case _GuideKind.faq:
        iconData = Icons.help_center_rounded;
        title = strings.faqBannerTitle;
        subtitle = strings.faqBannerSubtitle;
        buttonLabel = strings.faqBannerButton;
        buttonIcon = Icons.question_answer_rounded;
        accent = AppTheme.indigo;
        cardColor = AppTheme.indigo.withValues(alpha: 0.1);
        pageBuilder = (_) => const FaqScreen();
    }

    final icon = Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(iconData, color: accent, size: 25),
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );
    final button = FilledButton.icon(
      onPressed: () =>
          Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: pageBuilder)),
      icon: Icon(buttonIcon),
      label: Text(buttonLabel),
    );

    return Card(
      color: cardColor,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 560) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      icon,
                      const SizedBox(width: 12),
                      Expanded(child: text),
                    ],
                  ),
                  const SizedBox(height: 14),
                  button,
                ],
              );
            }
            return Row(
              children: [
                icon,
                const SizedBox(width: 12),
                Expanded(child: text),
                const SizedBox(width: 16),
                button,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ModulesHeader extends StatelessWidget {
  const _ModulesHeader({required this.modules, required this.lessons});

  final int modules;
  final int lessons;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.learningModulesTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          strings.learningModulesSummary(modules, lessons),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.module,
    required this.result,
    required this.progress,
    required this.isWeak,
  });

  final LearningModule module;
  final AssessmentResult? result;
  final ProgressService progress;
  final bool isWeak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final accent = moduleColor(module.id);
    final topic = module.topic;
    final reviewed = topic != null && progress.isTopicCompleted(topic);
    final recommended =
        isWeak ||
        (result != null &&
            topic != null &&
            result!.recommendedTopics.contains(topic) &&
            !reviewed);
    final completedLessons = progress.completedLessonsFor(module);
    final moduleComplete = progress.isModuleComplete(module);
    final ratio = module.lessons.isEmpty
        ? 0.0
        : completedLessons / module.lessons.length;

    return Card(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(moduleIcon(module.id), color: accent, size: 25),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        module.title.resolve(languageCode),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      if (recommended) ...[
                        const SizedBox(height: 6),
                        _ModuleTag(
                          icon: isWeak
                              ? Icons.tips_and_updates_rounded
                              : Icons.auto_awesome_rounded,
                          label: isWeak
                              ? strings.quizWeakBadge
                              : strings.moduleRecommended,
                          color: isWeak ? scheme.tertiary : accent,
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        module.description.resolve(languageCode),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                if (topic != null) ...[
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: reviewed
                        ? strings.topicCompleted
                        : strings.markTopicCompleted,
                    onPressed: () =>
                        progress.setTopicCompleted(topic, !reviewed),
                    icon: Icon(
                      reviewed
                          ? Icons.check_circle_rounded
                          : Icons.check_circle_outline_rounded,
                    ),
                    style: reviewed
                        ? IconButton.styleFrom(
                            backgroundColor: scheme.primary,
                            foregroundColor: scheme.onPrimary,
                          )
                        : IconButton.styleFrom(
                            foregroundColor: scheme.onSurfaceVariant,
                            side: BorderSide(color: scheme.outlineVariant),
                          ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    strings.moduleLessonsProgress(
                      completedLessons,
                      module.lessons.length,
                    ),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (moduleComplete)
                  _ModuleTag(
                    icon: Icons.verified_rounded,
                    label: strings.moduleComplete,
                    color: scheme.primary,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 6,
                color: accent,
                backgroundColor: accent.withValues(alpha: 0.16),
              ),
            ),
            const SizedBox(height: 10),
            Divider(height: 1, color: scheme.outlineVariant),
            for (var i = 0; i < module.lessons.length; i++)
              _LessonRow(
                module: module,
                lesson: module.lessons[i],
                number: i + 1,
                completed: progress.isLessonCompleted(module.lessons[i].id),
              ),
          ],
        ),
      ),
    );
  }
}

class _ModuleTag extends StatelessWidget {
  const _ModuleTag({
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
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Wrap(
        spacing: 5,
        runSpacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Icon(icon, size: 14, color: color),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.module,
    required this.lesson,
    required this.number,
    required this.completed,
  });

  final LearningModule module;
  final Lesson lesson;
  final int number;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final accent = moduleColor(module.id);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => LessonScreen(module: module, lesson: lesson),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 2),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: completed ? accent : accent.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: completed
                  ? Icon(Icons.check_rounded, size: 19, color: scheme.surface)
                  : Text(
                      '$number',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title.resolve(languageCode),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    strings.lessonMinutes(lesson.minutes),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
