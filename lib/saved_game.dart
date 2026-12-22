import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

/// Abgeschlossenes Spiel, lokal gespeichert (Liste von JSON-Strings in SharedPreferences).
class SavedGame {
  static const _key = 'saved_games';

  final DateTime savedAt;
  final Sport sport;
  final String nameA;
  final String nameB;
  final int scoreA;
  final int scoreB;
  final int periods;
  final int periodMinutes;
  final List<GameEvent> events;

  SavedGame({
    required this.savedAt,
    required this.sport,
    required this.nameA,
    required this.nameB,
    required this.scoreA,
    required this.scoreB,
    required this.periods,
    required this.periodMinutes,
    required this.events,
  });

  factory SavedGame.fromState(GameState s) => SavedGame(
        savedAt: DateTime.now(),
        sport: s.sport,
        nameA: s.nameA,
        nameB: s.nameB,
        scoreA: s.scoreA,
        scoreB: s.scoreB,
        periods: s.settings.halves,
        periodMinutes: s.settings.halfDurationMinutes,
        events: List.of(s.events),
      );

  Map<String, dynamic> toJson() => {
        'savedAt': savedAt.toIso8601String(),
        'sport': sport.prefKey,
        'nameA': nameA,
        'nameB': nameB,
        'scoreA': scoreA,
        'scoreB': scoreB,
        'periods': periods,
        'periodMinutes': periodMinutes,
        'events': events.map((e) => e.toJson()).toList(),
      };

  factory SavedGame.fromJson(Map<String, dynamic> j) => SavedGame(
        savedAt: DateTime.parse(j['savedAt'] as String),
        sport: SportExt.fromPrefKey(j['sport'] as String),
        nameA: j['nameA'] as String,
        nameB: j['nameB'] as String,
        scoreA: j['scoreA'] as int,
        scoreB: j['scoreB'] as int,
        periods: j['periods'] as int,
        periodMinutes: j['periodMinutes'] as int,
        events: [
          for (final e in j['events'] as List) GameEvent.fromJson(e as Map<String, dynamic>),
        ],
      );

  String teamName(String team) => team == 'A' ? nameA : nameB;

  /// Spielbericht als Text, z. B. zum Teilen per Messenger.
  String toShareText() {
    final d = savedAt;
    String two(int n) => n.toString().padLeft(2, '0');
    final b = StringBuffer()
      ..writeln(sport.label)
      ..writeln('${two(d.day)}.${two(d.month)}.${d.year}')
      ..writeln('$nameA $scoreA : $scoreB $nameB');
    if (events.isNotEmpty) b.writeln();
    for (final e in events) {
      final time = formatEventTime(sport, periodMinutes, e, regularPeriods: periods);
      final who = e.playerName != null ? '#${e.jerseyNumber} ${e.playerName}' : '#${e.jerseyNumber}';
      b.writeln('$time ${_label(e)} $who (${teamName(e.team)})');
    }
    return b.toString().trimRight();
  }

  String _label(GameEvent e) => switch (e.type) {
        'tor' => sport.isBasketball ? '+${e.points}' : 'Tor',
        'gelb' => 'Gelbe Karte',
        'rot' => 'Rote Karte',
        'zeitstrafe' => 'Zeitstrafe',
        'foul' => 'Foul',
        _ => 'Ereignis',
      };

  /// Alle gespeicherten Spiele, neueste zuerst.
  static Future<List<SavedGame>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final games = <SavedGame>[];
    for (final raw in prefs.getStringList(_key) ?? const <String>[]) {
      try {
        games.add(SavedGame.fromJson(jsonDecode(raw) as Map<String, dynamic>));
      } catch (_) {
        // beschädigten Eintrag überspringen
      }
    }
    games.sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return games;
  }

  static Future<void> _writeAll(List<SavedGame> games) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, [for (final g in games) jsonEncode(g.toJson())]);
  }

  static Future<void> add(SavedGame game) async {
    final games = await loadAll();
    games.add(game);
    await _writeAll(games);
  }

  static Future<void> remove(SavedGame game) async {
    final games = await loadAll();
    games.removeWhere((g) => g.savedAt == game.savedAt);
    await _writeAll(games);
  }
}
