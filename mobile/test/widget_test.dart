import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kubgu_app/shared/widgets/app_badge.dart';

void main() {
  testWidgets('AppBadge показывает переданный текст', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppBadge(
            label: 'Хакатоны',
            backgroundColor: Colors.blue,
            textColor: Colors.white,
          ),
        ),
      ),
    );

    expect(find.text('Хакатоны'), findsOneWidget);
  });
}
