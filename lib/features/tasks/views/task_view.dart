import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../models/task.dart';
import '../viewmodels/task_viewmodel.dart';

class TaskView extends StatefulWidget {
  const TaskView({super.key});

  @override
  State<TaskView> createState() => _TaskViewState();
}

class _TaskViewState extends State<TaskView> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskViewModel>().loadTasks();
    });
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'in_progress':
        return 'Dikerjakan';
      case 'completed':
        return 'Selesai';
      default:
        return 'Belum dikerjakan';
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'in_progress':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Tugas')),
      body: Consumer<TaskViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.errorMessage != null && viewModel.tasks.isEmpty) {
            return Center(child: Text(viewModel.errorMessage!));
          }

          if (viewModel.tasks.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.assignment_outlined,
                    size: 64,
                    color: AppTheme.primaryTeal,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Belum Ada Tugas',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text('Tugas yang kamu tambahkan akan muncul di sini.'),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: viewModel.loadTasks,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: viewModel.tasks.length,
              itemBuilder: (context, index) {
                final Task task = viewModel.tasks[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Text(
                      task.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(task.description),
                          const SizedBox(height: 8),
                          Text(
                            'Deadline: ${task.deadline.day}/'
                            '${task.deadline.month}/'
                            '${task.deadline.year}',
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _statusLabel(task.status),
                            style: TextStyle(
                              color: _statusColor(task.status),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: AppTheme.primaryTeal,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
