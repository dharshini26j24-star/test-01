import 'package:material_ui/material_ui.dart';

import '../data/glossary_content.dart';
import '../l10n/app_strings.dart';
import '../models/glossary.dart';
import '../services/search_service.dart';
import '../theme/app_theme.dart';
import '../widgets/language_menu_button.dart';

/// Bilingual glossary of copyright, sharing and licensing terminology.
class GlossaryScreen extends StatefulWidget {
  const GlossaryScreen({super.key, this.focusTermId});

  /// When set, the screen scrolls to this term and highlights it.
  final String? focusTermId;

  @override
  State<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends State<GlossaryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Map<String, GlobalKey> _termKeys = {};
  String _query = '';
  GlossaryCategory? _category;
  String? _highlightedTermId;

  @override
  void initState() {
    super.initState();
    _highlightedTermId = widget.focusTermId;
    if (_highlightedTermId != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _ensureVisible(_highlightedTermId!),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  GlobalKey _keyFor(String termId) =>
      _termKeys.putIfAbsent(termId, () => GlobalKey());

  void _ensureVisible(String termId) {
    if (!mounted) return;
    final targetContext = _termKeys[termId]?.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      alignment: 0.08,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _category = null;
    });
  }

  void _showRelatedTerm(String termId) {
    _searchController.clear();
    setState(() {
      _query = '';
      _category = null;
      _highlightedTermId = termId;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureVisible(termId));
  }

  List<GlossaryTerm> _visibleTerms() {
    final tokens = SearchService.tokenize(_query);
    return [
      for (final term in kGlossaryTerms)
        if ((_category == null || term.category == _category) &&
            _matches(term, tokens))
          term,
    ];
  }

  bool _matches(GlossaryTerm term, List<String> tokens) {
    if (tokens.isEmpty) return true;
    final haystack = SearchService.normalize(
      [
        term.term.en,
        term.term.ta,
        term.definition.en,
        term.definition.ta,
        term.example.en,
        term.example.ta,
        term.id.replaceAll('-', ' '),
        ...term.aliases,
      ].join(' '),
    );
    return tokens.every(haystack.contains);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final terms = _visibleTerms();
    final hasFilters = _query.trim().isNotEmpty || _category != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          strings.glossaryTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: const [LanguageMenuButton()],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _GlossaryHero(termCount: kGlossaryTerms.length),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _searchController,
                      onChanged: _onQueryChanged,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: strings.glossarySearchHint,
                        hintMaxLines: 2,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: strings.searchClear,
                                onPressed: _clearSearch,
                                icon: const Icon(Icons.close_rounded),
                              ),
                        filled: true,
                        fillColor: scheme.surfaceContainerLow,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: scheme.outlineVariant),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: scheme.outlineVariant),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: scheme.primary,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _CategoryChip(
                          label: strings.glossaryFilterAll,
                          selected: _category == null,
                          onSelected: () => setState(() => _category = null),
                        ),
                        for (final category in GlossaryCategory.values)
                          _CategoryChip(
                            label: _categoryLabel(category, strings),
                            selected: _category == category,
                            onSelected: () =>
                                setState(() => _category = category),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      strings.glossaryTermCount(terms.length),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (terms.isEmpty)
                      _GlossaryEmptyState(
                        hasFilters: hasFilters,
                        onClear: _clearFilters,
                      )
                    else
                      for (final term in terms)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _GlossaryCard(
                            key: _keyFor(term.id),
                            term: term,
                            languageCode: languageCode,
                            highlighted: term.id == _highlightedTermId,
                            onRelatedTap: _showRelatedTerm,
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

class _GlossaryHero extends StatelessWidget {
  const _GlossaryHero({required this.termCount});

  final int termCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.secondaryContainer.withValues(alpha: 0.8),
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
              color: scheme.secondary.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.menu_book_rounded,
              color: scheme.onSecondaryContainer,
              size: 28,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            strings.glossaryHeadline,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.18,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            strings.glossaryIntro,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: scheme.surface.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              strings.glossaryTermCount(termCount),
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: scheme.secondaryContainer,
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
      ),
      onSelected: (_) => onSelected(),
    );
  }
}

class _GlossaryCard extends StatelessWidget {
  const _GlossaryCard({
    super.key,
    required this.term,
    required this.languageCode,
    required this.highlighted,
    required this.onRelatedTap,
  });

  final GlossaryTerm term;
  final String languageCode;
  final bool highlighted;
  final ValueChanged<String> onRelatedTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final accent = _categoryColor(term.category, scheme);
    final related = [
      for (final id in term.relatedIds)
        if (findGlossaryTermById(id) case final GlossaryTerm relatedTerm)
          relatedTerm,
    ];

    return Card(
      color: highlighted
          ? scheme.primaryContainer.withValues(alpha: 0.4)
          : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: highlighted
            ? BorderSide(color: scheme.primary, width: 2)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _Pill(
                  icon: _categoryIcon(term.category),
                  label: _categoryLabel(term.category, strings),
                  color: accent,
                ),
                if (highlighted)
                  _Pill(
                    icon: Icons.search_rounded,
                    label: strings.searchMatch,
                    color: scheme.primary,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              term.term.resolve(languageCode),
              key: ValueKey('glossary-title-${term.id}'),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              strings.glossaryDefinitionLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                color: accent,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              term.definition.resolve(languageCode),
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 16,
                        color: accent,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          strings.glossaryExampleLabel,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    term.example.resolve(languageCode),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            if (related.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                strings.glossaryRelatedTitle,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final relatedTerm in related)
                    ActionChip(
                      key: ValueKey(
                        'glossary-related-${term.id}-${relatedTerm.id}',
                      ),
                      label: Text(relatedTerm.term.resolve(languageCode)),
                      backgroundColor: scheme.surface,
                      side: BorderSide(color: scheme.outlineVariant),
                      onPressed: () => onRelatedTap(relatedTerm.id),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlossaryEmptyState extends StatelessWidget {
  const _GlossaryEmptyState({required this.hasFilters, required this.onClear});

  final bool hasFilters;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 32,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              strings.glossaryNoResultsTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              strings.glossaryNoResultsBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            if (hasFilters) ...[
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded),
                label: Text(strings.glossaryClearFilters),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _categoryLabel(GlossaryCategory category, AppStrings strings) {
  switch (category) {
    case GlossaryCategory.fundamentals:
      return strings.glossaryCategoryFundamentals;
    case GlossaryCategory.rightsAndOwnership:
      return strings.glossaryCategoryRights;
    case GlossaryCategory.usingAndSharing:
      return strings.glossaryCategoryUsing;
    case GlossaryCategory.licensing:
      return strings.glossaryCategoryLicensing;
  }
}

IconData _categoryIcon(GlossaryCategory category) {
  switch (category) {
    case GlossaryCategory.fundamentals:
      return Icons.auto_stories_rounded;
    case GlossaryCategory.rightsAndOwnership:
      return Icons.verified_user_rounded;
    case GlossaryCategory.usingAndSharing:
      return Icons.share_rounded;
    case GlossaryCategory.licensing:
      return Icons.copyright_rounded;
  }
}

Color _categoryColor(GlossaryCategory category, ColorScheme scheme) {
  switch (category) {
    case GlossaryCategory.fundamentals:
      return scheme.primary;
    case GlossaryCategory.rightsAndOwnership:
      return AppTheme.indigo;
    case GlossaryCategory.usingAndSharing:
      return AppTheme.teal;
    case GlossaryCategory.licensing:
      return AppTheme.amber;
  }
}
