import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../repositories/task_repository.dart';

class TaskViewModel extends ChangeNotifier {
  final TaskRepository _repository;

  TaskViewModel({TaskRepository? repository})
    : _repository = repository ?? TaskRepository();

  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _repository.getAllTasks();
    } catch (e) {
      _errorMessage = 'Gagal mengambil data tugas.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addTask(Task task) async {
    try {
      await _repository.insertTask(task);
      await loadTasks();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambahkan tugas.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> editTask(Task task) async {
    try {
      await _repository.updateTask(task);
      await loadTasks();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mengubah tugas.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeTask(int id) async {
    try {
      final deleted = await _repository.deleteTask(id);
      await loadTasks();

      return deleted > 0;
    } catch (e) {
      _errorMessage = 'Gagal menghapus tugas.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> changeTaskStatus(int id, String status) async {
    try {
      final updated = await _repository.updateTaskStatus(id, status);

      if (updated > 0) {
        await loadTasks();
        return true;
      }

      return false;
    } catch (e) {
      _errorMessage = 'Gagal mengubah status tugas.';
      notifyListeners();
      return false;
    }
  }
}
