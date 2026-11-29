import 'package:sqflite/sqflite.dart';

import 'models.dart';

String searchText(String value) =>
    value.trim().toLowerCase().replaceAll('ё', 'е');

enum SearchKind { student, group, subject, topic, comment }

class SearchHit {
  const SearchHit(
    this.kind,
    this.id,
    this.title, {
    this.subtitle = '',
    this.date,
    this.group,
    this.subject,
    this.member,
  });
  final SearchKind kind;
  final int id;
  final String title, subtitle;
  final DateTime? date;
  final int? group, subject, member;
}

class JournalSearch {
  const JournalSearch(this._db);
  final Database _db;

  Future<List<SearchHit>> find(JournalData catalog, String query) async {
    final needle = searchText(query);
    if (needle.isEmpty) return [];
    bool matches(String value) => searchText(value).contains(needle);
    final catalogHits = [
      for (final student in catalog.students)
        if (matches('${student.fullName} ${student.note}'))
          SearchHit(
            SearchKind.student,
            student.id,
            student.fullName,
            subtitle: student.note,
          ),
      for (final group in catalog.groups)
        if (matches(group.name))
          SearchHit(SearchKind.group, group.id, group.name),
      for (final subject in catalog.subjects)
        if (matches(subject.name))
          SearchHit(SearchKind.subject, subject.id, subject.name),
    ];
    final rows = await _db.rawQuery("""
      SELECT l.id, l.lesson_date, t.topic AS text, NULL AS member, NULL AS group_id, NULL AS subject_id
        FROM lesson_topics t JOIN lessons l ON l.id = t.lesson_id WHERE t.topic <> ''
      UNION ALL
      SELECT l.id, l.lesson_date, c.text, m.id, m.group_id,
        (SELECT gs.subject_id FROM lesson_groups lg JOIN group_subjects gs ON gs.id = lg.group_subject_id
          WHERE lg.lesson_id = c.lesson_id AND gs.group_id = m.group_id LIMIT 1)
      FROM (
        SELECT lesson_id, membership_id, comment AS text FROM journal_entries WHERE comment <> ''
        UNION SELECT lesson_id, membership_id, question_text FROM journal_entries WHERE question_text <> ''
        UNION SELECT lesson_id, membership_id, comment FROM grades WHERE comment <> ''
      ) c JOIN lessons l ON l.id = c.lesson_id JOIN memberships m ON m.id = c.membership_id
      ORDER BY lesson_date DESC
    """);
    final recordHits = rows
        .where((row) => matches(row['text'] as String))
        .map(
          (row) => SearchHit(
            row['member'] == null ? SearchKind.topic : SearchKind.comment,
            row['id'] as int,
            row['text'] as String,
            date: DateTime.parse(row['lesson_date'] as String),
            group: row['group_id'] as int?,
            subject: row['subject_id'] as int?,
            member: row['member'] as int?,
          ),
        );
    final results = [...catalogHits, ...recordHits];
    return [
      for (final kind in SearchKind.values)
        ...results.where((hit) => hit.kind == kind).take(35),
    ];
  }
}
