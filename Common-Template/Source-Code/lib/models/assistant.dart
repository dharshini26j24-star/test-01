import 'assessment.dart';
import 'learning.dart';
import 'quiz.dart';

/// Intents recognised by the offline learning assistant.
enum AssistantIntent {
  greeting,
  thanks,
  fallback,
  nextStep,
  progress,
  studyPlan,
  fairUse,
  creativeCommons,
  chooseLicense,
  attribution,
  publicDomain,
  infringement,
  copyrightBasics,
  accountPrivacy,
}

/// Destinations the assistant can offer as follow-up actions.
enum AssistantActionType {
  lesson,
  quiz,
  glossary,
  license,
  faq,
  assessment,
  certification,
}

class AssistantAction {
  const AssistantAction(this.type, this.id);

  final AssistantActionType type;
  final String id;
}

/// Learner state used to personalise guidance.
class AssistantContext {
  const AssistantContext({
    this.assessment,
    this.completedTopics = const <AssessmentTopic>{},
    this.completedLessons = const <String>{},
    this.weakTopics = const <QuizAttempt>[],
  });

  final AssessmentResult? assessment;
  final Set<AssessmentTopic> completedTopics;
  final Set<String> completedLessons;
  final List<QuizAttempt> weakTopics;
}

class AssistantReply {
  const AssistantReply({
    required this.intent,
    required this.message,
    this.actions = const <AssistantAction>[],
  });

  final AssistantIntent intent;
  final LocalizedText message;
  final List<AssistantAction> actions;
}
