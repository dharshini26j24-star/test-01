import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../l10n/app_strings.dart';
import '../models/learning.dart';
import '../services/content_scope.dart';
import '../services/library_scope.dart';
import '../services/library_service.dart';
import '../services/progress_scope.dart';
import '../services/progress_service.dart';
import 'lesson_screen.dart';

/// Learner reading hub: continue reading, offline-saved lessons and bookmarks.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  void _openLesson(BuildContext context, String lessonId) {
    final lesson = findLessonById(lessonId);
    final module = moduleForLesson(lessonId);
    if (lesson == null || module == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonScreen(module: module, lesson: lesson),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild when content or library state changes.
    ContentScope.maybeOf(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final library = LibraryScope.of(context);
    final progress = ProgressScope.of(context);

    final lastReadId = library.lastReadLessonId;
    final continueLesson = lastReadId == null
        ? null
        : findLessonById(lastReadId);
    final continueModule = lastReadId == null
        ? null
        : moduleForLesson(lastReadId);

    final offlineIds = library.offlineLessonsSorted
        .where((id) => findLessonById(id) != null)
        .toList(growable: false);
    final bookmarkIds = library.bookmarkedLessonsSorted
        .where((id) => findLessonById(id) != null)
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(title: Text(strings.libraryTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _LibrarySummary(
                      bookmarks: bookmarkIds.length,
                      offline: offlineIds.length,
                      completed: progress.completedLessonCount,
                      total: progress.totalLessons,
                    ),
                    const SizedBox(height: 16),
                    _SectionHeading(
                      icon: Icons.play_circle_outline_rounded,
                      title: strings.continueReading,
                    ),
                    const SizedBox(height: 10),
                    if (continueLesson != null && continueModule != null)
                      _ContinueCard(
                        key: const ValueKey('library-continue-card'),
                        lesson: continueLesson,
                        module: continueModule,
                        readingProgress: library.readingProgressFor(
                          continueLesson.id,
                        ),
                        completed: progress.isLessonCompleted(
                          continueLesson.id,
                        ),
                        onOpen: () => _openLesson(context, continueLesson.id),
                      )
                    else
                      _EmptyCard(
                        key: const ValueKey('library-continue-empty'),
                        icon: Icons.auto_stories_outlined,
                        message: strings.libraryContinueEmpty,
                      ),
                    const SizedBox(height: 24),
                    _SectionHeading(
                      icon: Icons.offline_pin_outlined,
                      title: strings.offlineReadings,
                      count: offlineIds.length,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      strings.offlineLibraryNote,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (offlineIds.isEmpty)
                      _EmptyCard(
                        key: const ValueKey('library-offline-empty'),
                        icon: Icons.download_for_offline_outlined,
                        message: strings.libraryOfflineEmpty,
                      )
                    else
                      for (final id in offlineIds)
                        _LessonTile(
                          key: ValueKey('library-offline-$id'),
                          lessonId: id,
                          library: library,
                          progress: progress,
                          showBookmarkAction: false,
                          onOpen: () => _openLesson(context, id),
                        ),
                    const SizedBox(height: 24),
                    _SectionHeading(
                      icon: Icons.bookmark_border_rounded,
                      title: strings.bookmarksTitle,
                      count: bookmarkIds.length,
                    ),
                    const SizedBox(height: 10),
                    if (bookmarkIds.isEmpty)
                      _EmptyCard(
                        key: const ValueKey('library-bookmarks-empty'),
                        icon: Icons.bookmark_add_outlined,
                        message: strings.libraryBookmarksEmpty,
                      )
                    else
                      for (final id in bookmarkIds)
                        _LessonTile(
                          key: ValueKey('library-bookmark-$id'),
                          lessonId: id,
                          library: library,
                          progress: progress,
                          showBookmarkAction: true,
                          onOpen: () => _openLesson(context, id),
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

class _LibrarySummary extends StatelessWidget {
  const _LibrarySummary({
    required this.bookmarks,
    required this.offline,
    required this.completed,
    required this.total,
  });

  final int bookmarks;
  final int offline;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    return Card(
      color: scheme.primaryContainer.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.librarySummaryTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              strings.librarySummaryBody(completed, total),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _StatChip(
                  icon: Icons.bookmark_rounded,
                  label: strings.libraryStatBookmarks(bookmarks),
                ),
                _StatChip(
                  icon: Icons.offline_pin_rounded,
                  label: strings.libraryStatOffline(offline),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: scheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.icon, required this.title, this.count});

  final IconData icon;
  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Icon(icon, size: 20, color: scheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (count != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$count',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
      ],
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: scheme.onSurfaceVariant),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    super.key,
    required this.lesson,
    required this.module,
    required this.readingProgress,
    required this.completed,
    required this.onOpen,
  });

  final Lesson lesson;
  final LearningModule module;
  final double readingProgress;
  final bool completed;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final percent = (readingProgress * 100).round();

    return Card(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                module.title.resolve(languageCode),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                lesson.title.resolve(languageCode),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Text(
                    strings.readingProgressLabel(percent),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (completed)
                    Text(
                      strings.lessonCompleted,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: readingProgress.clamp(0.0, 1.0),
                  minHeight: 7,
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton.tonalIcon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(strings.continueReadingAction),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    super.key,
    required this.lessonId,
    required this.library,
    required this.progress,
    required this.showBookmarkAction,
    required this.onOpen,
  });

  final String lessonId;
  final LibraryService library;
  final ProgressService progress;
  final bool showBookmarkAction;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    final lesson = findLessonById(lessonId);
    final module = moduleForLesson(lessonId);
    if (lesson == null || module == null) return const SizedBox.shrink();
    final completed = progress.isLessonCompleted(lessonId);
    final reading = library.readingProgressFor(lessonId);
    final savedOffline = library.isSavedOffline(lessonId);

    return Card(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: completed
                      ? scheme.primaryContainer
                      : scheme.secondaryContainer.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  completed
                      ? Icons.check_circle_rounded
                      : Icons.menu_book_rounded,
                  color: completed
                      ? scheme.onPrimaryContainer
                      : scheme.onSecondaryContainer,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      module.title.resolve(languageCode),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      lesson.title.resolve(languageCode),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        strings.lessonMinutes(lesson.minutes),
                        if (reading > 0)
                          strings.readingProgressLabel((reading * 100).round()),
                      ].join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (showBookmarkAction)
                IconButton(
                  key: ValueKey('library-bookmark-remove-$lessonId'),
                  tooltip: strings.removeBookmark,
                  icon: const Icon(Icons.bookmark_remove_outlined),
                  onPressed: () => library.setBookmarked(lessonId, false),
                )
              else if (savedOffline)
                IconButton(
                  key: ValueKey('library-offline-remove-$lessonId'),
                  tooltip: strings.removeOffline,
                  icon: const Icon(Icons.offline_pin_rounded),
                  onPressed: () => library.setSavedOffline(lessonId, false),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
