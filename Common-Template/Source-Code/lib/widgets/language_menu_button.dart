import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../services/locale_scope.dart';

/// App-bar action that switches between English and Tamil.
class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = LocaleScope.of(context);
    final strings = AppStrings.of(context);

    return PopupMenuButton<String>(
      tooltip: strings.changeLanguage,
      icon: const Icon(Icons.language_rounded),
      initialValue: controller.locale.languageCode,
      onSelected: (code) => controller.setLocale(Locale(code)),
      itemBuilder: (context) => [
        _buildItem(context, 'en', 'English', controller.locale.languageCode),
        _buildItem(context, 'ta', 'தமிழ்', controller.locale.languageCode),
      ],
    );
  }

  PopupMenuItem<String> _buildItem(
    BuildContext context,
    String code,
    String label,
    String currentCode,
  ) {
    final selected = code == currentCode;
    return PopupMenuItem<String>(
      value: code,
      child: Row(
        children: [
          Icon(
            selected
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 18,
          ),
          const SizedBox(width: 10),
          Text(label),
        ],
      ),
    );
  }
}

/// Bottom sheet language picker used on the Account tab.
Future<void> showLanguagePicker(BuildContext context) {
  final controller = LocaleScope.of(context);

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final strings = AppStrings.of(sheetContext);
      final current = controller.locale.languageCode;

      Widget option(String code, String label) {
        final selected = code == current;
        return ListTile(
          leading: Icon(
            selected
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            color: selected ? Theme.of(sheetContext).colorScheme.primary : null,
          ),
          title: Text(label),
          onTap: () {
            controller.setLocale(Locale(code));
            Navigator.of(sheetContext).pop();
          },
        );
      }

      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                strings.language,
                style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            option('en', 'English'),
            option('ta', 'தமிழ்'),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}
