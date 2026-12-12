import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:ritma/core/database/database_helper.dart';
import 'package:ritma/features/courses/models/course.dart';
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
  });

  tearDown(() async {
    await databaseHelper.closeDatabase();
  });

  test('Berhasil menambahkan mata kuliah', () async {
    final course = Course(
      name: 'Basis Data',
      lecturer: 'Bu Diani',
      createdAt: DateTime.now(),
    );

    final id = await repository.insertCourse(course);

    expect(id, greaterThan(0));

    final savedCourse = await repository.getCourseById(id);
    expect(savedCourse?.name, 'Basis Data');
  });

  test('Berhasil menampilkan daftar mata kuliah', () async {
    await repository.insertCourse(
      Course(
        name: 'Pemrograman Mobile',
        lecturer: 'Pak Sepyan',
        createdAt: DateTime.now(),
      ),
    );

    final courses = await repository.getAllCourses();

    expect(courses.length, 1);
    expect(courses.first.name, 'Pemrograman Mobile');
  });

  test('Berhasil mengedit mata kuliah', () async {
    final id = await repository.insertCourse(
      Course(
        name: 'Basis Data',
        lecturer: 'Bu Diani',
        createdAt: DateTime.now(),
      ),
    );

    final updated = await repository.updateCourse(
      Course(
        id: id,
        name: 'Basis Data Lanjut',
        lecturer: 'Bu Diani',
        createdAt: DateTime.now(),
      ),
    );

    expect(updated, 1);

    final course = await repository.getCourseById(id);
    expect(course?.name, 'Basis Data Lanjut');
  });

  test('Berhasil menghapus mata kuliah tanpa tugas', () async {
    final id = await repository.insertCourse(
      Course(
        name: 'Basis Data',
        lecturer: 'Bu Diani',
        createdAt: DateTime.now(),
      ),
    );

    final deleted = await repository.deleteCourse(id);

    expect(deleted, true);
    expect(await repository.getCourseById(id), isNull);
  });

  test('Mata kuliah tidak bisa dihapus jika masih memiliki tugas', () async {
    final db = await databaseHelper.database;

    final courseId = await repository.insertCourse(
      Course(
        name: 'Pemrograman Mobile',
        lecturer: 'Dosen Pengampu',
        createdAt: DateTime.now(),
      ),
    );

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
