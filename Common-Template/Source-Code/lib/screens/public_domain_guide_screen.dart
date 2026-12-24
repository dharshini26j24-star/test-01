import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../data/public_domain_content.dart';
import '../l10n/app_strings.dart';
import '../models/learning.dart';
import '../models/public_domain.dart';
import '../theme/app_theme.dart';
import '../utils/learning_visuals.dart';
import 'lesson_screen.dart';

/// Detailed bilingual learning guide covering CC0 and the public domain.
class PublicDomainGuideScreen extends StatelessWidget {
  const PublicDomainGuideScreen({super.key});

  void _openModule(BuildContext context, LearningModuleId moduleId) {
    final module = moduleForId(moduleId);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            LessonScreen(module: module, lesson: module.lessons.first),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          strings.pdGuideScreenTitle,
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
                constraints: const BoxConstraints(maxWidth: 900),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Hero(strings: strings),
                    const SizedBox(height: 28),
                    _TrackHeader(
                      title: strings.pdCc0SectionTitle,
                      subtitle: strings.pdCc0SectionSubtitle,
                      countLabel: strings.pdSectionCount(kCc0Sections.length),
                      color: AppTheme.teal,
                    ),
                    const SizedBox(height: 14),
                    for (final section in kCc0Sections)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _SectionCard(
                          section: section,
                          color: AppTheme.teal,
                        ),
                      ),
                    const SizedBox(height: 10),
                    _TrackHeader(
                      title: strings.pdPublicDomainSectionTitle,
                      subtitle: strings.pdPublicDomainSectionSubtitle,
                      countLabel: strings.pdSectionCount(
                        kPublicDomainSections.length,
                      ),
                      color: AppTheme.indigo,
                    ),
                    const SizedBox(height: 14),
                    for (final section in kPublicDomainSections)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _SectionCard(
                          section: section,
                          color: AppTheme.indigo,
                        ),
                      ),
                    const SizedBox(height: 12),
                    _TrackHeader(
                      title: strings.pdCompareTitle,
                      subtitle: strings.pdCompareSubtitle,
                    ),
                    const SizedBox(height: 12),
                    const _ComparisonSection(),
                    const SizedBox(height: 26),
                    _GoDeeperCard(
                      title: strings.pdGoDeeperTitle,
                      subtitle: strings.pdGoDeeperSubtitle,
                      publicDomainLabel: strings.pdOpenPublicDomainModule,
                      sharingLabel: strings.pdOpenSharingModule,
                      onPublicDomain: () =>
                          _openModule(context, LearningModuleId.publicDomain),
                      onSharing: () => _openModule(
                        context,
                        LearningModuleId.sharingYourWork,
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

class _Hero extends StatelessWidget {
  const _Hero({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final span = theme.textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
      height: 1.18,
    );
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.indigo.withValues(alpha: 0.22),
            theme.colorScheme.surfaceContainerLow,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _HeroBadge(
                icon: Icons.public_off_rounded,
                label: 'CC0',
                color: AppTheme.teal,
              ),
              _HeroBadge(
                icon: Icons.lock_open_rounded,
                label: strings.pdColumnPublicDomain,
                color: AppTheme.indigo,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(strings.pdGuideHeadline, style: span),
          const SizedBox(height: 10),
          Text(
            strings.pdGuideIntro,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge({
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
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackHeader extends StatelessWidget {
  const _TrackHeader({
    required this.title,
    required this.subtitle,
    this.countLabel,
    this.color,
  });

  final String title;
  final String subtitle;
  final String? countLabel;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = color ?? scheme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 6,
              height: 28,
              margin: const EdgeInsets.only(top: 3),
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
              ),
            ),
            if (countLabel != null) ...[
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    countLabel!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 5),
        Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section, required this.color});

  final GuideSection section;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    pdSectionIcon(section.id),
                    color: color,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        section.title.resolve(languageCode),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.22,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        section.summary.resolve(languageCode),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < section.paragraphs.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              Text(
                section.paragraphs[i].resolve(languageCode),
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
              ),
            ],
            const SizedBox(height: 14),
            _ExampleBox(
              label: strings.pdExample,
              text: section.example.resolve(languageCode),
              color: color,
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.pdKeyPoints,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final tip in section.tips)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.check_circle_rounded,
                              size: 17,
                              color: color,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              tip.resolve(languageCode),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExampleBox extends StatelessWidget {
  const _ExampleBox({
    required this.label,
    required this.text,
    required this.color,
  });

  final String label;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 17,
                  color: color,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(text, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
        ],
      ),
    );
  }
}

class _ComparisonSection extends StatelessWidget {
  const _ComparisonSection();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 700) {
          return const _WideComparisonTable();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final row in kCc0VsPublicDomain)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _MobileComparisonCard(row: row),
              ),
          ],
        );
      },
    );
  }
}

class _WideComparisonTable extends StatelessWidget {
  const _WideComparisonTable();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final headerStyle = theme.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w800,
    );
    const cellWidth = 230.0;

    return Card(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 22,
          horizontalMargin: 18,
          headingRowHeight: 54,
          dataRowMinHeight: 64,
          dataRowMaxHeight: 110,
          headingTextStyle: headerStyle,
          columns: [
            DataColumn(label: Text(strings.pdColumnAspect)),
            DataColumn(label: Text(strings.pdColumnCc0)),
            DataColumn(label: Text(strings.pdColumnPublicDomain)),
          ],
          rows: [
            for (final row in kCc0VsPublicDomain)
              DataRow(
                cells: [
                  DataCell(
                    SizedBox(
                      width: 150,
                      child: Text(
                        row.aspect.resolve(languageCode),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ),
                  DataCell(
                    SizedBox(
                      width: cellWidth,
                      child: Text(
                        row.cc0.resolve(languageCode),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                  DataCell(
                    SizedBox(
                      width: cellWidth,
                      child: Text(
                        row.publicDomain.resolve(languageCode),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _MobileComparisonCard extends StatelessWidget {
  const _MobileComparisonCard({required this.row});

  final PublicDomainComparisonRow row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              row.aspect.resolve(languageCode),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 10),
            _CompareBlock(
              label: strings.pdColumnCc0,
              text: row.cc0.resolve(languageCode),
              color: AppTheme.teal,
            ),
            const SizedBox(height: 10),
            _CompareBlock(
              label: strings.pdColumnPublicDomain,
              text: row.publicDomain.resolve(languageCode),
              color: AppTheme.indigo,
            ),
          ],
        ),
      ),
    );
  }
}

class _CompareBlock extends StatelessWidget {
  const _CompareBlock({
    required this.label,
    required this.text,
    required this.color,
  });

  final String label;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(text, style: theme.textTheme.bodySmall?.copyWith(height: 1.45)),
        ],
      ),
    );
  }
}

class _GoDeeperCard extends StatelessWidget {
  const _GoDeeperCard({
    required this.title,
    required this.subtitle,
    required this.publicDomainLabel,
    required this.sharingLabel,
    required this.onPublicDomain,
    required this.onSharing,
  });

  final String title;
  final String subtitle;
  final String publicDomainLabel;
  final String sharingLabel;
  final VoidCallback onPublicDomain;
  final VoidCallback onSharing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      color: scheme.primaryContainer.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: onPublicDomain,
                  icon: const Icon(Icons.lock_open_rounded),
                  label: Text(publicDomainLabel),
                ),
                OutlinedButton.icon(
                  onPressed: onSharing,
                  icon: const Icon(Icons.share_rounded),
                  label: Text(sharingLabel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
