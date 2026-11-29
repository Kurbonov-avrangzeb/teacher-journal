// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/teaching_models.dart';
import 'components.dart';
import 'journal_view_model.dart';
import 'teaching_content.dart';

class LessonDetailsPage extends StatefulWidget {
  const LessonDetailsPage(this.model, this.lesson, {super.key});
  final JournalViewModel model;
  final Lesson lesson;

  @override
  State<LessonDetailsPage> createState() => _LessonDetailsPageState();
}

class _LessonDetailsPageState extends State<LessonDetailsPage> {
  late final _topic = TextEditingController(text: widget.lesson.details.topic);
  late final _homework = TextEditingController(
    text: widget.lesson.details.homework,
  );
  late DateTime? _due = widget.lesson.details.dueOn;
  bool _busy = false;

  @override
  void dispose() {
    _topic.dispose();
    _homework.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.lessonDetails)),
      body: SafeArea(
        child: PageList(
          children: [
            Text(
              '${widget.lesson.groupNames} · ${shortDate(widget.lesson.date)}',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _topic,
              maxLength: 300,
              maxLines: 3,
              decoration: InputDecoration(labelText: s.lessonTopic),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _busy
                    ? null
                    : () async {
                        final topic = await widget.model.teaching.previousTopic(
                          widget.lesson.id,
                        );
                        if (!context.mounted) return;
                        if (topic != null) {
                          _topic.text = topic;
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(s.noPriorTopic)),
                          );
                        }
                      },
                icon: const Icon(LucideIcons.history),
                label: Text(s.copyPriorTopic),
              ),
            ),
            TextField(
              controller: _homework,
              maxLength: 300,
              maxLines: 4,
              decoration: InputDecoration(labelText: s.lessonHomework),
            ),
            Wrap(
              children: [
                OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () async {
                          final date = await pickDay(
                            context,
                            _due ?? widget.lesson.date,
                          );
                          if (date != null && mounted)
                            setState(() => _due = date);
                        },
                  icon: const Icon(Icons.event),
                  label: Text(
                    _due == null
                        ? s.homeworkDue
                        : '${s.homeworkDue} · ${fullDate(_due!)}',
                  ),
                ),
                if (_due != null)
                  IconButton(
                    tooltip: s.close,
                    onPressed: _busy ? null : () => setState(() => _due = null),
                    icon: const Icon(Icons.clear),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy
                  ? null
                  : () async {
                      setState(() => _busy = true);
                      final details = LessonDetails(
                        topic: _topic.text.trim(),
                        homework: _homework.text.trim(),
                        dueOn: _due,
                      );
                      final ok = await widget.model.updateTeaching(
                        (db) => db.saveLessonDetails(widget.lesson.id, details),
                      );
                      if (!context.mounted) return;
                      if (ok) {
                        Navigator.pop(context);
                      } else {
                        setState(() => _busy = false);
                        showSaveError(context);
                      }
                    },
              child: Text(s.save),
            ),
          ],
        ),
      ),
    );
  }
}

class LessonTopicSearchPage extends StatefulWidget {
  const LessonTopicSearchPage(this.model, this.open, {super.key});
  final JournalViewModel model;
  final Future<void> Function(BuildContext, Lesson) open;

  @override
  State<LessonTopicSearchPage> createState() => _LessonTopicSearchPageState();
}

class _LessonTopicSearchPageState extends State<LessonTopicSearchPage> {
  String _query = '';
  late Future<List<(int, DateTime, String)>> _results = widget.model.teaching
      .findLessonTopics(_query);

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.topicSearch)),
      body: SafeArea(
        child: FutureBuilder(
          future: _results,
          builder: (context, snapshot) => PageList(
            children: [
              TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(LucideIcons.search),
                  labelText: s.lessonTopic,
                ),
                onChanged: (value) => setState(() {
                  _query = value;
                  _results = widget.model.teaching.findLessonTopics(_query);
                }),
              ),
              if (snapshot.connectionState == ConnectionState.waiting)
                const LinearProgressIndicator()
              else if (snapshot.hasError)
                Text(s.loadError)
              else if (snapshot.data?.isEmpty ?? true)
                Text(s.noMatch)
              else
                for (final (id, date, topic) in snapshot.data!)
                  ListTile(
                    title: Text(topic),
                    subtitle: Text(fullDate(date)),
                    trailing: const Icon(LucideIcons.chevronRight),
                    onTap: () async {
                      final lessons = await widget.model.teaching.lessons(
                        DateRange(date, date),
                      );
                      final lesson = lessons
                          .where((item) => item.id == id)
                          .firstOrNull;
                      if (lesson != null && context.mounted) {
                        await widget.open(context, lesson);
                        if (mounted)
                          setState(
                            () => _results = widget.model.teaching
                                .findLessonTopics(_query),
                          );
                      }
                    },
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
