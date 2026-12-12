import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class TaskExplorerView extends StatelessWidget {
  const TaskExplorerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jelajahi')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.explore_outlined, size: 64, color: AppTheme.primaryTeal),
            SizedBox(height: 16),
            Text(
              'Task Explorer',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Fitur ini akan dikembangkan bersama Juwita.'),
          ],
        ),
      ),
    );
  }
}
