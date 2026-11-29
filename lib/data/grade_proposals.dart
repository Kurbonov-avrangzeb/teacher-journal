import 'teaching_models.dart';

typedef GradeProposal = ({Grade grade, double mean, int count});

GradeProposal? gradeProposal(Iterable<Grade> grades, int scale, int roundAt) {
  var total = 0;
  var weights = 0;
  var count = 0;
  for (final grade in grades.where((item) => item.scale == scale)) {
    total += grade.value * grade.weight;
    weights += grade.weight;
    count++;
  }
  if (weights == 0) return null;
  final roundUp = (total % weights) * 100 >= roundAt * weights;
  final value = (total ~/ weights + (roundUp ? 1 : 0)).clamp(
    scale == 5 ? 1 : 0,
    scale,
  );
  return (grade: Grade(value, scale), mean: total / weights, count: count);
}
