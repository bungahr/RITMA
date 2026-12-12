import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          AppConstants.appName,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Halo, Mahasiswa!',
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
            const Card(
              child: ListTile(
                leading: Icon(
                  Icons.assignment_outlined,
                  color: AppTheme.primaryTeal,
                ),
                title: Text('Total Tugas'),
                subtitle: Text('Ringkasan tugas akan ditampilkan di sini.'),
              ),
            ),
            const Card(
              child: ListTile(
                leading: Icon(
                  Icons.menu_book_outlined,
                  color: AppTheme.primaryTeal,
                ),
                title: Text('Mata Kuliah'),
                subtitle: Text('Daftar mata kuliah akan ditampilkan di sini.'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
