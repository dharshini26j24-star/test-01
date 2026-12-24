import 'package:material_ui/material_ui.dart';

import 'library_service.dart';

/// Exposes the [LibraryService] and rebuilds dependents when bookmarks,
/// offline copies or reading positions change.
class LibraryScope extends InheritedNotifier<LibraryService> {
  const LibraryScope({
    super.key,
    required LibraryService service,
    required super.child,
  }) : super(notifier: service);

  static LibraryService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LibraryScope>();
    assert(scope != null, 'No LibraryScope found in the widget tree.');
    return scope!.notifier!;
  }

  static LibraryService? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LibraryScope>()?.notifier;
}
