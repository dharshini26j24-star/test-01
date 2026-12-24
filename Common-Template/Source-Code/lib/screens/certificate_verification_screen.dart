import 'package:material_ui/material_ui.dart';

import '../data/certification_content.dart';
import '../l10n/app_strings.dart';
import '../models/certification.dart';
import '../services/assessment_scope.dart';
import '../theme/app_theme.dart';
import 'certificate_screen.dart';

/// Verifies a certificate verification code against certificates saved on this
/// device, then shows the matching certificate details.
class CertificateVerificationScreen extends StatefulWidget {
  const CertificateVerificationScreen({super.key});

  @override
  State<CertificateVerificationScreen> createState() =>
      _CertificateVerificationScreenState();
}

class _CertificateVerificationScreenState
    extends State<CertificateVerificationScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _searched = false;
  CompletionCertificate? _result;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onQueryChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onQueryChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged() {
    if (!mounted) return;
    setState(() {
      if (_searched) {
        _searched = false;
        _result = null;
      }
    });
  }

  void _verify() {
    final query = _controller.text.trim();
    if (query.isEmpty) return;
    FocusScope.of(context).unfocus();
    final certificate = AssessmentScope.of(context).certificateForCode(query);
    setState(() {
      _searched = true;
      _result = certificate;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final result = _result;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          strings.certVerifyTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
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
                              Icons.verified_user_rounded,
                              color: AppTheme.teal,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            strings.certVerifyTitle,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            strings.certVerifyIntro,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Card(
                      color: scheme.surfaceContainerLow,
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextField(
                              controller: _controller,
                              textCapitalization: TextCapitalization.characters,
                              textInputAction: TextInputAction.search,
                              autocorrect: false,
                              decoration: InputDecoration(
                                labelText: strings.certVerifyInputLabel,
                                hintText: strings.certVerifyHint,
                                prefixIcon: const Icon(Icons.pin_outlined),
                              ),
                              onSubmitted: (_) => _verify(),
                            ),
                            const SizedBox(height: 14),
                            FilledButton.icon(
                              onPressed: _controller.text.trim().isEmpty
                                  ? null
                                  : _verify,
                              icon: const Icon(Icons.fact_check_rounded),
                              label: Text(strings.certVerifyAction),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.offline_pin_rounded,
                          size: 18,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            strings.certVerifyLocalNote,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_searched && result == null) ...[
                      const SizedBox(height: 18),
                      _InvalidCertificateCard(
                        title: strings.certVerifyInvalidTitle,
                        body: strings.certVerifyInvalidBody,
                      ),
                    ],
                    if (result != null) ...[
                      const SizedBox(height: 18),
                      _VerifiedCertificateCard(
                        certificate: result,
                        onView: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                CertificateScreen(certificate: result),
                          ),
                        ),
                      ),
                    ],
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

class _InvalidCertificateCard extends StatelessWidget {
  const _InvalidCertificateCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.errorContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.error.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline_rounded, color: scheme.error, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onErrorContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onErrorContainer,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VerifiedCertificateCard extends StatelessWidget {
  const _VerifiedCertificateCard({
    required this.certificate,
    required this.onView,
  });

  final CompletionCertificate certificate;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final assessment = certificationAssessmentFor(certificate.level);
    final percent = (certificate.ratio * 100).round();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.teal.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.teal.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.teal.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.verified_rounded,
                  color: AppTheme.teal,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  strings.certVerifyValidTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _DetailRow(
            label: strings.certNameLabel,
            value: certificate.holderName,
          ),
          _DetailRow(
            label: strings.certLevelLabel,
            value: assessment.title.resolve(languageCode),
          ),
          _DetailRow(
            label: strings.certIssuedOn,
            value: strings.certDate(certificate.issuedAt),
          ),
          _DetailRow(
            label: strings.certScoreLabel,
            value: strings.certScoreSummary(
              certificate.score,
              certificate.total,
              percent,
            ),
          ),
          _DetailRow(
            label: strings.certVerificationCodeLabel,
            value: certificate.verificationCode,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: onView,
              icon: const Icon(Icons.workspace_premium_rounded),
              label: Text(strings.certViewCertificate),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
