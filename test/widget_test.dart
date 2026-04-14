import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediai/app.dart';

void main() {
  testWidgets('MediAI Pro starts without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MediAIApp()),
    );
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
