import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class CourseView extends StatelessWidget {
  const CourseView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mata Kuliah')),
      body: const Center(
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
              'Manajemen Mata Kuliah',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Fitur ini akan dikembangkan bersama Afifa.'),
          ],
        ),
      ),
    );
  }
}
