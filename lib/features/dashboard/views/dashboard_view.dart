import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../tasks/models/task.dart';
import '../../tasks/viewmodels/task_viewmodel.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<TaskViewModel>().loadTasks();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          AppConstants.appName,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<TaskViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    Text(viewModel.errorMessage!),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => viewModel.loadTasks(),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final tasks = viewModel.tasks;
          final now = DateUtils.dateOnly(DateTime.now());

          final completedTasks = tasks
              .where((task) => task.status == 'completed')
              .length;

          final unfinishedTasks = tasks
              .where((task) => task.status != 'completed')
              .length;

          final overdueTasks = tasks.where((task) {
            return task.status != 'completed' &&
                DateUtils.dateOnly(task.deadline).isBefore(now);
          }).toList()..sort((a, b) => a.deadline.compareTo(b.deadline));

          final upcomingTasks = tasks.where((task) {
            return task.status != 'completed' &&
                !DateUtils.dateOnly(task.deadline).isBefore(now);
          }).toList()..sort((a, b) => a.deadline.compareTo(b.deadline));

          final nearestTask = upcomingTasks.isNotEmpty
              ? upcomingTasks.first
              : null;

          return RefreshIndicator(
            onRefresh: viewModel.loadTasks,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Halo, Mahasiswa! 👋',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Atur tugasmu dan temukan ritme belajarmu.',
                    style: TextStyle(color: AppTheme.textPrimary),
                  ),
                  const SizedBox(height: 24),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            size: 36,
                            color: AppTheme.primaryTeal,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Find Your Rhythm',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(AppConstants.tagline),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Text(
                    'Ringkasan Aktivitas',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                  const SizedBox(height: 12),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.35,
                    children: [
                      _summaryCard(
                        'Total Tugas',
                        tasks.length,
                        Icons.assignment_outlined,
                        AppTheme.primaryNavy,
                      ),
                      _summaryCard(
                        'Tugas Selesai',
                        completedTasks,
                        Icons.check_circle_outline,
                        Colors.green,
                      ),
                      _summaryCard(
                        'Belum Selesai',
                        unfinishedTasks,
                        Icons.pending_actions,
                        Colors.orange,
                      ),
                      _summaryCard(
                        'Tugas Terlambat',
                        overdueTasks.length,
                        Icons.warning_amber_outlined,
                        Colors.red,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  const Text(
                    'Deadline Terdekat',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (nearestTask == null)
                    _emptyCard(
                      Icons.event_available,
                      'Tidak ada deadline mendatang.',
                    )
                  else
                    _taskCard(nearestTask, Icons.calendar_today, Colors.orange),

                  const SizedBox(height: 24),
                  const Text(
                    'Tugas Terlambat',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (overdueTasks.isEmpty)
                    _emptyCard(
                      Icons.check_circle_outline,
                      'Tidak ada tugas yang terlambat.',
                    )
                  else
                    ...overdueTasks.map(
                      (task) =>
                          _taskCard(task, Icons.warning_amber, Colors.red),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _summaryCard(String title, int count, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 8),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(title, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _taskCard(Task task, IconData icon, Color color) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(
          task.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Deadline: ${_formatDate(task.deadline)}\n'
          'Status: ${_statusLabel(task.status)}',
        ),
        isThreeLine: true,
      ),
    );
  }

  Widget _emptyCard(IconData icon, String message) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: AppTheme.primaryTeal),
        title: Text(message),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Belum dikerjakan';
      case 'in_progress':
        return 'Sedang dikerjakan';
      case 'completed':
        return 'Selesai';
      default:
        return status;
    }
  }
}
