import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/learning.dart';
import '../models/quiz.dart';
import '../services/content_scope.dart';

/// Administrator list of practice quizzes with add, edit and delete actions.
class AdminQuizzesPane extends StatelessWidget {
  const AdminQuizzesPane({super.key});

  Future<void> _openEditor(BuildContext context, {Quiz? quiz}) async {
    final strings = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AdminQuizEditorScreen(quiz: quiz),
      ),
    );
    if (saved == true && context.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(strings.adminQuizSaved)));
    }
  }

  Future<void> _deleteQuiz(
    BuildContext context,
    Quiz quiz,
    String title,
  ) async {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final content = ContentScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.adminDeleteQuizTitle(title)),
        content: Text(strings.adminDeleteQuizBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancelAction),
          ),
          FilledButton(
            key: const ValueKey('admin-delete-quiz-confirm'),
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await content.deleteQuiz(quiz.id);
    if (!context.mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(strings.adminQuizDeleted)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final content = ContentScope.of(context);
    final languageCode = strings.locale.languageCode;
    final quizzes = content.quizzes;

    String moduleTitle(LearningModuleId id) {
      for (final module in content.modules) {
        if (module.id == id) return module.title.resolve(languageCode);
      }
      return id.name;
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.adminQuizzesTitle,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          strings.adminQuizzesSummary(
                            content.quizCount,
                            content.questionCount,
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    FilledButton.icon(
                      key: const ValueKey('admin-add-quiz'),
                      onPressed: () => _openEditor(context),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(strings.adminAddQuiz),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                for (final quiz in quizzes)
                  Card(
                    key: ValueKey('admin-quiz-${quiz.id}'),
                    color: scheme.surfaceContainerLow,
                    margin: const EdgeInsets.only(bottom: 12),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _openEditor(context, quiz: quiz),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: scheme.tertiaryContainer.withValues(
                                  alpha: 0.75,
                                ),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(
                                Icons.quiz_rounded,
                                color: scheme.onTertiaryContainer,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    quiz.title.resolve(languageCode),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      height: 1.25,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        moduleTitle(quiz.moduleId),
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: quiz.questions.isEmpty
                                              ? scheme.errorContainer
                                              : scheme.secondaryContainer,
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Text(
                                          quiz.questions.isEmpty
                                              ? strings
                                                    .adminQuizNoQuestionsBadge
                                              : '${quiz.questions.length}',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: quiz.questions.isEmpty
                                                    ? scheme.onErrorContainer
                                                    : scheme
                                                          .onSecondaryContainer,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              key: ValueKey('admin-delete-quiz-${quiz.id}'),
                              tooltip: strings.adminDeleteQuiz,
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: scheme.error,
                              ),
                              onPressed: () => _deleteQuiz(
                                context,
                                quiz,
                                quiz.title.resolve(languageCode),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Form for editing quiz details and its questions.
class AdminQuizEditorScreen extends StatefulWidget {
  const AdminQuizEditorScreen({super.key, this.quiz});

  final Quiz? quiz;

  @override
  State<AdminQuizEditorScreen> createState() => _AdminQuizEditorScreenState();
}

class _AdminQuizEditorScreenState extends State<AdminQuizEditorScreen> {
  String? _quizId;
  late LearningModuleId _moduleId;
  late final TextEditingController _titleEn;
  late final TextEditingController _titleTa;
  late final TextEditingController _descriptionEn;
  late final TextEditingController _descriptionTa;
  late final List<QuizQuestion> _questions;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final quiz = widget.quiz;
    _moduleId = quiz?.moduleId ?? LearningModuleId.copyrightBasics;
    _titleEn = TextEditingController(text: quiz?.title.en ?? '');
    _titleTa = TextEditingController(text: quiz?.title.ta ?? '');
    _descriptionEn = TextEditingController(text: quiz?.description.en ?? '');
    _descriptionTa = TextEditingController(text: quiz?.description.ta ?? '');
    _questions = List<QuizQuestion>.of(quiz?.questions ?? const []);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _quizId ??= widget.quiz?.id ?? ContentScope.of(context).newQuizId();
  }

  @override
  void dispose() {
    _titleEn.dispose();
    _titleTa.dispose();
    _descriptionEn.dispose();
    _descriptionTa.dispose();
    super.dispose();
  }

  static LocalizedText _localized(String en, String ta) {
    final english = en.trim();
    final tamil = ta.trim();
    return LocalizedText(english, tamil.isEmpty ? english : tamil);
  }

  Future<void> _editQuestion({QuizQuestion? question}) async {
    final content = ContentScope.of(context);
    final result = await Navigator.of(context).push<QuizQuestion>(
      MaterialPageRoute<QuizQuestion>(
        builder: (_) => AdminQuestionEditorScreen(
          defaultId: content.newQuestionId(_quizId!),
          question: question,
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      final index = _questions.indexWhere((item) => item.id == result.id);
      if (index < 0) {
        _questions.add(result);
      } else {
        _questions[index] = result;
      }
    });
  }

  Future<void> _deleteQuestion(QuizQuestion question) async {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.adminDeleteQuestionTitle),
        content: Text(strings.adminDeleteQuestionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancelAction),
          ),
          FilledButton(
            key: const ValueKey('admin-delete-question-confirm'),
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _questions.removeWhere((item) => item.id == question.id));
  }

  Future<void> _save() async {
    if (_saving) return;
    final strings = AppStrings.of(context);
    final content = ContentScope.of(context);
    if (_titleEn.text.trim().isEmpty || _descriptionEn.text.trim().isEmpty) {
      setState(() => _error = strings.adminEnglishRequired);
      return;
    }
    final quiz = Quiz(
      id: _quizId!,
      moduleId: _moduleId,
      title: _localized(_titleEn.text, _titleTa.text),
      description: _localized(_descriptionEn.text, _descriptionTa.text),
      questions: List<QuizQuestion>.unmodifiable(_questions),
    );
    setState(() {
      _saving = true;
      _error = null;
    });
    final ok = await content.saveQuiz(quiz);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _saving = false;
        _error = strings.adminEnglishRequired;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final content = ContentScope.of(context);
    final languageCode = strings.locale.languageCode;
    final isEditing = widget.quiz != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? strings.adminEditQuiz : strings.adminNewQuiz,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null) ...[
                      Container(
                        key: const ValueKey('admin-quiz-error'),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.errorContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _error!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onErrorContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    DropdownButtonFormField<LearningModuleId>(
                      key: const ValueKey('quiz-module-dropdown'),
                      initialValue: _moduleId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: strings.adminLessonModule,
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        for (final module in content.modules)
                          DropdownMenuItem(
                            value: module.id,
                            child: Text(
                              module.title.resolve(languageCode),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _moduleId = value);
                      },
                    ),
                    const SizedBox(height: 14),
                    _QuizFieldPair(
                      label: strings.adminQuizTitle,
                      strings: strings,
                      enController: _titleEn,
                      taController: _titleTa,
                      enKey: const ValueKey('quiz-title-en'),
                      taKey: const ValueKey('quiz-title-ta'),
                    ),
                    const SizedBox(height: 14),
                    _QuizFieldPair(
                      label: strings.adminQuizDescription,
                      strings: strings,
                      enController: _descriptionEn,
                      taController: _descriptionTa,
                      enKey: const ValueKey('quiz-description-en'),
                      taKey: const ValueKey('quiz-description-ta'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${strings.adminQuestionsTitle} '
                            '(${_questions.length})',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        FilledButton.tonalIcon(
                          key: const ValueKey('admin-add-question'),
                          onPressed: () => _editQuestion(),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: Text(strings.adminAddQuestion),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (_questions.isEmpty)
                      Card(
                        key: const ValueKey('admin-questions-empty'),
                        color: scheme.surfaceContainerLow,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            strings.adminNoQuestions,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ),
                      )
                    else
                      for (final question in _questions)
                        Card(
                          key: ValueKey('admin-question-${question.id}'),
                          color: scheme.surfaceContainerLow,
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        question.prompt.resolve(languageCode),
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              height: 1.3,
                                            ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        '${strings.adminCorrectOption}: '
                                        '${question.options[question.correctIndex].resolve(languageCode)}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                              height: 1.35,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  key: ValueKey(
                                    'admin-edit-question-${question.id}',
                                  ),
                                  tooltip: strings.editAction,
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () =>
                                      _editQuestion(question: question),
                                ),
                                IconButton(
                                  key: ValueKey(
                                    'admin-delete-question-${question.id}',
                                  ),
                                  tooltip: strings.adminDeleteQuestion,
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: scheme.error,
                                  ),
                                  onPressed: () => _deleteQuestion(question),
                                ),
                              ],
                            ),
                          ),
                        ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      key: const ValueKey('admin-save-quiz'),
                      onPressed: _saving ? null : _save,
                      icon: const Icon(Icons.save_rounded),
                      label: Text(
                        _saving ? strings.adminSaving : strings.adminSaveQuiz,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizFieldPair extends StatelessWidget {
  const _QuizFieldPair({
    required this.label,
    required this.strings,
    required this.enController,
    required this.taController,
    required this.enKey,
    required this.taKey,
    this.maxLines = 1,
    this.showLabel = true,
  });

  final String label;
  final AppStrings strings;
  final TextEditingController enController;
  final TextEditingController taController;
  final Key enKey;
  final Key taKey;
  final int maxLines;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final enField = TextField(
      key: enKey,
      controller: enController,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: '${strings.adminEnglish} · $label',
        alignLabelWithHint: maxLines > 1,
        border: const OutlineInputBorder(),
      ),
    );
    final taField = TextField(
      key: taKey,
      controller: taController,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: '${strings.adminTamil} · $label',
        alignLabelWithHint: maxLines > 1,
        border: const OutlineInputBorder(),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 620) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: enField),
              const SizedBox(width: 12),
              Expanded(child: taField),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showLabel) ...[
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
            ],
            enField,
            const SizedBox(height: 8),
            taField,
          ],
        );
      },
    );
  }
}

/// Form for adding or editing one four-option quiz question.
class AdminQuestionEditorScreen extends StatefulWidget {
  const AdminQuestionEditorScreen({
    super.key,
    required this.defaultId,
    this.question,
  });

  final String defaultId;
  final QuizQuestion? question;

  @override
  State<AdminQuestionEditorScreen> createState() =>
      _AdminQuestionEditorScreenState();
}

class _AdminQuestionEditorScreenState extends State<AdminQuestionEditorScreen> {
  static const int _optionCount = 4;

  late final String _id;
  late final TextEditingController _promptEn;
  late final TextEditingController _promptTa;
  late final List<TextEditingController> _optionEn;
  late final List<TextEditingController> _optionTa;
  late final TextEditingController _explanationEn;
  late final TextEditingController _explanationTa;
  int _correctIndex = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    final question = widget.question;
    _id = question?.id ?? widget.defaultId;
    _promptEn = TextEditingController(text: question?.prompt.en ?? '');
    _promptTa = TextEditingController(text: question?.prompt.ta ?? '');
    _optionEn = List<TextEditingController>.generate(
      _optionCount,
      (index) => TextEditingController(
        text: question != null && index < question.options.length
            ? question.options[index].en
            : '',
      ),
    );
    _optionTa = List<TextEditingController>.generate(
      _optionCount,
      (index) => TextEditingController(
        text: question != null && index < question.options.length
            ? question.options[index].ta
            : '',
      ),
    );
    _explanationEn = TextEditingController(
      text: question?.explanation.en ?? '',
    );
    _explanationTa = TextEditingController(
      text: question?.explanation.ta ?? '',
    );
    if (question != null &&
        question.correctIndex >= 0 &&
        question.correctIndex < _optionCount) {
      _correctIndex = question.correctIndex;
    }
  }

  @override
  void dispose() {
    _promptEn.dispose();
    _promptTa.dispose();
    for (final controller in _optionEn) {
      controller.dispose();
    }
    for (final controller in _optionTa) {
      controller.dispose();
    }
    _explanationEn.dispose();
    _explanationTa.dispose();
    super.dispose();
  }

  static LocalizedText _localized(String en, String ta) {
    final english = en.trim();
    final tamil = ta.trim();
    return LocalizedText(english, tamil.isEmpty ? english : tamil);
  }

  void _save() {
    final strings = AppStrings.of(context);
    if (_promptEn.text.trim().isEmpty) {
      setState(() => _error = strings.adminEnglishRequired);
      return;
    }
    final options = <LocalizedText>[];
    for (var i = 0; i < _optionCount; i++) {
      if (_optionEn[i].text.trim().isEmpty) {
        setState(() => _error = strings.adminOptionsRequired);
        return;
      }
      options.add(_localized(_optionEn[i].text, _optionTa[i].text));
    }
    if (_explanationEn.text.trim().isEmpty) {
      setState(() => _error = strings.adminEnglishRequired);
      return;
    }
    final question = QuizQuestion(
      id: _id,
      prompt: _localized(_promptEn.text, _promptTa.text),
      options: List<LocalizedText>.unmodifiable(options),
      correctIndex: _correctIndex,
      explanation: _localized(_explanationEn.text, _explanationTa.text),
    );
    Navigator.of(context).pop(question);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final isEditing = widget.question != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? strings.adminEditQuestion : strings.adminNewQuestion,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null) ...[
                      Container(
                        key: const ValueKey('admin-question-error'),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.errorContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _error!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onErrorContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    _QuizFieldPair(
                      label: strings.adminQuestionPrompt,
                      strings: strings,
                      enController: _promptEn,
                      taController: _promptTa,
                      enKey: const ValueKey('question-prompt-en'),
                      taKey: const ValueKey('question-prompt-ta'),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      strings.adminCorrectOption,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (var i = 0; i < _optionCount; i++) ...[
                      Card(
                        color: scheme.surfaceContainerLow,
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    strings.adminOptionLabel(i + 1),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  FilterChip(
                                    key: ValueKey('question-correct-$i'),
                                    selected: _correctIndex == i,
                                    onSelected: (_) =>
                                        setState(() => _correctIndex = i),
                                    avatar: Icon(
                                      _correctIndex == i
                                          ? Icons.check_circle_rounded
                                          : Icons.circle_outlined,
                                      size: 18,
                                    ),
                                    label: Text(strings.adminCorrectOption),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              _QuizFieldPair(
                                label: strings.adminOptionLabel(i + 1),
                                strings: strings,
                                enController: _optionEn[i],
                                taController: _optionTa[i],
                                enKey: ValueKey('question-option-$i-en'),
                                taKey: ValueKey('question-option-$i-ta'),
                                showLabel: false,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    _QuizFieldPair(
                      label: strings.adminExplanation,
                      strings: strings,
                      enController: _explanationEn,
                      taController: _explanationTa,
                      enKey: const ValueKey('question-explanation-en'),
                      taKey: const ValueKey('question-explanation-ta'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 22),
                    FilledButton.icon(
                      key: const ValueKey('admin-save-question'),
                      onPressed: _save,
                      icon: const Icon(Icons.save_rounded),
                      label: Text(strings.adminSaveQuestion),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
