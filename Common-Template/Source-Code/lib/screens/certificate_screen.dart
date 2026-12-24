import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/certification_content.dart';
import '../l10n/app_strings.dart';
import '../models/certification.dart';
import '../services/assessment_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';

const Color _paper = Color(0xFFFFFDF7);
const Color _ink = Color(0xFF1F2933);
const Color _mutedInk = Color(0xFF5B6570);
const Color _navy = Color(0xFF0F3D3E);
const Color _gold = Color(0xFFC7A250);
const Color _goldInk = Color(0xFF8A6518);

Color _levelAccent(CertificationLevel level) {
  switch (level) {
    case CertificationLevel.beginner:
      return AppTheme.teal;
    case CertificationLevel.intermediate:
      return AppTheme.indigo;
    case CertificationLevel.finalCertification:
      return _goldInk;
  }
}

/// Displays a printable-looking completion certificate with its unique
/// verification code, and lets the learner personalise the printed name.
class CertificateScreen extends StatefulWidget {
  const CertificateScreen({super.key, required this.certificate});

  final CompletionCertificate certificate;

  @override
  State<CertificateScreen> createState() => _CertificateScreenState();
}

class _CertificateScreenState extends State<CertificateScreen> {
  late CompletionCertificate _certificate = widget.certificate;

  Future<void> _copyCode() async {
    final strings = AppStrings.of(context);
    await Clipboard.setData(ClipboardData(text: _certificate.verificationCode));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(strings.certCodeCopied)));
  }

  Future<void> _editName() async {
    final strings = AppStrings.of(context);
    final service = AssessmentScope.of(context);
    final newName = await showDialog<String>(
      context: context,
      builder: (_) =>
          _EditCertificateNameDialog(initialName: _certificate.holderName),
    );
    if (newName == null || !mounted) return;

    final updated = await service.updateCertificateHolderName(
      _certificate.level,
      newName,
    );
    if (updated == null || !mounted) return;
    setState(() => _certificate = updated);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(strings.certNameUpdated)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          strings.certDocumentTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CertificateDocument(certificate: _certificate),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: _copyCode,
                        icon: const Icon(Icons.copy_rounded),
                        label: Text(strings.certCopyCode),
                      ),
                      OutlinedButton.icon(
                        onPressed: _editName,
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(strings.certEditName),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    strings.certVerificationHint,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.4,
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
}

class _EditCertificateNameDialog extends StatefulWidget {
  const _EditCertificateNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditCertificateNameDialog> createState() =>
      _EditCertificateNameDialogState();
}

class _EditCertificateNameDialogState
    extends State<_EditCertificateNameDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return AlertDialog(
      title: Text(strings.certEditName),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          maxLength: 60,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: strings.certNameLabel,
            prefixIcon: const Icon(Icons.badge_outlined),
          ),
          validator: (value) => (value == null || value.trim().isEmpty)
              ? strings.certNameRequired
              : null,
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.certCancel),
        ),
        FilledButton(onPressed: _save, child: Text(strings.certNameSave)),
      ],
    );
  }
}

class _CertificateDocument extends StatelessWidget {
  const _CertificateDocument({required this.certificate});

  final CompletionCertificate certificate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final assessment = certificationAssessmentFor(certificate.level);
    final accent = _levelAccent(certificate.level);
    final percent = (certificate.ratio * 100).round();

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 540;
        final horizontal = compact ? 18.0 : 44.0;
        final vertical = compact ? 24.0 : 40.0;

        return Container(
          decoration: BoxDecoration(
            color: _paper,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 26,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              border: Border.all(color: _gold, width: 1.6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: horizontal,
                vertical: vertical,
              ),
              decoration: BoxDecoration(
                border: Border.all(color: _navy.withValues(alpha: 0.22)),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_paper, Color(0xFFF8F3E6)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    children: [
                      const BrandMark(size: 46),
                      const SizedBox(height: 10),
                      Text(
                        'LICENSIA',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: _navy,
                          fontWeight: FontWeight.w900,
                          letterSpacing: compact ? 3 : 5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        strings.certKicker,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: _goldInk,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Expanded(child: Divider(color: _gold, height: 1)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Icon(
                          Icons.diamond_rounded,
                          color: _gold,
                          size: compact ? 14 : 16,
                        ),
                      ),
                      const Expanded(child: Divider(color: _gold, height: 1)),
                    ],
                  ),
                  SizedBox(height: compact ? 18 : 28),
                  Text(
                    strings.certDocumentTitle,
                    textAlign: TextAlign.center,
                    style:
                        (compact
                                ? theme.textTheme.headlineSmall
                                : theme.textTheme.headlineMedium)
                            ?.copyWith(
                              color: _navy,
                              fontWeight: FontWeight.w900,
                              letterSpacing: compact ? 0.8 : 1.6,
                              height: 1.2,
                            ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    strings.certPresentedTo,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: _mutedInk,
                      fontStyle: FontStyle.italic,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 620),
                      padding: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: _gold.withValues(alpha: 0.75),
                          ),
                        ),
                      ),
                      child: Text(
                        certificate.holderName,
                        textAlign: TextAlign.center,
                        style:
                            (compact
                                    ? theme.textTheme.headlineSmall
                                    : theme.textTheme.headlineMedium)
                                ?.copyWith(
                                  color: _ink,
                                  fontWeight: FontWeight.w800,
                                  height: 1.2,
                                ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    strings.certHasCompleted,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: _mutedInk,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: Text(
                      assessment.title.resolve(languageCode),
                      textAlign: TextAlign.center,
                      style:
                          (compact
                                  ? theme.textTheme.titleLarge
                                  : theme.textTheme.headlineSmall)
                              ?.copyWith(
                                color: accent,
                                fontWeight: FontWeight.w900,
                                height: 1.25,
                              ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        strings.certScoreSummary(
                          certificate.score,
                          certificate.total,
                          percent,
                        ),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: _ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: compact ? 24 : 34),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: compact ? 16 : 28,
                    runSpacing: 20,
                    children: [
                      _CertificateMetaBlock(
                        label: strings.certIssuedOn,
                        value: strings.certDate(certificate.issuedAt),
                        width: compact ? 142 : 180,
                      ),
                      _CertificateSeal(label: strings.certOfficialSeal),
                      _CertificateSignatureBlock(
                        name: strings.certSignatory,
                        caption: strings.certAuthorizedSignature,
                        width: compact ? 142 : 180,
                      ),
                    ],
                  ),
                  SizedBox(height: compact ? 22 : 30),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: _navy.withValues(alpha: 0.045),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _gold.withValues(alpha: 0.55)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          strings.certVerificationCodeLabel.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: _goldInk,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          certificate.verificationCode,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: _navy,
                            fontWeight: FontWeight.w900,
                            letterSpacing: compact ? 0.6 : 1.4,
                            fontFamily: 'monospace',
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          strings.certVerificationHint,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: _mutedInk,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    strings.disclaimer,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: _mutedInk,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CertificateMetaBlock extends StatelessWidget {
  const _CertificateMetaBlock({
    required this.label,
    required this.value,
    required this.width,
  });

  final String label;
  final String value;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: _goldInk,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 5),
          Container(width: 112, height: 1, color: _gold.withValues(alpha: 0.7)),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: _ink,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _CertificateSignatureBlock extends StatelessWidget {
  const _CertificateSignatureBlock({
    required this.name,
    required this.caption,
    required this.width,
  });

  final String name;
  final String caption;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            name,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: _ink,
              fontWeight: FontWeight.w700,
              fontStyle: FontStyle.italic,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 5),
          Container(width: 112, height: 1, color: _gold.withValues(alpha: 0.7)),
          const SizedBox(height: 6),
          Text(
            caption.toUpperCase(),
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: _goldInk,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }
}

class _CertificateSeal extends StatelessWidget {
  const _CertificateSeal({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 150,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76,
            height: 76,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _gold, width: 2),
              color: _paper,
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_navy, Color(0xFF1C6B69)],
                ),
                border: Border.all(
                  color: _gold.withValues(alpha: 0.7),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.workspace_premium_rounded,
                color: _gold,
                size: 36,
              ),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            label.toUpperCase(),
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: _navy,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}
