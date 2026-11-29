// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/journal_search.dart';
import '../data/teaching_models.dart';
import 'components.dart';
import 'groups.dart';
import 'journal_page.dart';
import 'journal_view_model.dart';
import 'overview.dart';
import 'student_contacts_page.dart';
import 'student_photo_card.dart';
import 'teaching_content.dart';

class GlobalSearchPage extends StatefulWidget {
  const GlobalSearchPage(this.model, {super.key});
  final JournalViewModel model;

  @override
  State<GlobalSearchPage> createState() => _GlobalSearchPageState();
}

class _GlobalSearchPageState extends State<GlobalSearchPage> {
  Future<List<SearchHit>>? _results;

  Future<void> _open(SearchHit hit) async {
    final model = widget.model;
    final data = model.data!;
    final navigator = Navigator.of(context);
    switch (hit.kind) {
      case SearchKind.group:
        await navigator.push(
          MaterialPageRoute<void>(builder: (_) => GroupPage(model, hit.id)),
        );
      case SearchKind.student:
        final student = data.students.firstWhere((item) => item.id == hit.id);
        final group = data.groups
            .where(
              (item) => data.rosters[item.id]!.students.any(
                (m) => m.id == student.id,
              ),
            )
            .firstOrNull;
        final member = group == null
            ? null
            : await model.teaching.memberForStudent(group.id, student.id);
        if (!mounted) return;
        if (member != null && group != null) {
          await navigator.push(
            MaterialPageRoute<Lesson>(
              builder: (_) => StudentCardPage(
                model: model,
                member: member,
                groupId: group.id,
                groupName: group.name,
                anchor: schoolNow(),
              ),
            ),
          );
        } else {
          await showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(student.fullName),
              scrollable: true,
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (student.note.isNotEmpty) Text(student.note),
                  StudentPhotoCard(model, student.id),
                  StudentContactsButton(model, student.id),
                ],
              ),
            ),
          );
        }
      case SearchKind.subject:
        await showDialog<void>(
          context: context,
          builder: (context) => SimpleDialog(
            title: Text(hit.title),
            children: [
              for (final group in data.groups.where(
                (item) => data.rosters[item.id]!.subjectIds.contains(hit.id),
              ))
                SimpleDialogOption(
                  onPressed: () {
                    Navigator.pop(context);
                    navigator.push(
                      MaterialPageRoute<void>(
                        builder: (_) => JournalPage(
                          model: model,
                          groupId: group.id,
                          groupName: group.name,
                          subject: hit.id,
                        ),
                      ),
                    );
                  },
                  child: Text(group.name),
                ),
            ],
          ),
        );
      case SearchKind.topic:
        final date = hit.date!;
        final lessons = await model.teaching.lessons(DateRange(date, date));
        final lesson = lessons.where((item) => item.id == hit.id).firstOrNull;
        if (mounted && lesson != null) await showLesson(context, model, lesson);
      case SearchKind.comment:
        final group = data.groups
            .where((item) => item.id == hit.group)
            .firstOrNull;
        if (group == null) return;
        await navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => JournalPage(
              model: model,
              groupId: group.id,
              groupName: group.name,
              subject: hit.subject,
              focusLessonId: hit.id,
              focusMemberId: hit.member,
              focusDate: hit.date,
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.globalSearch)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                autofocus: true,
                decoration: InputDecoration(
                  labelText: s.globalSearch,
                  prefixIcon: const Icon(LucideIcons.search),
                ),
                onChanged: (value) => setState(
                  () => _results = value.trim().isEmpty
                      ? null
                      : widget.model.search(value),
                ),
              ),
            ),
            if (_results != null)
              Expanded(
                child: FutureBuilder(
                  future: _results,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting)
                      return const Center(child: CircularProgressIndicator());
                    if (snapshot.hasError)
                      return Center(child: Text(s.loadError));
                    final hits = snapshot.data ?? [];
                    if (hits.isEmpty) return Center(child: Text(s.noMatch));
                    return ListView.builder(
                      itemCount: hits.length,
                      itemBuilder: (context, index) {
                        final hit = hits[index];
                        return ListTile(
                          leading: Icon(switch (hit.kind) {
                            SearchKind.student => LucideIcons.userRound,
                            SearchKind.group => LucideIcons.users,
                            SearchKind.subject => LucideIcons.bookOpen,
                            SearchKind.topic => LucideIcons.calendarDays,
                            SearchKind.comment => LucideIcons.messageSquare,
                          }),
                          title: Text(
                            hit.title,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: hit.date == null
                              ? (hit.subtitle.isEmpty
                                    ? null
                                    : Text(
                                        hit.subtitle,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ))
                              : Text(fullDate(hit.date!)),
                          onTap: () => _open(hit),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
