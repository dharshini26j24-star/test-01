import 'learning.dart';

/// One detailed learning section in the CC0 and public domain guide.
class GuideSection {
  const GuideSection({
    required this.id,
    required this.title,
    required this.summary,
    required this.paragraphs,
    required this.example,
    required this.tips,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText summary;
  final List<LocalizedText> paragraphs;
  final LocalizedText example;
  final List<LocalizedText> tips;
}

/// One row comparing CC0 with the public domain.
class PublicDomainComparisonRow {
  const PublicDomainComparisonRow({
    required this.aspect,
    required this.cc0,
    required this.publicDomain,
  });

  final LocalizedText aspect;
  final LocalizedText cc0;
  final LocalizedText publicDomain;
}
