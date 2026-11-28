import 'teaching_models.dart';

class StudentSummary {
  const StudentSummary(this.attended, this.held, this.averages);

  final int attended;
  final int held;
  final Map<int, double> averages;

  int get missed => held - attended;

  static StudentSummary fromSheet(
    JournalSheet sheet,
    JournalMember member,
    DateTime today,
  ) {
    var attended = 0;
    var held = 0;
    final totals = <int, (int, int)>{};
    for (final lesson in sheet.lessons) {
      if (lesson.status != LessonStatus.held ||
          lesson.canceled ||
          lesson.date.isAfter(dayOnly(today)) ||
          !member.includes(lesson.date)) {
        continue;
      }
      held++;
      final entry = sheet.entries[(lesson.id, member.id)];
      if (entry?.absent == true) continue;
      attended++;
      for (final grade in entry?.grades ?? <Grade>[]) {
        final (sum, count) = totals[grade.scale] ?? (0, 0);
        totals[grade.scale] = (sum + grade.value, count + 1);
      }
    }
    return StudentSummary(attended, held, {
      for (final MapEntry(key: scale, value: (sum, count)) in totals.entries)
        scale: sum / count,
    });
  }
}
