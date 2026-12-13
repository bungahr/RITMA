
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:ritma/main.dart';
import 'package:ritma/features/courses/viewmodels/course_viewmodel.dart';
import 'package:ritma/features/tasks/viewmodels/task_viewmodel.dart';

void main() {
  testWidgets('RITMA app displays its identity', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => CourseViewModel()),
          ChangeNotifierProvider(create: (_) => TaskViewModel()),
        ],
        child: const RitmaApp(),
      ),
    );

    expect(find.text('RITMA'), findsOneWidget);
    expect(find.text('Halo, Mahasiswa! 👋'), findsOneWidget);
    expect(find.text('Find Your Rhythm'), findsOneWidget);
  });
}
