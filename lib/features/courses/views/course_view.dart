import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../models/course.dart';
import '../viewmodels/course_viewmodel.dart';

class CourseView extends StatefulWidget {
  const CourseView({super.key});

  @override
  State<CourseView> createState() => _CourseViewState();
}

class _CourseViewState extends State<CourseView> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CourseViewModel>().loadCourses();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mata Kuliah')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCourseForm(),
        backgroundColor: AppTheme.primaryTeal,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: Consumer<CourseViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.errorMessage != null && viewModel.courses.isEmpty) {
            return Center(child: Text(viewModel.errorMessage!));
          }

          if (viewModel.courses.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.menu_book_outlined,
                    size: 64,
                    color: AppTheme.primaryTeal,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Belum ada mata kuliah',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text('Tekan tombol + untuk menambahkan.'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: viewModel.courses.length,
            itemBuilder: (context, index) {
              final course = viewModel.courses[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppTheme.softTeal,
                    child: Icon(Icons.menu_book, color: AppTheme.primaryTeal),
                  ),
                  title: Text(
                    course.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(course.lecturer ?? 'Dosen belum diisi'),
                      const SizedBox(height: 4),
                      Text(
                        '${viewModel.taskCounts[course.id] ?? 0} Tugas',
                        style: const TextStyle(
                          color: AppTheme.primaryTeal,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        _showCourseForm(course: course);
                      } else if (value == 'delete') {
                        _confirmDelete(course);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Hapus')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showCourseForm({Course? course}) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return _CourseFormDialog(course: course);
      },
    );
  }

  Future<void> _confirmDelete(Course course) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Mata Kuliah?'),
          content: Text('Apakah kamu yakin ingin menghapus "${course.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || course.id == null) return;

    if (!mounted) return;

    final viewModel = context.read<CourseViewModel>();
    final success = await viewModel.removeCourse(course.id!);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Mata kuliah berhasil dihapus.'
              : 'Mata kuliah tidak dapat dihapus karena masih memiliki tugas.',
        ),
      ),
    );
  }
}
class _CourseFormDialog extends StatefulWidget {
  final Course? course;

  const _CourseFormDialog({this.course});

  @override
  State<_CourseFormDialog> createState() => _CourseFormDialogState();
}

class _CourseFormDialogState extends State<_CourseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _lecturerController;

  bool _isSaving = false;

  bool get _isEditing => widget.course != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.course?.name ?? '',
    );
    _lecturerController = TextEditingController(
      text: widget.course?.lecturer ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _lecturerController.dispose();
    super.dispose();
  }

  Future<void> _saveCourse() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);

    final course = Course(
      id: widget.course?.id,
      name: _nameController.text.trim(),
      lecturer: _lecturerController.text.trim().isEmpty
          ? null
          : _lecturerController.text.trim(),
      createdAt: widget.course?.createdAt ?? DateTime.now(),
    );

    try {
      final viewModel = context.read<CourseViewModel>();
      final success = _isEditing
          ? await viewModel.editCourse(course)
          : await viewModel.addCourse(course);

      if (!mounted) return;

      if (success) {
        final messenger = ScaffoldMessenger.of(context);
        Navigator.pop(context);
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Mata kuliah berhasil diperbarui.'
                  : 'Mata kuliah berhasil ditambahkan.',
            ),
          ),
        );
      } else {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Gagal memperbarui mata kuliah.'
                  : 'Gagal menambahkan mata kuliah.',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit Mata Kuliah' : 'Tambah Mata Kuliah'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Mata Kuliah',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama mata kuliah wajib diisi.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _lecturerController,
              decoration: const InputDecoration(
                labelText: 'Nama Dosen (Opsional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _saveCourse,
          child: Text(
            _isSaving
                ? 'Menyimpan...'
                : (_isEditing ? 'Simpan' : 'Tambah'),
          ),
        ),
      ],
    );
  }
}
