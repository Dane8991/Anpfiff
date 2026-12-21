import 'package:flutter/material.dart';
import '../models.dart';

class TeamPlayersScreen extends StatefulWidget {
  final Team team;
  const TeamPlayersScreen({super.key, required this.team});

  @override
  State<TeamPlayersScreen> createState() => _TeamPlayersScreenState();
}

class _TeamPlayersScreenState extends State<TeamPlayersScreen> {
  int _nextJersey() {
    if (widget.team.players.isEmpty) return 1;
    return widget.team.players.map((p) => p.jerseyNumber).reduce((a, b) => a > b ? a : b) + 1;
  }

  Future<void> _save() async {
    await TeamStore.saveAll([
      for (final t in await TeamStore.loadAll())
        t.id == widget.team.id ? widget.team : t,
    ]);
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _addSingle() async {
    final nameCtrl = TextEditingController();
    final jerseyCtrl = TextEditingController(text: _nextJersey().toString());

    await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Spieler hinzufügen'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Name'),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: jerseyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Rückennummer'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen')),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              final jersey = int.tryParse(jerseyCtrl.text.trim());
              if (name.isEmpty || jersey == null || jersey <= 0) return;
              Navigator.pop(context, true);
              widget.team.players.add(Player(jerseyNumber: jersey, name: name));
              _save();
            },
            child: const Text('Hinzufügen'),
          ),
        ],
      ),
    );
  }

  Future<void> _addBulk() async {
    final countCtrl = TextEditingController(text: '11');
    final startCtrl = TextEditingController(text: '1');

    await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Mehrere Spieler hinzufügen'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: countCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Anzahl Spieler'),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: startCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Start-Rückennummer'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen')),
          ElevatedButton(
            onPressed: () {
              final count = int.tryParse(countCtrl.text.trim());
              final start = int.tryParse(startCtrl.text.trim());
              if (count == null || count <= 0 || start == null || start <= 0) return;
              Navigator.pop(context, true);
              for (var i = 0; i < count; i++) {
                widget.team.players.add(Player(jerseyNumber: start + i, name: ''));
              }
              _save();
            },
            child: const Text('Hinzufügen'),
          ),
        ],
      ),
    );
  }

  Future<void> _editPlayer(Player p) async {
    final nameCtrl = TextEditingController(text: p.name);
    final jerseyCtrl = TextEditingController(text: p.jerseyNumber.toString());

    await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Spieler bearbeiten'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name'), autofocus: true),
            const SizedBox(height: 12),
            TextField(controller: jerseyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Rückennummer')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen')),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              final jersey = int.tryParse(jerseyCtrl.text.trim());
              if (name.isEmpty || jersey == null || jersey <= 0) return;
              Navigator.pop(context, true);
              p.name = name;
              p.jerseyNumber = jersey;
              _save();
            },
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
  }

  Future<void> _deletePlayer(Player p) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Spieler löschen?'),
        content: Text('"${p.name}" (#${p.jerseyNumber}) entfernen?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    widget.team.players.remove(p);
    _save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.team.name} – Spieler'),
        actions: [
          IconButton(icon: const Icon(Icons.group_add), onPressed: _addBulk, tooltip: 'Mehrere hinzufügen'),
        ],
      ),
      body: widget.team.players.isEmpty
          ? const Center(child: Text('Noch keine Spieler'))
          : ListView.builder(
              itemCount: widget.team.players.length,
              itemBuilder: (_, i) {
                final p = widget.team.players[i];
                return ListTile(
                  leading: CircleAvatar(child: Text('#${p.jerseyNumber}')),
                  title: Text(p.name.isEmpty ? '(kein Name)' : p.name),
                  subtitle: Text('Rückennummer: ${p.jerseyNumber}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.edit), onPressed: () => _editPlayer(p)),
                      IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deletePlayer(p)),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addSingle,
        child: const Icon(Icons.person_add),
      ),
    );
  }
}
