import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../l10n/app_strings.dart';
import '../models/learning.dart';
import '../services/content_scope.dart';
import '../services/library_scope.dart';
import '../services/progress_scope.dart';
import '../utils/learning_visuals.dart';

/// Administrator list of modules and lessons with add, edit and delete.
class AdminLessonsPane extends StatelessWidget {
  const AdminLessonsPane({super.key});

  Future<void> _openEditor(
    BuildContext context, {
    required LearningModuleId moduleId,
    Lesson? lesson,
  }) async {
    final strings = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            AdminLessonEditorScreen(initialModuleId: moduleId, lesson: lesson),
      ),
    );
    if (saved == true && context.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(strings.adminLessonSaved)));
    }
  }

  Future<void> _deleteLesson(
    BuildContext context,
    Lesson lesson,
    String title,
  ) async {
    final strings = AppStrings.of(context);
    final content = ContentScope.of(context);
    final library = LibraryScope.maybeOf(context);
    final progress = ProgressScope.maybeOf(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.adminDeleteLessonTitle(title)),
        content: Text(strings.adminDeleteLessonBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancelAction),
          ),
          FilledButton(
            key: const ValueKey('admin-delete-lesson-confirm'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await progress?.setLessonCompleted(lesson.id, false);
    await library?.removeLessonData(lesson.id);
    await content.deleteLesson(lesson.id);
    if (!context.mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(strings.adminLessonDeleted)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final content = ContentScope.of(context);
    final languageCode = strings.locale.languageCode;
    final modules = content.modules;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.adminLessonsTitle,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          strings.adminLessonsSummary(
                            content.lessonCount,
                            modules.length,
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    FilledButton.icon(
                      key: const ValueKey('admin-add-lesson'),
                      onPressed: () => _openEditor(
                        context,
                        moduleId: LearningModuleId.copyrightBasics,
                      ),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(strings.adminAddLesson),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                for (final module in modules)
                  Card(
                    key: ValueKey('admin-module-${module.id.name}'),
                    color: scheme.surfaceContainerLow,
                    margin: const EdgeInsets.only(bottom: 14),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: moduleColor(module.id)
                                      .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.menu_book_rounded,
                                  color: moduleColor(module.id),
                                  size: 21,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  module.title.resolve(languageCode),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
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
                                  '${module.lessons.length}',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: scheme.onSecondaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (module.lessons.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                strings.adminNoLessons,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            )
                          else
                            for (final lesson in module.lessons)
                              _AdminLessonTile(
                                key: ValueKey('admin-lesson-${lesson.id}'),
                                lesson: lesson,
                                onEdit: () => _openEditor(
                                  context,
                                  moduleId: module.id,
                                  lesson: lesson,
                                ),
                                onDelete: () => _deleteLesson(
                                  context,
                                  lesson,
                                  lesson.title.resolve(languageCode),
                                ),
                              ),
                          const SizedBox(height: 6),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: OutlinedButton.icon(
                              key: ValueKey(
                                'admin-add-lesson-${module.id.name}',
                              ),
                              onPressed: () =>
                                  _openEditor(context, moduleId: module.id),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: Text(strings.adminAddLesson),
                            ),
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

class _AdminLessonTile extends StatelessWidget {
  const _AdminLessonTile({
    super.key,
    required this.lesson,
    required this.onEdit,
    required this.onDelete,
  });

  final Lesson lesson;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final languageCode = strings.locale.languageCode;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lesson.title.resolve(languageCode),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${strings.lessonMinutes(lesson.minutes)} · '
                  '${lesson.sections.length}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            key: ValueKey('admin-edit-lesson-${lesson.id}'),
            tooltip: strings.editAction,
            icon: const Icon(Icons.edit_outlined),
            onPressed: onEdit,
          ),
          IconButton(
            key: ValueKey('admin-delete-lesson-${lesson.id}'),
            tooltip: strings.adminDeleteLesson,
            icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _SectionControllers {
  _SectionControllers({
    String headingEn = '',
    String headingTa = '',
    String paragraphsEn = '',
    String paragraphsTa = '',
  }) : headingEn = TextEditingController(text: headingEn),
       headingTa = TextEditingController(text: headingTa),
       paragraphsEn = TextEditingController(text: paragraphsEn),
       paragraphsTa = TextEditingController(text: paragraphsTa);

  final TextEditingController headingEn;
  final TextEditingController headingTa;
  final TextEditingController paragraphsEn;
  final TextEditingController paragraphsTa;

  void dispose() {
    headingEn.dispose();
    headingTa.dispose();
    paragraphsEn.dispose();
    paragraphsTa.dispose();
  }
}

/// Form for adding or editing one lesson, including bilingual content.
class AdminLessonEditorScreen extends StatefulWidget {
  const AdminLessonEditorScreen({
    super.key,
    required this.initialModuleId,
    this.lesson,
  });

  final LearningModuleId initialModuleId;
  final Lesson? lesson;

  @override
  State<AdminLessonEditorScreen> createState() =>
      _AdminLessonEditorScreenState();
}

class _AdminLessonEditorScreenState extends State<AdminLessonEditorScreen> {
  late LearningModuleId _moduleId;
  late final TextEditingController _titleEn;
  late final TextEditingController _titleTa;
  late final TextEditingController _summaryEn;
  late final TextEditingController _summaryTa;
  late final TextEditingController _minutes;
  late final TextEditingController _takeawaysEn;
  late final TextEditingController _takeawaysTa;
  late final TextEditingController _exampleEn;
  late final TextEditingController _exampleTa;
  final List<_SectionControllers> _sections = <_SectionControllers>[];
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final lesson = widget.lesson;
    _moduleId = lesson == null
        ? widget.initialModuleId
        : (moduleForLesson(lesson.id)?.id ?? widget.initialModuleId);
    _titleEn = TextEditingController(text: lesson?.title.en ?? '');
    _titleTa = TextEditingController(text: lesson?.title.ta ?? '');
    _summaryEn = TextEditingController(text: lesson?.summary.en ?? '');
    _summaryTa = TextEditingController(text: lesson?.summary.ta ?? '');
    _minutes = TextEditingController(text: '${lesson?.minutes ?? 5}');
    _takeawaysEn = TextEditingController(
      text: lesson?.takeaways.map((item) => item.en).join('\n') ?? '',
    );
    _takeawaysTa = TextEditingController(
      text: lesson?.takeaways.map((item) => item.ta).join('\n') ?? '',
    );
    _exampleEn = TextEditingController(text: lesson?.example?.en ?? '');
    _exampleTa = TextEditingController(text: lesson?.example?.ta ?? '');
    if (lesson != null && lesson.sections.isNotEmpty) {
      for (final section in lesson.sections) {
        _sections.add(
          _SectionControllers(
            headingEn: section.heading.en,
            headingTa: section.heading.ta,
            paragraphsEn: section.paragraphs
                .map((paragraph) => paragraph.en)
                .join('\n'),
            paragraphsTa: section.paragraphs
                .map((paragraph) => paragraph.ta)
                .join('\n'),
          ),
        );
      }
    } else {
      _sections.add(_SectionControllers());
    }
  }

  @override
  void dispose() {
    _titleEn.dispose();
    _titleTa.dispose();
    _summaryEn.dispose();
    _summaryTa.dispose();
    _minutes.dispose();
    _takeawaysEn.dispose();
    _takeawaysTa.dispose();
    _exampleEn.dispose();
    _exampleTa.dispose();
    for (final section in _sections) {
      section.dispose();
    }
    super.dispose();
  }

  static LocalizedText _localized(String en, String ta) {
    final english = en.trim();
    final tamil = ta.trim();
    return LocalizedText(english, tamil.isEmpty ? english : tamil);
  }

  static List<String> _lines(String value) => value
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList(growable: false);

  static List<LocalizedText> _pairLines(String en, String ta) {
    final enLines = _lines(en);
    final taLines = _lines(ta);
    final count = enLines.length > taLines.length
        ? enLines.length
        : taLines.length;
    final result = <LocalizedText>[];
    for (var i = 0; i < count; i++) {
      final english = i < enLines.length ? enLines[i] : '';
      final tamil = i < taLines.length ? taLines[i] : '';
      if (english.isEmpty && tamil.isEmpty) continue;
      if (english.isEmpty) {
        result.add(LocalizedText(tamil, tamil));
      } else {
        result.add(LocalizedText(english, tamil.isEmpty ? english : tamil));
      }
    }
    return result;
  }

  Future<void> _save() async {
    if (_saving) return;
    final strings = AppStrings.of(context);
    final content = ContentScope.of(context);

    final titleEn = _titleEn.text.trim();
    final summaryEn = _summaryEn.text.trim();
    final minutes = int.tryParse(_minutes.text.trim());
    if (titleEn.isEmpty) {
      setState(() => _error = strings.adminEnglishRequired);
      return;
    }
    if (summaryEn.isEmpty) {
      setState(() => _error = strings.adminEnglishRequired);
      return;
    }
    if (minutes == null || minutes < 1 || minutes > 600) {
      setState(() => _error = strings.adminMinutesInvalid);
      return;
    }
    if (_sections.isEmpty) {
      setState(() => _error = strings.adminSectionsRequired);
      return;
    }

    final sections = <LessonSection>[];
    for (final section in _sections) {
      final headingEn = section.headingEn.text.trim();
      final paragraphs = _pairLines(
        section.paragraphsEn.text,
        section.paragraphsTa.text,
      );
      final enParagraphs = _lines(section.paragraphsEn.text);
      if (headingEn.isEmpty) {
        setState(() => _error = strings.adminEnglishRequired);
        return;
      }
      if (paragraphs.isEmpty || enParagraphs.isEmpty) {
        setState(() => _error = strings.adminParagraphsRequired);
        return;
      }
      sections.add(
        LessonSection(
          heading: _localized(headingEn, section.headingTa.text),
          paragraphs: List<LocalizedText>.unmodifiable(paragraphs),
        ),
      );
    }

    final exampleEn = _exampleEn.text.trim();
    final exampleTa = _exampleTa.text.trim();
    final lesson = Lesson(
      id: widget.lesson?.id ?? content.newLessonId(),
      title: _localized(titleEn, _titleTa.text),
      summary: _localized(summaryEn, _summaryTa.text),
      minutes: minutes,
      sections: List<LessonSection>.unmodifiable(sections),
      takeaways: List<LocalizedText>.unmodifiable(
        _pairLines(_takeawaysEn.text, _takeawaysTa.text),
      ),
      example: exampleEn.isEmpty && exampleTa.isEmpty
          ? null
          : _localized(exampleEn, exampleTa),
    );

    setState(() {
      _saving = true;
      _error = null;
    });
    final ok = await content.saveLesson(_moduleId, lesson);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _saving = false;
        _error = strings.adminEnglishRequired;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppStrings.of(context);
    final content = ContentScope.of(context);
    final languageCode = strings.locale.languageCode;
    final isEditing = widget.lesson != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? strings.adminEditLesson : strings.adminNewLesson,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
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
                    if (_error != null) ...[
                      Container(
                        key: const ValueKey('admin-lesson-error'),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.errorContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              color: scheme.onErrorContainer,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _error!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onErrorContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    DropdownButtonFormField<LearningModuleId>(
                      key: const ValueKey('lesson-module-dropdown'),
                      initialValue: _moduleId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: strings.adminLessonModule,
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        for (final module in content.modules)
                          DropdownMenuItem(
                            value: module.id,
                            child: Text(
                              module.title.resolve(languageCode),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _moduleId = value);
                      },
                    ),
                    const SizedBox(height: 14),
                    _BilingualField(
                      label: strings.adminLessonTitle,
                      strings: strings,
                      enController: _titleEn,
                      taController: _titleTa,
                      enKey: const ValueKey('lesson-title-en'),
                      taKey: const ValueKey('lesson-title-ta'),
                    ),
                    const SizedBox(height: 14),
                    _BilingualField(
                      label: strings.adminSummaryLabel,
                      strings: strings,
                      enController: _summaryEn,
                      taController: _summaryTa,
                      enKey: const ValueKey('lesson-summary-en'),
                      taKey: const ValueKey('lesson-summary-ta'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      key: const ValueKey('lesson-minutes'),
                      controller: _minutes,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: strings.adminMinutes,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      strings.adminSectionsLabel,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (var i = 0; i < _sections.length; i++)
                      _SectionEditor(
                        key: ValueKey('lesson-section-editor-$i'),
                        index: i,
                        controllers: _sections[i],
                        strings: strings,
                        canRemove: _sections.length > 1,
                        onRemove: () {
                          final removed = _sections.removeAt(i);
                          removed.dispose();
                          setState(() {});
                        },
                      ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OutlinedButton.icon(
                        key: const ValueKey('lesson-add-section'),
                        onPressed: () => setState(
                          () => _sections.add(_SectionControllers()),
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: Text(strings.adminAddSection),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _BilingualField(
                      label: strings.adminTakeawaysLabel,
                      strings: strings,
                      enController: _takeawaysEn,
                      taController: _takeawaysTa,
                      enKey: const ValueKey('lesson-takeaways-en'),
                      taKey: const ValueKey('lesson-takeaways-ta'),
                      maxLines: 4,
                    ),
                    const SizedBox(height: 14),
                    _BilingualField(
                      label: strings.adminExampleLabel,
                      strings: strings,
                      enController: _exampleEn,
                      taController: _exampleTa,
                      enKey: const ValueKey('lesson-example-en'),
                      taKey: const ValueKey('lesson-example-ta'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 22),
                    FilledButton.icon(
                      key: const ValueKey('admin-save-lesson'),
                      onPressed: _saving ? null : _save,
                      icon: const Icon(Icons.save_rounded),
                      label: Text(
                        _saving ? strings.adminSaving : strings.adminSaveLesson,
                      ),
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

class _BilingualField extends StatelessWidget {
  const _BilingualField({
    required this.label,
    required this.strings,
    required this.enController,
    required this.taController,
    required this.enKey,
    required this.taKey,
    this.maxLines = 1,
  });

  final String label;
  final AppStrings strings;
  final TextEditingController enController;
  final TextEditingController taController;
  final Key enKey;
  final Key taKey;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enField = TextField(
      key: enKey,
      controller: enController,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: '${strings.adminEnglish} · $label',
        alignLabelWithHint: maxLines > 1,
        border: const OutlineInputBorder(),
      ),
    );
    final taField = TextField(
      key: taKey,
      controller: taController,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: '${strings.adminTamil} · $label',
        alignLabelWithHint: maxLines > 1,
        border: const OutlineInputBorder(),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 620) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: enField),
              const SizedBox(width: 12),
              Expanded(child: taField),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            enField,
            const SizedBox(height: 8),
            taField,
          ],
        );
      },
    );
  }
}

class _SectionEditor extends StatelessWidget {
  const _SectionEditor({
    super.key,
    required this.index,
    required this.controllers,
    required this.strings,
    required this.canRemove,
    required this.onRemove,
  });

  final int index;
  final _SectionControllers controllers;
  final AppStrings strings;
  final bool canRemove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      color: scheme.surfaceContainerLow,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${strings.adminSectionsLabel} ${index + 1}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (canRemove)
                  IconButton(
                    key: ValueKey('lesson-remove-section-$index'),
                    tooltip: strings.adminRemoveSection,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: scheme.error,
                    ),
                    onPressed: onRemove,
                  ),
              ],
            ),
            const SizedBox(height: 6),
            _BilingualField(
              label: strings.adminSectionHeading,
              strings: strings,
              enController: controllers.headingEn,
              taController: controllers.headingTa,
              enKey: ValueKey('lesson-section-heading-en-$index'),
              taKey: ValueKey('lesson-section-heading-ta-$index'),
            ),
            const SizedBox(height: 12),
            _BilingualField(
              label: strings.adminSectionParagraphs,
              strings: strings,
              enController: controllers.paragraphsEn,
              taController: controllers.paragraphsTa,
              enKey: ValueKey('lesson-section-paragraphs-en-$index'),
              taKey: ValueKey('lesson-section-paragraphs-ta-$index'),
              maxLines: 5,
            ),
          ],
        ),
      ),
    );
  }
}
