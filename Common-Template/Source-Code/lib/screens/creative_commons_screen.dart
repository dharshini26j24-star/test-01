import 'package:material_ui/material_ui.dart';

import '../data/creative_commons_content.dart';
import '../data/learning_content.dart';
import '../l10n/app_strings.dart';
import '../models/creative_commons.dart';
import '../models/learning.dart';
import '../theme/app_theme.dart';
import '../utils/learning_visuals.dart';
import 'lesson_screen.dart';

enum _CompareTone { positive, negative, neutral }

/// Comparison guide for all six main Creative Commons licences.
class CreativeCommonsGuideScreen extends StatefulWidget {
  const CreativeCommonsGuideScreen({
    super.key,
    this.focusLicenseId,
    this.embedded = false,
  });

  /// When set, the screen scrolls to this licence and highlights it.
  final String? focusLicenseId;

  /// When true, renders as tab content without its own Scaffold/AppBar.
  final bool embedded;

  @override
  State<CreativeCommonsGuideScreen> createState() =>
      _CreativeCommonsGuideScreenState();
}

class _CreativeCommonsGuideScreenState
    extends State<CreativeCommonsGuideScreen> {
  final Map<String, GlobalKey> _licenseKeys = {};
  String? _highlightedLicenseId;

  @override
  void initState() {
    super.initState();
    _highlightedLicenseId = widget.focusLicenseId;
    if (_highlightedLicenseId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToMatch());
    }
  }

  void _scrollToMatch() {
    final id = _highlightedLicenseId;
    if (!mounted || id == null) return;
    final targetContext = _licenseKeys[id]?.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      alignment: 0.08,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _openModule(BuildContext context) {
    final module = moduleForId(LearningModuleId.creativeCommons);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            LessonScreen(module: module, lesson: module.lessons.first),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);

    final content = SafeArea(
      child: ListView(
        padding: EdgeInsets.fromLTRB(24, widget.embedded ? 24 : 12, 24, 36),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 940),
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
                            AppTheme.amber.withValues(alpha: 0.22),
                            scheme.surfaceContainerLow,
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
                              color: AppTheme.amber.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.public_rounded,
                              color: AppTheme.amber,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            strings.ccGuideHeadline,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.18,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            strings.ccGuideIntro,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    _SectionHeader(
                      title: strings.ccBuildingBlocksTitle,
                      subtitle: strings.ccBuildingBlocksSubtitle,
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        final columns = width >= 720
                            ? 4
                            : (width >= 460 ? 2 : 1);
                        const spacing = 12.0;
                        final cardWidth =
                            (width - spacing * (columns - 1)) / columns;
                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            for (var i = 0; i < kCcConditions.length; i++)
                              SizedBox(
                                width: cardWidth,
                                child: _ConditionCard(
                                  condition: kCcConditions[i],
                                  color: copyrightTermColor(i),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 28),
                    _SectionHeader(
                      title: strings.ccComparisonTitle,
                      subtitle: strings.ccComparisonSubtitle,
                    ),
                    const SizedBox(height: 12),
                    const _ComparisonSection(),
                    const SizedBox(height: 30),
                    _SectionHeader(title: strings.ccDetailSectionTitle),
                    const SizedBox(height: 14),
                    for (var i = 0; i < kCcLicenses.length; i++)
                      Padding(
                        key: _licenseKeys.putIfAbsent(
                          kCcLicenses[i].id,
                          () => GlobalKey(),
                        ),
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _LicenseCard(
                          license: kCcLicenses[i],
                          color: ccLicenseColor(i),
                          highlighted:
                              kCcLicenses[i].id == _highlightedLicenseId,
                        ),
                      ),
                    const SizedBox(height: 6),
                    _Cc0Card(title: strings.cc0Title, body: strings.cc0Body),
                    const SizedBox(height: 18),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FilledButton.icon(
                        onPressed: () => _openModule(context),
                        icon: const Icon(Icons.menu_book_rounded),
                        label: Text(strings.ccGuideOpenModule),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );

    if (widget.embedded) return content;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          strings.ccGuideScreenTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: content,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }
}

class _ConditionCard extends StatelessWidget {
  const _ConditionCard({required this.condition, required this.color});

  final CcCondition condition;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final languageCode = AppStrings.of(context).locale.languageCode;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    ccConditionIcon(condition.code),
                    color: color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        condition.code,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                      Text(
                        condition.name.resolve(languageCode),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              condition.description.resolve(languageCode),
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _commercialValue(AppStrings strings, CcLicense license) =>
    license.allowsCommercial ? strings.ccYes : strings.ccNo;

String _adaptationsValue(AppStrings strings, CcLicense license) {
  if (!license.allowsAdaptations) return strings.ccNoAdaptations;
  if (license.requiresShareAlike) return strings.ccYesUnderSame;
  return strings.ccYes;
}

String _shareAlikeValue(AppStrings strings, CcLicense license) {
  if (license.requiresShareAlike) return strings.ccRequired;
  if (!license.allowsAdaptations) return strings.ccNotApplicable;
  return strings.ccNotRequired;
}

_CompareTone _commercialTone(CcLicense license) =>
    license.allowsCommercial ? _CompareTone.positive : _CompareTone.negative;

_CompareTone _adaptationsTone(CcLicense license) =>
    license.allowsAdaptations ? _CompareTone.positive : _CompareTone.negative;

_CompareTone _shareAlikeTone(CcLicense license) =>
    license.requiresShareAlike ? _CompareTone.positive : _CompareTone.neutral;

Color _toneColor(ColorScheme scheme, _CompareTone tone) {
  switch (tone) {
    case _CompareTone.positive:
      return scheme.primary;
    case _CompareTone.negative:
      return scheme.error;
    case _CompareTone.neutral:
      return scheme.onSurfaceVariant;
  }
}

IconData _toneIcon(_CompareTone tone) {
  switch (tone) {
    case _CompareTone.positive:
      return Icons.check_circle_rounded;
    case _CompareTone.negative:
      return Icons.cancel_rounded;
    case _CompareTone.neutral:
      return Icons.remove_circle_outline_rounded;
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
            for (var i = 0; i < kCcLicenses.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _MobileComparisonCard(
                  license: kCcLicenses[i],
                  color: ccLicenseColor(i),
                ),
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
    final headerStyle = theme.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w800,
    );

    return Card(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 24,
          horizontalMargin: 18,
          headingRowHeight: 54,
          dataRowMinHeight: 50,
          dataRowMaxHeight: 58,
          headingTextStyle: headerStyle,
          columns: [
            DataColumn(label: Text(strings.ccColumnLicense)),
            DataColumn(label: Text(strings.ccColumnCommercial)),
            DataColumn(label: Text(strings.ccColumnAdaptations)),
            DataColumn(label: Text(strings.ccColumnShareAlike)),
            DataColumn(label: Text(strings.ccColumnCredit)),
          ],
          rows: [
            for (var i = 0; i < kCcLicenses.length; i++)
              _comparisonRow(
                context,
                strings,
                kCcLicenses[i],
                ccLicenseColor(i),
              ),
          ],
        ),
      ),
    );
  }

  DataRow _comparisonRow(
    BuildContext context,
    AppStrings strings,
    CcLicense license,
    Color color,
  ) {
    return DataRow(
      cells: [
        DataCell(_CodeBadge(code: license.code, color: color, compact: true)),
        DataCell(
          _CompareValue(
            text: _commercialValue(strings, license),
            tone: _commercialTone(license),
          ),
        ),
        DataCell(
          _CompareValue(
            text: _adaptationsValue(strings, license),
            tone: _adaptationsTone(license),
          ),
        ),
        DataCell(
          _CompareValue(
            text: _shareAlikeValue(strings, license),
            tone: _shareAlikeTone(license),
          ),
        ),
        DataCell(
          _CompareValue(text: strings.ccRequired, tone: _CompareTone.positive),
        ),
      ],
    );
  }
}

class _MobileComparisonCard extends StatelessWidget {
  const _MobileComparisonCard({required this.license, required this.color});

  final CcLicense license;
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
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CodeBadge(code: license.code, color: color, compact: true),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      license.fullName.resolve(languageCode),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _PropertyPill(
                  text:
                      '${strings.ccColumnCommercial}: ${_commercialValue(strings, license)}',
                  tone: _commercialTone(license),
                ),
                _PropertyPill(
                  text:
                      '${strings.ccColumnAdaptations}: ${_adaptationsValue(strings, license)}',
                  tone: _adaptationsTone(license),
                ),
                _PropertyPill(
                  text:
                      '${strings.ccColumnShareAlike}: ${_shareAlikeValue(strings, license)}',
                  tone: _shareAlikeTone(license),
                ),
                _PropertyPill(
                  text: '${strings.ccColumnCredit}: ${strings.ccRequired}',
                  tone: _CompareTone.positive,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CompareValue extends StatelessWidget {
  const _CompareValue({required this.text, required this.tone});

  final String text;
  final _CompareTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = _toneColor(scheme, tone);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(_toneIcon(tone), size: 18, color: color),
        const SizedBox(width: 6),
        Text(
          text,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PropertyPill extends StatelessWidget {
  const _PropertyPill({required this.text, required this.tone});

  final String text;
  final _CompareTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = _toneColor(scheme, tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
          height: 1.3,
        ),
      ),
    );
  }
}

class _CodeBadge extends StatelessWidget {
  const _CodeBadge({
    required this.code,
    required this.color,
    this.compact = false,
  });

  final String code;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 11,
        vertical: compact ? 5 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        code,
        style:
            (compact ? theme.textTheme.labelMedium : theme.textTheme.labelLarge)
                ?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
      ),
    );
  }
}

class _MiniCode extends StatelessWidget {
  const _MiniCode({required this.code, required this.color});

  final String code;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        code,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _LicenseCard extends StatelessWidget {
  const _LicenseCard({
    required this.license,
    required this.color,
    this.highlighted = false,
  });

  final CcLicense license;
  final Color color;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final fullName = license.fullName.resolve(languageCode);

    return Card(
      color: highlighted
          ? color.withValues(alpha: 0.1)
          : scheme.surfaceContainerLow,
      shape: highlighted
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: color, width: 2),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (highlighted) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search_rounded, size: 15, color: color),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          strings.searchMatch,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CodeBadge(code: license.code, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullName,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final condition in license.conditionCodes)
                            _MiniCode(code: condition, color: color),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              license.summary.resolve(languageCode),
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.ccCanDoTitle,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _PropertyPill(
                        text:
                            '${strings.ccColumnCredit}: ${strings.ccRequired}',
                        tone: _CompareTone.positive,
                      ),
                      _PropertyPill(
                        text:
                            '${strings.ccColumnCommercial}: ${_commercialValue(strings, license)}',
                        tone: _commercialTone(license),
                      ),
                      _PropertyPill(
                        text:
                            '${strings.ccColumnAdaptations}: ${_adaptationsValue(strings, license)}',
                        tone: _adaptationsTone(license),
                      ),
                      _PropertyPill(
                        text:
                            '${strings.ccColumnShareAlike}: ${_shareAlikeValue(strings, license)}',
                        tone: _shareAlikeTone(license),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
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
                          strings.ccPracticalExample,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    license.example.resolve(languageCode),
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(Icons.flag_outlined, size: 19, color: color),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.ccBestFor,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        license.bestFor.resolve(languageCode),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.ccRemember,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          license.remember.resolve(languageCode),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.45,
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

class _Cc0Card extends StatelessWidget {
  const _Cc0Card({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      color: scheme.primaryContainer.withValues(alpha: 0.4),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.public_off_rounded,
                color: scheme.primary,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.45,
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
