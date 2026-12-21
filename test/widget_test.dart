import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:score_app/main.dart';

void main() {
  testWidgets('Startscreen zeigt Sportarten', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ScoreApp());
    await tester.pumpAndSettle();
    expect(find.text('Fußball'), findsWidgets);
  });
}
