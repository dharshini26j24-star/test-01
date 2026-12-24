import 'package:material_ui/material_ui.dart';

import '../data/creative_commons_content.dart';
import '../data/faq_content.dart';
import '../data/glossary_content.dart';
import '../data/learning_content.dart';
import '../data/quiz_content.dart';
import '../l10n/app_strings.dart';
import '../models/assistant.dart';
import '../models/creative_commons.dart';
import '../services/assessment_scope.dart';
import '../services/learning_assistant_engine.dart';
import '../services/progress_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/language_menu_button.dart';
import 'assessment_screen.dart';
import 'certification_hub_screen.dart';
import 'creative_commons_screen.dart';
import 'faq_screen.dart';
import 'glossary_screen.dart';
import 'lesson_screen.dart';
import 'quiz_screen.dart';

/// Offline educational guidance assistant with bilingual chat-style answers
/// and quick links into LICENSIA lessons, guides and quizzes.
class LearningAssistantScreen extends StatefulWidget {
  const LearningAssistantScreen({super.key});

  @override
  State<LearningAssistantScreen> createState() =>
      _LearningAssistantScreenState();
}

class _LearningAssistantScreenState extends State<LearningAssistantScreen> {
  static const LearningAssistantEngine _engine = LearningAssistantEngine();

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    _seeded = true;
    _messages.add(_ChatMessage.assistant(_engine.welcome()));
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _submit([String? suggestion]) {
    final query = (suggestion ?? _inputController.text).trim();
    if (query.isEmpty) return;
    if (suggestion == null) _inputController.clear();

    final assessment = AssessmentScope.of(context);
    final progress = ProgressScope.of(context);
    final reply = _engine.reply(
      query,
      context: AssistantContext(
        assessment: assessment.result,
        completedTopics: progress.completedTopics,
        completedLessons: progress.completedLessons,
        weakTopics: assessment.weakTopics,
      ),
    );
    FocusScope.of(context).unfocus();
    setState(() {
      _messages
        ..add(_ChatMessage.user(query))
        ..add(_ChatMessage.assistant(reply));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  void _resetChat() {
    setState(() {
      _messages
        ..clear()
        ..add(_ChatMessage.assistant(_engine.welcome()));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) _scrollController.jumpTo(0);
    });
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  void _openAction(AssistantAction action) {
    final Widget? page = switch (action.type) {
      AssistantActionType.lesson => _lessonPage(action.id),
      AssistantActionType.quiz => _quizPage(action.id),
      AssistantActionType.glossary => GlossaryScreen(focusTermId: action.id),
      AssistantActionType.license => _licensePage(action.id),
      AssistantActionType.faq => FaqScreen(focusFaqId: action.id),
      AssistantActionType.assessment => const AssessmentScreen(),
      AssistantActionType.certification => const CertificationHubScreen(),
    };
    if (page == null) return;
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Widget? _lessonPage(String lessonId) {
    final lesson = findLessonById(lessonId);
    final module = moduleForLesson(lessonId);
    if (lesson == null || module == null) return null;
    return LessonScreen(module: module, lesson: lesson);
  }

  Widget? _quizPage(String quizId) {
    for (final quiz in kQuizzes) {
      if (quiz.id == quizId) return QuizScreen(quiz: quiz);
    }
    return null;
  }

  Widget? _licensePage(String licenseId) {
    for (final license in kCcLicenses) {
      if (license.id == licenseId) {
        return CreativeCommonsGuideScreen(focusLicenseId: licenseId);
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          strings.assistantTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: strings.assistantClearTooltip,
            onPressed: _resetChat,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const LanguageMenuButton(),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 820),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _AssistantHero(onSuggestion: _submit),
                          const SizedBox(height: 18),
                          for (var i = 0; i < _messages.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _MessageBubble(
                                key: ValueKey('assistant-message-$i'),
                                message: _messages[i],
                                messageIndex: i,
                                languageCode: languageCode,
                                strings: strings,
                                onActionTap: _openAction,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _AssistantInputBar(controller: _inputController, onSend: _submit),
          ],
        ),
      ),
    );
  }
}

class _ChatMessage {
  _ChatMessage.user(this.userText) : isUser = true, reply = null;

  _ChatMessage.assistant(this.reply) : isUser = false, userText = '';

  final bool isUser;
  final String userText;
  final AssistantReply? reply;
}

class _AssistantHero extends StatelessWidget {
  const _AssistantHero({required this.onSuggestion});

  final ValueChanged<String> onSuggestion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final suggestions = <String>[
      strings.assistantSuggestionNext,
      strings.assistantSuggestionFairUse,
      strings.assistantSuggestionChooseLicense,
      strings.assistantSuggestionAttribution,
      strings.assistantSuggestionPublicDomain,
      strings.assistantSuggestionStudyPlan,
    ];

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.teal.withValues(alpha: 0.2),
            scheme.surfaceContainerLow,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppTheme.teal.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: AppTheme.teal,
              size: 28,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            strings.assistantHeadline,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.18,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            strings.assistantIntro,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              strings.assistantDisclaimerShort,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSecondaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            strings.assistantTryAsking,
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < suggestions.length; i++)
                ActionChip(
                  key: ValueKey('assistant-suggestion-$i'),
                  label: Text(suggestions[i]),
                  backgroundColor: scheme.surface,
                  side: BorderSide(color: scheme.outlineVariant),
                  onPressed: () => onSuggestion(suggestions[i]),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    super.key,
    required this.message,
    required this.messageIndex,
    required this.languageCode,
    required this.strings,
    required this.onActionTap,
  });

  final _ChatMessage message;
  final int messageIndex;
  final String languageCode;
  final AppStrings strings;
  final ValueChanged<AssistantAction> onActionTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (message.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(4),
              ),
            ),
            child: Text(
              message.userText,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: scheme.onPrimaryContainer,
                height: 1.4,
              ),
            ),
          ),
        ),
      );
    }

    final reply = message.reply!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppTheme.teal.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.auto_awesome_rounded,
            color: AppTheme.teal,
            size: 19,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(18),
                    bottomLeft: Radius.circular(18),
                    bottomRight: Radius.circular(18),
                  ),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Text(
                  reply.message.resolve(languageCode),
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
              ),
              if (reply.actions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  strings.assistantNextSteps,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final action in reply.actions)
                      if (_actionLabel(action, languageCode, strings)
                          case final String label)
                        ActionChip(
                          key: ValueKey(
                            'assistant-action-$messageIndex-'
                            '${action.type.name}-${action.id}',
                          ),
                          avatar: Icon(
                            _actionIcon(action.type),
                            size: 17,
                            color: AppTheme.teal,
                          ),
                          label: Text(label),
                          backgroundColor: scheme.surface,
                          side: BorderSide(color: scheme.outlineVariant),
                          onPressed: () => onActionTap(action),
                        ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _AssistantInputBar extends StatelessWidget {
  const _AssistantInputBar({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: InputDecoration(
                    hintText: strings.assistantInputHint,
                    hintMaxLines: 2,
                    filled: true,
                    fillColor: scheme.surfaceContainerLow,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: scheme.outlineVariant),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: scheme.outlineVariant),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: scheme.primary, width: 2),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: strings.assistantSendTooltip,
                onPressed: onSend,
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _actionIcon(AssistantActionType type) {
  switch (type) {
    case AssistantActionType.lesson:
      return Icons.menu_book_rounded;
    case AssistantActionType.quiz:
      return Icons.quiz_rounded;
    case AssistantActionType.glossary:
      return Icons.balance_rounded;
    case AssistantActionType.license:
      return Icons.copyright_rounded;
    case AssistantActionType.faq:
      return Icons.help_center_rounded;
    case AssistantActionType.assessment:
      return Icons.fact_check_rounded;
    case AssistantActionType.certification:
      return Icons.workspace_premium_rounded;
  }
}

String? _actionLabel(
  AssistantAction action,
  String languageCode,
  AppStrings strings,
) {
  switch (action.type) {
    case AssistantActionType.lesson:
      return findLessonById(action.id)?.title.resolve(languageCode);
    case AssistantActionType.quiz:
      for (final quiz in kQuizzes) {
        if (quiz.id == action.id) return quiz.title.resolve(languageCode);
      }
      return null;
    case AssistantActionType.glossary:
      return findGlossaryTermById(action.id)?.term.resolve(languageCode);
    case AssistantActionType.license:
      return _findLicense(action.id)?.fullName.resolve(languageCode);
    case AssistantActionType.faq:
      return findFaqById(action.id)?.question.resolve(languageCode);
    case AssistantActionType.assessment:
      return strings.assistantActionAssessment;
    case AssistantActionType.certification:
      return strings.assistantActionCertification;
  }
}

CcLicense? _findLicense(String id) {
  for (final license in kCcLicenses) {
    if (license.id == id) return license;
  }
  return null;
}
