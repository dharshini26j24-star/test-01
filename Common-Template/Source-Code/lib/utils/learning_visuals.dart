import 'package:material_ui/material_ui.dart';

import '../models/learning.dart';
import '../theme/app_theme.dart';

IconData moduleIcon(LearningModuleId id) {
  switch (id) {
    case LearningModuleId.copyrightBasics:
      return Icons.copyright_rounded;
    case LearningModuleId.fairUse:
      return Icons.balance_rounded;
    case LearningModuleId.creativeCommons:
      return Icons.public_rounded;
    case LearningModuleId.attribution:
      return Icons.assignment_ind_rounded;
    case LearningModuleId.publicDomain:
      return Icons.lock_open_rounded;
    case LearningModuleId.sharingYourWork:
      return Icons.share_rounded;
  }
}

Color moduleColor(LearningModuleId id) {
  switch (id) {
    case LearningModuleId.copyrightBasics:
    case LearningModuleId.attribution:
      return AppTheme.teal;
    case LearningModuleId.fairUse:
    case LearningModuleId.publicDomain:
      return AppTheme.indigo;
    case LearningModuleId.creativeCommons:
    case LearningModuleId.sharingYourWork:
      return AppTheme.amber;
  }
}

IconData copyrightTermIcon(String id) {
  switch (id) {
    case 'copyright':
      return Icons.copyright_rounded;
    case 'original-work':
      return Icons.draw_rounded;
    case 'fixation':
      return Icons.save_alt_rounded;
    case 'idea-expression':
      return Icons.lightbulb_outline_rounded;
    case 'exclusive-rights':
      return Icons.key_rounded;
    case 'copyright-owner':
      return Icons.person_outline_rounded;
    case 'infringement':
      return Icons.gavel_rounded;
    case 'fair-use':
      return Icons.balance_rounded;
    case 'public-domain':
      return Icons.lock_open_rounded;
    case 'creative-commons':
      return Icons.public_rounded;
    case 'attribution':
      return Icons.assignment_ind_rounded;
    case 'copyright-term':
      return Icons.hourglass_bottom_rounded;
    default:
      return Icons.info_outline_rounded;
  }
}

Color copyrightTermColor(int index) {
  const colors = [AppTheme.teal, AppTheme.indigo, AppTheme.amber];
  return colors[index % colors.length];
}

IconData ccConditionIcon(String code) {
  switch (code) {
    case 'BY':
      return Icons.assignment_ind_rounded;
    case 'NC':
      return Icons.storefront_outlined;
    case 'ND':
      return Icons.block_rounded;
    case 'SA':
      return Icons.sync_alt_rounded;
    default:
      return Icons.info_outline_rounded;
  }
}

Color ccLicenseColor(int index) {
  const colors = [AppTheme.teal, AppTheme.indigo, AppTheme.amber];
  return colors[index % colors.length];
}

IconData pdSectionIcon(String id) {
  switch (id) {
    case 'what-is-cc0':
      return Icons.public_off_rounded;
    case 'using-cc0-works':
      return Icons.download_done_rounded;
    case 'applying-cc0':
      return Icons.edit_note_rounded;
    case 'cc0-limits':
      return Icons.gpp_maybe_outlined;
    case 'public-domain-meaning':
      return Icons.lock_open_rounded;
    case 'entering-public-domain':
      return Icons.hourglass_bottom_rounded;
    case 'checking-public-domain':
      return Icons.fact_check_outlined;
    case 'using-public-domain':
      return Icons.volunteer_activism_rounded;
    default:
      return Icons.info_outline_rounded;
  }
}

Color pdSectionColor(int index) {
  const colors = [AppTheme.teal, AppTheme.amber, AppTheme.indigo];
  return colors[index % colors.length];
}

Color taslColor(int index) {
  const colors = [AppTheme.teal, AppTheme.indigo, AppTheme.amber];
  return colors[index % colors.length];
}
