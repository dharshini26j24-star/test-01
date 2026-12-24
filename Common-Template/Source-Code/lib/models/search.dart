import 'learning.dart';

/// The kind of content a search result points to.
enum SearchCategory { lesson, license, legalTerm }

/// One searchable item in the offline LICENSIA index.
class SearchEntry {
  const SearchEntry({
    required this.id,
    required this.targetId,
    required this.category,
    required this.title,
    this.context,
    this.badge,
    this.summary,
    required this.details,
    this.aliases = const [],
  });

  /// Stable unique id for this searchable item.
  final String id;

  /// Identifier used by the destination screen to locate the item.
  final String targetId;

  final SearchCategory category;
  final LocalizedText title;

  /// Optional context shown under the title, such as the module name.
  final LocalizedText? context;

  /// Optional short label such as a licence code.
  final String? badge;

  /// Short summary shown when the title itself matched.
  final LocalizedText? summary;

  /// Full searchable text for the item.
  final LocalizedText details;

  /// Extra keywords or alternate spellings that help discovery.
  final List<String> aliases;
}

/// A scored search match with a localized excerpt.
class SearchResult {
  const SearchResult({
    required this.entry,
    required this.score,
    required this.excerpt,
  });

  final SearchEntry entry;
  final int score;
  final String excerpt;
}
