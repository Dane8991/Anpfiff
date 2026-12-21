import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';
import 'models.dart';

/// Muster in Millisekunden (Pause, Vibration, Pause, Vibration, ...).
List<int> _whistle(int pfiffe) {
  final pattern = <int>[0];
  for (var i = 0; i < pfiffe; i++) {
    if (i > 0) pattern.add(250);
    pattern.add(i == pfiffe - 1 && pfiffe == 3 ? 900 : 500);
  }
  return pattern;
}

Future<void> _play(List<int> pattern) async {
  if (await Vibration.hasVibrator() == true) {
    await Vibration.vibrate(pattern: pattern);
  } else {
    await HapticFeedback.vibrate(); // Gerät ohne Motor (z. B. Emulator, iPad)
  }
}

/// Test-Button in den Einstellungen: Schlusspfiff (3 Pfiffe).
Future<void> playWhistleVibration() => _play(_whistle(3));

/// Signal am Ende eines Abschnitts, je nach Sportart:
/// - Fußball: Pause 2 Pfiffe, Schlusspfiff 3 Pfiffe (Schiedsrichter)
/// - Basketball/Handball: ein langes Signal (Horn/Summer des Zeitnehmers),
///   beim Spielende etwas länger. (Annahme, bei Bedarf anpassen.)
Future<void> playPeriodEndVibration(Sport sport, {required bool isFinal}) {
  switch (sport) {
    case Sport.soccer:
      return _play(_whistle(isFinal ? 3 : 2));
    case Sport.basketball:
    case Sport.handball:
      return _play([0, isFinal ? 2000 : 1200]);
  }
}
