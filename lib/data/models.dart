import 'personalization.dart';

enum JournalTheme { system, light, dark }

class JournalSettings {
  const JournalSettings({
    this.language = 'ru',
    this.theme = JournalTheme.system,
    this.reminderMinutes,
    this.journal = const JournalAppearance(),
    this.personalization = const Personalization(),
    this.favoriteGroups = const {},
    this.commentTemplates,
    this.termRoundAt = 50,
    this.termMinimum = 3,
  });

  final String language;
  final JournalTheme theme;
  final int? reminderMinutes;
  final JournalAppearance journal;
  final Personalization personalization;
  final Set<int> favoriteGroups;
  final List<String>? commentTemplates;
  final int termRoundAt, termMinimum;
}

enum JournalDensity { compact, normal, spacious }

class JournalAppearance {
  const JournalAppearance({
    this.cellWidth = 92,
    this.nameWidth = 136,
    this.rowHeight = 48,
    this.gradeSize = 16,
    this.nameSize = 14,
    this.dateSize = 12,
    this.serif = false,
    this.density = JournalDensity.normal,
    this.gridLines = true,
    this.lineStrength = 36,
    this.highlightSelection = true,
    this.highlightCurrent = true,
    this.showWorkTypes = true,
  });

  final int cellWidth,
      nameWidth,
      rowHeight,
      gradeSize,
      nameSize,
      dateSize,
      lineStrength;
  final bool serif, gridLines, highlightSelection, highlightCurrent;
  final JournalDensity density;

  final bool showWorkTypes;

  String? get fontFamily => serif ? 'Journal Serif' : null;

  JournalAppearance copyWith({
    int? cellWidth,
    int? nameWidth,
    int? rowHeight,
    int? gradeSize,
    int? nameSize,
    int? dateSize,
    int? lineStrength,
    bool? serif,
    bool? gridLines,
    bool? highlightSelection,
    bool? highlightCurrent,
    bool? showWorkTypes,
    JournalDensity? density,
  }) => JournalAppearance(
    cellWidth: cellWidth ?? this.cellWidth,
    nameWidth: nameWidth ?? this.nameWidth,
    rowHeight: rowHeight ?? this.rowHeight,
    gradeSize: gradeSize ?? this.gradeSize,
    nameSize: nameSize ?? this.nameSize,
    dateSize: dateSize ?? this.dateSize,
    serif: serif ?? this.serif,
    density: density ?? this.density,
    gridLines: gridLines ?? this.gridLines,
    lineStrength: lineStrength ?? this.lineStrength,
    highlightSelection: highlightSelection ?? this.highlightSelection,
    highlightCurrent: highlightCurrent ?? this.highlightCurrent,
    showWorkTypes: showWorkTypes ?? this.showWorkTypes,
  );

  JournalAppearance withDensity(JournalDensity value) => switch (value) {
    JournalDensity.compact => copyWith(
      density: value,
      cellWidth: 88,
      nameWidth: 110,
      rowHeight: 44,
    ),
    JournalDensity.normal => copyWith(
      density: value,
      cellWidth: const JournalAppearance().cellWidth,
      nameWidth: const JournalAppearance().nameWidth,
      rowHeight: const JournalAppearance().rowHeight,
    ),
    JournalDensity.spacious => copyWith(
      density: value,
      cellWidth: 146,
      nameWidth: 164,
      rowHeight: 72,
    ),
  };
}

class JournalGroup {
  const JournalGroup(
    this.id,
    this.name, {
    required this.isDemo,
    this.archived = false,
  });

  final int id;
  final String name;
  final bool isDemo;
  final bool archived;
}

class Subject {
  const Subject(
    this.id,
    this.name, {
    required this.isDemo,
    this.archived = false,
  });

  final int id;
  final String name;
  final bool isDemo;
  final bool archived;
}

class Student {
  const Student(
    this.id,
    this.lastName,
    this.firstName,
    this.middleName,
    this.note, {
    this.archived = false,
    this.left = false,
  });

  final int id;
  final String lastName;
  final String firstName;
  final String middleName;
  final String note;
  final bool archived;
  final bool left;

  String get fullName => [
    lastName,
    firstName,
    middleName,
  ].where((part) => part.isNotEmpty).join(' ');
}

class GroupRoster {
  GroupRoster(Iterable<Student> students, Iterable<int> subjectIds)
    : students = List.unmodifiable(students),
      subjectIds = Set.unmodifiable(subjectIds);

  final List<Student> students;
  final Set<int> subjectIds;
}

class JournalData {
  JournalData({
    required Iterable<JournalGroup> groups,
    required Iterable<Subject> subjects,
    required Iterable<Student> students,
    required Map<int, GroupRoster> rosters,
    required this.settings,
    required this.hasDemo,
  }) : groups = List.unmodifiable(groups),
       subjects = List.unmodifiable(subjects),
       students = List.unmodifiable(students),
       rosters = Map.unmodifiable(rosters);

  final List<JournalGroup> groups;
  final List<Subject> subjects;
  final List<Student> students;
  final Map<int, GroupRoster> rosters;
  final JournalSettings settings;
  final bool hasDemo;
}
