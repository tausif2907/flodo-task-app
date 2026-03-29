import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:task_management_app/main.dart';
import 'package:task_management_app/services/storage_service.dart';
import 'package:task_management_app/providers/task_provider.dart';

void main() {
  testWidgets('App smoke test — HomeScreen renders', (WidgetTester tester) async {
    // Set up mock SharedPreferences with no stored data
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storageService = StorageService(prefs);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => TaskProvider(storageService),
          ),
        ],
        child: const TaskApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Verify the home screen renders with the title
    expect(find.text('Tasks'), findsOneWidget);

    // Verify the FAB is present
    expect(find.text('New Task'), findsOneWidget);

    // Verify the search bar is present
    expect(find.byType(TextField), findsOneWidget);
  });
}
