// Android builds use the Material widgets bundled with the Flutter SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/models.dart';
import '../data/record_management.dart';
import '../data/teaching_models.dart';
import 'components.dart';
import 'editors.dart';
import 'journal_page.dart';
import 'import_students_page.dart';
import 'group_insights_page.dart';
import 'journal_view_model.dart';
import 'record_actions.dart';
import 'schedule_management.dart';
import 'student_photo_card.dart';
import 'student_contacts_page.dart';
import 'student_attention_page.dart';

class GroupsPage extends StatefulWidget {
  const GroupsPage(this.model, {super.key});

  final JournalViewModel model;

  @override
  State<GroupsPage> createState() => _GroupsPageState();
}

enum _GroupFilter { all, favorites, archive }

class _GroupsPageState extends State<GroupsPage> {
  _GroupFilter _filter = _GroupFilter.all;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final model = widget.model;
    final data = model.data!;
    String searchable(String text) => text.toLowerCase().replaceAll('ё', 'е');
    final query = searchable(_query);
    final favorites = data.settings.favoriteGroups;
    final groups = data.groups.where((group) {
      final included = switch (_filter) {
        _GroupFilter.all => !group.archived,
        _GroupFilter.favorites =>
          !group.archived && favorites.contains(group.id),
        _GroupFilter.archive => group.archived,
      };
      return included &&
          (query.isEmpty ||
              searchable(group.name).contains(query) ||
              data.rosters[group.id]!.students.any(
                (student) => searchable(student.fullName).contains(query),
              ));
    }).toList();
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, bounds) {
        final gutter = bounds.maxWidth > 880
            ? (bounds.maxWidth - 816) / 2
            : 16.0;
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      onChanged: (value) =>
                          setState(() => _query = value.trim().toLowerCase()),
                      decoration: InputDecoration(
                        labelText: s.groupSearchPrompt,
                        prefixIcon: const Icon(LucideIcons.search),
                      ),
                    ),
                    const SizedBox(height: 9),
                    JournalSegments<_GroupFilter>(
                      options: [
                        (_GroupFilter.all, s.groupFilterAll),
                        (_GroupFilter.favorites, s.groupFilterFavorites),
                        (_GroupFilter.archive, s.groupFilterArchive),
                      ],
                      selected: _filter,
                      onSelected: (value) => setState(() => _filter = value),
                    ),
                    const SizedBox(height: 8),
                    if (groups.isEmpty)
                      EmptyCard(
                        icon: LucideIcons.users,
                        title: _filter == _GroupFilter.archive && query.isEmpty
                            ? s.emptyGroupArchive
                            : data.groups.isEmpty
                            ? s.noGroups
                            : s.noMatch,
                        action: _filter == _GroupFilter.archive
                            ? TextButton(
                                onPressed: () =>
                                    setState(() => _filter = _GroupFilter.all),
                                child: Text(s.groupFilterAll),
                              )
                            : null,
                        description: data.groups.isEmpty
                            ? s.groupsHint
                            : s.noMatchHint,
                      ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 24),
              sliver: SliverList.builder(
                itemCount: groups.length,
                itemBuilder: (context, index) {
                  final group = groups[index];
                  final roster = data.rosters[group.id]!;
                  final favorite = favorites.contains(group.id);
                  final subjects = data.subjects.where(
                    (item) => roster.subjectIds.contains(item.id),
                  );
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Card(
                      color: favorite
                          ? Color.alphaBlend(
                              colors.primary.withValues(alpha: .10),
                              colors.surfaceContainerLowest,
                            )
                          : null,
                      shape: favorite
                          ? RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: colors.primary.withValues(alpha: .45),
                              ),
                            )
                          : null,
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 4,
                        ),
                        leading: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(9),
                            child: Icon(
                              LucideIcons.users,
                              color: colors.primary,
                            ),
                          ),
                        ),
                        title: Text(
                          group.isDemo
                              ? '${group.name} · ${s.demoLabel}'
                              : group.name,
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${s.studentCount(roster.students.where((student) => !student.left && !student.archived).length)} · ${s.subjectCount(roster.subjectIds.length)}',
                              ),
                              if (group.archived) Text(s.archivedRecord),
                              if (favorite && subjects.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 5),
                                  child: Wrap(
                                    spacing: 5,
                                    runSpacing: 3,
                                    children: [
                                      for (final item in subjects.take(2))
                                        DecoratedBox(
                                          decoration: BoxDecoration(
                                            color:
                                                colors.surfaceContainerHighest,
                                            borderRadius: BorderRadius.circular(
                                              7,
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            child: Text(
                                              item.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(
                                                context,
                                              ).textTheme.labelSmall,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!group.archived)
                              IconButton(
                                tooltip: favorites.contains(group.id)
                                    ? s.favoriteGroupRemove
                                    : s.favoriteGroupAdd,
                                icon: Icon(
                                  favorites.contains(group.id)
                                      ? Icons.star
                                      : LucideIcons.star,
                                ),
                                color: favorites.contains(group.id)
                                    ? (colors.brightness == Brightness.dark
                                          ? const Color(0xffFFCC63)
                                          : const Color(0xff8A5800))
                                    : colors.onSurfaceVariant,
                                onPressed: model.busy
                                    ? null
                                    : () async {
                                        final saved = await model
                                            .setFavoriteGroup(
                                              group.id,
                                              !favorites.contains(group.id),
                                            );
                                        if (!saved && context.mounted)
                                          showSaveError(context);
                                      },
                              ),
                            const Icon(LucideIcons.chevronRight, size: 18),
                          ],
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => GroupPage(model, group.id),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 16),
              sliver: SliverToBoxAdapter(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  children: [
                    TextButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => StudentsPage(model),
                        ),
                      ),
                      icon: const Icon(LucideIcons.users, size: 19),
                      label: Text(s.students),
                    ),
                    TextButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SubjectsPage(model),
                        ),
                      ),
                      icon: const Icon(LucideIcons.bookOpen, size: 19),
                      label: Text(s.subjects),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class GroupPage extends StatefulWidget {
  const GroupPage(this.model, this.groupId, {super.key});

  final JournalViewModel model;
  final int groupId;

  @override
  State<GroupPage> createState() => _GroupPageState();
}

class _GroupPageState extends State<GroupPage> {
  JournalViewModel get model => widget.model;
  int get groupId => widget.groupId;
  int _section = 0;
  String _studentQuery = '';

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final s = context.strings;
      final data = model.data!;
      final group = data.groups.where((item) => item.id == groupId).firstOrNull;
      if (group == null)
        return Scaffold(
          appBar: AppBar(),
          body: Center(child: Text(s.noGroups)),
        );
      final roster = data.rosters[groupId]!;
      final subjects = data.subjects.where(
        (item) => roster.subjectIds.contains(item.id),
      );
      final assignable = data.subjects
          .where((item) => item.isDemo == group.isDemo && !item.archived)
          .toList();
      return Scaffold(
        appBar: AppBar(
          title: Text(
            group.isDemo ? '${group.name} · ${s.demoLabel}' : group.name,
          ),
          actions: [
            IconButton(
              tooltip: s.editGroup,
              onPressed: model.busy
                  ? null
                  : () => editGroup(context, model, group),
              icon: const Icon(LucideIcons.pencil),
            ),
            IconButton(
              tooltip: s.recordActions,
              icon: const Icon(LucideIcons.ellipsisVertical),
              onPressed: model.busy
                  ? null
                  : () async {
                      await manageCatalogRecord(
                        context,
                        model,
                        CatalogRecord.group,
                        group.id,
                        group.name,
                        archived: group.archived,
                      );
                      if (context.mounted &&
                          !model.data!.rosters.containsKey(groupId)) {
                        Navigator.of(context).pop();
                      }
                    },
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          top: false,
          child: PageList(
            children: [
              Text(
                '${s.studentCount(roster.students.where((item) => !item.archived && !item.left).length)} · ${s.subjectCount(subjects.length)}',
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => JournalPage(
                        model: model,
                        groupId: groupId,
                        groupName: group.name,
                      ),
                    ),
                  ),
                  icon: const Icon(LucideIcons.table2),
                  label: Text(s.openJournal),
                ),
              ),
              const SizedBox(height: 8),
              if (group.archived) Text(s.archivedRecord),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => GroupSchedulePage(
                        model,
                        groupId,
                        s.groupSchedule,
                        archived: group.archived,
                      ),
                    ),
                  ),
                  icon: const Icon(LucideIcons.calendar),
                  label: Text(s.groupSchedule),
                ),
              ),
              const SizedBox(height: 8),
              JournalSegments<int>(
                options: [
                  (0, s.students),
                  (1, s.subjects),
                  (2, s.groupOverview),
                ],
                selected: _section,
                onSelected: (index) => setState(() => _section = index),
              ),
              const SizedBox(height: 12),
              if (_section == 2) ...[
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(LucideIcons.chartNoAxesColumnIncreasing),
                      label: Text(s.groupStatistics),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => GroupInsightsPage(
                            model: model,
                            group: groupId,
                            name: group.name,
                          ),
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(LucideIcons.flag),
                      label: Text(s.attention),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              StudentAttentionPage(model, groupId, group.name),
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(LucideIcons.fileCheck),
                      label: Text(s.termGrades),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => GroupInsightsPage(
                            model: model,
                            group: groupId,
                            name: group.name,
                            termGrades: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              if (_section == 1) ...[
                SectionTitle(s.subjects),
                if (subjects.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(s.noAssigned),
                  ),
                for (final subject in subjects)
                  _RecordCard(
                    icon: LucideIcons.bookOpen,
                    name: subject.name,
                    detail: subject.archived
                        ? s.archivedRecord
                        : s.assignSchedule,
                    editLabel: s.editSubject,
                    open: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => GroupSchedulePage(
                          model,
                          groupId,
                          subject.name,
                          subjectId: subject.id,
                          archived: group.archived || subject.archived,
                        ),
                      ),
                    ),
                    edit: () => editSubject(context, model, subject: subject),
                    manage: () => manageCatalogRecord(
                      context,
                      model,
                      CatalogRecord.subject,
                      subject.id,
                      subject.name,
                      archived: subject.archived,
                    ),
                  ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed:
                          model.busy || group.archived || assignable.isEmpty
                          ? null
                          : () => _chooseSubjects(context, assignable, roster),
                      icon: const Icon(Icons.checklist),
                      label: Text(s.assignSubjects),
                    ),
                    OutlinedButton.icon(
                      onPressed: model.busy || group.archived
                          ? null
                          : () => editSubject(context, model, groupId: groupId),
                      icon: const Icon(LucideIcons.plus),
                      label: Text(s.newSubject),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
              if (_section == 0) ...[
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (value) => setState(
                          () => _studentQuery = value.trim().toLowerCase(),
                        ),
                        decoration: InputDecoration(
                          labelText: s.findStudent,
                          prefixIcon: const Icon(LucideIcons.search),
                        ),
                      ),
                    ),
                    if (!group.archived) ...[
                      const SizedBox(width: 6),
                      IconButton.outlined(
                        tooltip: s.importStudents,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ImportStudentsPage(model, groupId),
                          ),
                        ),
                        icon: const Icon(LucideIcons.download, size: 20),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                if (roster.students.isEmpty)
                  EmptyCard(icon: LucideIcons.userRound, title: s.noStudents),
                for (final student in roster.students.where(
                  (item) => item.fullName.toLowerCase().contains(_studentQuery),
                ))
                  _RecordCard(
                    icon: LucideIcons.userRound,
                    name: student.fullName,
                    detail: [
                      if (student.archived)
                        s.archivedRecord
                      else if (student.left)
                        s.formerStudent,
                      if (student.note.isNotEmpty) student.note,
                    ].join(' · '),
                    manage: () => manageCatalogRecord(
                      context,
                      model,
                      CatalogRecord.student,
                      student.id,
                      student.fullName,
                      archived: student.archived,
                      currentGroup: student.left ? null : groupId,
                    ),
                    editLabel: s.editStudent,
                    open: () async {
                      final member = await model.teaching.memberForStudent(
                        groupId,
                        student.id,
                      );
                      if (member == null || !context.mounted) return;
                      final lesson = await Navigator.of(context).push<Lesson>(
                        MaterialPageRoute(
                          builder: (_) => StudentCardPage(
                            model: model,
                            member: member,
                            groupId: groupId,
                            groupName: group.name,
                            anchor: dayOnly(schoolNow()),
                          ),
                        ),
                      );
                      if (lesson == null || !context.mounted) return;
                      final subject = lesson.groups.firstWhere(
                        (item) => item.groupId == groupId,
                      );
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => JournalPage(
                            model: model,
                            groupId: groupId,
                            groupName: group.name,
                            subject: subject.subjectId,
                            focusLessonId: lesson.id,
                            focusMemberId: member.id,
                            focusDate: lesson.date,
                          ),
                        ),
                      );
                    },
                    edit: () => editStudent(context, model, groupId, student),
                  ),
              ],
            ],
          ),
        ),
        bottomNavigationBar: _section == 0 && !group.archived
            ? SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(16, 5, 16, 10),
                child: FilledButton.icon(
                  onPressed: model.busy
                      ? null
                      : () => editStudent(context, model, groupId),
                  icon: const Icon(LucideIcons.userRoundPlus),
                  label: Text(s.newStudent),
                ),
              )
            : null,
      );
    },
  );

  Future<void> _chooseSubjects(
    BuildContext context,
    List<Subject> subjects,
    GroupRoster roster,
  ) async {
    final selected = await showDialog<Set<int>>(
      context: context,
      builder: (context) => _SubjectPicker(subjects, roster.subjectIds),
    );
    if (selected == null) return;
    if (!await model.setSubjects(groupId, selected) && context.mounted) {
      showSaveError(context);
    }
  }
}

class SubjectsPage extends StatefulWidget {
  const SubjectsPage(this.model, {super.key});

  final JournalViewModel model;

  @override
  State<SubjectsPage> createState() => _SubjectsPageState();
}

class _SubjectsPageState extends State<SubjectsPage> {
  JournalViewModel get model => widget.model;
  bool _archived = false;
  String _query = '';

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final s = context.strings;
      final subjects = model.data!.subjects
          .where(
            (subject) =>
                subject.archived == _archived &&
                subject.name.toLowerCase().contains(_query),
          )
          .toList();
      return Scaffold(
        appBar: AppBar(
          title: Text(s.subjects),
          actions: [
            IconButton(
              tooltip: s.newSubject,
              onPressed: model.busy ? null : () => editSubject(context, model),
              icon: const Icon(LucideIcons.plus),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: PageList(
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: s.subjectSearchHint,
                  prefixIcon: const Icon(LucideIcons.search),
                ),
                onChanged: (value) =>
                    setState(() => _query = value.trim().toLowerCase()),
              ),
              const SizedBox(height: 6),
              JournalSegments<bool>(
                options: [
                  (false, s.activeCatalog),
                  (true, s.groupFilterArchive),
                ],
                selected: _archived,
                onSelected: (value) => setState(() => _archived = value),
              ),
              const SizedBox(height: 8),
              if (subjects.isEmpty)
                EmptyCard(
                  icon: LucideIcons.bookOpen,
                  title: _archived
                      ? s.emptySubjectArchive
                      : _query.isEmpty
                      ? s.noSubjects
                      : s.noMatch,
                  description: _archived || _query.isNotEmpty
                      ? null
                      : s.subjectsHint,
                ),
              for (final subject in subjects)
                _RecordCard(
                  icon: LucideIcons.bookOpen,
                  name: subject.isDemo
                      ? '${subject.name} · ${s.demoLabel}'
                      : subject.name,
                  editLabel: s.editSubject,
                  detail: subject.archived
                      ? s.archivedRecord
                      : s.subjectGroupCount(
                          model.data!.rosters.values
                              .where(
                                (roster) =>
                                    roster.subjectIds.contains(subject.id),
                              )
                              .length,
                        ),
                  manage: () => manageCatalogRecord(
                    context,
                    model,
                    CatalogRecord.subject,
                    subject.id,
                    subject.name,
                    archived: subject.archived,
                  ),
                  open: () => showDialog<void>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(subject.name),
                      content: Text(
                        model.data!.groups
                            .where(
                              (group) => model
                                  .data!
                                  .rosters[group.id]!
                                  .subjectIds
                                  .contains(subject.id),
                            )
                            .map((group) => group.name)
                            .join(', '),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(s.close),
                        ),
                      ],
                    ),
                  ),
                  edit: () => editSubject(context, model, subject: subject),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class StudentsPage extends StatelessWidget {
  const StudentsPage(this.model, {super.key});
  final JournalViewModel model;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final s = context.strings;
      final data = model.data!;
      return Scaffold(
        appBar: AppBar(title: Text(s.studentDirectory)),
        body: SafeArea(
          child: PageList(
            children: [
              if (data.students.isEmpty) Text(s.noStudents),
              for (final student in data.students)
                _RecordCard(
                  icon: LucideIcons.userRound,
                  name: student.fullName,
                  detail: student.archived ? s.archivedRecord : null,
                  editLabel: s.editStudent,
                  edit: () => editStudent(context, model, null, student),
                  manage: () => manageCatalogRecord(
                    context,
                    model,
                    CatalogRecord.student,
                    student.id,
                    student.fullName,
                    archived: student.archived,
                  ),
                  open: () {
                    final navigator = Navigator.of(context);
                    showDialog<void>(
                      context: context,
                      builder: (context) => AlertDialog(
                        scrollable: true,
                        title: Text(student.fullName),
                        content: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            StudentPhotoCard(model, student.id),
                            StudentContactsButton(model, student.id),
                            if (student.note.isNotEmpty) Text(student.note),
                            for (final group in data.groups.where(
                              (group) => data.rosters[group.id]!.students.any(
                                (item) => item.id == student.id,
                              ),
                            ))
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  navigator.push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          GroupPage(model, group.id),
                                    ),
                                  );
                                },
                                child: Text(group.name),
                              ),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(s.close),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.icon,
    required this.name,
    this.detail,
    required this.editLabel,
    required this.edit,
    this.open,
    this.manage,
  });

  final IconData icon;
  final String name;
  final String? detail;
  final String editLabel;
  final VoidCallback edit;
  final VoidCallback? open;
  final VoidCallback? manage;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(icon),
        title: Text(name),
        subtitle: detail == null ? null : Text(detail!),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: editLabel,
              onPressed: edit,
              icon: const Icon(LucideIcons.pencil),
            ),
            if (manage != null)
              IconButton(
                tooltip: context.strings.recordActions,
                onPressed: manage,
                icon: const Icon(LucideIcons.ellipsisVertical),
              ),
          ],
        ),
        onTap: open ?? edit,
      ),
    ),
  );
}

class _SubjectPicker extends StatefulWidget {
  const _SubjectPicker(this.subjects, this.initial);

  final List<Subject> subjects;
  final Set<int> initial;

  @override
  State<_SubjectPicker> createState() => _SubjectPickerState();
}

class _SubjectPickerState extends State<_SubjectPicker> {
  late final Set<int> _selected = {...widget.initial};

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return AlertDialog(
      title: Text(s.assignSubjects),
      content: SizedBox(
        width: 420,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: widget.subjects.length,
          itemBuilder: (context, index) {
            final subject = widget.subjects[index];
            return CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(subject.name),
              value: _selected.contains(subject.id),
              onChanged: (value) => setState(() {
                if (value == true) {
                  _selected.add(subject.id);
                } else {
                  _selected.remove(subject.id);
                }
              }),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _selected),
          child: Text(s.save),
        ),
      ],
    );
  }
}
