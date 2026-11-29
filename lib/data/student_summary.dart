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
    final totals = <int, (int, int, int)>{};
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
        final (sum, count, weights) = totals[grade.scale] ?? (0, 0, 0);
        totals[grade.scale] = (
          sum + grade.value * grade.weight,
          count + 1,
          weights + grade.weight,
        );
      }
    }
    return StudentSummary(attended, held, {
      for (final MapEntry(key: scale, value: (sum, _, weights))
          in totals.entries)
        scale: sum / weights,
    });
  }
}
