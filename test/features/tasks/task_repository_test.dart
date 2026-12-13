import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:ritma/core/database/database_helper.dart';
import 'package:ritma/features/tasks/models/task.dart';
import 'package:ritma/features/tasks/repositories/task_repository.dart';

void main() {
  late DatabaseHelper databaseHelper;
  late TaskRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    databaseHelper = DatabaseHelper.forTesting(
      databaseName: 'ritma_tasks_test.db',
    );
    repository = TaskRepository(databaseHelper: databaseHelper);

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

  test('Menambahkan dan mengambil tugas', () async {
    final db = await databaseHelper.database;
    final courses = await db.query('courses');
    final courseId = courses.first['id'] as int;

    final task = Task(
      courseId: courseId,
      title: 'Membuat aplikasi Flutter',
      description: 'Praktikum UAS',
      deadline: DateTime(2026, 12, 20),
      createdAt: DateTime.now(),
    );

    final id = await repository.insertTask(task);
    final result = await repository.getTaskById(id);

    expect(result, isNotNull);
    expect(result!.title, 'Membuat aplikasi Flutter');
    expect(result.courseId, courseId);
  });

  test('Mengubah status tugas', () async {
    final db = await databaseHelper.database;
    final courses = await db.query('courses');
    final courseId = courses.first['id'] as int;

    final task = Task(
      courseId: courseId,
      title: 'Tugas pengujian',
      deadline: DateTime(2026, 12, 20),
      createdAt: DateTime.now(),
    );

    final id = await repository.insertTask(task);

    final updated = await repository.updateTaskStatus(id, 'completed');

    final result = await repository.getTaskById(id);

    expect(updated, 1);
    expect(result!.status, 'completed');
  });

  test('Menolak status tugas yang tidak valid', () async {
    expect(
      () => repository.updateTaskStatus(1, 'invalid'),
      throwsArgumentError,
    );
  });
}
