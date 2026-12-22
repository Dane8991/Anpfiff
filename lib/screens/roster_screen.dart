import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models.dart';
import '../roster_csv.dart';
import 'team_players_screen.dart';

class RosterScreen extends StatefulWidget {
  const RosterScreen({super.key});

  @override
  State<RosterScreen> createState() => _RosterScreenState();
}

class _RosterScreenState extends State<RosterScreen> {
  List<Team> _teams = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final teams = await TeamStore.loadAll();
    if (!mounted) return;
    setState(() {
      _teams = teams;
      _loading = false;
    });
  }

  Future<void> _addTeam() async {
    final nameCtrl = TextEditingController();
    Sport selected = Sport.soccer;

    final result = await showDialog<Team>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Team hinzufÃ¼gen'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Teamname'),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            DropdownButton<Sport>(
              value: selected,
              items: Sport.values.map((s) => DropdownMenuItem(
                value: s,
                child: Text(s.label),
              )).toList(),
              onChanged: (s) => selected = s!,
              isExpanded: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              Navigator.pop(context, Team(
                id: DateTime.now().toIso8601String(),
                name: name,
                sport: selected,
              ));
            },
            child: const Text('HinzufÃ¼gen'),
          ),
        ],
      ),
    );

    if (result == null) return;
    await TeamStore.add(result);
    _load();
  }

  Future<void> _shareCsv(String text, String fileName) async {
    await Share.shareXFiles(
      [XFile.fromData(encodeCsv(text), mimeType: 'text/csv')],
      fileNameOverrides: [fileName],
    );
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _export() async {
    if (_teams.every((t) => t.players.isEmpty)) {
      _snack('Noch keine Spieler zum Exportieren');
      return;
    }
    await _shareCsv(rosterToCsv(_teams), 'Anpfiff-Kader.csv');
  }

  Future<void> _import() async {
    final picked = await FilePicker.platform.pickFiles(type: FileType.any, withData: true);
    final bytes = picked?.files.single.bytes;
    if (bytes == null) return;
    final parsed = parseRosterCsv(decodeCsvBytes(bytes));
    if (parsed.rows.isEmpty) {
      _snack('Keine Spieler in der Datei gefunden (Spalten: Mannschaft, RÃ¼ckennummer, Name)');
      return;
    }
    var sport = Sport.soccer;
    if (parsed.needsSport) {
      if (!mounted) return;
      final chosen = await showDialog<Sport>(
        context: context,
        builder: (dialogContext) => SimpleDialog(
          title: const Text('Sportart der Teams ohne Angabe'),
          children: [
            for (final s in Sport.values)
              SimpleDialogOption(onPressed: () => Navigator.pop(dialogContext, s), child: Text(s.label)),
          ],
        ),
      );
      if (chosen == null) return;
      sport = chosen;
    }
    final teams = await TeamStore.loadAll();
    final result = mergeRoster(teams, parsed.rows, sport);
    await TeamStore.saveAll(teams);
    await _load();
    final skip = parsed.skipped > 0 ? ', ${parsed.skipped} Zeilen Ã¼bersprungen' : '';
    _snack('Import: ${result.teamsAdded} neue Teams, ${result.playersAdded} neue Spieler, '
        '${result.playersUpdated} aktualisiert$skip');
  }

  Future<void> _deleteTeam(Team team) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Team lÃ¶schen?'),
        content: Text('"${team.name}" und alle Spieler werden entfernt.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('LÃ¶schen'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await TeamStore.remove(team.id);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('KaderÃ¼bersicht'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.import_export),
            tooltip: 'Sichern / Wiederherstellen',
            onSelected: (v) => switch (v) {
              'export' => _export(),
              'import' => _import(),
              _ => _shareCsv(rosterTemplateCsv(), 'Anpfiff-Kader-Vorlage.csv'),
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'export', child: Text('Kader exportieren (CSV)')),
              PopupMenuItem(value: 'import', child: Text('Kader importieren (CSV)')),
              PopupMenuItem(value: 'template', child: Text('Vorlage teilen')),
            ],
          ),
        ],
      ),
      body: _teams.isEmpty
          ? const Center(child: Text('Noch keine Teams angelegt'))
          : ListView.builder(
              itemCount: _teams.length,
              itemBuilder: (_, i) {
                final t = _teams[i];
                return Dismissible(
                  key: ValueKey(t.id),
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  // Dialog entscheidet; Liste wird danach per _load() neu aufgebaut
                  confirmDismiss: (_) async {
                    await _deleteTeam(t);
                    return false;
                  },
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: t.sport.color,
                      child: Icon(t.sport.icon, color: Colors.white),
                    ),
                    title: Text(t.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${t.sport.label} Â· ${t.players.length} Spieler'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Team lÃ¶schen',
                          onPressed: () => _deleteTeam(t),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: () async {
                      await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(builder: (_) => TeamPlayersScreen(team: t)),
                      );
                      _load();
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTeam,
        child: const Icon(Icons.add),
      ),
    );
  }
}
