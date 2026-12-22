import 'package:flutter/material.dart';
import '../vibrate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import '../models.dart';
import '../saved_game.dart';
import '../widgets/event_dialog.dart';
import '../widgets/app_drawer.dart';

const _yellow = Color(0xFFFFD600);
const _red = Color(0xFFD50000);

class GameScreen extends StatefulWidget {
  final GameSettings settings;
  const GameScreen({super.key, required this.settings});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameState _state;

  @override
  void initState() {
    super.initState();
    _state = GameState(sport: widget.settings.sport, settings: widget.settings)
      ..onTick = () {
        if (mounted) setState(() {});
      }
      ..onHalfEnd = _vibrateIfEnabled;
    SharedPreferences.getInstance().then((p) => _state.countStoppage = p.getBool('stoppage_enabled') ?? false);
  }

  Future<void> _vibrateIfEnabled(bool isFinal) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('vibration_enabled') ?? false) await playPeriodEndVibration(_state.sport, isFinal: isFinal);
  }
  @override
  void dispose() {
    _state.onTick = null;
    _state.onHalfEnd = null;
    _state.timer?.cancel();
    super.dispose();
  }

  void _toggleTimer() => setState(() => _state.toggleTimer());
  void _resetTimer() => setState(() => _state.resetTimer());

  void _add(String type, String team, {int points = 1}) {
    final sport = _state.sport;
    // Schnellauswahl nur beim Torerfolg: bisherige Torschützen des Teams
    final picks = type != 'tor'
        ? <QuickPick>[]
        : [
            for (final s in _state.scorers(team))
              QuickPick(
                jersey: s.key,
                name: _state.roster[team]![s.key],
                label: '#${s.key}${_state.roster[team]![s.key] != null ? ' ${_state.roster[team]![s.key]}' : ''}'
                    ' (${sport.isBasketball ? '${s.value} Pkt' : s.value == 1 ? '1 Tor' : '${s.value} Tore'})',
              ),
          ];
    showEventDialog(
      context: context,
      title: '${eventLabel(sport, type, points: points)} – ${_state.teamName(team)}',
      quickPicks: picks,
      suggestName: (j) => _state.roster[team]![j],
      onSaved: (j, n) => setState(() => _state.addEvent(type, team, j, n, points: points)),
    );
  }

  /// Spiel abschließen: Endstand und Protokoll lokal speichern.
  Future<void> _finishGame() async {
    final save = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Spiel beenden?'),
        content: Text('Endstand ${_state.nameA} ${_state.scoreA} : ${_state.scoreB} ${_state.nameB}\n'
            'wird mit dem Protokoll gespeichert.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Abbrechen')),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Speichern & beenden'),
          ),
        ],
      ),
    );
    if (save != true) return;
    _state.timer?.cancel();
    await SavedGame.add(SavedGame.fromState(_state));
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(const SnackBar(content: Text('Spiel gespeichert')));
  }

  /// Rückfrage, damit ein laufendes Spiel nicht versehentlich verloren geht.
  /// true = Spiel darf verworfen werden (auch ohne Fortschritt).
  Future<bool> _confirmDiscard() async {
    if (!_state.hasProgress) return true;
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Spiel beenden?'),
        content: const Text('Der aktuelle Spielstand und das Protokoll gehen verloren.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Weiterspielen')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Beenden'),
          ),
        ],
      ),
    );
    return leave == true;
  }

  Future<void> _confirmLeave() async {
    if (await _confirmDiscard() && mounted) Navigator.of(context).pop();
  }

  Future<void> _renameTeam(String team) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(initial: _state.teamName(team)),
    );
    if (name == null || name.isEmpty) return;
    setState(() => team == 'A' ? _state.nameA = name : _state.nameB = name);
  }

  void _share() => Share.share('''
${_state.sport.label}
${_state.nameA} ${_state.scoreA} : ${_state.scoreB} ${_state.nameB}
${_state.periodTitle}, ${_state.currentMinute}. Minute
''');

  @override
  Widget build(BuildContext context) {
    final sportColor = _state.sport.color;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: DefaultTabController(
      length: 2,
      child: Scaffold(
        drawer: AppDrawer(confirmLeave: _confirmDiscard),
        appBar: AppBar(
          title: Text('${_state.sport.label} – Live'),
          centerTitle: true,
          backgroundColor: sportColor,
          foregroundColor: Colors.white,
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              tooltip: 'Menü',
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          actions: [
            IconButton(icon: const Icon(Icons.share), tooltip: 'Teilen', onPressed: _share),
            IconButton(icon: const Icon(Icons.flag), tooltip: 'Spiel beenden', onPressed: _finishGame),
          ],
        ),
        body: Column(
          children: [
            _buildHeader(sportColor),
            TabBar(
              labelColor: sportColor,
              indicatorColor: sportColor,
              tabs: [Tab(text: _state.nameA), Tab(text: _state.nameB)],
            ),
            Expanded(
              child: TabBarView(
                children: [_buildTeamPage('A'), _buildTeamPage('B')],
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }

  /// Score, Halbzeit, Uhr und Steuerung – kompakt.
  Widget _buildHeader(Color sportColor) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _ScoreColumn(name: _state.nameA, score: _state.scoreA, color: sportColor, onRename: () => _renameTeam('A'))),
              Column(
                children: [
                  Text(_state.periodTitle,
                      style: TextStyle(fontWeight: FontWeight.w700, color: sportColor)),
                  Text(
                    _state.timerText,
                    style: TextStyle(color: _state.inStoppage ? _red : null, fontSize: 40, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                  ),
                ],
              ),
              Expanded(child: _ScoreColumn(name: _state.nameB, score: _state.scoreB, color: sportColor, onRename: () => _renameTeam('B'))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                icon: Icon(_state.isRunning ? Icons.pause : Icons.play_arrow),
                label: Text(_state.isRunning ? 'Stopp' : 'Start'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _state.isRunning ? _red : sportColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(130, 44),
                ),
                onPressed: _state.finished ? null : _toggleTimer,
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.refresh, size: 20),
                label: const Text('Reset'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(110, 44)),
                onPressed: _resetTimer,
              ),
            ],
          ),
          if (_state.inStoppage || (_state.countStoppage && _state.isRunning && _state.remainingSeconds == 0))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: FilledButton.icon(
                icon: const Icon(Icons.sports),
                label: Text('${_state.sport.periodLabel} beenden'),
                onPressed: _state.inStoppage ? () => setState(_state.endPeriod) : null,
              ),
            ),
          if (_state.finished)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                children: [
                  Text('Spielende', style: TextStyle(fontWeight: FontWeight.w700, color: sportColor)),
                  TextButton.icon(
                    icon: const Icon(Icons.add_alarm),
                    label: Text('Verlängerung (${_state.sport.overtimePeriods} × ${_state.sport.overtimeMinutes} min)'),
                    onPressed: () => setState(_state.startOvertime),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Eine Seite pro Team: Eingabe-Buttons und eigenes Protokoll.
  Widget _buildTeamPage(String team) {
    final events = _state.events.where((e) => e.team == team).toList().reversed.toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // Basketball: +1/+2/+3 Punkte, sonst ein Tor-Button
              if (_state.sport.isBasketball)
                Row(
                  children: [
                    for (final p in [1, 2, 3]) ...[
                      if (p > 1) const SizedBox(width: 10),
                      Expanded(child: _scoreButton('+$p', () => _add('tor', team, points: p))),
                    ],
                  ],
                )
              else
                SizedBox(width: double.infinity, child: _scoreButton('Tor', () => _add('tor', team))),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final (i, t) in _state.sport.penaltyTypes.indexed) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(child: _penaltyButton(t, team)),
                  ],
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: events.isEmpty
              ? const Center(child: Text('Noch keine Ereignisse', style: TextStyle(color: Colors.grey)))
              : ListView.separated(
                  itemCount: events.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) => _eventTile(events[i]),
                ),
        ),
      ],
    );
  }

  Widget _scoreButton(String label, VoidCallback onPressed) {
    return SizedBox(
      height: 60,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _state.sport.color,
          foregroundColor: Colors.white,
        ),
        onPressed: onPressed,
        child: Text(label, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _penaltyButton(String type, String team) {
    final (label, bg, fg) = switch (type) {
      'gelb' => ('Gelb', _yellow, Colors.black),
      'rot' => ('Rot', _red, Colors.white),
      'zeitstrafe' => ('Zeitstrafe', Colors.blueGrey.shade700, Colors.white),
      _ => ('Foul', Colors.blueGrey.shade700, Colors.white),
    };
    return _cardButton(label, bg, fg, () => _add(type, team));
  }

  Widget _cardButton(String label, Color bg, Color fg, VoidCallback onPressed) {
    return SizedBox(
      height: 64,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        onPressed: onPressed,
        child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  /// Ereignis löschen; per Snackbar rückgängig zu machen.
  void _removeEvent(GameEvent e) {
    late final int index;
    setState(() => index = _state.removeEvent(e));
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(SnackBar(
      content: Text('${eventLabel(_state.sport, e.type, points: e.points)} #${e.jerseyNumber} gelöscht'),
      action: SnackBarAction(label: 'Rückgängig', onPressed: () => setState(() => _state.restoreEvent(index, e))),
    ));
  }

  Widget _eventTile(GameEvent e) {
    final cardColor = switch (e.type) {
      'gelb' => _yellow,
      'rot' => _red,
      _ => null,
    };
    return ListTile(
      leading: SizedBox(
        width: 88,
        child: Row(
          children: [
            Text(_state.eventTime(e), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(width: 8),
            if (cardColor != null)
              Container(
                width: 14,
                height: 20,
                decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(2)),
              ),
          ],
        ),
      ),
      title: Text(cardColor != null ? '#${e.jerseyNumber}' : '${eventLabel(_state.sport, e.type, points: e.points)} – #${e.jerseyNumber}'),
      subtitle: e.playerName != null ? Text(e.playerName!) : null,
      trailing: IconButton(
        icon: const Icon(Icons.close, size: 20),
        tooltip: 'Löschen',
        onPressed: () => _removeEvent(e),
      ),
    );
  }
}

/// Dialog besitzt seinen Controller selbst, damit er erst nach der
/// Ausblend-Animation freigegeben wird.
class _RenameDialog extends StatefulWidget {
  final String initial;
  const _RenameDialog({required this.initial});

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Teamname ändern'),
      content: TextField(controller: _controller, autofocus: true),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('OK'),
        ),
      ],
    );
  }
}

class _ScoreColumn extends StatelessWidget {
  final String name;
  final int score;
  final Color color;
  final VoidCallback onRename;

  const _ScoreColumn({
    required this.name,
    required this.score,
    required this.color,
    required this.onRename,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onRename,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, decoration: TextDecoration.underline, decorationStyle: TextDecorationStyle.dotted),
            ),
          ),
        ),
        Text('$score', style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}
