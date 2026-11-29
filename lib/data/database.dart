import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

Future<Database> openJournalDatabase({
  DatabaseFactory? factory,
  String? databasePath,
  int schemaVersion = journalSchemaVersion,
}) async {
  final dbFactory = factory ?? databaseFactory;
  return dbFactory.openDatabase(
    databasePath ?? path.join(await dbFactory.getDatabasesPath(), 'journal.db'),
    options: OpenDatabaseOptions(
      version: schemaVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
        final oldVersion = await db.getVersion();
        if (oldVersion > 0 &&
            oldVersion < schemaVersion &&
            schemaVersion >= 5 &&
            db.path != inMemoryDatabasePath) {
          final checkpoint = (await db.rawQuery(
            'PRAGMA wal_checkpoint(TRUNCATE)',
          )).single;
          if (checkpoint.values.first != 0)
            throw StateError('Database checkpoint is busy');
          final original = File(db.path);
          final target = '${db.path}.before-v${oldVersion < 5 ? 5 : 6}';
          final temporary = await original.copy('$target.tmp');
          await temporary.rename(target);
        }
      },
      onCreate: (db, version) async {
        await _executeSchema(db, _schema);
        if (version >= 2) await _executeSchema(db, _teachingSchema);
        if (version >= 3) await _executeSchema(db, _managementSchema);
        if (version >= 4) await _executeSchema(db, _journalExtrasSchema);
        if (version >= 5) await _executeSchema(db, _learningSchema);
        if (version >= 6) await _executeSchema(db, _weightedSchema);
      },
      onUpgrade: (db, from, to) async {
        if (from < 2 && to >= 2) await _executeSchema(db, _teachingSchema);
        if (from < 3 && to >= 3) await _executeSchema(db, _managementSchema);
        if (from < 4 && to >= 4) await _executeSchema(db, _journalExtrasSchema);
        if (from < 5 && to >= 5) await _executeSchema(db, _learningSchema);
        if (from < 6 && to >= 6) await _executeSchema(db, _weightedSchema);
      },
    ),
  );
}

const journalSchemaVersion = 6;

Future<void> _executeSchema(Database db, List<String> statements) async {
  final batch = db.batch();
  for (final statement in statements) {
    batch.execute(statement);
  }
  await batch.commit(noResult: true);
}

const _schema = [
  '''CREATE TABLE groups (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL CHECK(length(trim(name)) > 0),
    is_demo INTEGER NOT NULL DEFAULT 0 CHECK(is_demo IN (0, 1)),
    archived_on TEXT
  )''',
  '''CREATE TABLE students (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    last_name TEXT NOT NULL CHECK(length(trim(last_name)) > 0),
    first_name TEXT NOT NULL CHECK(length(trim(first_name)) > 0),
    middle_name TEXT NOT NULL DEFAULT '',
    note TEXT NOT NULL DEFAULT '',
    archived_on TEXT
  )''',
  '''CREATE TABLE memberships (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    group_id INTEGER NOT NULL REFERENCES groups(id),
    student_id INTEGER NOT NULL REFERENCES students(id),
    joined_on TEXT,
    left_on TEXT,
    CHECK(joined_on IS NULL OR left_on IS NULL OR left_on >= joined_on)
  )''',
  '''CREATE UNIQUE INDEX current_membership
     ON memberships(group_id, student_id) WHERE left_on IS NULL''',
  'CREATE INDEX memberships_student ON memberships(student_id)',
  '''CREATE TABLE subjects (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL CHECK(length(trim(name)) > 0),
    is_demo INTEGER NOT NULL DEFAULT 0 CHECK(is_demo IN (0, 1))
  )''',
  '''CREATE TABLE group_subjects (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    group_id INTEGER NOT NULL REFERENCES groups(id),
    subject_id INTEGER NOT NULL REFERENCES subjects(id),
    default_grade_scale INTEGER NOT NULL DEFAULT 5 CHECK(default_grade_scale IN (5, 100)),
    active INTEGER NOT NULL DEFAULT 1 CHECK(active IN (0, 1)),
    UNIQUE(group_id, subject_id)
  )''',
  '''CREATE TRIGGER group_subjects_demo_boundary
     BEFORE INSERT ON group_subjects
     WHEN (SELECT is_demo FROM groups WHERE id = NEW.group_id) <>
          (SELECT is_demo FROM subjects WHERE id = NEW.subject_id)
     BEGIN SELECT RAISE(ABORT, 'Cannot mix demo and regular subjects'); END''',
  'CREATE INDEX group_subjects_subject ON group_subjects(subject_id)',
  'CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
];

const _teachingSchema = [
  '''CREATE TABLE academic_years (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    starts_on TEXT NOT NULL,
    ends_on TEXT NOT NULL CHECK(ends_on >= starts_on),
    UNIQUE(starts_on, ends_on)
  )''',
  '''CREATE TABLE academic_periods (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    starts_on TEXT NOT NULL,
    ends_on TEXT NOT NULL CHECK(ends_on >= starts_on),
    title TEXT NOT NULL CHECK(length(trim(title)) > 0)
  )''',
  '''CREATE TABLE calendar_exceptions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    starts_on TEXT NOT NULL,
    ends_on TEXT NOT NULL CHECK(ends_on >= starts_on),
    title TEXT NOT NULL CHECK(length(trim(title)) > 0)
  )''',
  '''CREATE TABLE lesson_bells (
    number INTEGER PRIMARY KEY CHECK(number > 0),
    start_minute INTEGER NOT NULL CHECK(start_minute BETWEEN 0 AND 1439),
    end_minute INTEGER NOT NULL CHECK(end_minute BETWEEN 1 AND 1439 AND end_minute > start_minute)
  )''',
  '''CREATE TABLE schedule_rules (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    series_id INTEGER REFERENCES schedule_rules(id),
    weekday INTEGER NOT NULL CHECK(weekday BETWEEN 1 AND 7),
    number INTEGER NOT NULL CHECK(number > 0),
    start_minute INTEGER NOT NULL CHECK(start_minute BETWEEN 0 AND 1439),
    end_minute INTEGER NOT NULL CHECK(end_minute BETWEEN 1 AND 1439 AND end_minute > start_minute),
    starts_on TEXT NOT NULL,
    ends_on TEXT NOT NULL,
    room TEXT NOT NULL DEFAULT ''
  )''',
  '''CREATE TABLE schedule_groups (
    rule_id INTEGER NOT NULL REFERENCES schedule_rules(id),
    group_subject_id INTEGER NOT NULL REFERENCES group_subjects(id),
    PRIMARY KEY(rule_id, group_subject_id)
  )''',
  '''CREATE TABLE lessons (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    rule_id INTEGER REFERENCES schedule_rules(id),
    original_date TEXT NOT NULL,
    lesson_date TEXT NOT NULL,
    number INTEGER NOT NULL CHECK(number > 0),
    start_minute INTEGER NOT NULL CHECK(start_minute BETWEEN 0 AND 1439),
    end_minute INTEGER NOT NULL CHECK(end_minute BETWEEN 1 AND 1439 AND end_minute > start_minute),
    room TEXT NOT NULL DEFAULT '',
    status TEXT NOT NULL DEFAULT 'planned' CHECK(status IN ('planned', 'held', 'canceled')),
    status_before_cancel TEXT NOT NULL DEFAULT 'planned' CHECK(status_before_cancel IN ('planned', 'held')),
    overridden INTEGER NOT NULL DEFAULT 0 CHECK(overridden IN (0, 1)),
    UNIQUE(rule_id, original_date)
  )''',
  'CREATE INDEX lessons_by_date ON lessons(lesson_date, start_minute)',
  '''CREATE TABLE lesson_groups (
    lesson_id INTEGER NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
    group_subject_id INTEGER NOT NULL REFERENCES group_subjects(id),
    PRIMARY KEY(lesson_id, group_subject_id)
  )''',
  'CREATE INDEX lessons_by_group_subject ON lesson_groups(group_subject_id, lesson_id)',
  '''CREATE TABLE journal_entries (
    lesson_id INTEGER NOT NULL REFERENCES lessons(id),
    membership_id INTEGER NOT NULL REFERENCES memberships(id),
    absent INTEGER NOT NULL CHECK(absent IN (0, 1)),
    mark TEXT NOT NULL CHECK(mark IN ('none', 'plus', 'minus', 'text')),
    custom_text TEXT NOT NULL DEFAULT '',
    question TEXT NOT NULL CHECK(question IN ('none', 'open', 'closed')),
    question_text TEXT NOT NULL DEFAULT '',
    comment TEXT NOT NULL DEFAULT '',
    PRIMARY KEY(lesson_id, membership_id)
  )''',
  '''CREATE TABLE grades (
    lesson_id INTEGER NOT NULL,
    membership_id INTEGER NOT NULL,
    position INTEGER NOT NULL CHECK(position IN (1, 2)),
    scale INTEGER NOT NULL CHECK(scale IN (5, 100)),
    value INTEGER NOT NULL CHECK(
      (scale = 5 AND value BETWEEN 1 AND 5) OR
      (scale = 100 AND value BETWEEN 0 AND 100)
    ),
    comment TEXT NOT NULL DEFAULT '',
    PRIMARY KEY(lesson_id, membership_id, position),
    FOREIGN KEY(lesson_id, membership_id)
      REFERENCES journal_entries(lesson_id, membership_id) ON DELETE CASCADE
  )''',
  'CREATE INDEX journal_entries_by_member ON journal_entries(membership_id, lesson_id)',
  '''CREATE TABLE journal_preferences (
    group_id INTEGER NOT NULL REFERENCES groups(id),
    subject_filter INTEGER NOT NULL,
    lesson_limit INTEGER CHECK(lesson_limit IS NULL OR lesson_limit > 0),
    PRIMARY KEY(group_id, subject_filter)
  )''',
];

const _managementSchema = [
  'ALTER TABLE subjects ADD COLUMN archived_on TEXT',
  'ALTER TABLE students ADD COLUMN photo BLOB',
  'ALTER TABLE lessons ADD COLUMN archived_on TEXT',
  '''CREATE TABLE skipped_occurrences (
    series_id INTEGER NOT NULL REFERENCES schedule_rules(id) ON DELETE CASCADE,
    original_date TEXT NOT NULL,
    PRIMARY KEY(series_id, original_date)
  )''',
];

const _journalExtrasSchema = [
  '''CREATE TABLE term_grades (
    period_id INTEGER NOT NULL REFERENCES academic_periods(id) ON DELETE CASCADE,
    group_subject_id INTEGER NOT NULL REFERENCES group_subjects(id) ON DELETE CASCADE,
    membership_id INTEGER NOT NULL REFERENCES memberships(id) ON DELETE CASCADE,
    scale INTEGER NOT NULL CHECK(scale IN (5, 100)),
    value INTEGER NOT NULL CHECK(
      (scale = 5 AND value BETWEEN 1 AND 5) OR (scale = 100 AND value BETWEEN 0 AND 100)
    ),
    PRIMARY KEY(period_id, group_subject_id, membership_id)
  )''',
  '''CREATE TRIGGER term_grade_membership BEFORE INSERT ON term_grades
    WHEN NOT EXISTS (
      SELECT 1 FROM memberships m JOIN group_subjects gs ON gs.group_id = m.group_id
      JOIN academic_periods p ON p.id = NEW.period_id
      WHERE m.id = NEW.membership_id AND gs.id = NEW.group_subject_id
    )
    BEGIN SELECT RAISE(ABORT, 'Student is not enrolled for the selected subject and period'); END''',
  'CREATE INDEX term_grades_by_member ON term_grades(membership_id)',
  'CREATE TABLE schedule_reference (id INTEGER PRIMARY KEY CHECK(id = 1), photo BLOB NOT NULL)',
];

const _learningSchema = [
  '''CREATE TABLE lesson_topics (
    lesson_id INTEGER PRIMARY KEY REFERENCES lessons(id) ON DELETE CASCADE,
    topic TEXT NOT NULL CHECK(length(topic) <= 300),
    homework TEXT NOT NULL CHECK(length(homework) <= 300),
    due_on TEXT
  )''',
  '''CREATE TABLE student_contacts (
    student_id INTEGER NOT NULL REFERENCES students(id) ON DELETE CASCADE,
    slot INTEGER NOT NULL CHECK(slot BETWEEN 1 AND 3),
    name TEXT NOT NULL,
    role TEXT NOT NULL CHECK(role IN ('mother', 'father', 'guardian')),
    phone TEXT NOT NULL,
    PRIMARY KEY(student_id, slot)
  )''',
];

const defaultWorkTypes = [
  'current',
  'oral',
  'independent',
  'test',
  'dictation',
  'report',
];
final _weightedSchema = [
  'CREATE TABLE work_types (id TEXT PRIMARY KEY NOT NULL, weight INTEGER NOT NULL CHECK(weight BETWEEN 1 AND 5))',
  'ALTER TABLE grades ADD COLUMN work_type_id TEXT REFERENCES work_types(id)',
  for (final id in defaultWorkTypes) "INSERT INTO work_types VALUES ('$id', 1)",
];
