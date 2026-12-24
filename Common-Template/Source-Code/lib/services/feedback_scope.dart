import 'package:material_ui/material_ui.dart';

import 'feedback_service.dart';

/// Exposes the [FeedbackService] to the widget tree.
class FeedbackScope extends InheritedNotifier<FeedbackService> {
  const FeedbackScope({
    super.key,
    required FeedbackService service,
    required super.child,
  }) : super(notifier: service);

  static FeedbackService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<FeedbackScope>();
    assert(scope != null, 'No FeedbackScope found in the widget tree.');
    return scope!.notifier!;
  }

  static FeedbackService? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FeedbackScope>()?.notifier;
}
