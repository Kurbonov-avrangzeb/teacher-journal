// Android builds use the Material widgets bundled with the Flutter SDK.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/teaching_models.dart';
import 'components.dart';
import 'editors.dart';
import 'journal_page.dart';
import 'journal_view_model.dart';

class GroupsPage extends StatefulWidget {
  const GroupsPage(this.model, {super.key});

  final JournalViewModel model;

  @override
  State<GroupsPage> createState() => _GroupsPageState();
}

class _GroupsPageState extends State<GroupsPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final model = widget.model;
    final data = model.data!;
    final groups = data.groups
        .where((g) => g.name.toLowerCase().contains(_query))
        .toList();
    return LayoutBuilder(
      builder: (context, bounds) {
        final gutter = bounds.maxWidth > 880
            ? (bounds.maxWidth - 816) / 2
            : 20.0;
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
                        labelText: s.findGroup,
                        prefixIcon: const Icon(Icons.search),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: model.busy
                              ? null
                              : () => editGroup(context, model),
                          icon: const Icon(Icons.add),
                          label: Text(s.newGroup),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SubjectsPage(model),
                            ),
                          ),
                          icon: const Icon(Icons.menu_book_outlined),
                          label: Text(s.subjectCatalog),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SectionTitle(s.groupCatalog),
                    if (groups.isEmpty)
                      EmptyCard(
                        icon: Icons.groups_outlined,
                        title: data.groups.isEmpty ? s.noGroups : s.noMatch,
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
                  final subjects = data.subjects.where(
                    (item) => roster.subjectIds.contains(item.id),
                  );
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: const Icon(Icons.groups_outlined),
                        title: Text(
                          group.isDemo
                              ? '${group.name} · ${s.demoLabel}'
                              : group.name,
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            [
                              '${s.studentCount(roster.students.length)} · ${s.subjectCount(roster.subjectIds.length)}',
                              if (subjects.isNotEmpty)
                                subjects.map((item) => item.name).join(', '),
                            ].join('\n'),
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right),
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
          ],
        );
      },
    );
  }
}

class GroupPage extends StatelessWidget {
  const GroupPage(this.model, this.groupId, {super.key});

  final JournalViewModel model;
  final int groupId;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final s = context.strings;
      final data = model.data!;
      final group = data.groups.firstWhere((item) => item.id == groupId);
      final roster = data.rosters[groupId]!;
      final subjects = data.subjects.where(
        (item) => roster.subjectIds.contains(item.id),
      );
      final assignable = data.subjects
          .where((item) => item.isDemo == group.isDemo)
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
              icon: const Icon(Icons.edit_outlined),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          top: false,
          child: PageList(
            children: [
              Align(
                alignment: Alignment.centerLeft,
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
                  icon: const Icon(Icons.table_chart_outlined),
                  label: Text(s.openJournal),
                ),
              ),
              const SizedBox(height: 16),
              SectionTitle(s.subjects),
              if (subjects.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(s.noAssigned),
                ),
              for (final subject in subjects)
                _RecordCard(
                  icon: Icons.menu_book_outlined,
                  name: subject.name,
                  editLabel: s.editSubject,
                  edit: () => editSubject(context, model, subject: subject),
                ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: model.busy || assignable.isEmpty
                        ? null
                        : () => _chooseSubjects(context, assignable, roster),
                    icon: const Icon(Icons.checklist),
                    label: Text(s.assignSubjects),
                  ),
                  OutlinedButton.icon(
                    onPressed: model.busy
                        ? null
                        : () => editSubject(context, model, groupId: groupId),
                    icon: const Icon(Icons.add),
                    label: Text(s.newSubject),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SectionTitle(s.students),
              if (roster.students.isEmpty)
                EmptyCard(icon: Icons.person_outline, title: s.noStudents),
              for (final student in roster.students)
                _RecordCard(
                  icon: Icons.person_outline,
                  name: student.fullName,
                  detail: student.note.isEmpty ? null : student.note,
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
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  onPressed: model.busy
                      ? null
                      : () => editStudent(context, model, groupId),
                  icon: const Icon(Icons.person_add_outlined),
                  label: Text(s.newStudent),
                ),
              ),
            ],
          ),
        ),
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

class SubjectsPage extends StatelessWidget {
  const SubjectsPage(this.model, {super.key});

  final JournalViewModel model;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final s = context.strings;
      final subjects = model.data!.subjects;
      return Scaffold(
        appBar: AppBar(title: Text(s.subjectCatalog)),
        body: SafeArea(
          top: false,
          child: PageList(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  onPressed: model.busy
                      ? null
                      : () => editSubject(context, model),
                  icon: const Icon(Icons.add),
                  label: Text(s.newSubject),
                ),
              ),
              const SizedBox(height: 16),
              if (subjects.isEmpty)
                EmptyCard(
                  icon: Icons.menu_book_outlined,
                  title: s.noSubjects,
                  description: s.subjectsHint,
                ),
              for (final subject in subjects)
                _RecordCard(
                  icon: Icons.menu_book_outlined,
                  name: subject.isDemo
                      ? '${subject.name} · ${s.demoLabel}'
                      : subject.name,
                  editLabel: s.editSubject,
                  edit: () => editSubject(context, model, subject: subject),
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
  });

  final IconData icon;
  final String name;
  final String? detail;
  final String editLabel;
  final VoidCallback edit;
  final VoidCallback? open;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(icon),
        title: Text(name),
        subtitle: detail == null ? null : Text(detail!),
        trailing: IconButton(
          tooltip: editLabel,
          onPressed: edit,
          icon: const Icon(Icons.edit_outlined),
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
