import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/assessment.dart';
import '../services/assessment_scope.dart';
import '../services/progress_scope.dart';
import '../widgets/language_menu_button.dart';

class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  final Map<String, int> _selected = {};
  int _index = 0;
  bool _submitting = false;

  AssessmentQuestion get _question => kAssessmentQuestions[_index];

  bool get _isLast => _index == kAssessmentQuestions.length - 1;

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
    final navigator = Navigator.of(context);
    final assessment = AssessmentScope.of(context);
    final progress = ProgressScope.of(context);
    await assessment.submit(Map<String, int>.from(_selected));
    await progress.recordActivity();
    if (!mounted) return;
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final total = kAssessmentQuestions.length;
    final selected = _currentSelection;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.assessmentTitle),
        actions: const [LanguageMenuButton()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    strings.questionOf(_index + 1, total),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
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
                    strings.assessmentQuestion(_question.id),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 20),
                  for (var i = 0; i < 4; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    _OptionCard(
                      letter: String.fromCharCode(65 + i),
                      text: strings.assessmentOption(_question.id, i),
                      selected: selected == i,
                      onTap: () => _select(i),
                    ),
                  ],
                  const SizedBox(height: 24),
                  if (_index > 0)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _submitting ? null : _back,
                            icon: const Icon(Icons.arrow_back_rounded),
                            label: Text(strings.previousQuestion),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: selected == null || _submitting
                                ? null
                                : _next,
                            icon: _buildTrailingIcon(_isLast, _submitting),
                            label: Text(
                              _isLast
                                  ? strings.seeResults
                                  : strings.nextQuestion,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed:
                            selected == null || _submitting ? null : _next,
                        icon: _buildTrailingIcon(_isLast, _submitting),
                        label: Text(
                          _isLast ? strings.seeResults : strings.nextQuestion,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTrailingIcon(bool isLast, bool submitting) {
    if (submitting) {
      return const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    return Icon(isLast ? Icons.check_rounded : Icons.arrow_forward_rounded);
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
  final VoidCallback onTap;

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
                    color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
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
