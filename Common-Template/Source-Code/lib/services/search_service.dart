import '../data/creative_commons_content.dart';
import '../data/glossary_content.dart';
import '../data/learning_content.dart';
import '../models/creative_commons.dart';
import '../models/glossary.dart';
import '../models/learning.dart';
import '../models/search.dart';

/// Offline full-text search across lessons, Creative Commons licences and
/// copyright glossary terms.
class SearchService {
  SearchService(Iterable<SearchEntry> entries)
    : entries = List.unmodifiable(entries);

  /// The app-wide index built from the bundled bilingual content.
  static final SearchService builtIn = SearchService(_buildEntries());

  final List<SearchEntry> entries;

  static final RegExp _separators = RegExp(
    r'''[\s\-–—_/\\.,:;!?()\[\]{}<>'"“”‘’…]+''',
  );

  /// Lowercases text and replaces punctuation with single spaces.
  static String normalize(String value) =>
      value.toLowerCase().replaceAll(_separators, ' ').trim();

  /// Splits a query into normalized words. Returns an empty list for blank
  /// queries so callers can show their initial state.
  static List<String> tokenize(String query) {
    final normalized = normalize(query);
    if (normalized.isEmpty) return const [];
    return normalized.split(' ').where((token) => token.isNotEmpty).toList();
  }

  /// Finds every entry that contains all query words in either language.
  ///
  /// Matches in the current language rank above matches in the other language,
  /// and title matches rank above body matches. Results are ordered by score
  /// and then by category and title for stable output.
  List<SearchResult> search(
    String query, {
    required String languageCode,
    SearchCategory? category,
  }) {
    final tokens = tokenize(query);
    if (tokens.isEmpty) return const [];
    final fullQuery = tokens.join(' ');
    final results = <SearchResult>[];

    for (final entry in entries) {
      if (category != null && entry.category != category) continue;
      final score = _score(entry, tokens, fullQuery, languageCode);
      if (score == 0) continue;
      results.add(
        SearchResult(
          entry: entry,
          score: score,
          excerpt: _excerpt(entry, tokens, languageCode),
        ),
      );
    }

    results.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      final byCategory = a.entry.category.index.compareTo(
        b.entry.category.index,
      );
      if (byCategory != 0) return byCategory;
      final byTitle = a.entry.title
          .resolve(languageCode)
          .compareTo(b.entry.title.resolve(languageCode));
      if (byTitle != 0) return byTitle;
      return a.entry.id.compareTo(b.entry.id);
    });
    return results;
  }

  int _score(
    SearchEntry entry,
    List<String> tokens,
    String fullQuery,
    String languageCode,
  ) {
    final fields = <_SearchField>[];
    for (final language in const ['en', 'ta']) {
      final primary = language == languageCode;
      fields
        ..add(
          _SearchField(
            normalize(entry.title.resolve(language)),
            primary ? 120 : 84,
          ),
        )
        ..add(
          _SearchField(
            normalize(entry.details.resolve(language)),
            primary ? 22 : 15,
          ),
        );
      if (entry.context != null) {
        fields.add(
          _SearchField(
            normalize(entry.context!.resolve(language)),
            primary ? 62 : 44,
          ),
        );
      }
      if (entry.summary != null) {
        fields.add(
          _SearchField(
            normalize(entry.summary!.resolve(language)),
            primary ? 42 : 30,
          ),
        );
      }
    }
    if (entry.badge != null) {
      fields.add(_SearchField(normalize(entry.badge!), 105));
    }
    for (final alias in entry.aliases) {
      fields.add(_SearchField(normalize(alias), 58));
    }

    var total = 0;
    for (final token in tokens) {
      var best = 0;
      for (final field in fields) {
        final match = _fieldScore(field.text, token, field.weight);
        if (match > best) best = match;
      }
      // Every word in a multi-word query must match somewhere in the entry.
      if (best == 0) return 0;
      total += best;
    }

    for (final language in const ['en', 'ta']) {
      final title = normalize(entry.title.resolve(language));
      final bonusScale = language == languageCode ? 1.0 : 0.7;
      if (title == fullQuery) {
        total += (300 * bonusScale).round();
      } else if (title.startsWith(fullQuery)) {
        total += (170 * bonusScale).round();
      } else if (title.contains(fullQuery)) {
        total += (110 * bonusScale).round();
      }
    }
    if (entry.badge != null) {
      final badge = normalize(entry.badge!);
      if (badge == fullQuery) {
        total += 320;
      } else if (badge.startsWith(fullQuery)) {
        total += 170;
      }
    }
    return total;
  }

  int _fieldScore(String field, String token, int weight) {
    if (field.isEmpty) return 0;
    if (field == token) return weight * 3;
    if (field.startsWith(token) || ' $field'.contains(' $token')) {
      return weight * 2;
    }
    // Short tokens (such as "sa" or "by") only match at the start of a word so
    // they do not produce noise from the middle of unrelated words.
    if (token.length >= 4 && field.contains(token)) return weight;
    return 0;
  }

  String _excerpt(SearchEntry entry, List<String> tokens, String languageCode) {
    final summary = entry.summary?.resolve(languageCode) ?? '';
    final normalizedSummary = normalize(summary);
    if (summary.isNotEmpty &&
        tokens.any((token) => _fieldScore(normalizedSummary, token, 1) > 0)) {
      return summary;
    }

    final details = entry.details.resolve(languageCode);
    final words = details.split(RegExp(r'\s+'));
    final matchIndex = words.indexWhere((word) {
      final normalized = normalize(word);
      return tokens.any((token) => _fieldScore(normalized, token, 1) > 0);
    });
    if (matchIndex < 0) {
      return summary.isNotEmpty ? summary : details;
    }

    final start = matchIndex > 10 ? matchIndex - 10 : 0;
    final end = matchIndex + 16 < words.length ? matchIndex + 16 : words.length;
    final excerpt = words.sublist(start, end).join(' ');
    return '${start > 0 ? '… ' : ''}$excerpt${end < words.length ? ' …' : ''}';
  }

  static List<SearchEntry> _buildEntries() {
    final entries = <SearchEntry>[];

    for (final module in kLearningModules) {
      for (final lesson in module.lessons) {
        entries.add(_lessonEntry(module, lesson));
      }
    }
    for (final license in kCcLicenses) {
      entries.add(_licenseEntry(license));
    }
    for (final term in kGlossaryTerms) {
      entries.add(_termEntry(term));
    }
    return entries;
  }

  static SearchEntry _lessonEntry(LearningModule module, Lesson lesson) {
    final parts = <String>[
      lesson.summary.en,
      for (final section in lesson.sections) ...[
        section.heading.en,
        ...section.paragraphs.map((paragraph) => paragraph.en),
      ],
      if (lesson.example != null) lesson.example!.en,
      ...lesson.takeaways.map((takeaway) => takeaway.en),
    ];
    final partsTa = <String>[
      lesson.summary.ta,
      for (final section in lesson.sections) ...[
        section.heading.ta,
        ...section.paragraphs.map((paragraph) => paragraph.ta),
      ],
      if (lesson.example != null) lesson.example!.ta,
      ...lesson.takeaways.map((takeaway) => takeaway.ta),
    ];

    return SearchEntry(
      id: 'lesson:${lesson.id}',
      targetId: lesson.id,
      category: SearchCategory.lesson,
      title: lesson.title,
      context: module.title,
      summary: lesson.summary,
      details: LocalizedText(parts.join(' '), partsTa.join(' ')),
      aliases: ['lesson', 'module', lesson.id.replaceAll('-', ' ')],
    );
  }

  static SearchEntry _licenseEntry(CcLicense license) {
    final conditions = [
      for (final condition in kCcConditions)
        if (license.conditionCodes.contains(condition.code)) condition,
    ];
    final parts = <String>[
      license.code,
      license.summary.en,
      license.bestFor.en,
      license.example.en,
      license.remember.en,
      for (final condition in conditions) ...[
        condition.code,
        condition.name.en,
        condition.description.en,
      ],
    ];
    final partsTa = <String>[
      license.code,
      license.summary.ta,
      license.bestFor.ta,
      license.example.ta,
      license.remember.ta,
      for (final condition in conditions) ...[
        condition.code,
        condition.name.ta,
        condition.description.ta,
      ],
    ];

    return SearchEntry(
      id: 'license:${license.id}',
      targetId: license.id,
      category: SearchCategory.license,
      title: license.fullName,
      badge: license.code,
      summary: license.summary,
      details: LocalizedText(parts.join(' '), partsTa.join(' ')),
      aliases: [
        'license',
        'licence',
        'creative commons',
        license.code,
        ...license.conditionCodes,
        for (final condition in conditions) condition.name.en,
        for (final condition in conditions) condition.name.ta,
      ],
    );
  }

  static SearchEntry _termEntry(GlossaryTerm term) {
    return SearchEntry(
      id: 'term:${term.id}',
      targetId: term.id,
      category: SearchCategory.legalTerm,
      title: term.term,
      summary: term.definition,
      details: LocalizedText(
        '${term.definition.en} ${term.example.en}',
        '${term.definition.ta} ${term.example.ta}',
      ),
      aliases: [
        'legal term',
        'copyright term',
        'definition',
        term.id.replaceAll('-', ' '),
        ...term.aliases,
        if (term.id == 'creative-commons') ...['license', 'licence'],
      ],
    );
  }
}

class _SearchField {
  const _SearchField(this.text, this.weight);

  final String text;
  final int weight;
}
