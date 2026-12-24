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

  Map<String, dynamic> toJson() => {'en': en, 'ta': ta};

  static LocalizedText? fromJson(Object? value) {
    if (value is! Map) return null;
    final en = value['en'];
    final ta = value['ta'];
    if (en is! String && ta is! String) return null;
    final english = en is String ? en : '';
    final tamil = ta is String ? ta : '';
    if (english.trim().isEmpty && tamil.trim().isEmpty) return null;
    return LocalizedText(english, tamil);
  }
}

class LessonSection {
  const LessonSection({required this.heading, required this.paragraphs});

  final LocalizedText heading;
  final List<LocalizedText> paragraphs;

  Map<String, dynamic> toJson() => {
    'heading': heading.toJson(),
    'paragraphs': paragraphs.map((paragraph) => paragraph.toJson()).toList(),
  };

  static LessonSection? fromJson(Object? value) {
    if (value is! Map) return null;
    final heading = LocalizedText.fromJson(value['heading']);
    final rawParagraphs = value['paragraphs'];
    if (heading == null || rawParagraphs is! List) return null;
    final paragraphs = <LocalizedText>[];
    for (final item in rawParagraphs) {
      final paragraph = LocalizedText.fromJson(item);
      if (paragraph != null) paragraphs.add(paragraph);
    }
    if (paragraphs.isEmpty) return null;
    return LessonSection(
      heading: heading,
      paragraphs: List<LocalizedText>.unmodifiable(paragraphs),
    );
  }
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

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title.toJson(),
    'summary': summary.toJson(),
    'minutes': minutes,
    'sections': sections.map((section) => section.toJson()).toList(),
    'takeaways': takeaways.map((takeaway) => takeaway.toJson()).toList(),
    'example': example?.toJson(),
  };

  static Lesson? fromJson(Object? value) {
    if (value is! Map) return null;
    final id = value['id'];
    final title = LocalizedText.fromJson(value['title']);
    final summary = LocalizedText.fromJson(value['summary']);
    final minutes = value['minutes'];
    final rawSections = value['sections'];
    final rawTakeaways = value['takeaways'];
    if (id is! String || id.trim().isEmpty) return null;
    if (title == null || summary == null) return null;
    if (minutes is! int || minutes <= 0 || minutes > 600) return null;
    if (rawSections is! List || rawSections.isEmpty) return null;
    final sections = <LessonSection>[];
    for (final item in rawSections) {
      final section = LessonSection.fromJson(item);
      if (section != null) sections.add(section);
    }
    if (sections.isEmpty) return null;
    final takeaways = <LocalizedText>[];
    if (rawTakeaways is List) {
      for (final item in rawTakeaways) {
        final takeaway = LocalizedText.fromJson(item);
        if (takeaway != null) takeaways.add(takeaway);
      }
    }
    return Lesson(
      id: id.trim(),
      title: title,
      summary: summary,
      minutes: minutes,
      sections: List<LessonSection>.unmodifiable(sections),
      takeaways: List<LocalizedText>.unmodifiable(takeaways),
      example: LocalizedText.fromJson(value['example']),
    );
  }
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

  LearningModule copyWith({List<Lesson>? lessons}) => LearningModule(
    id: id,
    topic: topic,
    title: title,
    description: description,
    lessons: lessons ?? this.lessons,
  );

  Map<String, dynamic> toJson() => {
    'id': id.name,
    'topic': topic?.name,
    'title': title.toJson(),
    'description': description.toJson(),
    'lessons': lessons.map((lesson) => lesson.toJson()).toList(),
  };

  static LearningModule? fromJson(Object? value) {
    if (value is! Map) return null;
    final idName = value['id'];
    final title = LocalizedText.fromJson(value['title']);
    final description = LocalizedText.fromJson(value['description']);
    final rawLessons = value['lessons'];
    if (idName is! String || title == null || description == null) {
      return null;
    }
    if (rawLessons is! List) return null;
    LearningModuleId? id;
    for (final candidate in LearningModuleId.values) {
      if (candidate.name == idName) id = candidate;
    }
    if (id == null) return null;
    AssessmentTopic? topic;
    final topicName = value['topic'];
    for (final candidate in AssessmentTopic.values) {
      if (candidate.name == topicName) topic = candidate;
    }
    final lessons = <Lesson>[];
    final seenIds = <String>{};
    for (final item in rawLessons) {
      final lesson = Lesson.fromJson(item);
      if (lesson != null && seenIds.add(lesson.id)) lessons.add(lesson);
    }
    return LearningModule(
      id: id,
      topic: topic,
      title: title,
      description: description,
      lessons: List<Lesson>.unmodifiable(lessons),
    );
  }
}
