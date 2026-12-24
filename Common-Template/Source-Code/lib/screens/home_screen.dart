import 'package:material_ui/material_ui.dart';

import '../widgets/brand_mark.dart';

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
    _Section(
      icon: Icons.more_horiz_rounded,
      title: 'More',
      message: 'Quizzes, attribution tools and settings will live here.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final section = _sections[_index];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const BrandLockup(markSize: 32),
      ),
      body: Padding(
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
      ),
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
            icon: Icon(Icons.more_horiz_rounded),
            label: 'More',
          ),
        ],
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
