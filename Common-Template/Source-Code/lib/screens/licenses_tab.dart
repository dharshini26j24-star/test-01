import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import 'copyright_basics_screen.dart';
import 'creative_commons_screen.dart';
import 'glossary_screen.dart';
import 'public_domain_guide_screen.dart';
import 'tasl_guide_screen.dart';

/// Hub for everything about licences. Every card opens a fully offline guide.
class LicensesTab extends StatelessWidget {
  const LicensesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final entries = <_Entry>[
      _Entry(
        Icons.public_rounded,
        strings.ccGuideTitle,
        strings.ccGuideSubtitle,
        (_) => const CreativeCommonsGuideScreen(),
      ),
      _Entry(
        Icons.lock_open_rounded,
        strings.pdGuideTitle,
        strings.pdGuideSubtitle,
        (_) => const PublicDomainGuideScreen(),
      ),
      _Entry(
        Icons.assignment_ind_rounded,
        strings.taslGuideTitle,
        strings.taslGuideSubtitle,
        (_) => const TaslGuideScreen(),
      ),
      _Entry(
        Icons.auto_stories_rounded,
        strings.copyrightBasicsGuideTitle,
        strings.copyrightBasicsGuideSubtitle,
        (_) => const CopyrightBasicsScreen(),
      ),
      _Entry(
        Icons.library_books_rounded,
        strings.glossaryBannerTitle,
        strings.glossaryBannerSubtitle,
        (_) => const GlossaryScreen(),
      ),
    ];
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  strings.licensesTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  strings.licensesMessage,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                for (final e in entries)
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: Icon(e.icon, color: theme.colorScheme.primary),
                      title: Text(
                        e.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(e.subtitle),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(
                        context,
                      ).push(MaterialPageRoute<void>(builder: e.builder)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Entry {
  const _Entry(this.icon, this.title, this.subtitle, this.builder);
  final IconData icon;
  final String title;
  final String subtitle;
  final WidgetBuilder builder;
}
