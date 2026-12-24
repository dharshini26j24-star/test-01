import 'package:material_ui/material_ui.dart';

import 'progress_service.dart';

/// Exposes the [ProgressService] and rebuilds dependents when progress changes.
class ProgressScope extends InheritedNotifier<ProgressService> {
  const ProgressScope({
    super.key,
    required ProgressService service,
    required super.child,
  }) : super(notifier: service);

  static ProgressService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ProgressScope>();
    assert(scope != null, 'No ProgressScope found in the widget tree.');
    return scope!.notifier!;
  }

  static ProgressService? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ProgressScope>()?.notifier;
}
