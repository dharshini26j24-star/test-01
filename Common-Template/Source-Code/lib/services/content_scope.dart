import 'package:material_ui/material_ui.dart';

import 'content_service.dart';

/// Exposes the [ContentService] and rebuilds dependents when lessons, quizzes
/// or questions are changed from the admin panel.
class ContentScope extends InheritedNotifier<ContentService> {
  const ContentScope({
    super.key,
    required ContentService service,
    required super.child,
  }) : super(notifier: service);

  static ContentService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ContentScope>();
    assert(scope != null, 'No ContentScope found in the widget tree.');
    return scope!.notifier!;
  }

  static ContentService? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ContentScope>()?.notifier;
}
