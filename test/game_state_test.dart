import 'package:flutter_test/flutter_test.dart';
import 'package:score_app/models.dart';

GameState _soccer() => GameState(
      sport: Sport.soccer,
      settings: GameSettings(sport: Sport.soccer, halves: 2, halfDurationMinutes: 45),
    );

void main() {
  test('Ereignis löschen und wiederherstellen korrigiert den Spielstand', () {
    final s = _soccer()..addEvent('tor', 'A', 9, 'Max');
    s.addEvent('tor', 'B', 7, null);
    final e = s.events.first;
    final i = s.removeEvent(e);
    expect(s.scoreA, 0);
    s.restoreEvent(i, e);
    expect(s.scoreA, 1);
    expect(s.events.first, e);
  });

  test('Nachspielzeit wird als 45+n protokolliert', () {
    final s = _soccer()
      ..remainingSeconds = 0
      ..inStoppage = true
      ..stoppageSeconds = 130;
    s.addEvent('tor', 'A', 9, null);
    expect(s.eventTime(s.events.single), "45+3'");
  });

  test('Verlängerung nur nach Spielende, mit eigener Zählung', () {
    final s = _soccer();
    s.startOvertime();
    expect(s.currentHalf, 1); // noch nicht zu Ende: ignoriert
    s.endPeriod();
    s.endPeriod();
    expect(s.finished, isTrue);
    s.startOvertime();
    expect(s.periodTitle, 'Verlängerung 1');
    expect(s.remainingSeconds, 15 * 60);
    s.addEvent('tor', 'B', 7, null);
    expect(s.events.single.minute, 91);
    s.resetTimer();
    expect(s.currentHalf, 1);
    expect(s.finished, isFalse);
  });
}
