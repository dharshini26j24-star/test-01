import 'learning.dart';

/// Subject groups used to browse the frequently asked questions.
enum FaqCategory {
  basics,
  licensing,
  usingContent,
  sharingWork,
  learningAndAccount,
}

/// A piece of LICENSIA content linked from an FAQ answer.
enum FaqResourceType { lesson, legalTerm, license }

class FaqResource {
  const FaqResource(this.type, this.id);

  final FaqResourceType type;
  final String id;
}

/// One bilingual frequently asked question with an educational answer.
class FaqItem {
  const FaqItem({
    required this.id,
    required this.category,
    required this.question,
    required this.answer,
    this.resources = const [],
  });

  final String id;
  final FaqCategory category;
  final LocalizedText question;
  final LocalizedText answer;
  final List<FaqResource> resources;
}
