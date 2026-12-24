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
