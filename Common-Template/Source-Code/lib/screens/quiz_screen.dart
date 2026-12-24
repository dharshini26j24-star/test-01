import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../l10n/app_strings.dart';
import '../models/quiz.dart';
import '../services/assessment_scope.dart';
import '../services/content_scope.dart';
import '../services/progress_scope.dart';
import 'lesson_screen.dart';

/// Interactive multiple-choice quiz with instant feedback after each answer.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.quiz});

  final Quiz quiz;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  bool _finished = false;
  bool _submitting = false;
  QuizAttempt? _attempt;
  late final List<int?> _answers;

  @override
  void initState() {
    super.initState();
    _answers = List<int?>.filled(widget.quiz.questions.length, null);
  }

  QuizQuestion get _question => widget.quiz.questions[_index];

  int? get _answer => _answers[_index];

  bool get _isLast => _index == widget.quiz.questions.length - 1;

  void _select(int option) {
    if (_answer != null) return;
    setState(() => _answers[_index] = option);
  }

  Future<void> _next() async {
    if (_answer == null || _submitting) return;
    if (!_isLast) {
      setState(() => _index++);
      return;
    }

    setState(() => _submitting = true);
    final assessment = AssessmentScope.of(context);
    final progress = ProgressScope.of(context);
    final attempt = await assessment.submitQuiz(
      widget.quiz,
      List<int?>.from(_answers),
    );
    await progress.recordActivity();
    if (!mounted) return;
    setState(() {
      _attempt = attempt;
      _finished = true;
      _submitting = false;
    });
  }

  void _restart() {
    setState(() {
      _index = 0;
      _finished = false;
      _submitting = false;
      _attempt = null;
      for (var i = 0; i < _answers.length; i++) {
        _answers[i] = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ContentScope.maybeOf(context);
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final attempt = _attempt;

    if (widget.quiz.questions.isEmpty) {
      final theme = Theme.of(context);
      return Scaffold(
        appBar: AppBar(
          title: Text(
            widget.quiz.title.resolve(languageCode),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.quiz_outlined,
                  size: 52,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 14),
                Text(
                  strings.quizUnavailableTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  strings.quizUnavailableBody,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.quiz.title.resolve(languageCode),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: _finished && attempt != null
            ? _QuizResults(
                quiz: widget.quiz,
                answers: _answers,
                attempt: attempt,
                onRestart: _restart,
              )
            : _buildQuestion(context, strings, languageCode),
      ),
    );
  }

  Widget _buildQuestion(
    BuildContext context,
    AppStrings strings,
    String languageCode,
  ) {
    final theme = Theme.of(context);
    final total = widget.quiz.questions.length;
    final answered = _answer;
    final isCorrect = answered == _question.correctIndex;
    final correctLetter = String.fromCharCode(65 + _question.correctIndex);
    final correctText = _question.options[_question.correctIndex].resolve(
      languageCode,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.quizQuestionOf(_index + 1, total),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (_index + 1) / total,
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _question.prompt.resolve(languageCode),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 18),
              for (var i = 0; i < _question.options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _QuizOption(
                    letter: String.fromCharCode(65 + i),
                    text: _question.options[i].resolve(languageCode),
                    state: _optionState(i, answered),
                    onTap: answered == null ? () => _select(i) : null,
                  ),
                ),
              if (answered != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isCorrect
                        ? theme.colorScheme.primaryContainer.withValues(
                            alpha: 0.6,
                          )
                        : theme.colorScheme.errorContainer.withValues(
                            alpha: 0.6,
                          ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color:
                          (isCorrect
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.error)
                              .withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            isCorrect
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            color: isCorrect
                                ? theme.colorScheme.primary
                                : theme.colorScheme.error,
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isCorrect
                                  ? strings.quizCorrectTitle
                                  : strings.quizIncorrectTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: isCorrect
                                    ? theme.colorScheme.onPrimaryContainer
                                    : theme.colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (!isCorrect) ...[
                        const SizedBox(height: 8),
                        Text(
                          strings.quizCorrectAnswer(
                            '$correctLetter. $correctText',
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.4,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        _question.explanation.resolve(languageCode),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: answered == null || _submitting ? null : _next,
                  icon: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          _isLast
                              ? Icons.check_rounded
                              : Icons.arrow_forward_rounded,
                        ),
                  label: Text(
                    _isLast ? strings.quizSeeResults : strings.quizNextQuestion,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _OptionState _optionState(int index, int? answered) {
    if (answered == null) return _OptionState.idle;
    if (index == _question.correctIndex) return _OptionState.correct;
    if (index == answered) return _OptionState.wrong;
    return _OptionState.muted;
  }
}

enum _OptionState { idle, correct, wrong, muted }

class _QuizOption extends StatelessWidget {
  const _QuizOption({
    required this.letter,
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String letter;
  final String text;
  final _OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final Color background;
    final Color border;
    final Color letterBackground;
    final Color letterForeground;
    final Color textColor;
    final IconData? trailingIcon;
    final Color? trailingColor;
    var borderWidth = 1.0;

    switch (state) {
      case _OptionState.idle:
        background = scheme.surfaceContainerLow;
        border = scheme.outlineVariant;
        letterBackground = scheme.surface;
        letterForeground = scheme.onSurfaceVariant;
        textColor = scheme.onSurface;
        trailingIcon = null;
        trailingColor = null;
      case _OptionState.correct:
        background = scheme.primaryContainer.withValues(alpha: 0.55);
        border = scheme.primary;
        letterBackground = scheme.primary;
        letterForeground = scheme.onPrimary;
        textColor = scheme.onSurface;
        trailingIcon = Icons.check_circle_rounded;
        trailingColor = scheme.primary;
        borderWidth = 2;
      case _OptionState.wrong:
        background = scheme.errorContainer.withValues(alpha: 0.55);
        border = scheme.error;
        letterBackground = scheme.error;
        letterForeground = scheme.onError;
        textColor = scheme.onSurface;
        trailingIcon = Icons.cancel_rounded;
        trailingColor = scheme.error;
        borderWidth = 2;
      case _OptionState.muted:
        background = scheme.surfaceContainerLow.withValues(alpha: 0.5);
        border = scheme.outlineVariant.withValues(alpha: 0.6);
        letterBackground = scheme.surfaceContainerHighest;
        letterForeground = scheme.onSurfaceVariant;
        textColor = scheme.onSurfaceVariant;
        trailingIcon = null;
        trailingColor = null;
    }

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: borderWidth),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: letterBackground,
                  border: Border.all(
                    color: state == _OptionState.idle ? scheme.outline : border,
                  ),
                ),
                child: Text(
                  letter,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: letterForeground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    text,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.4,
                      color: textColor,
                      fontWeight:
                          state == _OptionState.correct ||
                              state == _OptionState.wrong
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Icon(trailingIcon, color: trailingColor, size: 22),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _QuizResults extends StatelessWidget {
  const _QuizResults({
    required this.quiz,
    required this.answers,
    required this.attempt,
    required this.onRestart,
  });

  final Quiz quiz;
  final List<int?> answers;
  final QuizAttempt attempt;
  final VoidCallback onRestart;

  void _openReviewLesson(BuildContext context) {
    final module = moduleForId(quiz.moduleId);
    if (module.lessons.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            LessonScreen(module: module, lesson: module.lessons.first),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final total = quiz.questions.length;
    final score = attempt.score;
    final percent = total == 0 ? 0 : ((score / total) * 100).round();
    final isPerfect = score == total;
    final isGood = score / total >= 0.6;
    final message = isPerfect
        ? strings.quizResultPerfect
        : isGood
        ? strings.quizResultGood
        : strings.quizResultKeepPractising;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      (isGood ? scheme.primaryContainer : scheme.errorContainer)
                          .withValues(alpha: 0.75),
                      scheme.surfaceContainerLow,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: scheme.surface.withValues(alpha: 0.7),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isPerfect
                            ? Icons.emoji_events_rounded
                            : isGood
                            ? Icons.thumb_up_alt_rounded
                            : Icons.school_rounded,
                        color: isGood ? scheme.primary : scheme.error,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      strings.quizResultsTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      strings.quizScorePercent(percent),
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      strings.quizScoreLabel(score, total),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              if (attempt.incorrectQuestionIds.isNotEmpty) ...[
                const SizedBox(height: 18),
                _WeakTopicResultCard(
                  quiz: quiz,
                  attempt: attempt,
                  onReviewLesson: () => _openReviewLesson(context),
                ),
              ],
              const SizedBox(height: 22),
              Text(
                strings.quizReviewTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < quiz.questions.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ReviewCard(
                    index: i,
                    question: quiz.questions[i],
                    selected: answers[i],
                    strings: strings,
                    languageCode: languageCode,
                  ),
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: onRestart,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(strings.quizTryAgain),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: Text(strings.quizBackToQuizzes),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeakTopicResultCard extends StatelessWidget {
  const _WeakTopicResultCard({
    required this.quiz,
    required this.attempt,
    required this.onReviewLesson,
  });

  final Quiz quiz;
  final QuizAttempt attempt;
  final VoidCallback onReviewLesson;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final module = moduleForId(quiz.moduleId);
    final missed = attempt.total - attempt.score;
    final percent = ((attempt.ratio) * 100).round();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.tertiary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: scheme.tertiary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.tips_and_updates_rounded,
                  color: scheme.tertiary,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.quizWeakResultTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      module.title.resolve(languageCode),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      strings.quizWeakScore(
                        attempt.score,
                        attempt.total,
                        percent,
                      ),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            strings.quizWeakResultMessage(missed, attempt.total),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.tonalIcon(
              onPressed: onReviewLesson,
              icon: const Icon(Icons.menu_book_rounded),
              label: Text(strings.quizWeakReviewLesson),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.index,
    required this.question,
    required this.selected,
    required this.strings,
    required this.languageCode,
  });

  final int index;
  final QuizQuestion question;
  final int? selected;
  final AppStrings strings;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isCorrect = selected == question.correctIndex;
    final selectedLetter = selected == null
        ? null
        : String.fromCharCode(65 + selected!);
    final correctLetter = String.fromCharCode(65 + question.correctIndex);

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${index + 1}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    question.prompt.resolve(languageCode),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  size: 18,
                  color: isCorrect ? scheme.primary : scheme.error,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    isCorrect
                        ? strings.quizAnswerCorrect
                        : strings.quizAnswerIncorrect,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: isCorrect ? scheme.primary : scheme.error,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              strings.quizYourAnswer.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              selected == null
                  ? '—'
                  : '$selectedLetter. ${question.options[selected!].resolve(languageCode)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (!isCorrect) ...[
              const SizedBox(height: 10),
              Text(
                strings.quizCorrectAnswerLabel.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '$correctLetter. ${question.options[question.correctIndex].resolve(languageCode)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.quizExplanationLabel.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    question.explanation.resolve(languageCode),
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
