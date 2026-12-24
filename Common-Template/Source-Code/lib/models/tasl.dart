import 'learning.dart';

/// One letter of the TASL attribution formula.
class TaslElement {
  const TaslElement({
    required this.letter,
    required this.name,
    required this.question,
    required this.description,
    required this.example,
    required this.tip,
  });

  final String letter;
  final LocalizedText name;
  final LocalizedText question;
  final LocalizedText description;
  final LocalizedText example;
  final LocalizedText tip;
}

/// A worked credit that maps each TASL element to a real-looking example.
class TaslWorkedExample {
  const TaslWorkedExample({
    required this.title,
    required this.author,
    required this.source,
    required this.license,
    required this.creditLine,
    required this.note,
  });

  final LocalizedText title;
  final LocalizedText author;
  final LocalizedText source;
  final LocalizedText license;
  final LocalizedText creditLine;
  final LocalizedText note;
}

/// A copy-ready credit sentence for a common type of reuse.
class TaslTemplate {
  const TaslTemplate({
    required this.id,
    required this.title,
    required this.template,
    required this.note,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText template;
  final LocalizedText note;
}

/// A vague or incomplete credit with a better version beside it.
class TaslMistake {
  const TaslMistake({required this.wrong, required this.better});

  final LocalizedText wrong;
  final LocalizedText better;
}
