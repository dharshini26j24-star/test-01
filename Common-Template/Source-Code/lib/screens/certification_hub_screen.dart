import 'package:material_ui/material_ui.dart';

import '../data/certification_content.dart';
import '../l10n/app_strings.dart';
import '../models/certification.dart';
import '../services/assessment_scope.dart';
import '../theme/app_theme.dart';
import 'certificate_screen.dart';
import 'certificate_verification_screen.dart';
import 'certification_assessment_screen.dart';

/// Shows the three certification assessments and their unlock status.
class CertificationHubScreen extends StatelessWidget {
  const CertificationHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final assessment = AssessmentScope.of(context);
    final total = kCertificationAssessments.length;
    final earned = assessment.certifiedCount;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          strings.certHubTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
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
                            AppTheme.amber.withValues(alpha: 0.2),
                            theme.colorScheme.surfaceContainerLow,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: AppTheme.amber.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.workspace_premium_rounded,
                              color: AppTheme.amber,
                              size: 30,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            strings.certHubHeadline,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.18,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            strings.certHubIntro,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            strings.certEarnedCount(earned, total),
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: total == 0 ? 0 : earned / total,
                              minHeight: 8,
                              color: AppTheme.amber,
                              backgroundColor: AppTheme.amber.withValues(
                                alpha: 0.18,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        const CertificateVerificationScreen(),
                                  ),
                                ),
                                icon: const Icon(Icons.fact_check_outlined),
                                label: Text(strings.certVerifyOpen),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    for (final track in kCertificationAssessments)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _CertificationCard(
                          assessment: track,
                          bestAttempt: assessment.certificationFor(track.level),
                          certificate: assessment.certificateFor(track.level),
                          unlocked: assessment.isCertificationUnlocked(
                            track.level,
                          ),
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

class _CertificationCard extends StatelessWidget {
  const _CertificationCard({
    required this.assessment,
    required this.bestAttempt,
    required this.certificate,
    required this.unlocked,
  });

  final CertificationAssessment assessment;
  final CertificationAttempt? bestAttempt;
  final CompletionCertificate? certificate;
  final bool unlocked;

  Color get _accent {
    switch (assessment.level) {
      case CertificationLevel.beginner:
        return AppTheme.teal;
      case CertificationLevel.intermediate:
        return AppTheme.indigo;
      case CertificationLevel.finalCertification:
        return AppTheme.amber;
    }
  }

  IconData get _icon {
    switch (assessment.level) {
      case CertificationLevel.beginner:
        return Icons.school_rounded;
      case CertificationLevel.intermediate:
        return Icons.auto_stories_rounded;
      case CertificationLevel.finalCertification:
        return Icons.workspace_premium_rounded;
    }
  }

  String _levelName(AppStrings strings) {
    final languageCode = strings.locale.languageCode;
    switch (assessment.level) {
      case CertificationLevel.beginner:
        return strings.levelBeginner;
      case CertificationLevel.intermediate:
        return strings.levelIntermediate;
      case CertificationLevel.finalCertification:
        return languageCode == 'ta'
            ? 'இறுதிச் சான்றிதழ்'
            : 'Final certification';
    }
  }

  void _open(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CertificationAssessmentScreen(assessment: assessment),
      ),
    );
  }

  void _openCertificate(BuildContext context) {
    final certificate = this.certificate;
    if (certificate == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CertificateScreen(certificate: certificate),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final certified = bestAttempt?.passed ?? false;
    final certificate = this.certificate;
    final accent = _accent;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(_icon, color: accent, size: 26),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        assessment.title.resolve(languageCode),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        assessment.tagline.resolve(languageCode),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _StatusChip(
                        certified: certified,
                        unlocked: unlocked,
                        accent: accent,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              assessment.description.resolve(languageCode),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _MetaPill(
                  icon: Icons.format_list_bulleted_rounded,
                  label: strings.certQuestionCount(assessment.total),
                  color: accent,
                ),
                _MetaPill(
                  icon: Icons.flag_outlined,
                  label: strings.certPassMark(
                    assessment.passScore,
                    assessment.total,
                  ),
                  color: accent,
                ),
              ],
            ),
            if (bestAttempt != null) ...[
              const SizedBox(height: 10),
              Text(
                strings.certBestScore(bestAttempt!.score, bestAttempt!.total),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            if (certificate != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.amber.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppTheme.amber.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      size: 17,
                      color: AppTheme.amber,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        strings.certVerificationCode(
                          certificate.verificationCode,
                        ),
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            if (unlocked)
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  if (certificate != null)
                    FilledButton.icon(
                      onPressed: () => _openCertificate(context),
                      icon: const Icon(Icons.workspace_premium_rounded),
                      label: Text(strings.certViewCertificate),
                    ),
                  if (certificate != null)
                    OutlinedButton.icon(
                      onPressed: () => _open(context),
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(strings.certRetakeButton),
                    )
                  else
                    FilledButton.icon(
                      onPressed: () => _open(context),
                      icon: Icon(
                        bestAttempt == null
                            ? Icons.play_arrow_rounded
                            : Icons.refresh_rounded,
                      ),
                      label: Text(
                        bestAttempt == null
                            ? strings.certStartButton
                            : strings.certRetakeButton,
                      ),
                    ),
                ],
              )
            else ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        strings.certUnlockHint(_levelName(strings)),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.lock_rounded),
                  label: Text(strings.certLocked),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.certified,
    required this.unlocked,
    required this.accent,
  });

  final bool certified;
  final bool unlocked;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final color = certified
        ? AppTheme.teal
        : unlocked
        ? accent
        : theme.colorScheme.onSurfaceVariant;
    final icon = certified
        ? Icons.verified_rounded
        : unlocked
        ? Icons.play_circle_outline_rounded
        : Icons.lock_rounded;
    final label = certified
        ? strings.certCertified
        : unlocked
        ? strings.certAvailable
        : strings.certLocked;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
