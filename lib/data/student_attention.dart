import 'grade_proposals.dart';
import 'teaching_models.dart';

enum AttentionRule { drop, absences, questions, noGrades }

Map<int, Set<AttentionRule>> studentAttention(
  JournalSheet sheet,
  DateTime today,
  DateRange range,
  Map<AttentionRule, bool> enabled, {
  required int dropTenths,
  required int absenceCount,
  required int questionCount,
}) {
  final day = dayOnly(today);
  final held =
      sheet.lessons
          .where(
            (lesson) =>
                lesson.status == LessonStatus.held &&
                !lesson.canceled &&
                !lesson.date.isAfter(day),
          )
          .toList()
        ..sort((a, b) {
          final date = a.date.compareTo(b.date);
          return date != 0 ? date : a.time.start.compareTo(b.time.start);
        });
  final recentStart = shiftDay(day, -13);
  final previousStart = shiftDay(day, -27);
  final result = <int, Set<AttentionRule>>{};
  for (final member in sheet.members) {
    if (!member.includes(day)) continue;
    final recent = <Grade>[];
    final previous = <Grade>[];
    var trailingAbsences = 0;
    var lessonsWithoutQuestion = 0;
    var hasGradeInRange = false;
    var hasLessonInRange = false;
    for (final lesson in held.where((item) => member.includes(item.date))) {
      final entry = sheet.entries[(lesson.id, member.id)];
      final inRange =
          !lesson.date.isBefore(range.start) && !lesson.date.isAfter(range.end);
      if (inRange) hasLessonInRange = true;
      if (entry?.absent == true) {
        trailingAbsences++;
        continue;
      }
      trailingAbsences = 0;
      lessonsWithoutQuestion = entry?.question == QuestionStatus.closed
          ? 0
          : lessonsWithoutQuestion + 1;
      final grades = entry?.grades ?? const <Grade>[];
      if (inRange && grades.isNotEmpty) hasGradeInRange = true;
      if (!lesson.date.isBefore(recentStart)) {
        recent.addAll(grades);
      } else if (!lesson.date.isBefore(previousStart)) {
        previous.addAll(grades);
      }
    }
    final dropped = [5, 100].any((scale) {
      final before = gradeProposal(previous, scale, 50)?.mean;
      final after = gradeProposal(recent, scale, 50)?.mean;
      return before != null &&
          after != null &&
          (before - after) * 10 > dropTenths + 1e-9;
    });
    final flags = {
      if (enabled[AttentionRule.drop] == true && dropped) AttentionRule.drop,
      if (enabled[AttentionRule.absences] == true &&
          trailingAbsences >= absenceCount)
        AttentionRule.absences,
      if (enabled[AttentionRule.questions] == true &&
          lessonsWithoutQuestion > questionCount)
        AttentionRule.questions,
      if (enabled[AttentionRule.noGrades] == true &&
          hasLessonInRange &&
          !hasGradeInRange)
        AttentionRule.noGrades,
    };
    if (flags.isNotEmpty) result[member.id] = flags;
  }
  return result;
}
