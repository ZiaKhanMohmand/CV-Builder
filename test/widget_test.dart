// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:cv_resume_builder/main.dart';
import 'package:provider/provider.dart';
import 'package:cv_resume_builder/providers/cv_provider.dart';
import 'package:cv_resume_builder/services/premium_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Provide required ChangeNotifiers and build the app.
    final cvProvider = CVProvider();
    final premiumService = PremiumService();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: cvProvider),
          ChangeNotifierProvider.value(value: premiumService),
        ],
        child: const CVBuilderApp(showOnboarding: false),
      ),
    );

    // Let the widget tree settle and verify the app built without exceptions.
    await tester.pumpAndSettle();
    expect(find.byType(CVBuilderApp), findsOneWidget);
  });
}
