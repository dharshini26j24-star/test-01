import 'learning.dart';

/// One plain-language copyright term with a simple definition and a real-world
/// example.
class CopyrightTerm {
  const CopyrightTerm({
    required this.id,
    required this.term,
    required this.definition,
    required this.example,
  });

  final String id;
  final LocalizedText term;
  final LocalizedText definition;
  final LocalizedText example;
}
