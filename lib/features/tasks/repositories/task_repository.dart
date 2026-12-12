import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import '../models/task.dart';

class TaskRepository {
  final DatabaseHelper _databaseHelper;

  TaskRepository({DatabaseHelper? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  Future<List<Task>> getAllTasks() async {
    final db = await _databaseHelper.database;

    final result = await db.query('tasks', orderBy: 'deadline ASC');

    return result.map((map) => Task.fromMap(map)).toList();
  }

  Future<Task?> getTaskById(int id) async {
    final db = await _databaseHelper.database;

    final result = await db.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return Task.fromMap(result.first);
  }

  Future<List<Task>> getTasksByCourse(int courseId) async {
    final db = await _databaseHelper.database;

    final result = await db.query(
      'tasks',
      where: 'course_id = ?',
      whereArgs: [courseId],
      orderBy: 'deadline ASC',
    );

    return result.map((map) => Task.fromMap(map)).toList();
  }

  Future<int> insertTask(Task task) async {
    final db = await _databaseHelper.database;

    return await db.insert(
      'tasks',
      task.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> updateTask(Task task) async {
    if (task.id == null) {
      throw ArgumentError('ID tugas tidak boleh kosong.');
    }

    final db = await _databaseHelper.database;

    return await db.update(
      'tasks',
      task.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await _databaseHelper.database;

    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateTaskStatus(int id, String status) async {
    if (!['pending', 'in_progress', 'completed'].contains(status)) {
      throw ArgumentError('Status tugas tidak valid.');
    }

    final db = await _databaseHelper.database;

    return await db.update(
      'tasks',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
