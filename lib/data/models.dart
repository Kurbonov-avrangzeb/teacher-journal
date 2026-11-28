enum JournalTheme { system, light, dark }

class JournalSettings {
  const JournalSettings({
    this.language = 'ru',
    this.theme = JournalTheme.system,
  });

  final String language;
  final JournalTheme theme;
}

class JournalGroup {
  const JournalGroup(this.id, this.name, {required this.isDemo});

  final int id;
  final String name;
  final bool isDemo;
}

class Subject {
  const Subject(this.id, this.name, {required this.isDemo});

  final int id;
  final String name;
  final bool isDemo;
}

class Student {
  const Student(
    this.id,
    this.lastName,
    this.firstName,
    this.middleName,
    this.note,
  );

  final int id;
  final String lastName;
  final String firstName;
  final String middleName;
  final String note;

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
    required Map<int, GroupRoster> rosters,
    required this.settings,
    required this.hasDemo,
  }) : groups = List.unmodifiable(groups),
       subjects = List.unmodifiable(subjects),
       rosters = Map.unmodifiable(rosters);

  final List<JournalGroup> groups;
  final List<Subject> subjects;
  final Map<int, GroupRoster> rosters;
  final JournalSettings settings;
  final bool hasDemo;
}
