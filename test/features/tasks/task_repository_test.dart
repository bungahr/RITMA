import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:ritma/core/database/database_helper.dart';
import 'package:ritma/features/tasks/models/task.dart';
import 'package:ritma/features/tasks/repositories/task_repository.dart';

void main() {
  late DatabaseHelper databaseHelper;
  late TaskRepository repository;
  late int courseId;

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

    courseId = await db.insert('courses', {
      'name': 'Pemrograman Mobile',
      'lecturer': 'Dosen Pengampu',
      'created_at': DateTime.now().toIso8601String(),
    });
  });

  tearDown(() async {
    await databaseHelper.closeDatabase();
  });

  test('Menambahkan dan mengambil tugas', () async {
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

  test('Mengambil seluruh tugas', () async {
    final task1 = Task(
      courseId: courseId,
      title: 'Tugas pertama',
      deadline: DateTime(2026, 12, 20),
      createdAt: DateTime.now(),
    );

    final task2 = Task(
      courseId: courseId,
      title: 'Tugas kedua',
      deadline: DateTime(2026, 12, 25),
      createdAt: DateTime.now(),
    );

    await repository.insertTask(task1);
    await repository.insertTask(task2);

    final result = await repository.getAllTasks();

    expect(result.length, 2);
    expect(result.map((task) => task.title), contains('Tugas pertama'));
    expect(result.map((task) => task.title), contains('Tugas kedua'));
  });

  test('Mengambil tugas berdasarkan mata kuliah', () async {
    final secondCourseId = await (await databaseHelper.database).insert(
      'courses',
      {
        'name': 'Basis Data',
        'lecturer': 'Dosen Pengampu',
        'created_at': DateTime.now().toIso8601String(),
      },
    );

    await repository.insertTask(
      Task(
        courseId: courseId,
        title: 'Tugas Flutter',
        deadline: DateTime(2026, 12, 20),
        createdAt: DateTime.now(),
      ),
    );

    await repository.insertTask(
      Task(
        courseId: secondCourseId,
        title: 'Tugas Database',
        deadline: DateTime(2026, 12, 25),
        createdAt: DateTime.now(),
      ),
    );

    final result = await repository.getTasksByCourse(courseId);

    expect(result.length, 1);
    expect(result.first.title, 'Tugas Flutter');
    expect(result.first.courseId, courseId);
  });

  test('Mengubah data tugas', () async {
    final task = Task(
      courseId: courseId,
      title: 'Judul lama',
      description: 'Deskripsi lama',
      deadline: DateTime(2026, 12, 20),
      createdAt: DateTime.now(),
    );

    final id = await repository.insertTask(task);

    final updatedTask = Task(
      id: id,
      courseId: courseId,
      title: 'Judul baru',
      description: 'Deskripsi baru',
      deadline: DateTime(2026, 12, 25),
      createdAt: task.createdAt,
    );

    final updated = await repository.updateTask(updatedTask);
    final result = await repository.getTaskById(id);

    expect(updated, 1);
    expect(result!.title, 'Judul baru');
    expect(result.description, 'Deskripsi baru');
  });

  test('Menghapus tugas', () async {
    final task = Task(
      courseId: courseId,
      title: 'Tugas yang akan dihapus',
      deadline: DateTime(2026, 12, 20),
      createdAt: DateTime.now(),
    );

    final id = await repository.insertTask(task);

    final deleted = await repository.deleteTask(id);
    final result = await repository.getTaskById(id);

    expect(deleted, 1);
    expect(result, isNull);
  });

  test('Mengubah status tugas', () async {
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
