import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:score_app/models.dart';
import 'package:score_app/screens/game_setup_screen.dart';

void main() {
  testWidgets('Teamvorschlag erscheint bei "Th"', (tester) async {
    final team = Team(id: '1', name: 'Thenried E Jugend', sport: Sport.soccer);
    SharedPreferences.setMockInitialValues({
      'teams': [jsonEncode(team.toJson())],
    });
    await tester.pumpWidget(const MaterialApp(home: GameSetupScreen(sport: Sport.soccer)));
    await tester.pumpAndSettle();
    final field = find.byType(TextField).first;
    await tester.enterText(field, 'Th');
    await tester.pumpAndSettle();
    expect(find.text('Thenried E Jugend'), findsOneWidget);
  });
}
