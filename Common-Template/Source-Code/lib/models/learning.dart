import 'assessment.dart';

/// Stable identifiers for the six learning modules.
enum LearningModuleId {
  copyrightBasics,
  fairUse,
  creativeCommons,
  attribution,
  publicDomain,
  sharingYourWork,
}

/// A piece of text available in English and Tamil.
class LocalizedText {
  const LocalizedText(this.en, this.ta);

  final String en;
  final String ta;

  String resolve(String languageCode) => languageCode == 'ta' ? ta : en;
}

class LessonSection {
  const LessonSection({required this.heading, required this.paragraphs});

  final LocalizedText heading;
  final List<LocalizedText> paragraphs;
}

/// One detailed lesson inside a [LearningModule].
class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.summary,
    required this.minutes,
    required this.sections,
    required this.takeaways,
    this.example,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText summary;
  final int minutes;
  final List<LessonSection> sections;
  final List<LocalizedText> takeaways;
  final LocalizedText? example;
}

/// A thematic group of lessons. The first five modules map to an
/// [AssessmentTopic]; the final module covers sharing your own work.
class LearningModule {
  const LearningModule({
    required this.id,
    required this.topic,
    required this.title,
    required this.description,
    required this.lessons,
  });

  final LearningModuleId id;
  final AssessmentTopic? topic;
  final LocalizedText title;
  final LocalizedText description;
  final List<Lesson> lessons;
}
