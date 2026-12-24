import 'package:material_ui/material_ui.dart';

import 'locale_controller.dart';

/// Exposes the [LocaleController] and notifies dependents on language change.
class LocaleScope extends InheritedNotifier<LocaleController> {
  const LocaleScope({
    super.key,
    required LocaleController controller,
    required super.child,
  }) : super(notifier: controller);

  static LocaleController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LocaleScope>();
    assert(scope != null, 'No LocaleScope found in the widget tree.');
    return scope!.notifier!;
  }
}
