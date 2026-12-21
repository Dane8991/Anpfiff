import 'dart:async';
import 'package:flutter/material.dart';

enum Sport { soccer, basketball, handball }

extension SportExt on Sport {
  String get label {
    switch (this) {
      case Sport.soccer:
        return 'Fußball';
      case Sport.basketball:
        return 'Basketball';
      case Sport.handball:
        return 'Handball';
    }
  }

  IconData get icon {
    switch (this) {
      case Sport.soccer:
        return Icons.sports_soccer;
      case Sport.basketball:
        return Icons.sports_basketball;
      case Sport.handball:
        return Icons.sports_handball;
    }
  }

  Color get color {
    switch (this) {
      case Sport.soccer:
        return const Color(0xFF1B5E20); // Dunkelgrün
      case Sport.basketball:
        return const Color(0xFFE65100); // Dunkelorange
      case Sport.handball:
        return const Color(0xFF1565C0); // Dunkelblau
    }
  }

  bool get isBasketball => this == Sport.basketball;

  /// Basketball zählt Punkte, die anderen Sportarten Tore.
  String get scoreLabel => isBasketball ? 'Punkte' : 'Tor';

  // Spielabschnitte: Basketball hat Viertel, Fußball/Handball Halbzeiten
  String get periodLabel => isBasketball ? 'Viertel' : 'Halbzeit';
  String get periodsLabel => isBasketball ? 'Viertel' : 'Halbzeiten';

  // Standardwerte pro Sportart
  int get defaultPeriods => isBasketball ? 4 : 2;
  int get defaultMinutes => switch (this) {
        Sport.soccer => 45,
        Sport.handball => 30,
        Sport.basketball => 10,
      };
  int get defaultBreak => switch (this) {
        Sport.soccer => 15,
        Sport.handball => 10,
        Sport.basketball => 2,
      };

  /// Ereignisse neben dem Torerfolg, die es in der Sportart gibt.
  List<String> get penaltyTypes => switch (this) {
        Sport.soccer => ['gelb', 'rot'],
        Sport.handball => ['gelb', 'zeitstrafe', 'rot'],
        Sport.basketball => ['foul'],
      };

  String get prefKey => toString().split('.').last;

  static Sport fromPrefKey(String key) {
    try {
      return Sport.values.firstWhere((e) => e.prefKey == key);
    } catch (_) {
      return Sport.soccer;
    }
  }
}

class GameSettings {
  final Sport sport;
  final int halves;
  final int halfDurationMinutes;
  final int breakMinutes;
  final String teamAName;
  final String teamBName;

  GameSettings({
    required this.sport,
    this.halves = 2,
    this.halfDurationMinutes = 45,
    this.breakMinutes = 15,
    this.teamAName = 'Team A',
    this.teamBName = 'Team B',
  });
}

class GameEvent {
  final String type; // tor, gelb, rot, zeitstrafe
  final String team; // 'A' oder 'B'
  final int jerseyNumber;
  final String? playerName;
  final int minute; // Spielminute, abschnittsübergreifend (z. B. 2. HZ ab 46')
  final int period; // Halbzeit bzw. Viertel
  final int points; // bei 'tor': 1 (Basketball: 1, 2 oder 3)

  GameEvent({
    required this.type,
    required this.team,
    required this.jerseyNumber,
    this.playerName,
    required this.minute,
    required this.period,
    this.points = 1,
  });

  Map<String, dynamic> toJson() => {
        'type': type,
        'team': team,
        'jersey': jerseyNumber,
        'name': playerName,
        'minute': minute,
        'period': period,
        'points': points,
      };

  factory GameEvent.fromJson(Map<String, dynamic> j) => GameEvent(
        type: j['type'] as String,
        team: j['team'] as String,
        jerseyNumber: j['jersey'] as int,
        playerName: j['name'] as String?,
        minute: j['minute'] as int,
        period: j['period'] as int,
        points: j['points'] as int? ?? 1,
      );
}

/// Zeitangabe im Protokoll: Basketball "2. V 5'", sonst Spielminute "23'".
String formatEventTime(Sport sport, int periodMinutes, GameEvent e) {
  if (!sport.isBasketball) return "${e.minute}'";
  final inPeriod = e.minute - (e.period - 1) * periodMinutes;
  return "${e.period}. V $inPeriod'";
}

class GameState {
  final Sport sport;
  final GameSettings settings;
  String nameA;
  String nameB;
  int scoreA = 0;
  int scoreB = 0;
  int currentHalf = 1;
  int remainingSeconds;
  bool isRunning = false;
  Timer? timer;
  List<GameEvent> events = [];

  /// Wird bei jedem Timer-Tick aufgerufen, damit der Screen neu zeichnet.
  VoidCallback? onTick;

  /// Automatisch gelernter Kader: Team -> Rückennummer -> Name.
  final Map<String, Map<int, String>> roster = {'A': {}, 'B': {}};

  GameState({
    required this.sport,
    required this.settings,
    int? remainingSeconds,
  })  : nameA = settings.teamAName,
        nameB = settings.teamBName,
        remainingSeconds = remainingSeconds ?? settings.halfDurationMinutes * 60;

  String teamName(String team) => team == 'A' ? nameA : nameB;

  /// Aktuelle Spielminute über alle Halbzeiten (1-basiert).
  int get currentMinute {
    final elapsed = settings.halfDurationMinutes * 60 - remainingSeconds;
    return (currentHalf - 1) * settings.halfDurationMinutes + elapsed ~/ 60 + 1;
  }

  /// Noch nichts passiert? Dann braucht das Verlassen keine Rückfrage.
  bool get hasProgress =>
      events.isNotEmpty ||
      currentHalf > 1 ||
      remainingSeconds != settings.halfDurationMinutes * 60;

  void addEvent(String type, String team, int jersey, String? name, {int points = 1}) {
    events.add(GameEvent(
      type: type,
      team: team,
      jerseyNumber: jersey,
      playerName: name,
      minute: currentMinute,
      period: currentHalf,
      points: points,
    ));
    if (type == 'tor') team == 'A' ? scoreA += points : scoreB += points;
    if (name != null) roster[team]![jersey] = name;
  }

  void removeEvent(GameEvent e) {
    events.remove(e);
    if (e.type == 'tor') e.team == 'A' ? scoreA -= e.points : scoreB -= e.points;
  }

  String eventTime(GameEvent e) => formatEventTime(sport, settings.halfDurationMinutes, e);

  /// Bisherige Torschützen eines Teams (Nummer -> erzielte Tore/Punkte),
  /// die meisten zuerst. Grundlage der Schnellauswahl.
  List<MapEntry<int, int>> scorers(String team) {
    final totals = <int, int>{};
    for (final e in events) {
      if (e.team == team && e.type == 'tor') {
        totals[e.jerseyNumber] = (totals[e.jerseyNumber] ?? 0) + (sport.isBasketball ? e.points : 1);
      }
    }
    return totals.entries.toList()
      ..sort((a, b) => b.value != a.value ? b.value.compareTo(a.value) : a.key.compareTo(b.key));
  }

  void toggleTimer() {
    isRunning = !isRunning;
    if (isRunning) {
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (remainingSeconds > 0) {
          remainingSeconds--;
        } else {
          _nextHalf();
        }
        onTick?.call();
      });
    } else {
      timer?.cancel();
    }
  }

  void _nextHalf() {
    timer?.cancel();
    isRunning = false;
    if (currentHalf < settings.halves) {
      currentHalf++;
      remainingSeconds = settings.halfDurationMinutes * 60;
    }
  }

  void resetTimer() {
    timer?.cancel();
    isRunning = false;
    currentHalf = 1;
    remainingSeconds = settings.halfDurationMinutes * 60;
  }

  String get timerText {
    final m = (remainingSeconds / 60).floor();
    final s = remainingSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String get scoreText => '$scoreA : $scoreB';
}