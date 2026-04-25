import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_word_search_tiles/main.dart';

void main() {
  testWidgets('app boots without crashing', (tester) async {
    await tester.pumpWidget(const GameWordSearchTilesApp());
    await tester.pump();
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
