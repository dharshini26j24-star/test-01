import 'learning.dart';

/// One Creative Commons condition block, such as BY, NC, ND or SA.
class CcCondition {
  const CcCondition({
    required this.code,
    required this.name,
    required this.description,
  });

  final String code;
  final LocalizedText name;
  final LocalizedText description;
}

/// One of the six main Creative Commons licences.
class CcLicense {
  const CcLicense({
    required this.id,
    required this.code,
    required this.fullName,
    required this.summary,
    required this.bestFor,
    required this.example,
    required this.remember,
    required this.allowsCommercial,
    required this.allowsAdaptations,
    required this.requiresShareAlike,
  });

  final String id;
  final String code;
  final LocalizedText fullName;
  final LocalizedText summary;
  final LocalizedText bestFor;
  final LocalizedText example;
  final LocalizedText remember;
  final bool allowsCommercial;
  final bool allowsAdaptations;
  final bool requiresShareAlike;

  /// Attribution (BY) is part of every one of the six main licences.
  bool get requiresAttribution => true;

  /// The condition codes shown on the licence badge, in CC order.
  List<String> get conditionCodes => [
    'BY',
    if (!allowsCommercial) 'NC',
    if (allowsAdaptations && requiresShareAlike) 'SA',
    if (!allowsAdaptations) 'ND',
  ];
}
