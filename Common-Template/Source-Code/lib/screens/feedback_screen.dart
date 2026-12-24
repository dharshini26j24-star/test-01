import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/feedback.dart';
import '../services/auth_scope.dart';
import '../services/feedback_scope.dart';

/// Learner feedback form and a list of submissions saved on this device.
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final TextEditingController _messageController = TextEditingController();
  FeedbackCategory _category = FeedbackCategory.general;
  bool _showRequired = false;
  bool _sending = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending) return;
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      setState(() => _showRequired = true);
      return;
    }
    setState(() {
      _sending = true;
      _showRequired = false;
    });
    final auth = AuthScope.of(context);
    final feedback = FeedbackScope.of(context);
    final strings = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await feedback.submit(
      category: _category,
      message: message,
      authorEmail: auth.currentEmail,
    );
    if (!mounted) return;
    _messageController.clear();
    setState(() {
      _sending = false;
      _category = FeedbackCategory.general;
    });
    messenger.showSnackBar(SnackBar(content: Text(strings.feedbackSent)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final feedback = FeedbackScope.of(context);
    final auth = AuthScope.of(context);
    final email = auth.currentEmail;
    final mine = feedback.entries
        .where((entry) => email != null && entry.authorEmail == email)
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(title: Text(strings.feedbackTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      strings.feedbackSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Card(
                      color: scheme.surfaceContainerLow,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              strings.feedbackCategoryLabel,
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final category in FeedbackCategory.values)
                                  ChoiceChip(
                                    key: ValueKey(
                                      'feedback-category-${category.name}',
                                    ),
                                    label: Text(
                                      category.categoryLabel.resolve(
                                        languageCode,
                                      ),
                                    ),
                                    selected: _category == category,
                                    onSelected: (_) =>
                                        setState(() => _category = category),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              key: const ValueKey('feedback-message-field'),
                              controller: _messageController,
                              minLines: 4,
                              maxLines: 7,
                              maxLength: 800,
                              textInputAction: TextInputAction.newline,
                              onChanged: (_) {
                                if (_showRequired) {
                                  setState(() => _showRequired = false);
                                }
                              },
                              decoration: InputDecoration(
                                labelText: strings.feedbackMessageLabel,
                                hintText: strings.feedbackMessageHint,
                                errorText: _showRequired
                                    ? strings.feedbackMessageRequired
                                    : null,
                                alignLabelWithHint: true,
                                border: const OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: FilledButton.icon(
                                key: const ValueKey('feedback-submit-button'),
                                onPressed: _sending ? null : _submit,
                                icon: const Icon(Icons.send_rounded),
                                label: Text(strings.feedbackSubmit),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      strings.feedbackMineTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (mine.isEmpty)
                      Card(
                        key: const ValueKey('feedback-mine-empty'),
                        color: scheme.surfaceContainerLow,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            strings.feedbackMineEmpty,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    else
                      for (final entry in mine)
                        _MyFeedbackCard(
                          key: ValueKey('feedback-mine-${entry.id}'),
                          entry: entry,
                          date: strings.certDate(entry.createdAt.toLocal()),
                        ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MyFeedbackCard extends StatelessWidget {
  const _MyFeedbackCard({super.key, required this.entry, required this.date});

  final FeedbackEntry entry;
  final String date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final category = entry.category.categoryLabel.resolve(
      strings.locale.languageCode,
    );
    final statusColor = switch (entry.status) {
      FeedbackStatus.newFeedback => scheme.secondaryContainer,
      FeedbackStatus.reviewing => scheme.tertiaryContainer,
      FeedbackStatus.resolved => scheme.primaryContainer,
    };
    final onStatusColor = switch (entry.status) {
      FeedbackStatus.newFeedback => scheme.onSecondaryContainer,
      FeedbackStatus.reviewing => scheme.onTertiaryContainer,
      FeedbackStatus.resolved => scheme.onPrimaryContainer,
    };

    return Card(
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
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    category,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    strings.feedbackStatus(entry.status),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: onStatusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  date,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              entry.message,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
            ),
            if (entry.adminNote != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.feedbackAdminNoteLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.adminNote!,
                      style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
