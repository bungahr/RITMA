import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import '../models/course.dart';

class CourseRepository {
  final DatabaseHelper _databaseHelper;

  CourseRepository({DatabaseHelper? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  Future<List<Course>> getAllCourses() async {
    final db = await _databaseHelper.database;

    final result = await db.query('courses', orderBy: 'name ASC');

    return result.map((map) => Course.fromMap(map)).toList();
  }

  Future<Course?> getCourseById(int id) async {
    final db = await _databaseHelper.database;

    final result = await db.query(
      'courses',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return Course.fromMap(result.first);
  }

  Future<int> insertCourse(Course course) async {
    final db = await _databaseHelper.database;

    return await db.insert(
      'courses',
      course.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<int> updateCourse(Course course) async {
    if (course.id == null) {
      throw ArgumentError('ID mata kuliah tidak boleh kosong.');
    }

    final db = await _databaseHelper.database;

    return await db.update(
      'courses',
      course.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [course.id],
    );
  }

  Future<int> getTaskCountByCourse(int courseId) async {
    final db = await _databaseHelper.database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM tasks WHERE course_id = ?',
      [courseId],
    );

    return (result.first['total'] as int?) ?? 0;
  }

  Future<bool> deleteCourse(int id) async {
    final db = await _databaseHelper.database;

    return await db.transaction((txn) async {
      final relatedTasks = await txn.query(
        'tasks',
        columns: ['id'],
        where: 'course_id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (relatedTasks.isNotEmpty) {
        return false;
      }

      final deleted = await txn.delete(
        'courses',
        where: 'id = ?',
        whereArgs: [id],
      );

      return deleted > 0;
    });
  }
}
