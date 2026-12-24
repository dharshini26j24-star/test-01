import 'learning.dart';

/// Broad subject groups used to browse the legal glossary.
enum GlossaryCategory {
  fundamentals,
  rightsAndOwnership,
  usingAndSharing,
  licensing,
}

/// One explainer entry in the bilingual legal glossary.
class GlossaryTerm {
  const GlossaryTerm({
    required this.id,
    required this.term,
    required this.definition,
    required this.example,
    required this.category,
    this.relatedIds = const [],
    this.aliases = const [],
  });

  final String id;
  final LocalizedText term;
  final LocalizedText definition;
  final LocalizedText example;
  final GlossaryCategory category;
  final List<String> relatedIds;
  final List<String> aliases;
}
