import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

Future<Database> openJournalDatabase({
  DatabaseFactory? factory,
  String? databasePath,
}) async {
  final dbFactory = factory ?? databaseFactory;
  return dbFactory.openDatabase(
    databasePath ?? path.join(await dbFactory.getDatabasesPath(), 'journal.db'),
    options: OpenDatabaseOptions(
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, _) async {
        final batch = db.batch();
        for (final sql in _schema) {
          batch.execute(sql);
        }
        await batch.commit(noResult: true);
      },
    ),
  );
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
