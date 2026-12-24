import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../widgets/brand_mark.dart';
import '../widgets/language_menu_button.dart';
import 'account_tab.dart';
import 'dashboard_tab.dart';
import 'learn_tab.dart';
import 'learning_assistant_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  void _openLearn() {
    setState(() => _index = 1);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const BrandLockup(markSize: 32),
        actions: [
          IconButton(
            tooltip: strings.assistantTitle,
            icon: const Icon(Icons.auto_awesome_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const LearningAssistantScreen(),
              ),
            ),
          ),
          IconButton(
            tooltip: strings.searchTooltip,
            icon: const Icon(Icons.search_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
            ),
          ),
          const LanguageMenuButton(),
        ],
      ),
      body: switch (_index) {
        0 => DashboardTab(onOpenLearn: _openLearn),
        1 => const LearnTab(),
        2 => _SectionPlaceholder(
          icon: Icons.balance_rounded,
          title: strings.licensesTitle,
          message: strings.licensesMessage,
        ),
        _ => const AccountTab(),
      },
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
  const _SectionPlaceholder({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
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
