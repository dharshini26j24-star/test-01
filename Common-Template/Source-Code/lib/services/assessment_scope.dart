import 'package:material_ui/material_ui.dart';

import 'assessment_service.dart';

/// Exposes the [AssessmentService] and rebuilds dependents on new results.
class AssessmentScope extends InheritedNotifier<AssessmentService> {
  const AssessmentScope({
    super.key,
    required AssessmentService service,
    required super.child,
  }) : super(notifier: service);

  static AssessmentService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AssessmentScope>();
    assert(scope != null, 'No AssessmentScope found in the widget tree.');
    return scope!.notifier!;
  }
}
