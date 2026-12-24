import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../services/auth_scope.dart';
import '../services/locale_scope.dart';
import '../widgets/language_menu_button.dart';
import 'admin_panel_screen.dart';
import 'auth_screen.dart';
import 'change_password_screen.dart';
import 'feedback_screen.dart';
import 'library_screen.dart';

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final auth = AuthScope.of(context);
    final locale = LocaleScope.of(context);

    if (!auth.isLoggedIn) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.lock_person_rounded,
                    size: 44,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  strings.accountTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  strings.accountSignedOutMessage,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const AuthScreen()),
                  ),
                  icon: const Icon(Icons.login_rounded),
                  label: Text(strings.signInOrCreate),
                ),
                const SizedBox(height: 16),
                Card(
                  color: scheme.surfaceContainerLow,
                  child: ListTile(
                    leading: const Icon(Icons.language_rounded),
                    title: Text(strings.language),
                    subtitle: Text(locale.languageLabel),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => showLanguagePicker(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final email = auth.currentEmail!;
    final initial = email.isNotEmpty ? email[0].toUpperCase() : '?';

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: scheme.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: scheme.primary,
                          foregroundColor: scheme.onPrimary,
                          child: Text(
                            initial,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: scheme.onPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                email,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                auth.isAdmin
                                    ? '${strings.signedInOnDevice} · ${strings.adminRoleAdmin}'
                                    : strings.signedInOnDevice,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  color: scheme.surfaceContainerLow,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.password_rounded),
                        title: Text(strings.changePassword),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ChangePasswordScreen(),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        key: const ValueKey('account-library-tile'),
                        leading: const Icon(Icons.collections_bookmark_rounded),
                        title: Text(strings.libraryTitle),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const LibraryScreen(),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        key: const ValueKey('account-feedback-tile'),
                        leading: const Icon(Icons.feedback_outlined),
                        title: Text(strings.feedbackTileTitle),
                        subtitle: Text(strings.feedbackTileSubtitle),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const FeedbackScreen(),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.language_rounded),
                        title: Text(strings.language),
                        subtitle: Text(locale.languageLabel),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => showLanguagePicker(context),
                      ),
                      if (auth.isAdmin) ...[
                        const Divider(height: 1),
                        ListTile(
                          key: const ValueKey('account-admin-tile'),
                          leading: Icon(
                            Icons.admin_panel_settings_rounded,
                            color: scheme.primary,
                          ),
                          title: Text(
                            strings.adminTitle,
                            style: TextStyle(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(strings.adminEntrySubtitle),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const AdminPanelScreen(),
                            ),
                          ),
                        ),
                      ],
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.logout_rounded,
                          color: scheme.error,
                        ),
                        title: Text(
                          strings.logout,
                          style: TextStyle(
                            color: scheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onTap: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          await auth.logout();
                          messenger.showSnackBar(
                            SnackBar(content: Text(strings.signedOut)),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        auth.api != null
                            ? strings.accountCloudSecurityNote
                            : strings.accountSecurityNote,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
