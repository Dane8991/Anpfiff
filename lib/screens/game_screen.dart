import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models.dart';
import '../widgets/event_dialog.dart';

class GameScreen extends StatefulWidget {
  final GameSettings settings;
  const GameScreen({super.key, required this.settings});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameState _state;

  @override
  void initState() {
    super.initState();
    _state = GameState(sport: widget.settings.sport, settings: widget.settings);
  }

  @override
  void dispose() {
    _state.timer?.cancel();
    super.dispose();
  }

  void _toggleTimer() => setState(() => _state.toggleTimer());
  void _resetTimer() => setState(() => _state.resetTimer());

  String _l(String t) => switch (t) {
        'tor' => 'Tor',
        'gelb' => 'Gelbe Karte',
        'rot' => 'Rote Karte',
        'zeitstrafe' => 'Zeitstrafe',
        _ => 'Ereignis',
      };

  IconData _eventIcon(String t) => switch (t) {
        'tor' => Icons.sports_soccer,
        'gelb' => Icons.remove_circle_outline,
        'rot' => Icons.cancel,
        'zeitstrafe' => Icons.timer,
        _ => Icons.flag,
      };

  Color _eventColor(String t) => switch (t) {
        'tor' => const Color(0xFF1B5E20),
        'gelb' => const Color(0xFFE65100),
        'rot' => const Color(0xFFB71C1C),
        'zeitstrafe' => const Color(0xFF1565C0),
        _ => const Color(0xFF212121),
      };

  void _add(String t, String tm) {
    showEventDialog(
      context: context,
      type: t,
      team: tm,
      onSaved: (j, n) => setState(() {
        _state.events.add(
          GameEvent(type: t, team: tm, jerseyNumber: j, playerName: n, time: DateTime.now()),
        );
        if (t == 'tor') tm == 'A' ? _state.scoreA++ : _state.scoreB++;
      }),
    );
  }

  void _share() => Share.share('''
${_state.sport.label}
Team A ${_state.scoreA} - ${_state.scoreB} Team B
Halbzeit ${_state.currentHalf} von ${_state.settings.halves}
Verbleibend: ${_state.timerText}
''');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sportColor = _state.sport.color;

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: Text('${_state.sport.label} – Live'),
        centerTitle: true,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [sportColor, sportColor.withOpacity(0.7)],
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Colors.white),
            onPressed: _share,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Container(
              margin: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: sportColor.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: sportColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_state.currentHalf}. Halbzeit',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: sportColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _ScoreColumn(
                        label: 'Team A',
                        score: _state.scoreA,
                        color: sportColor,
                      ),
                      Container(
                        width: 2,
                        height: 60,
                        color: Colors.grey.shade300,
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                      ),
                      _ScoreColumn(
                        label: 'Team B',
                        score: _state.scoreB,
                        color: sportColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text(
                    _state.timerText,
                    style: const TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                      letterSpacing: -2,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: _state.isRunning
                              ? const Color(0xFFB71C1C)
                              : sportColor,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: (_state.isRunning
                                      ? const Color(0xFFB71C1C)
                                      : sportColor)
                                  .withOpacity(0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: Icon(
                            _state.isRunning ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                            size: 28,
                          ),
                          onPressed: _toggleTimer,
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            minimumSize: const Size(56, 56),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.refresh, size: 20),
                        label: const Text('Reset'),
                        onPressed: _resetTimer,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: sportColor,
                          side: BorderSide(color: sportColor, width: 1.5),
                          minimumSize: const Size(110, 56),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 0.85,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: 8,
                itemBuilder: (_, i) {
                  final isTeamA = i.isEven;
                  final eventType = ['tor', 'gelb', 'rot', 'zeitstrafe'][i ~/ 2];
                  final label = '${isTeamA ? 'A' : 'B'} ${_l(eventType)}';
                  return _EventButton(
                    type: eventType,
                    team: isTeamA ? 'A' : 'B',
                    label: label,
                    onPressed: () => _add(eventType, isTeamA ? 'A' : 'B'),
                  );
                },
              ),
            ),
          ),
          if (_state.events.isNotEmpty)
            Expanded(
              flex: 2,
              child: Container(
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: sportColor.withOpacity(0.05),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.list, color: sportColor, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Ereignisse (${_state.events.length})',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: _state.events.length,
                        itemBuilder: (_, i) {
                          final e = _state.events[i];
                          final time =
                              '${e.time.hour.toString().padLeft(2, '0')}:${e.time.minute.toString().padLeft(2, '0')}:${e.time.second.toString().padLeft(2, '0')}';
                          final isLast = i == _state.events.length - 1;
                          return Column(
                            children: [
                              ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                leading: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: _eventColor(e.type).withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    _eventIcon(e.type),
                                    color: _eventColor(e.type),
                                    size: 22,
                                  ),
                                ),
                                title: Text(
                                  '${_l(e.type)} – Team ${e.team}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                subtitle: Text(
                                  'Nr. ${e.jerseyNumber}${e.playerName != null ? ' · ${e.playerName}' : ''}   $time',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                                  ),
                                ),
                                trailing: isLast
                                    ? Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: sportColor.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'Jetzt',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: sportColor,
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                              if (i < _state.events.length - 1)
                                Divider(
                                  height: 1,
                                  indent: 72,
                                  endIndent: 16,
                                  color: Colors.grey.shade200,
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ScoreColumn extends StatelessWidget {
  final String label;
  final int score;
  final Color color;

  const _ScoreColumn({
    required this.label,
    required this.score,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$score',
          style: TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _EventButton extends StatelessWidget {
  final String type;
  final String team;
  final String label;
  final VoidCallback onPressed;

  const _EventButton({
    required this.type,
    required this.team,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final color = switch (type) {
      'tor' => const Color(0xFF1B5E20),
      'gelb' => const Color(0xFFE65100),
      'rot' => const Color(0xFFB71C1C),
      'zeitstrafe' => const Color(0xFF1565C0),
      _ => const Color(0xFF212121),
    };
    final icon = switch (type) {
      'tor' => Icons.sports_soccer,
      'gelb' => Icons.remove_circle_outline,
      'rot' => Icons.cancel,
      'zeitstrafe' => Icons.timer,
      _ => Icons.flag,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.3), width: 1.5),
          ),
          child: IconButton(
            icon: Icon(icon, color: color, size: 24),
            onPressed: onPressed,
            style: IconButton.styleFrom(
              backgroundColor: Colors.transparent,
              padding: const EdgeInsets.all(14),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}