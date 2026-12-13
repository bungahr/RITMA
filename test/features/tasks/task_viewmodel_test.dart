import 'package:flutter_test/flutter_test.dart';

import 'package:ritma/features/tasks/models/task.dart';
import 'package:ritma/features/tasks/repositories/task_repository.dart';
import 'package:ritma/features/tasks/viewmodels/task_viewmodel.dart';

class FakeTaskRepository extends TaskRepository {
  final List<Task> data = [];

  bool shouldFail = false;
  int nextId = 1;

  @override
  Future<List<Task>> getAllTasks() async {
    if (shouldFail) throw Exception('Database error');
    return List<Task>.from(data);
  }

  @override
  Future<int> insertTask(Task task) async {
    if (shouldFail) throw Exception('Database error');

    final newTask = Task(
      id: nextId++,
      courseId: task.courseId,
      title: task.title,
      description: task.description,
      deadline: task.deadline,
      status: task.status,
      createdAt: task.createdAt,
    );

    data.add(newTask);
    return newTask.id!;
  }

  @override
  Future<int> updateTask(Task task) async {
    if (shouldFail) throw Exception('Database error');

    final index = data.indexWhere((item) => item.id == task.id);
    if (index == -1) return 0;

    data[index] = task;
    return 1;
  }

  @override
  Future<int> deleteTask(int id) async {
    if (shouldFail) throw Exception('Database error');

    final initialLength = data.length;
    data.removeWhere((task) => task.id == id);
    return initialLength - data.length;
  }

  @override
  Future<int> updateTaskStatus(int id, String status) async {
    if (shouldFail) throw Exception('Database error');

    final index = data.indexWhere((task) => task.id == id);
    if (index == -1) return 0;

    final oldTask = data[index];

    data[index] = Task(
      id: oldTask.id,
      courseId: oldTask.courseId,
      title: oldTask.title,
      description: oldTask.description,
      deadline: oldTask.deadline,
      status: status,
      createdAt: oldTask.createdAt,
    );

    return 1;
  }
}

void main() {
  late FakeTaskRepository repository;
  late TaskViewModel viewModel;

  setUp(() {
    repository = FakeTaskRepository();
    viewModel = TaskViewModel(repository: repository);
  });

  tearDown(() {
    viewModel.dispose();
  });

  Task createTask({
    int? id,
    String title = 'Tugas Flutter',
    String status = 'pending',
  }) {
    return Task(
      id: id,
      courseId: 1,
      title: title,
      description: 'Tugas pengujian',
      deadline: DateTime(2026, 12, 20),
      status: status,
      createdAt: DateTime(2026, 12, 13),
    );
  }

  test('Memuat seluruh tugas', () async {
    repository.data.add(createTask(id: 1));

    await viewModel.loadTasks();

    expect(viewModel.tasks.length, 1);
    expect(viewModel.tasks.first.title, 'Tugas Flutter');
    expect(viewModel.isLoading, false);
    expect(viewModel.errorMessage, isNull);
  });

  test('Menambahkan tugas', () async {
    final result = await viewModel.addTask(createTask());

    expect(result, true);
    expect(viewModel.tasks.length, 1);
    expect(viewModel.tasks.first.title, 'Tugas Flutter');
  });

  test('Mengubah tugas', () async {
    repository.data.add(createTask(id: 1));

    final result = await viewModel.editTask(
      createTask(id: 1, title: 'Tugas Flutter diperbarui'),
    );

    expect(result, true);
    expect(viewModel.tasks.first.title, 'Tugas Flutter diperbarui');
  });

  test('Menghapus tugas', () async {
    repository.data.add(createTask(id: 1));

    final result = await viewModel.removeTask(1);

    expect(result, true);
    expect(viewModel.tasks, isEmpty);
  });

  test('Mengubah status tugas', () async {
    repository.data.add(createTask(id: 1));

    final result = await viewModel.changeTaskStatus(1, 'completed');

    expect(result, true);
    expect(viewModel.tasks.first.status, 'completed');
  });

  test('Menangani kegagalan memuat tugas', () async {
    repository.shouldFail = true;

    await viewModel.loadTasks();

    expect(viewModel.isLoading, false);
    expect(viewModel.errorMessage, 'Gagal mengambil data tugas.');
  });

  test('Menangani kegagalan menambahkan tugas', () async {
    repository.shouldFail = true;

    final result = await viewModel.addTask(createTask());

    expect(result, false);
    expect(viewModel.errorMessage, 'Gagal menambahkan tugas.');
  });

  test('Mengembalikan false jika tugas tidak ditemukan saat dihapus', () async {
    final result = await viewModel.removeTask(99);

    expect(result, false);
  });

  test(
    'Mengembalikan false jika tugas tidak ditemukan saat status diubah',
    () async {
      final result = await viewModel.changeTaskStatus(99, 'completed');

      expect(result, false);
    },
  );
}
