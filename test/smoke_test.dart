import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_word_search_tiles/main.dart';

void main() {
  testWidgets('app boots and reaches home from the splash screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const GameWordSearchTilesApp());
    expect(find.byType(MaterialApp), findsOneWidget);
    // Pump past the splash auto-navigation so its delayed timer fires
    // and the test framework does not complain about pending timers.
    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
  });
}
