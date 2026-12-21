import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:score_app/main.dart';

void main() {
  testWidgets('Startscreen zeigt Sportarten, wenn Tutorial ausgeblendet', (tester) async {
    SharedPreferences.setMockInitialValues({'tutorial_hidden': true});
    await tester.pumpWidget(const ScoreApp());
    await tester.pumpAndSettle();
    expect(find.text('Fußball'), findsWidgets);
  });

  testWidgets('Tutorial erscheint beim ersten Start und führt zur Sportauswahl', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ScoreApp());
    await tester.pumpAndSettle();
    expect(find.text('Willkommen bei Anpfiff'), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text("Los geht's"));
    await tester.pumpAndSettle();
    expect(find.text('Fußball'), findsWidgets);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('tutorial_hidden'), true);
  });
}
