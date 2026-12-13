import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../courses/models/course.dart';
import '../../courses/viewmodels/course_viewmodel.dart';
import '../models/task.dart';
import '../viewmodels/task_viewmodel.dart';

class TaskView extends StatefulWidget {
  const TaskView({super.key});

  @override
  State<TaskView> createState() => _TaskViewState();
}

class _TaskViewState extends State<TaskView> {
  String _searchQuery = '';
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<TaskViewModel>().loadTasks();
      context.read<CourseViewModel>().loadCourses();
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

  List<Task> _filterTasks(List<Task> tasks) {
    return tasks.where((task) {
      final matchesSearch = task.title.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );

      final matchesStatus =
          _selectedFilter == 'all' || task.status == _selectedFilter;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showTaskForm({
    Task? task,
    required List<Course> courses,
  }) async {
    if (courses.isEmpty) {
      _showMessage('Tambahkan mata kuliah terlebih dahulu.');
      return;
    }

    final result = await showDialog<Task>(
      context: context,
      builder: (context) {
        return TaskFormDialog(courses: courses, task: task);
      },
    );

    if (result == null || !mounted) return;

    final viewModel = context.read<TaskViewModel>();

    final success = task == null
        ? await viewModel.addTask(result)
        : await viewModel.editTask(result);

    if (!mounted) return;

    _showMessage(
      success
          ? task == null
                ? 'Tugas berhasil ditambahkan.'
                : 'Tugas berhasil diperbarui.'
          : 'Gagal menyimpan tugas.',
    );
  }

  Future<void> _deleteTask(Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Tugas'),
          content: Text('Yakin ingin menghapus "${task.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || task.id == null || !mounted) return;

    final success = await context.read<TaskViewModel>().removeTask(task.id!);

    if (!mounted) return;

    _showMessage(
      success ? 'Tugas berhasil dihapus.' : 'Gagal menghapus tugas.',
    );
  }

  Future<void> _changeStatus(Task task, String status) async {
    if (task.id == null) return;

    final success = await context.read<TaskViewModel>().changeTaskStatus(
      task.id!,
      status,
    );

    if (!mounted) return;

    if (!success) {
      _showMessage('Gagal mengubah status tugas.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Tugas')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final courses = context.read<CourseViewModel>().courses;
          _showTaskForm(courses: courses);
        },
        backgroundColor: AppTheme.primaryTeal,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: Consumer2<TaskViewModel, CourseViewModel>(
        builder: (context, taskVM, courseVM, child) {
          if (taskVM.isLoading || courseVM.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (taskVM.errorMessage != null && taskVM.tasks.isEmpty) {
            return Center(child: Text(taskVM.errorMessage!));
          }

          final tasks = _filterTasks(taskVM.tasks);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Cari tugas...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    _buildFilterChip('all', 'Semua'),
                    _buildFilterChip('pending', 'Belum'),
                    _buildFilterChip('in_progress', 'Dikerjakan'),
                    _buildFilterChip('completed', 'Selesai'),
                  ],
                ),
              ),

              Expanded(
                child: tasks.isEmpty
                    ? _buildEmptyState(taskVM.tasks.isEmpty)
                    : RefreshIndicator(
                        onRefresh: () async {
                          await taskVM.loadTasks();
                          await courseVM.loadCourses();
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                          itemCount: tasks.length,
                          itemBuilder: (context, index) {
                            final task = tasks[index];

                            final course = courseVM.courses
                                .where((item) => item.id == task.courseId)
                                .firstOrNull;

                            return _buildTaskCard(task, course);
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final selected = _selectedFilter == value;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: AppTheme.softTeal,
        onSelected: (_) {
          setState(() {
            _selectedFilter = value;
          });
        },
      ),
    );
  }

  Widget _buildEmptyState(bool noTasks) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              noTasks ? Icons.assignment_outlined : Icons.search_off_outlined,
              size: 64,
              color: AppTheme.primaryTeal,
            ),
            const SizedBox(height: 16),
            Text(
              noTasks ? 'Belum Ada Tugas' : 'Tugas Tidak Ditemukan',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              noTasks
                  ? 'Tambahkan tugas kuliahmu melalui tombol +.'
                  : 'Coba gunakan kata kunci atau filter lain.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(Task task, Course? course) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    task.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      final courses = context.read<CourseViewModel>().courses;
                      _showTaskForm(task: task, courses: courses);
                    } else if (value == 'delete') {
                      _deleteTask(task);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Hapus')),
                  ],
                ),
              ],
            ),

            if (course != null)
              Text(
                course.name,
                style: const TextStyle(
                  color: AppTheme.primaryTeal,
                  fontWeight: FontWeight.w600,
                ),
              ),

            if (task.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(task.description),
            ],

            const SizedBox(height: 12),

            Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 16),
                const SizedBox(width: 6),
                Text('Deadline: ${_formatDate(task.deadline)}'),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor(task.status).withAlpha(25),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _statusLabel(task.status),
                      style: TextStyle(
                        color: _statusColor(task.status),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Ubah status',
                  onSelected: (value) => _changeStatus(task, value),
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'pending',
                      child: Text('Belum dikerjakan'),
                    ),
                    PopupMenuItem(
                      value: 'in_progress',
                      child: Text('Dikerjakan'),
                    ),
                    PopupMenuItem(value: 'completed', child: Text('Selesai')),
                  ],
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.more_horiz),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class TaskFormDialog extends StatefulWidget {
  final List<Course> courses;
  final Task? task;

  const TaskFormDialog({super.key, required this.courses, this.task});

  @override
  State<TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends State<TaskFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  int? _selectedCourseId;
  late DateTime _deadline;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.task?.title ?? '');

    _descriptionController = TextEditingController(
      text: widget.task?.description ?? '',
    );

    _selectedCourseId =
        widget.task?.courseId ??
        widget.courses.firstWhere((course) => course.id != null).id;

    _deadline =
        widget.task?.deadline ?? DateTime.now().add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDeadline() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (selectedDate != null) {
      setState(() {
        _deadline = selectedDate;
      });
    }
  }

  void _saveTask() {
    if (!_formKey.currentState!.validate()) return;

    final task = Task(
      id: widget.task?.id,
      courseId: _selectedCourseId!,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      deadline: _deadline,
      status: widget.task?.status ?? 'pending',
      createdAt: widget.task?.createdAt ?? DateTime.now(),
    );

    Navigator.pop(context, task);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.task == null ? 'Tambah Tugas' : 'Edit Tugas'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Tugas',
                    prefixIcon: Icon(Icons.assignment_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama tugas harus diisi.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi',
                    alignLabelWithHint: true,
                  ),
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<int>(
                  isExpanded: true,
                  initialValue: _selectedCourseId,
                  decoration: const InputDecoration(labelText: 'Mata Kuliah'),
                  items: widget.courses
                      .where((course) => course.id != null)
                      .map((course) {
                        return DropdownMenuItem<int>(
                          value: course.id,
                          child: SizedBox(
                            width: double.infinity,
                            child: Text(
                              course.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        );
                      })
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCourseId = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Pilih mata kuliah.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.calendar_month,
                    color: AppTheme.primaryTeal,
                  ),
                  title: const Text('Deadline'),
                  subtitle: Text(
                    '${_deadline.day}/${_deadline.month}/${_deadline.year}',
                  ),
                  trailing: const Icon(Icons.edit_calendar),
                  onTap: _selectDeadline,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _saveTask,
          style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryTeal),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
