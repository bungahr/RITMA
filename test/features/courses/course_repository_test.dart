import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:ritma/core/database/database_helper.dart';
import 'package:ritma/features/courses/repositories/course_repository.dart';

void main() {
  late DatabaseHelper databaseHelper;
  late CourseRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    databaseHelper = DatabaseHelper.forTesting(
      databaseName: 'ritma_courses_test.db',
    );
    repository = CourseRepository(databaseHelper: databaseHelper);

    final db = await databaseHelper.database;

    await db.delete('tasks');
    await db.delete('courses');

    await db.insert('courses', {
      'name': 'Pemrograman Mobile',
      'lecturer': 'Dosen Pengampu',
      'created_at': DateTime.now().toIso8601String(),
    });
  });

  tearDown(() async {
    await databaseHelper.closeDatabase();
  });

  test('Mata kuliah tidak bisa dihapus jika masih memiliki tugas', () async {
    final db = await databaseHelper.database;

    final courses = await db.query('courses');
    final courseId = courses.first['id'] as int;

    await db.insert('tasks', {
      'course_id': courseId,
      'title': 'Membuat aplikasi Flutter',
      'description': 'Tugas UAS',
      'deadline': DateTime.now().add(const Duration(days: 3)).toIso8601String(),
      'status': 'pending',
      'created_at': DateTime.now().toIso8601String(),
    });

    final deleted = await repository.deleteCourse(courseId);

    expect(deleted, false);

    final remainingCourses = await db.query('courses');
    expect(remainingCourses.length, 1);
  });
}
