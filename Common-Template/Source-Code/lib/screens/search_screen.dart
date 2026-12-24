import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../l10n/app_strings.dart';
import '../models/search.dart';
import '../services/search_service.dart';
import '../theme/app_theme.dart';
import '../widgets/language_menu_button.dart';
import 'copyright_basics_screen.dart';
import 'creative_commons_screen.dart';
import 'lesson_screen.dart';

/// Offline search across lessons, Creative Commons licences and legal terms.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _query = '';
  SearchCategory? _category;

  bool get _hasQuery => _query.trim().isNotEmpty;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
  }

  void _clearSearch() {
    _controller.clear();
    setState(() {
      _query = '';
      _category = null;
    });
    _focusNode.requestFocus();
  }

  void _applySuggestion(String query) {
    _controller.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    setState(() => _query = query);
    _focusNode.requestFocus();
  }

  void _openResult(SearchResult result) {
    final entry = result.entry;
    final Widget? page = switch (entry.category) {
      SearchCategory.lesson => _lessonPage(entry.targetId),
      SearchCategory.license => CreativeCommonsGuideScreen(
        focusLicenseId: entry.targetId,
      ),
      SearchCategory.legalTerm => CopyrightBasicsScreen(
        focusTermId: entry.targetId,
      ),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final tokens = SearchService.tokenize(_query);
    final results = _hasQuery
        ? SearchService.builtIn.search(
            _query,
            languageCode: languageCode,
            category: _category,
          )
        : const <SearchResult>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          strings.searchTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: const [LanguageMenuButton()],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SearchField(
                      controller: _controller,
                      focusNode: _focusNode,
                      onChanged: _onQueryChanged,
                      onClear: _clearSearch,
                    ),
                    if (!_hasQuery)
                      _SearchIntro(onSuggestion: _applySuggestion)
                    else ...[
                      const SizedBox(height: 14),
                      _CategoryFilters(
                        selected: _category,
                        onSelected: (category) {
                          setState(() => _category = category);
                        },
                      ),
                      const SizedBox(height: 14),
                      Text(
                        strings.searchResultsCount(results.length),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (results.isEmpty)
                        _NoResults(onClear: _clearSearch)
                      else
                        for (final result in results)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _SearchResultCard(
                              result: result,
                              tokens: tokens,
                              onTap: () => _openResult(result),
                            ),
                          ),
                    ],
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

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);

    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: color, width: width),
    );

    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: true,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onSubmitted: (_) => FocusScope.of(context).unfocus(),
      decoration: InputDecoration(
        hintText: strings.searchHint,
        hintMaxLines: 2,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: strings.searchClear,
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded),
              ),
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: border(scheme.outlineVariant, 1),
        enabledBorder: border(scheme.outlineVariant, 1),
        focusedBorder: border(scheme.primary, 2),
      ),
    );
  }
}

class _SearchIntro extends StatelessWidget {
  const _SearchIntro({required this.onSuggestion});

  final ValueChanged<String> onSuggestion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final lessons = _countCategory(SearchCategory.lesson);
    final licenses = _countCategory(SearchCategory.license);
    final terms = _countCategory(SearchCategory.legalTerm);
    final suggestions = <({String label, String query})>[
      (label: strings.searchSuggestionFairUse, query: 'fair use'),
      (label: 'CC BY-SA', query: 'CC BY-SA'),
      (label: strings.searchSuggestionPublicDomain, query: 'public domain'),
      (label: 'TASL', query: 'TASL'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 28),
        Center(
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.65),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.manage_search_rounded,
              size: 42,
              color: scheme.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          strings.searchIntroTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          strings.searchIntroBody,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              strings.searchCoverage(lessons, licenses, terms),
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSecondaryContainer,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ),
        ),
        const SizedBox(height: 26),
        Text(
          strings.searchTry,
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final suggestion in suggestions)
              ActionChip(
                label: Text(suggestion.label),
                backgroundColor: scheme.surfaceContainerLow,
                side: BorderSide(color: scheme.outlineVariant),
                onPressed: () => onSuggestion(suggestion.query),
              ),
          ],
        ),
      ],
    );
  }
}

class _CategoryFilters extends StatelessWidget {
  const _CategoryFilters({required this.selected, required this.onSelected});

  final SearchCategory? selected;
  final ValueChanged<SearchCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final options = <({SearchCategory? category, String label})>[
      (category: null, label: strings.searchFilterAll),
      (category: SearchCategory.lesson, label: strings.searchCategoryLessons),
      (category: SearchCategory.license, label: strings.searchCategoryLicenses),
      (
        category: SearchCategory.legalTerm,
        label: strings.searchCategoryLegalTerms,
      ),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          ChoiceChip(
            label: Text(option.label),
            selected: selected == option.category,
            showCheckmark: false,
            selectedColor: scheme.secondaryContainer,
            labelStyle: theme.textTheme.labelLarge?.copyWith(
              color: selected == option.category
                  ? scheme.onSecondaryContainer
                  : scheme.onSurfaceVariant,
              fontWeight: selected == option.category
                  ? FontWeight.w800
                  : FontWeight.w600,
            ),
            onSelected: (_) => onSelected(option.category),
          ),
      ],
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.onClear});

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
              strings.searchNoResultsTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              strings.searchNoResultsBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: onClear,
              icon: const Icon(Icons.close_rounded),
              label: Text(strings.searchClear),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({
    required this.result,
    required this.tokens,
    required this.onTap,
  });

  final SearchResult result;
  final List<String> tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final entry = result.entry;
    final accent = _categoryColor(entry.category, scheme);
    final contextText = entry.context?.resolve(languageCode);

    return Card(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _categoryIcon(entry.category),
                  color: accent,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _ResultPill(
                          icon: _categoryIcon(entry.category),
                          label: _categoryLabel(entry.category, strings),
                          color: accent,
                        ),
                        if (entry.badge != null)
                          _ResultPill(label: entry.badge!, color: accent),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _HighlightedText(
                      text: entry.title.resolve(languageCode),
                      tokens: tokens,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                      highlightColor: scheme.primary,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (contextText != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        contextText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                    ],
                    const SizedBox(height: 7),
                    _HighlightedText(
                      text: result.excerpt,
                      tokens: tokens,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                      highlightColor: scheme.primary,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(top: 18),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultPill extends StatelessWidget {
  const _ResultPill({required this.label, required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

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
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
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

class _HighlightedText extends StatelessWidget {
  const _HighlightedText({
    required this.text,
    required this.tokens,
    required this.highlightColor,
    this.style,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final List<String> tokens;
  final Color highlightColor;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    if (tokens.isEmpty) {
      return Text(text, style: style, maxLines: maxLines, overflow: overflow);
    }

    final sorted = [...tokens]..sort((a, b) => b.length.compareTo(a.length));
    final pattern = sorted.map(RegExp.escape).join('|');
    final matches = RegExp(pattern, caseSensitive: false).allMatches(text);
    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final match in matches) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(0),
          style: TextStyle(color: highlightColor, fontWeight: FontWeight.w800),
        ),
      );
      cursor = match.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }

    return Text.rich(
      TextSpan(style: style, children: spans),
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

int _countCategory(SearchCategory category) => SearchService.builtIn.entries
    .where((entry) => entry.category == category)
    .length;

String _categoryLabel(SearchCategory category, AppStrings strings) {
  switch (category) {
    case SearchCategory.lesson:
      return strings.searchCategoryLesson;
    case SearchCategory.license:
      return strings.searchCategoryLicense;
    case SearchCategory.legalTerm:
      return strings.searchCategoryLegalTerm;
  }
}

IconData _categoryIcon(SearchCategory category) {
  switch (category) {
    case SearchCategory.lesson:
      return Icons.menu_book_rounded;
    case SearchCategory.license:
      return Icons.copyright_rounded;
    case SearchCategory.legalTerm:
      return Icons.balance_rounded;
  }
}

Color _categoryColor(SearchCategory category, ColorScheme scheme) {
  switch (category) {
    case SearchCategory.lesson:
      return scheme.primary;
    case SearchCategory.license:
      return AppTheme.amber;
    case SearchCategory.legalTerm:
      return AppTheme.indigo;
  }
}
