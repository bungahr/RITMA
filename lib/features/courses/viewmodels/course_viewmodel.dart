import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../repositories/course_repository.dart';

class CourseViewModel extends ChangeNotifier {
  final CourseRepository _repository;

  CourseViewModel({CourseRepository? repository})
    : _repository = repository ?? CourseRepository();

  List<Course> _courses = [];
  Map<int, int> _taskCounts = {};

  bool _isLoading = false;
  String? _errorMessage;

  List<Course> get courses => _courses;
  Map<int, int> get taskCounts => _taskCounts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadCourses() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _courses = await _repository.getAllCourses();
      _taskCounts = {};

      for (final course in _courses) {
        if (course.id != null) {
          _taskCounts[course.id!] = await _repository.getTaskCountByCourse(
            course.id!,
          );
        }
      }
    } catch (e) {
      _errorMessage = 'Gagal mengambil data mata kuliah.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addCourse(Course course) async {
    try {
      await _repository.insertCourse(course);
      await loadCourses();
      return true;
    } catch (e) {
      debugPrint('ERROR TAMBAH MATA KULIAH: $e');
      _errorMessage = 'Gagal menambahkan mata kuliah.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> editCourse(Course course) async {
    try {
      await _repository.updateCourse(course);
      await loadCourses();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mengubah mata kuliah.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeCourse(int id) async {
    try {
      final deleted = await _repository.deleteCourse(id);
      await loadCourses();

      if (!deleted) {
        _errorMessage =
            'Mata kuliah masih memiliki tugas atau tidak ditemukan.';
        notifyListeners();
      }

      return deleted;
    } catch (e) {
      _errorMessage = 'Gagal menghapus mata kuliah.';
      notifyListeners();
      return false;
    }
  }
}
