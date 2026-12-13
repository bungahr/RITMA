
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:ritma/features/dashboard/views/dashboard_view.dart';
import 'package:ritma/features/tasks/models/task.dart';
import 'package:ritma/features/tasks/repositories/task_repository.dart';
import 'package:ritma/features/tasks/viewmodels/task_viewmodel.dart';

class FakeTaskRepository extends TaskRepository {
  FakeTaskRepository(this.testTasks);

  final List<Task> testTasks;

  @override
  Future<List<Task>> getAllTasks() async => testTasks;
}

void main() {
  final today = DateUtils.dateOnly(DateTime.now());

  final testTasks = [
    Task(
      id: 1,
      courseId: 1,
      title: 'Tugas Terlambat',
      deadline: today.subtract(const Duration(days: 2)),
      status: 'pending',
      createdAt: today,
    ),
    Task(
      id: 2,
      courseId: 1,
      title: 'Tugas Selesai',
      deadline: today.subtract(const Duration(days: 1)),
      status: 'completed',
      createdAt: today,
    ),
    Task(
      id: 3,
      courseId: 1,
      title: 'Tugas Hari Ini',
      deadline: today,
      status: 'in_progress',
      createdAt: today,
    ),
    Task(
      id: 4,
      courseId: 1,
      title: 'Tugas Mendatang',
      deadline: today.add(const Duration(days: 3)),
      status: 'pending',
      createdAt: today,
    ),
  ];

  Future<void> showDashboard(WidgetTester tester) async {
    final viewModel = TaskViewModel(
      repository: FakeTaskRepository(testTasks),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<TaskViewModel>.value(
        value: viewModel,
        child: const MaterialApp(
          home: DashboardView(),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('Dashboard & Deadline', () {
    testWidgets('Menampilkan ringkasan jumlah tugas', (tester) async {
      await showDashboard(tester);

      expect(find.text('4'), findsOneWidget);
      expect(find.text('1'), findsNWidgets(2));
      expect(find.text('3'), findsOneWidget);

      expect(find.text('Total Tugas'), findsOneWidget);
      expect(find.text('Tugas Selesai'), findsOneWidget);
      expect(find.text('Belum Selesai'), findsOneWidget);
      expect(find.text('Tugas Terlambat'), findsNWidgets(3));
    });

    testWidgets('Menampilkan tugas yang terlambat', (tester) async {
      await showDashboard(tester);

      expect(
        find.widgetWithText(ListTile, 'Tugas Terlambat'),
        findsOneWidget,
      );
    });

    testWidgets('Menampilkan deadline terdekat', (tester) async {
      await showDashboard(tester);

      expect(find.text('Deadline Terdekat'), findsOneWidget);
      expect(find.text('Tugas Hari Ini'), findsOneWidget);
    });

    testWidgets('Tidak menampilkan deadline mendatang jika kosong',
        (tester) async {
      final viewModel = TaskViewModel(
        repository: FakeTaskRepository([
          testTasks[0],
          testTasks[1],
        ]),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<TaskViewModel>.value(
          value: viewModel,
          child: const MaterialApp(home: DashboardView()),
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('Tidak ada deadline mendatang.'),
        findsOneWidget,
      );
    });
  });
}
