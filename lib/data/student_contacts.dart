import 'package:sqflite/sqflite.dart';

enum ContactRole { mother, father, guardian }

class StudentContact {
  const StudentContact(this.slot, this.name, this.role, this.phone);
  final int slot;
  final String name;
  final ContactRole role;
  final String phone;

  static String? normalizePhone(String value) {
    final number = value.trim().replaceAll(RegExp(r'[\s().-]'), '');
    return RegExp(r'^\+?[0-9]{5,15}$').hasMatch(number) ? number : null;
  }
}

class StudentContacts {
  const StudentContacts(this._db);
  final Database _db;

  Future<List<StudentContact>> read(int student) async => [
    for (final row in await _db.query(
      'student_contacts',
      where: 'student_id = ?',
      whereArgs: [student],
      orderBy: 'slot',
    ))
      StudentContact(
        row['slot'] as int,
        row['name'] as String,
        ContactRole.values.byName(row['role'] as String),
        row['phone'] as String,
      ),
  ];

  Future<void> save(int student, StudentContact contact) async {
    final phone = StudentContact.normalizePhone(contact.phone);
    if (phone == null || contact.name.trim().isEmpty)
      throw ArgumentError('Invalid contact');
    await _db.insert('student_contacts', {
      'student_id': student,
      'slot': contact.slot,
      'name': contact.name.trim(),
      'role': contact.role.name,
      'phone': phone,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> remove(int student, int slot) => _db.delete(
    'student_contacts',
    where: 'student_id = ? AND slot = ?',
    whereArgs: [student, slot],
  );
}
