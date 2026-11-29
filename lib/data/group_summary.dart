import 'teaching_models.dart';

class GroupSummary {
  const GroupSummary(
    this.lessons,
    this.possibleVisits,
    this.visits,
    this.scales,
    this.gradeCounts,
    this.recent,
  );

  final int lessons;
  final int possibleVisits;
  final int visits;
  final Map<int, ({int count, double mean})> scales;

  final Map<int, Map<int, int>> gradeCounts;
  final List<Lesson> recent;

  int get missed => possibleVisits - visits;

  factory GroupSummary.fromSheet(JournalSheet sheet, DateTime today) {
    final completed = sheet.lessons.where(
      (lesson) =>
          lesson.status == LessonStatus.held &&
          !lesson.canceled &&
          !lesson.date.isAfter(dayOnly(today)),
    );
    var lessons = 0;
    var possibleVisits = 0;
    var visits = 0;
    final totals = <int, (int, int, int)>{};
    final gradeCounts = <int, Map<int, int>>{};
    final recent = completed.toList()
      ..sort((a, b) {
        final dates = b.date.compareTo(a.date);
        return dates != 0 ? dates : b.time.start.compareTo(a.time.start);
      });
    for (final lesson in recent) {
      lessons++;
      for (final member in sheet.members) {
        if (!member.includes(lesson.date)) continue;
        possibleVisits++;
        final entry = sheet.entries[(lesson.id, member.id)];
        if (entry?.absent == true) continue;
        visits++;
        for (final grade in entry?.grades ?? const <Grade>[]) {
          final scale = gradeCounts.putIfAbsent(grade.scale, () => {});
          scale.update(grade.value, (count) => count + 1, ifAbsent: () => 1);
          final (total, count, weights) = totals[grade.scale] ?? (0, 0, 0);
          totals[grade.scale] = (
            total + grade.value * grade.weight,
            count + 1,
            weights + grade.weight,
          );
        }
      }
    }
    return GroupSummary(
      lessons,
      possibleVisits,
      visits,
      {
        for (final MapEntry(key: scale, value: (total, count, weights))
            in totals.entries)
          scale: (count: count, mean: total / weights),
      },
      gradeCounts,
      recent.take(3).toList(),
    );
  }
}
