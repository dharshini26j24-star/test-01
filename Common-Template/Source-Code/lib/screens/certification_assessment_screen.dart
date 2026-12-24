import 'package:material_ui/material_ui.dart';

import '../data/certification_content.dart';
import '../l10n/app_strings.dart';
import '../models/certification.dart';
import '../services/assessment_scope.dart';
import '../services/auth_scope.dart';
import '../services/progress_scope.dart';
import '../theme/app_theme.dart';
import 'certificate_screen.dart';

/// Runs one certification assessment, then shows the result and review.
class CertificationAssessmentScreen extends StatefulWidget {
  const CertificationAssessmentScreen({super.key, required this.assessment});

  final CertificationAssessment assessment;

  @override
  State<CertificationAssessmentScreen> createState() =>
      _CertificationAssessmentScreenState();
}

class _CertificationAssessmentScreenState
    extends State<CertificationAssessmentScreen> {
  final Map<String, int> _selected = {};
  int _index = 0;
  bool _submitting = false;
  CertificationAttempt? _attempt;

  CertificationQuestion get _question => widget.assessment.questions[_index];

  bool get _isLast => _index == widget.assessment.questions.length - 1;

  int? get _currentSelection => _selected[_question.id];

  void _select(int option) {
    setState(() => _selected[_question.id] = option);
  }

  void _back() {
    if (_index > 0) setState(() => _index--);
  }

  Future<void> _next() async {
    if (_currentSelection == null) return;
    if (!_isLast) {
      setState(() => _index++);
      return;
    }

    setState(() => _submitting = true);
    final assessment = AssessmentScope.of(context);
    final progress = ProgressScope.of(context);
    final strings = AppStrings.of(context);
    final holderName = certificateHolderName(
      AuthScope.of(context).currentEmail,
      strings.certDefaultHolder,
    );
    final attempt = await assessment.submitCertification(
      widget.assessment.level,
      Map<String, int>.from(_selected),
      holderName: holderName,
    );
    await progress.recordActivity();
    if (!mounted) return;
    setState(() {
      _attempt = attempt;
      _submitting = false;
    });
  }

  void _restart() {
    setState(() {
      _selected.clear();
      _index = 0;
      _attempt = null;
      _submitting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final attempt = _attempt;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.assessment.title.resolve(languageCode),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: attempt != null
            ? _CertificationResult(
                assessment: widget.assessment,
                attempt: attempt,
                selected: Map<String, int>.from(_selected),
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
    final scheme = theme.colorScheme;
    final total = widget.assessment.questions.length;
    final selected = _currentSelection;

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
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                strings.certPassMark(
                  widget.assessment.passScore,
                  widget.assessment.total,
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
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
                  child: _OptionCard(
                    letter: String.fromCharCode(65 + i),
                    text: _question.options[i].resolve(languageCode),
                    selected: selected == i,
                    onTap: _submitting ? null : () => _select(i),
                  ),
                ),
              const SizedBox(height: 16),
              if (_index > 0)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _submitting ? null : _back,
                        icon: const Icon(Icons.arrow_back_rounded),
                        label: Text(
                          strings.previousQuestion,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: selected == null || _submitting
                            ? null
                            : _next,
                        icon: _trailingIcon(),
                        label: Text(
                          _isLast
                              ? strings.certSubmitButton
                              : strings.nextQuestion,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                )
              else
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: selected == null || _submitting ? null : _next,
                    icon: _trailingIcon(),
                    label: Text(
                      _isLast ? strings.certSubmitButton : strings.nextQuestion,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _trailingIcon() {
    if (_submitting) {
      return const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    return Icon(_isLast ? Icons.check_rounded : Icons.arrow_forward_rounded);
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.letter,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String letter;
  final String text;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: selected
          ? scheme.primaryContainer.withValues(alpha: 0.5)
          : scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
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
                  color: selected ? scheme.primary : scheme.surface,
                  border: Border.all(
                    color: selected ? scheme.primary : scheme.outline,
                  ),
                ),
                child: Text(
                  letter,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selected
                        ? scheme.onPrimary
                        : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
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
                      height: 1.35,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CertificationResult extends StatelessWidget {
  const _CertificationResult({
    required this.assessment,
    required this.attempt,
    required this.selected,
    required this.onRestart,
  });

  final CertificationAssessment assessment;
  final CertificationAttempt attempt;
  final Map<String, int> selected;
  final VoidCallback onRestart;

  CertificationAssessment? get _nextAssessment {
    if (!attempt.passed) return null;
    switch (assessment.level) {
      case CertificationLevel.beginner:
        return certificationAssessmentFor(CertificationLevel.intermediate);
      case CertificationLevel.intermediate:
        return certificationAssessmentFor(
          CertificationLevel.finalCertification,
        );
      case CertificationLevel.finalCertification:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final passed = attempt.passed;
    final percent = attempt.total == 0
        ? 0
        : ((attempt.score / attempt.total) * 100).round();
    final isFinal = assessment.level == CertificationLevel.finalCertification;
    final next = _nextAssessment;
    final assessmentService = AssessmentScope.of(context);
    final certificate = assessmentService.certificateFor(assessment.level);
    final canContinue =
        next != null && assessmentService.isCertificationUnlocked(next.level);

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
                      (passed
                              ? (isFinal ? AppTheme.amber : scheme.primary)
                              : scheme.error)
                          .withValues(alpha: 0.32),
                      scheme.surfaceContainerLow,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        color: scheme.surface.withValues(alpha: 0.75),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        passed
                            ? (isFinal
                                  ? Icons.workspace_premium_rounded
                                  : Icons.verified_rounded)
                            : Icons.school_rounded,
                        color: passed
                            ? (isFinal ? AppTheme.amber : scheme.primary)
                            : scheme.error,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      passed
                          ? strings.certPassedTitle
                          : strings.certFailedTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      strings.quizScorePercent(percent),
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      strings.quizScoreLabel(attempt.score, attempt.total),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      passed
                          ? strings.certPassedMessage(
                              assessment.title.resolve(languageCode),
                            )
                          : strings.certFailedMessage(
                              assessment.passScore,
                              assessment.total,
                            ),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    if (passed && isFinal) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.amber.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          strings.certFinalEarned,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (passed) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppTheme.amber.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppTheme.amber.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.military_tech_rounded,
                          color: AppTheme.amber,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.certCertificateTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              strings.certCertificateBody(
                                assessment.title.resolve(languageCode),
                                attempt.score,
                                attempt.total,
                              ),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.45,
                              ),
                            ),
                            if (certificate != null) ...[
                              const SizedBox(height: 10),
                              Text(
                                strings.certVerificationCode(
                                  certificate.verificationCode,
                                ),
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              const SizedBox(height: 12),
                              FilledButton.tonalIcon(
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => CertificateScreen(
                                      certificate: certificate,
                                    ),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.workspace_premium_rounded,
                                ),
                                label: Text(strings.certViewCertificate),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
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
              for (var i = 0; i < assessment.questions.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ReviewCard(
                    index: i,
                    question: assessment.questions[i],
                    selected: selected[assessment.questions[i].id],
                    strings: strings,
                    languageCode: languageCode,
                  ),
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  if (passed && canContinue)
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              CertificationAssessmentScreen(assessment: next),
                        ),
                      ),
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(
                        strings.certContinueWith(
                          next.title.resolve(languageCode),
                        ),
                      ),
                    )
                  else if (!passed)
                    FilledButton.icon(
                      onPressed: onRestart,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(strings.quizTryAgain),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: Text(strings.certBackToPath),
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

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.index,
    required this.question,
    required this.selected,
    required this.strings,
    required this.languageCode,
  });

  final int index;
  final CertificationQuestion question;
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
