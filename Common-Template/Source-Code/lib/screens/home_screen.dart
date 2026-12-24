import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../widgets/brand_mark.dart';
import '../widgets/language_menu_button.dart';
import 'account_tab.dart';
import 'learn_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    const accountIndex = 3;
    final strings = AppStrings.of(context);
    final sections = [
      _Section(
        icon: Icons.home_rounded,
        title: strings.homeTitle,
        message: strings.homeMessage,
      ),
      _Section(
        icon: Icons.menu_book_rounded,
        title: strings.learnTitle,
        message: strings.learnMessage,
      ),
      _Section(
        icon: Icons.balance_rounded,
        title: strings.licensesTitle,
        message: strings.licensesMessage,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const BrandLockup(markSize: 32),
        actions: const [LanguageMenuButton()],
      ),
      body: _index == accountIndex
          ? const AccountTab()
          : _index == 1
              ? const LearnTab()
              : _SectionPlaceholder(section: sections[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: strings.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book_rounded),
            label: strings.navLearn,
          ),
          NavigationDestination(
            icon: const Icon(Icons.balance_outlined),
            selectedIcon: const Icon(Icons.balance_rounded),
            label: strings.navLicenses,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: strings.navAccount,
          ),
        ],
      ),
    );
  }
}

class _SectionPlaceholder extends StatelessWidget {
  const _SectionPlaceholder({required this.section});

  final _Section section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(section.icon, size: 56, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              section.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              section.message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section {
  const _Section({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;
}
