import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models.dart';
import '../saved_game.dart';
import '../widgets/event_dialog.dart';

String _date(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year} '
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Liste aller gespeicherten Spiele.
class SavedGamesScreen extends StatefulWidget {
  const SavedGamesScreen({super.key});

  @override
  State<SavedGamesScreen> createState() => _SavedGamesScreenState();
}

class _SavedGamesScreenState extends State<SavedGamesScreen> {
  late Future<List<SavedGame>> _games = SavedGame.loadAll();

  void _reload() => setState(() => _games = SavedGame.loadAll());

  Future<bool> _confirmDelete(SavedGame g) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Spiel löschen?'),
        content: Text('${g.nameA} ${g.scoreA} : ${g.scoreB} ${g.nameB} wird endgültig entfernt.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Abbrechen')),
          ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Löschen')),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _delete(SavedGame g) async {
    await SavedGame.remove(g);
    _reload();
  }

  Future<void> _open(SavedGame game) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => SavedGameDetailScreen(game: game)));
    if (mounted) _reload(); // evtl. gelöscht
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gespeicherte Spiele'), centerTitle: true),
      body: FutureBuilder<List<SavedGame>>(
        future: _games,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final games = snapshot.data!;
          if (games.isEmpty) {
            return const Center(child: Text('Noch keine Spiele gespeichert', style: TextStyle(color: Colors.grey)));
          }
          return ListView.separated(
            itemCount: games.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final g = games[i];
              return Dismissible(
                key: ValueKey(g.savedAt.toIso8601String()),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (_) => _confirmDelete(g),
                onDismissed: (_) => _delete(g),
                child: ListTile(
                  leading: Icon(g.sport.icon, color: g.sport.color, size: 32),
                  title: Text('${g.nameA}  ${g.scoreA} : ${g.scoreB}  ${g.nameB}',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${g.sport.label} · ${_date(g.savedAt)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.share),
                    tooltip: 'Teilen',
                    onPressed: () => Share.share(g.toShareText()),
                  ),
                  onTap: () => _open(g),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Endstand und Protokoll eines gespeicherten Spiels.
class SavedGameDetailScreen extends StatelessWidget {
  final SavedGame game;
  const SavedGameDetailScreen({super.key, required this.game});

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Spiel löschen?'),
        content: const Text('Das gespeicherte Spiel wird endgültig entfernt.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Abbrechen')),
          ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Löschen')),
        ],
      ),
    );
    if (ok != true) return;
    await SavedGame.remove(game);
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final color = game.sport.color;
    return Scaffold(
      appBar: AppBar(
        title: Text(game.sport.label),
        centerTitle: true,
        backgroundColor: color,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.share), tooltip: 'Teilen', onPressed: () => Share.share(game.toShareText())),
          IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Löschen', onPressed: () => _delete(context)),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(_date(game.savedAt), style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: Text(game.nameA, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
                    Text('${game.scoreA} : ${game.scoreB}',
                        style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: color)),
                    Expanded(child: Text(game.nameB, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: game.events.isEmpty
                ? const Center(child: Text('Keine Ereignisse', style: TextStyle(color: Colors.grey)))
                : ListView.separated(
                    itemCount: game.events.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) => _tile(game.events[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _tile(GameEvent e) {
    final cardColor = switch (e.type) {
      'gelb' => const Color(0xFFFFD600),
      'rot' => const Color(0xFFD50000),
      _ => null,
    };
    return ListTile(
      leading: SizedBox(
        width: 88,
        child: Row(
          children: [
            Text(formatEventTime(game.sport, game.periodMinutes, e, regularPeriods: game.periods),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
      title: Text('${eventLabel(game.sport, e.type, points: e.points)} – #${e.jerseyNumber}'),
      subtitle: Text(e.playerName != null ? '${e.playerName} · ${game.teamName(e.team)}' : game.teamName(e.team)),
    );
  }
}
