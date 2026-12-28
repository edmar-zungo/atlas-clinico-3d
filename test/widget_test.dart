import 'package:atlas_clinico_3d/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AppTheme builds dark clinical Material 3 theme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(),
        darkTheme: AppTheme.darkTheme(),
        themeMode: ThemeMode.dark,
        home: const Scaffold(
          body: Center(child: Text('Atlas Clínico 3D')),
        ),
      ),
    );

    expect(find.text('Atlas Clínico 3D'), findsOneWidget);
  });
}
