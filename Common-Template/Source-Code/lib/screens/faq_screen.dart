import 'package:material_ui/material_ui.dart';

import '../data/creative_commons_content.dart';
import '../data/faq_content.dart';
import '../data/glossary_content.dart';
import '../data/learning_content.dart';
import '../l10n/app_strings.dart';
import '../models/creative_commons.dart';
import '../models/faq.dart';
import '../services/search_service.dart';
import '../theme/app_theme.dart';
import '../widgets/language_menu_button.dart';
import 'creative_commons_screen.dart';
import 'glossary_screen.dart';
import 'lesson_screen.dart';

/// Bilingual frequently asked questions about copyright, licensing and
/// learning with LICENSIA.
class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key, this.focusFaqId});

  /// When set, the matching question is expanded, highlighted and scrolled
  /// into view.
  final String? focusFaqId;

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Map<String, GlobalKey> _faqKeys = {};
  final Set<String> _expandedIds = {};
  String _query = '';
  FaqCategory? _category;
  String? _highlightedFaqId;

  @override
  void initState() {
    super.initState();
    final focusId = widget.focusFaqId;
    if (focusId != null && findFaqById(focusId) != null) {
      _highlightedFaqId = focusId;
      _expandedIds.add(focusId);
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _ensureVisible(focusId),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  GlobalKey _keyFor(String faqId) =>
      _faqKeys.putIfAbsent(faqId, () => GlobalKey());

  void _ensureVisible(String faqId) {
    if (!mounted) return;
    final targetContext = _faqKeys[faqId]?.currentContext;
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

  void _onExpansionChanged(String faqId, bool expanded) {
    setState(() {
      if (expanded) {
        _expandedIds.add(faqId);
      } else {
        _expandedIds.remove(faqId);
      }
    });
  }

  List<FaqItem> _visibleItems() {
    final tokens = SearchService.tokenize(_query);
    return [
      for (final item in kFaqItems)
        if ((_category == null || item.category == _category) &&
            _matches(item, tokens))
          item,
    ];
  }

  bool _matches(FaqItem item, List<String> tokens) {
    if (tokens.isEmpty) return true;
    final haystack = SearchService.normalize(
      [
        item.question.en,
        item.question.ta,
        item.answer.en,
        item.answer.ta,
        item.id.replaceAll('-', ' '),
      ].join(' '),
    );
    return tokens.every(haystack.contains);
  }

  void _openResource(FaqResource resource) {
    final Widget? page = switch (resource.type) {
      FaqResourceType.lesson => _lessonPage(resource.id),
      FaqResourceType.legalTerm => GlossaryScreen(focusTermId: resource.id),
      FaqResourceType.license => _licensePage(resource.id),
    };
    if (page == null) return;
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Widget? _lessonPage(String lessonId) {
    final lesson = findLessonById(lessonId);
    final module = moduleForLesson(lessonId);
    if (lesson == null || module == null) return null;
    return LessonScreen(module: module, lesson: lesson);
  }

  Widget? _licensePage(String licenseId) {
    for (final license in kCcLicenses) {
      if (license.id == licenseId) {
        return CreativeCommonsGuideScreen(focusLicenseId: licenseId);
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final items = _visibleItems();
    final hasFilters = _query.trim().isNotEmpty || _category != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          strings.faqTitle,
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
                    _FaqHero(questionCount: kFaqItems.length),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _searchController,
                      onChanged: _onQueryChanged,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: strings.faqSearchHint,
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
                        _FaqCategoryChip(
                          label: strings.faqFilterAll,
                          selected: _category == null,
                          onSelected: () => setState(() => _category = null),
                        ),
                        for (final category in FaqCategory.values)
                          _FaqCategoryChip(
                            label: _categoryLabel(category, strings),
                            selected: _category == category,
                            onSelected: () =>
                                setState(() => _category = category),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      strings.faqCount(items.length),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (items.isEmpty)
                      _FaqEmptyState(
                        hasFilters: hasFilters,
                        onClear: _clearFilters,
                      )
                    else
                      for (final item in items)
                        Padding(
                          key: _keyFor(item.id),
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _FaqCard(
                            item: item,
                            languageCode: languageCode,
                            highlighted: item.id == _highlightedFaqId,
                            expanded: _expandedIds.contains(item.id),
                            onExpansionChanged: (expanded) =>
                                _onExpansionChanged(item.id, expanded),
                            onResourceTap: _openResource,
                          ),
                        ),
                    const SizedBox(height: 6),
                    _DisclaimerNote(text: strings.faqDisclaimer),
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

class _FaqHero extends StatelessWidget {
  const _FaqHero({required this.questionCount});

  final int questionCount;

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
            AppTheme.indigo.withValues(alpha: 0.2),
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
              color: AppTheme.indigo.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.help_center_rounded,
              color: AppTheme.indigo,
              size: 28,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            strings.faqHeadline,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.18,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            strings.faqIntro,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: scheme.surface.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  strings.faqTotalCount(questionCount),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  strings.faqDisclaimerShort,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FaqCategoryChip extends StatelessWidget {
  const _FaqCategoryChip({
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

class _FaqCard extends StatelessWidget {
  const _FaqCard({
    required this.item,
    required this.languageCode,
    required this.highlighted,
    required this.expanded,
    required this.onExpansionChanged,
    required this.onResourceTap,
  });

  final FaqItem item;
  final String languageCode;
  final bool highlighted;
  final bool expanded;
  final ValueChanged<bool> onExpansionChanged;
  final ValueChanged<FaqResource> onResourceTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final accent = _categoryColor(item.category, scheme);

    return Card(
      color: highlighted
          ? scheme.primaryContainer.withValues(alpha: 0.4)
          : scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: highlighted
            ? BorderSide(color: scheme.primary, width: 2)
            : BorderSide.none,
      ),
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: ValueKey('faq-item-${item.id}'),
          initiallyExpanded: expanded,
          onExpansionChanged: onExpansionChanged,
          tilePadding: const EdgeInsets.symmetric(horizontal: 18),
          childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_categoryIcon(item.category), color: accent, size: 21),
          ),
          title: Text(
            item.question.resolve(languageCode),
            key: ValueKey('faq-question-${item.id}'),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _categoryLabel(item.category, strings),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (highlighted)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      strings.faqFocusBadge,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          children: [
            Text(
              item.answer.resolve(languageCode),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.55,
              ),
            ),
            if (item.resources.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                strings.faqRelatedLabel,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final resource in item.resources)
                    if (_resourceLabel(resource, languageCode)
                        case final String label)
                      ActionChip(
                        key: ValueKey(
                          'faq-resource-${item.id}-${resource.type.name}-'
                          '${resource.id}',
                        ),
                        avatar: Icon(
                          _resourceIcon(resource.type),
                          size: 17,
                          color: accent,
                        ),
                        label: Text(label),
                        backgroundColor: scheme.surface,
                        side: BorderSide(color: scheme.outlineVariant),
                        onPressed: () => onResourceTap(resource),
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

class _FaqEmptyState extends StatelessWidget {
  const _FaqEmptyState({required this.hasFilters, required this.onClear});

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
              strings.faqNoResultsTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              strings.faqNoResultsBody,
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
                label: Text(strings.faqClearFilters),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DisclaimerNote extends StatelessWidget {
  const _DisclaimerNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 18,
          color: scheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

String _categoryLabel(FaqCategory category, AppStrings strings) {
  switch (category) {
    case FaqCategory.basics:
      return strings.faqCategoryBasics;
    case FaqCategory.licensing:
      return strings.faqCategoryLicensing;
    case FaqCategory.usingContent:
      return strings.faqCategoryUsing;
    case FaqCategory.sharingWork:
      return strings.faqCategorySharing;
    case FaqCategory.learningAndAccount:
      return strings.faqCategoryLearning;
  }
}

IconData _categoryIcon(FaqCategory category) {
  switch (category) {
    case FaqCategory.basics:
      return Icons.copyright_rounded;
    case FaqCategory.licensing:
      return Icons.balance_rounded;
    case FaqCategory.usingContent:
      return Icons.handshake_rounded;
    case FaqCategory.sharingWork:
      return Icons.share_rounded;
    case FaqCategory.learningAndAccount:
      return Icons.school_rounded;
  }
}

Color _categoryColor(FaqCategory category, ColorScheme scheme) {
  switch (category) {
    case FaqCategory.basics:
      return scheme.primary;
    case FaqCategory.licensing:
      return AppTheme.amber;
    case FaqCategory.usingContent:
      return AppTheme.teal;
    case FaqCategory.sharingWork:
      return AppTheme.indigo;
    case FaqCategory.learningAndAccount:
      return scheme.secondary;
  }
}

IconData _resourceIcon(FaqResourceType type) {
  switch (type) {
    case FaqResourceType.lesson:
      return Icons.menu_book_rounded;
    case FaqResourceType.legalTerm:
      return Icons.balance_rounded;
    case FaqResourceType.license:
      return Icons.copyright_rounded;
  }
}

String? _resourceLabel(FaqResource resource, String languageCode) {
  switch (resource.type) {
    case FaqResourceType.lesson:
      return findLessonById(resource.id)?.title.resolve(languageCode);
    case FaqResourceType.legalTerm:
      return findGlossaryTermById(resource.id)?.term.resolve(languageCode);
    case FaqResourceType.license:
      final CcLicense? license = _findLicense(resource.id);
      return license?.fullName.resolve(languageCode);
  }
}

CcLicense? _findLicense(String id) {
  for (final license in kCcLicenses) {
    if (license.id == id) return license;
  }
  return null;
}
