import 'package:material_ui/material_ui.dart';

import '../widgets/brand_mark.dart';
import 'account_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const List<_Section> _sections = [
    _Section(
      icon: Icons.home_rounded,
      title: 'Welcome to LICENSIA',
      message: 'Start by exploring copyright basics or choosing a license.',
    ),
    _Section(
      icon: Icons.menu_book_rounded,
      title: 'Learn',
      message: 'Plain-language lessons on copyright and Creative Commons.',
    ),
    _Section(
      icon: Icons.balance_rounded,
      title: 'Licenses',
      message: 'Compare licenses and find the right one for your work.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    const accountIndex = 3;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const BrandLockup(markSize: 32),
      ),
      body: _index == accountIndex
          ? const AccountTab()
          : _SectionPlaceholder(section: _sections[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Learn',
          ),
          NavigationDestination(
            icon: Icon(Icons.balance_outlined),
            selectedIcon: Icon(Icons.balance_rounded),
            label: 'Licenses',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Account',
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
