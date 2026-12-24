import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/feedback.dart';
import '../services/auth_scope.dart';
import '../services/auth_service.dart';
import '../services/content_scope.dart';
import '../services/feedback_scope.dart';
import 'admin_lessons_pane.dart';
import 'admin_quizzes_pane.dart';

/// Administrator console for users, lessons, quizzes and feedback.
///
/// In cloud mode it refreshes accounts, published content and feedback from
/// the REST API when opened and whenever the refresh action is pressed.
class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = AuthScope.of(context);
      if (auth.api == null || !auth.isAdmin) return;
      unawaited(_refresh(showResult: false));
    });
  }

  Future<void> _refresh({required bool showResult}) async {
    if (_refreshing) return;
    final auth = AuthScope.of(context);
    final content = ContentScope.of(context);
    final feedback = FeedbackScope.of(context);
    final strings = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _refreshing = true);
    var ok = true;
    try {
      final contentOk = await content.syncFromCloud();
      final feedbackOk = await feedback.syncFromCloud();
      final usersOk = await auth.refreshUsers();
      ok = contentOk && feedbackOk && usersOk;
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
    if (showResult && mounted) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            ok ? strings.adminRefreshDone : strings.adminRefreshFailed,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final auth = AuthScope.of(context);
    ContentScope.of(context);
    FeedbackScope.of(context);

    if (!auth.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: Text(strings.adminTitle)),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: scheme.errorContainer.withValues(alpha: 0.7),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.admin_panel_settings_outlined,
                      size: 42,
                      color: scheme.onErrorContainer,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    strings.adminAdminOnly,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    strings.adminAdminOnlyBody,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text(strings.adminTitle),
          actions: [
            if (auth.api != null)
              IconButton(
                key: const ValueKey('admin-refresh-button'),
                tooltip: strings.adminRefresh,
                onPressed: _refreshing
                    ? null
                    : () => _refresh(showResult: true),
                icon: _refreshing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync_rounded),
              ),
          ],
          bottom: _AdminTabBar(
            strings: strings,
            scrollable: MediaQuery.sizeOf(context).width >= 640,
          ),
        ),
        body: TabBarView(
          children: const [
            _AdminOverviewPane(),
            _AdminUsersPane(),
            AdminLessonsPane(),
            AdminQuizzesPane(),
            _AdminFeedbackPane(),
          ],
        ),
      ),
    );
  }
}

class _AdminTabBar extends StatelessWidget implements PreferredSizeWidget {
  const _AdminTabBar({required this.strings, required this.scrollable});

  final AppStrings strings;
  final bool scrollable;

  @override
  Size get preferredSize => const Size.fromHeight(72);

  Tab _tab({required Key key, required IconData icon, required String label}) {
    return Tab(
      key: key,
      icon: Icon(icon, size: 20),
      text: scrollable ? label : null,
      child: scrollable
          ? null
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, maxLines: 1, softWrap: false),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TabBar(
      isScrollable: scrollable,
      tabAlignment: scrollable ? TabAlignment.start : TabAlignment.fill,
      labelPadding: scrollable
          ? null
          : const EdgeInsets.symmetric(horizontal: 2),
      tabs: [
        _tab(
          key: const ValueKey('admin-tab-overview'),
          icon: Icons.dashboard_outlined,
          label: strings.adminTabOverview,
        ),
        _tab(
          key: const ValueKey('admin-tab-users'),
          icon: Icons.group_outlined,
          label: strings.adminTabUsers,
        ),
        _tab(
          key: const ValueKey('admin-tab-lessons'),
          icon: Icons.menu_book_outlined,
          label: strings.adminTabLessons,
        ),
        _tab(
          key: const ValueKey('admin-tab-quizzes'),
          icon: Icons.quiz_outlined,
          label: strings.adminTabQuizzes,
        ),
        _tab(
          key: const ValueKey('admin-tab-feedback'),
          icon: Icons.forum_outlined,
          label: strings.adminTabFeedback,
        ),
      ],
    );
  }
}

void _goToTab(BuildContext context, int index) {
  DefaultTabController.of(context).animateTo(index);
}

class _AdminOverviewPane extends StatelessWidget {
  const _AdminOverviewPane();

  Future<void> _resetContent(BuildContext context) async {
    final strings = AppStrings.of(context);
    final content = ContentScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.adminResetContentTitle),
        content: Text(strings.adminResetContentBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancelAction),
          ),
          FilledButton(
            key: const ValueKey('admin-reset-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.adminResetConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await content.resetToDefaults();
    if (!context.mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(strings.adminResetDone)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final auth = AuthScope.of(context);
    final content = ContentScope.of(context);
    final feedback = FeedbackScope.of(context);

    final cards = <_OverviewCardData>[
      _OverviewCardData(
        keyName: 'users',
        icon: Icons.group_rounded,
        label: strings.adminUsersLabel,
        value: '${auth.users.length}',
        color: scheme.primary,
        onTap: () => _goToTab(context, 1),
      ),
      _OverviewCardData(
        keyName: 'lessons',
        icon: Icons.menu_book_rounded,
        label: strings.adminLessonsLabel,
        value: '${content.lessonCount}',
        color: scheme.secondary,
        onTap: () => _goToTab(context, 2),
      ),
      _OverviewCardData(
        keyName: 'quizzes',
        icon: Icons.quiz_rounded,
        label: strings.adminQuizzesLabel,
        value: '${content.quizCount}',
        color: const Color(0xFF00897B),
        onTap: () => _goToTab(context, 3),
      ),
      _OverviewCardData(
        keyName: 'questions',
        icon: Icons.help_outline_rounded,
        label: strings.adminQuestionsLabel,
        value: '${content.questionCount}',
        color: const Color(0xFF6D4C41),
        onTap: () => _goToTab(context, 3),
      ),
      _OverviewCardData(
        keyName: 'feedback',
        icon: Icons.forum_rounded,
        label: strings.adminFeedbackLabel,
        value: '${feedback.count}',
        color: scheme.tertiary,
        onTap: () => _goToTab(context, 4),
      ),
      _OverviewCardData(
        keyName: 'pending',
        icon: Icons.mark_email_unread_rounded,
        label: strings.adminOpenFeedback,
        value: '${feedback.newCount}',
        color: scheme.error,
        onTap: () => _goToTab(context, 4),
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: scheme.primaryContainer.withValues(alpha: 0.42),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.admin_panel_settings_rounded,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                strings.adminOverviewTitle,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          strings.adminOverviewNote,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: content.isCustomized
                                ? scheme.tertiaryContainer
                                : scheme.surface,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            content.isCustomized
                                ? strings.adminCustomContent
                                : strings.adminBundledContent,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: content.isCustomized
                                  ? scheme.onTertiaryContainer
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final twoColumns = constraints.maxWidth >= 470;
                    final width = twoColumns
                        ? (constraints.maxWidth - 12) / 2
                        : constraints.maxWidth;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final card in cards)
                          SizedBox(
                            width: width,
                            child: _OverviewCard(data: card),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 22),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    key: const ValueKey('admin-reset-content'),
                    onPressed: () => _resetContent(context),
                    icon: const Icon(Icons.restore_rounded),
                    label: Text(strings.adminResetContent),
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

class _OverviewCardData {
  const _OverviewCardData({
    required this.keyName,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  final String keyName;
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback onTap;
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.data});

  final _OverviewCardData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      key: ValueKey('admin-overview-${data.keyName}'),
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: data.onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: data.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(data.icon, color: data.color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.value,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      data.label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminUsersPane extends StatelessWidget {
  const _AdminUsersPane();

  Future<void> _toggleRole(BuildContext context, LocalUser user) async {
    final strings = AppStrings.of(context);
    final auth = AuthScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final nextRole = user.isAdmin ? UserRole.learner : UserRole.admin;
    final ok = await auth.setUserRole(user.email, nextRole);
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(ok ? strings.adminUserUpdated : strings.adminRoleBlocked),
      ),
    );
  }

  Future<void> _deleteUser(BuildContext context, LocalUser user) async {
    final strings = AppStrings.of(context);
    final auth = AuthScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (auth.currentEmail == user.email) {
      messenger.showSnackBar(
        SnackBar(content: Text(strings.adminCannotDeleteSelf)),
      );
      return;
    }
    final confirmed = await _confirmDialog(
      context,
      title: strings.adminDeleteUserTitle,
      body: strings.adminDeleteUserBody(user.email),
      confirmLabel: strings.deleteAction,
    );
    if (confirmed != true) return;
    final ok = await auth.deleteUser(user.email);
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(ok ? strings.adminUserRemoved : strings.adminRoleBlocked),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final auth = AuthScope.of(context);
    final users = auth.users;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  strings.adminUsersTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  strings.adminUsersSummary(users.length, auth.adminCount),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                if (users.isEmpty)
                  Card(
                    color: scheme.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Text(strings.adminNoUsers),
                    ),
                  )
                else
                  for (final user in users)
                    Card(
                      key: ValueKey('admin-user-${user.email}'),
                      color: scheme.surfaceContainerLow,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: user.isAdmin
                                      ? scheme.primary
                                      : scheme.secondaryContainer,
                                  foregroundColor: user.isAdmin
                                      ? scheme.onPrimary
                                      : scheme.onSecondaryContainer,
                                  child: Text(
                                    user.email.isNotEmpty
                                        ? user.email[0].toUpperCase()
                                        : '?',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user.email,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: user.isAdmin
                                                  ? scheme.primaryContainer
                                                  : scheme.secondaryContainer,
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              user.isAdmin
                                                  ? strings.adminRoleAdmin
                                                  : strings.adminRoleLearner,
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                    color: user.isAdmin
                                                        ? scheme
                                                              .onPrimaryContainer
                                                        : scheme
                                                              .onSecondaryContainer,
                                                  ),
                                            ),
                                          ),
                                          if (auth.currentEmail == user.email)
                                            Text(
                                              strings.adminYou,
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                    color: scheme.primary,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          Text(
                                            user.createdAt == null
                                                ? strings.adminJoinedUnknown
                                                : strings.adminJoinedOn(
                                                    strings.certDate(
                                                      user.createdAt!.toLocal(),
                                                    ),
                                                  ),
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                OutlinedButton.icon(
                                  key: ValueKey(
                                    'admin-user-role-${user.email}',
                                  ),
                                  onPressed: () => _toggleRole(context, user),
                                  icon: Icon(
                                    user.isAdmin
                                        ? Icons.person_outline_rounded
                                        : Icons.shield_outlined,
                                    size: 18,
                                  ),
                                  label: Text(
                                    user.isAdmin
                                        ? strings.adminMakeLearner
                                        : strings.adminMakeAdmin,
                                  ),
                                ),
                                TextButton.icon(
                                  key: ValueKey(
                                    'admin-user-delete-${user.email}',
                                  ),
                                  onPressed: () => _deleteUser(context, user),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                  ),
                                  label: Text(strings.adminDeleteUser),
                                  style: TextButton.styleFrom(
                                    foregroundColor: scheme.error,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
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

class _AdminFeedbackPane extends StatefulWidget {
  const _AdminFeedbackPane();

  @override
  State<_AdminFeedbackPane> createState() => _AdminFeedbackPaneState();
}

class _AdminFeedbackPaneState extends State<_AdminFeedbackPane> {
  FeedbackStatus? _filter;

  Future<void> _advance(FeedbackEntry entry) async {
    final strings = AppStrings.of(context);
    final feedback = FeedbackScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final next = switch (entry.status) {
      FeedbackStatus.newFeedback => FeedbackStatus.reviewing,
      FeedbackStatus.reviewing => FeedbackStatus.resolved,
      FeedbackStatus.resolved => FeedbackStatus.newFeedback,
    };
    await feedback.updateStatus(entry.id, next);
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(strings.adminFeedbackStatusUpdated)),
    );
  }

  Future<void> _editNote(FeedbackEntry entry) async {
    final strings = AppStrings.of(context);
    final feedback = FeedbackScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _AdminNoteDialog(entry: entry, strings: strings),
    );
    if (result == null || !mounted) return;
    await feedback.updateNote(entry.id, result.isEmpty ? null : result);
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(strings.adminNoteSaved)));
  }

  Future<void> _delete(FeedbackEntry entry) async {
    final strings = AppStrings.of(context);
    final feedback = FeedbackScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await _confirmDialog(
      context,
      title: strings.adminDeleteFeedbackTitle,
      body: strings.adminDeleteFeedbackBody,
      confirmLabel: strings.deleteAction,
    );
    if (confirmed != true) return;
    await feedback.delete(entry.id);
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(strings.adminFeedbackDeleted)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final feedback = FeedbackScope.of(context);
    final entries = feedback.byStatus(_filter);
    final languageCode = strings.locale.languageCode;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  strings.adminFeedbackTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  strings.adminFeedbackSummary(
                    feedback.count,
                    feedback.newCount,
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      key: const ValueKey('admin-feedback-filter-all'),
                      label: Text(
                        '${strings.adminFilterAll} (${feedback.count})',
                      ),
                      selected: _filter == null,
                      onSelected: (_) => setState(() => _filter = null),
                    ),
                    for (final status in FeedbackStatus.values)
                      ChoiceChip(
                        key: ValueKey('admin-feedback-filter-${status.name}'),
                        label: Text(
                          '${strings.feedbackStatus(status)} '
                          '(${feedback.countForStatus(status)})',
                        ),
                        selected: _filter == status,
                        onSelected: (_) => setState(() => _filter = status),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                if (entries.isEmpty)
                  Card(
                    key: const ValueKey('admin-feedback-empty'),
                    color: scheme.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Text(
                        strings.adminFeedbackEmpty,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  for (final entry in entries)
                    Card(
                      key: ValueKey('admin-feedback-${entry.id}'),
                      color: scheme.surfaceContainerLow,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scheme.secondaryContainer,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    entry.category.categoryLabel.resolve(
                                      languageCode,
                                    ),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: scheme.onSecondaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scheme.tertiaryContainer,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    strings.feedbackStatus(entry.status),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: scheme.onTertiaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  strings.certDate(entry.createdAt.toLocal()),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              entry.authorEmail ?? strings.adminAnonymous,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              entry.message,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.45,
                              ),
                            ),
                            if (entry.adminNote != null) ...[
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: scheme.primaryContainer.withValues(
                                    alpha: 0.42,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${strings.feedbackAdminNoteLabel}: '
                                  '${entry.adminNote}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                FilledButton.tonalIcon(
                                  key: ValueKey(
                                    'admin-feedback-advance-${entry.id}',
                                  ),
                                  onPressed: () => _advance(entry),
                                  icon: Icon(
                                    entry.status == FeedbackStatus.resolved
                                        ? Icons.refresh_rounded
                                        : Icons.check_rounded,
                                    size: 18,
                                  ),
                                  label: Text(switch (entry.status) {
                                    FeedbackStatus.newFeedback =>
                                      strings.adminMarkReviewing,
                                    FeedbackStatus.reviewing =>
                                      strings.adminMarkResolved,
                                    FeedbackStatus.resolved =>
                                      strings.adminReopen,
                                  }),
                                ),
                                OutlinedButton.icon(
                                  key: ValueKey(
                                    'admin-feedback-note-${entry.id}',
                                  ),
                                  onPressed: () => _editNote(entry),
                                  icon: const Icon(
                                    Icons.edit_note_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    entry.adminNote == null
                                        ? strings.adminAddNote
                                        : strings.adminEditNote,
                                  ),
                                ),
                                TextButton.icon(
                                  key: ValueKey(
                                    'admin-feedback-delete-${entry.id}',
                                  ),
                                  onPressed: () => _delete(entry),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                  ),
                                  label: Text(strings.deleteAction),
                                  style: TextButton.styleFrom(
                                    foregroundColor: scheme.error,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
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

class _AdminNoteDialog extends StatefulWidget {
  const _AdminNoteDialog({required this.entry, required this.strings});

  final FeedbackEntry entry;
  final AppStrings strings;

  @override
  State<_AdminNoteDialog> createState() => _AdminNoteDialogState();
}

class _AdminNoteDialogState extends State<_AdminNoteDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.entry.adminNote ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final hasNote = widget.entry.adminNote != null;
    return AlertDialog(
      title: Text(hasNote ? strings.adminEditNote : strings.adminAddNote),
      content: TextField(
        key: const ValueKey('admin-note-field'),
        controller: _controller,
        maxLines: 3,
        maxLength: 400,
        decoration: InputDecoration(
          hintText: strings.adminNoteHint,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        if (hasNote)
          TextButton(
            key: const ValueKey('admin-note-clear'),
            onPressed: () => Navigator.of(context).pop(''),
            child: Text(strings.adminClearNote),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.cancelAction),
        ),
        FilledButton(
          key: const ValueKey('admin-note-save'),
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: Text(strings.adminSaveNote),
        ),
      ],
    );
  }
}

Future<bool?> _confirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
}) {
  final strings = AppStrings.of(context);
  final scheme = Theme.of(context).colorScheme;
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(strings.cancelAction),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
}
