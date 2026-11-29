DateTime schoolNow() => DateTime.now().toUtc().add(const Duration(hours: 5));

DateTime dayOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);
DateTime shiftDay(DateTime value, int count) =>
    DateTime(value.year, value.month, value.day + count);

String dateKey(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-'
    '${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';

String minuteLabel(int value) =>
    '${(value ~/ 60).toString().padLeft(2, '0')}:${(value % 60).toString().padLeft(2, '0')}';

class DateRange {
  const DateRange(this.start, this.end);

  final DateTime start;
  final DateTime end;

  static DateRange academic(DateTime date) {
    final year = date.month >= 9 ? date.year : date.year - 1;
    return DateRange(DateTime(year, 9, 1), DateTime(year + 1, 8, 31));
  }
}

class CalendarException {
  const CalendarException(this.id, this.range, this.title);

  final int id;
  final DateRange range;
  final String title;
}

class AcademicPeriod {
  const AcademicPeriod(this.id, this.range, this.title);

  final int id;
  final DateRange range;
  final String title;
}

class CalendarConfig {
  const CalendarConfig(
    this.year,
    this.days,
    this.exceptions,
    this.bells,
    this.periods,
  );

  final DateRange year;
  final Set<int> days;
  final List<CalendarException> exceptions;
  final List<LessonTime> bells;
  final List<AcademicPeriod> periods;
}

class LessonTime {
  const LessonTime(this.number, this.start, this.end);

  final int number;
  final int start;
  final int end;

  String get label => '${minuteLabel(start)}–${minuteLabel(end)}';
}

class TeachingGroup {
  const TeachingGroup({
    required this.id,
    required this.groupId,
    required this.subjectId,
    required this.groupName,
    required this.subjectName,
    required this.scale,
    required this.isDemo,
    this.isActive = true,
  });

  final int id;
  final int groupId;
  final int subjectId;
  final String groupName;
  final String subjectName;
  final int scale;
  final bool isDemo;
  final bool isActive;
}

class ScheduleRule {
  const ScheduleRule(
    this.id,
    this.weekday,
    this.range,
    this.time,
    this.room,
    this.groups,
  );

  final int id;
  final int weekday;
  final DateRange range;
  final LessonTime time;
  final String room;
  final List<TeachingGroup> groups;
}

enum LessonStatus { planned, held, canceled }

enum LessonMark { none, plus, minus, text }

enum QuestionStatus { none, open, closed }

class LessonDetails {
  const LessonDetails({this.topic = '', this.homework = '', this.dueOn});
  final String topic;
  final String homework;
  final DateTime? dueOn;
  bool get isEmpty => topic.isEmpty && homework.isEmpty && dueOn == null;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.originalDate,
    required this.date,
    required this.time,
    required this.room,
    required this.status,
    required this.groups,
    this.ruleId,
    this.holiday,
    this.archived = false,
    this.details = const LessonDetails(),
  });

  final int id;
  final int? ruleId;
  final DateTime originalDate;
  final DateTime date;
  final LessonTime time;
  final String room;
  final LessonStatus status;
  final List<TeachingGroup> groups;
  final String? holiday;
  final bool archived;
  final LessonDetails details;

  bool get canceled => status == LessonStatus.canceled || holiday != null;
  String get subjects =>
      groups.map((item) => item.subjectName).toSet().join(', ');
  String get groupNames =>
      groups.map((item) => item.groupName).toSet().join(', ');
}

class Grade {
  const Grade(
    this.value,
    this.scale, {
    this.comment = '',
    this.workType,
    this.weight = 1,
  });

  final int value;
  final int scale;
  final String comment;
  final String? workType;
  final int weight;
}

class JournalEntry {
  const JournalEntry({
    this.grades = const [],
    this.absent = false,
    this.mark = LessonMark.none,
    this.text = '',
    this.question = QuestionStatus.none,
    this.questionText = '',
    this.comment = '',
  });

  final List<Grade> grades;
  final bool absent;
  final LessonMark mark;
  final String text;
  final QuestionStatus question;
  final String questionText;
  final String comment;

  bool get hasComment =>
      comment.isNotEmpty || grades.any((grade) => grade.comment.isNotEmpty);
  bool get isEmpty =>
      grades.isEmpty &&
      !absent &&
      mark == LessonMark.none &&
      question == QuestionStatus.none &&
      !hasComment;

  String label(String absence) => [
    if (absent) absence,
    if (grades.isNotEmpty) grades.map((grade) => grade.value).join(' / '),
    if (question == QuestionStatus.open) '•',
    if (mark == LessonMark.plus) '+',
    if (mark == LessonMark.minus) '−',
    if (mark == LessonMark.text) text,
  ].join(' ');

  JournalEntry copyWith({
    List<Grade>? grades,
    bool? absent,
    LessonMark? mark,
    String? text,
    QuestionStatus? question,
    String? questionText,
    String? comment,
  }) => JournalEntry(
    grades: grades ?? this.grades,
    absent: absent ?? this.absent,
    mark: mark ?? this.mark,
    text: text ?? this.text,
    question: question ?? this.question,
    questionText: questionText ?? this.questionText,
    comment: comment ?? this.comment,
  );
}

class JournalMember {
  const JournalMember(
    this.id,
    this.studentId,
    this.name,
    this.note,
    this.joined,
    this.left,
  );

  final int id;
  final int studentId;
  final String name;
  final String note;
  final DateTime? joined;
  final DateTime? left;

  bool includes(DateTime date) =>
      (joined == null || !date.isBefore(joined!)) &&
      (left == null || !date.isAfter(left!));
}

class JournalSheet {
  const JournalSheet(
    this.members,
    this.lessons,
    this.entries,
    this.subjects,
    this.nearest,
  );

  final List<JournalMember> members;
  final List<Lesson> lessons;
  final Map<(int, int), JournalEntry> entries;
  final List<TeachingGroup> subjects;
  final Lesson? nearest;
}
