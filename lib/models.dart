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

  GameSettings({
    required this.sport,
    this.halves = 2,
    this.halfDurationMinutes = 45,
    this.breakMinutes = 15,
  });
}

class GameEvent {
  final String type; // tor, gelb, rot, zeitstrafe
  final String team; // 'A' oder 'B'
  final int jerseyNumber;
  final String? playerName;
  final DateTime time;

  GameEvent({
    required this.type,
    required this.team,
    required this.jerseyNumber,
    this.playerName,
    required this.time,
  });
}

class GameState {
  final Sport sport;
  final GameSettings settings;
  int scoreA = 0;
  int scoreB = 0;
  int currentHalf = 1;
  int remainingSeconds;
  bool isRunning = false;
  Timer? timer;
  List<GameEvent> events = [];

  GameState({
    required this.sport,
    required this.settings,
    int? remainingSeconds,
  }) : remainingSeconds = remainingSeconds ?? settings.halfDurationMinutes * 60;

  void toggleTimer() {
    isRunning = !isRunning;
    if (isRunning) {
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (remainingSeconds > 0) {
          remainingSeconds--;
        } else {
          _nextHalf();
        }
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