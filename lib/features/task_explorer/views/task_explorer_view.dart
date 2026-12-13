import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../courses/viewmodels/course_viewmodel.dart';
import '../../tasks/models/task.dart';
import '../../tasks/viewmodels/task_viewmodel.dart';

class TaskExplorerView extends StatefulWidget {
  const TaskExplorerView({super.key});

  @override
  State<TaskExplorerView> createState() => _TaskExplorerViewState();
}

class _TaskExplorerViewState extends State<TaskExplorerView> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'Semua';
  int? _selectedCourseId;

  static const List<String> _statusFilters = [
    'Semua',
    'Menunggu',
    'Dikerjakan',
    'Selesai',
    'Terlambat',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TaskViewModel>().loadTasks();
      context.read<CourseViewModel>().loadCourses();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _isOverdue(Task task) {
    if (task.status == 'completed') return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final deadline = DateTime(
      task.deadline.year,
      task.deadline.month,
      task.deadline.day,
    );
    return deadline.isBefore(today);
  }

  bool _matchesStatus(Task task) {
    switch (_selectedStatus) {
      case 'Menunggu':
        return task.status == 'pending';
      case 'Dikerjakan':
        return task.status == 'in_progress';
      case 'Selesai':
        return task.status == 'completed';
      case 'Terlambat':
        return _isOverdue(task);
      default:
        return true;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Menunggu';
      case 'in_progress':
        return 'Dikerjakan';
      case 'completed':
        return 'Selesai';
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange.shade700;
      case 'in_progress':
        return Colors.blue.shade700;
      case 'completed':
        return Colors.green.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<TaskViewModel, CourseViewModel>(
      builder: (context, taskVM, courseVM, child) {
        final tasks = taskVM.tasks;
        final courses = courseVM.courses;

        final filteredTasks = tasks.where((task) {
          final keyword = _searchController.text.trim().toLowerCase();
          final matchesSearch =
              task.title.toLowerCase().contains(keyword) ||
              task.description.toLowerCase().contains(keyword);
          final matchesCourse =
              _selectedCourseId == null || task.courseId == _selectedCourseId;
          return matchesSearch && matchesCourse && _matchesStatus(task);
        }).toList()..sort((a, b) => a.deadline.compareTo(b.deadline));

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Task Explorer',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                tooltip: 'Muat ulang',
                onPressed: () async {
                  await taskVM.loadTasks();
                  await courseVM.loadCourses();
                },
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: taskVM.isLoading && tasks.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: () async {
                    await taskVM.loadTasks();
                    await courseVM.loadCourses();
                  },
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                    children: [
                      _buildSummary(tasks),
                      const SizedBox(height: 18),
                      _buildSearchField(),
                      const SizedBox(height: 16),
                      _buildCourseDropdown(courses),
                      const SizedBox(height: 16),
                      _buildStatusFilters(),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Daftar Tugas',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryNavy,
                            ),
                          ),
                          Text(
                            '${filteredTasks.length} tugas',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (taskVM.errorMessage != null && tasks.isEmpty)
                        _buildError(taskVM.errorMessage!)
                      else if (filteredTasks.isEmpty)
                        _buildEmptyState()
                      else
                        ...filteredTasks.map((task) {
                          final matchingCourses = courses.where(
                            (course) => course.id == task.courseId,
                          );
                          final courseName = matchingCourses.isEmpty
                              ? 'Mata kuliah #${task.courseId}'
                              : matchingCourses.first.name;
                          return _buildTaskCard(task, courseName);
                        }),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildSummary(List<Task> tasks) {
    final completed = tasks.where((task) => task.status == 'completed').length;
    final overdue = tasks.where(_isOverdue).length;
    final active = tasks.length - completed;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryNavy, AppTheme.primaryTeal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Temukan semua tugasmu',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Cari, saring, dan pantau tugas kuliah dalam satu tempat.',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _summaryItem('Total', tasks.length, Icons.assignment_outlined),
              _summaryItem('Aktif', active, Icons.pending_actions),
              _summaryItem('Selesai', completed, Icons.check_circle_outline),
              _summaryItem('Terlambat', overdue, Icons.warning_amber_rounded),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, int count, IconData icon) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 19),
          const SizedBox(height: 7),
          Text(
            '$count',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Cari judul atau deskripsi tugas...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchController.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Hapus pencarian',
                onPressed: () {
                  _searchController.clear();
                  setState(() {});
                },
                icon: const Icon(Icons.close),
              ),
      ),
    );
  }

  Widget _buildCourseDropdown(List courses) {
    return DropdownButtonFormField<int?>(
      initialValue: _selectedCourseId,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Mata Kuliah',
        prefixIcon: Icon(Icons.menu_book_outlined),
      ),
      items: [
        const DropdownMenuItem<int?>(
          value: null,
          child: Text('Semua mata kuliah'),
        ),
        ...courses.map(
          (course) => DropdownMenuItem<int?>(
            value: course.id,
            child: Text(course.name, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
      onChanged: (value) => setState(() => _selectedCourseId = value),
    );
  }

  Widget _buildStatusFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Status Tugas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _statusFilters.map((status) {
              final selected = _selectedStatus == status;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(status),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedStatus = status),
                  selectedColor: AppTheme.softTeal,
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildTaskCard(Task task, String courseName) {
    final overdue = _isOverdue(task);
    final color = overdue ? Colors.red.shade700 : _statusColor(task.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showTaskDetail(task, courseName),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  const Icon(
                    Icons.menu_book_outlined,
                    size: 15,
                    color: AppTheme.primaryTeal,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      courseName,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.event_outlined, size: 16, color: color),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Deadline: ${_formatDate(task.deadline)}',
                      style: TextStyle(
                        color: color,
                        fontWeight: overdue
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                  _statusBadge(
                    overdue ? 'Terlambat' : _statusLabel(task.status),
                    color,
                  ),
                ],
              ),
              if (task.description.trim().isNotEmpty) ...[
                const SizedBox(height: 9),
                Text(
                  task.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey.shade700, height: 1.35),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showTaskDetail(Task task, String courseName) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Detail Tugas',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryNavy,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  task.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                _detailRow(Icons.menu_book_outlined, 'Mata Kuliah', courseName),
                _detailRow(
                  Icons.calendar_today_outlined,
                  'Deadline',
                  _formatDate(task.deadline),
                ),
                _detailRow(
                  Icons.flag_outlined,
                  'Status',
                  _isOverdue(task) ? 'Terlambat' : _statusLabel(task.status),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Deskripsi',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  task.description.trim().isEmpty
                      ? 'Tidak ada deskripsi tugas.'
                      : task.description,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryTeal, size: 20),
          const SizedBox(width: 10),
          SizedBox(
            width: 105,
            child: Text(title, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 42),
      child: Column(
        children: [
          Icon(Icons.search_off, size: 56, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          const Text(
            'Tugas tidak ditemukan',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(
            'Coba ubah kata kunci atau filter yang dipilih.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 42),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          const Text(
            'Periksa koneksi database lalu tekan tombol muat ulang.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
