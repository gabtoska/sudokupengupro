// Smoke test for Sudoku Pingu Pro.
//
// Verifies that the app's providers wire up correctly and a redesigned screen
// renders. We use the Statistics screen's empty state because it has no
// looping mascot animation, keeping the test deterministic.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sudokupengupro/providers/settings_provider.dart';
import 'package:sudokupengupro/screens/stats_screen.dart';
import 'package:sudokupengupro/services/storage_service.dart';
import 'package:sudokupengupro/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Statistics screen renders its empty state', (tester) async {
    final storage = StorageService();
    await storage.init();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [storageServiceProvider.overrideWithValue(storage)],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: StatsScreen()),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Statistics'), findsOneWidget);
    expect(find.text('No games yet'), findsOneWidget);
  });
}
