enum JournalTheme { system, light, dark }

class JournalSettings {
  const JournalSettings({
    this.language = 'ru',
    this.theme = JournalTheme.system,
    this.reminderMinutes,
    this.journal = const JournalAppearance(),
  });

  final String language;
  final JournalTheme theme;
  final int? reminderMinutes;
  final JournalAppearance journal;
}

class JournalAppearance {
  const JournalAppearance({
    this.cellWidth = 112,
    this.rowHeight = 56,
    this.gradeSize = 16,
    this.serif = false,
  });

  final int cellWidth;
  final int rowHeight;
  final int gradeSize;
  final bool serif;

  String? get fontFamily => serif ? 'Journal Serif' : null;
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
