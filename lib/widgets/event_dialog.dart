import 'package:flutter/material.dart';
import '../models.dart';

String eventLabel(Sport sport, String type, {int points = 1}) => switch (type) {
      'tor' => sport.isBasketball ? '+$points ${points == 1 ? 'Punkt' : 'Punkte'}' : 'Tor',
      'gelb' => 'Gelbe Karte',
      'rot' => 'Rote Karte',
      'zeitstrafe' => 'Zeitstrafe',
      'foul' => 'Foul',
      _ => 'Ereignis',
    };

/// Eintrag der Schnellauswahl: bekannter Torschütze.
class QuickPick {
  final int jersey;
  final String label;
  final String? name;
  const QuickPick({required this.jersey, required this.label, this.name});
}

/// Eingabe für ein Ereignis: Rückennummer (Pflicht), Name (optional).
/// [suggestName] liefert einen bekannten Namen zur Rückennummer,
/// [quickPicks] eine Schnellauswahl (leer = nicht anzeigen).
Future<void> showEventDialog({
  required BuildContext context,
  required String title,
  required List<QuickPick> quickPicks,
  required String? Function(int jersey) suggestName,
  required void Function(int jersey, String? name) onSaved,
}) {
  final jerseyController = TextEditingController();
  final nameController = TextEditingController();
  var nameEdited = false;
  String? error;

  return showDialog(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (quickPicks.isNotEmpty) ...[
                const Text('Schnellauswahl', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final p in quickPicks)
                      ActionChip(
                        label: Text(p.label),
                        onPressed: () {
                          jerseyController.text = '${p.jersey}';
                          nameController.text = p.name ?? '';
                          nameEdited = false;
                          setDialogState(() => error = null);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: jerseyController,
                autofocus: quickPicks.isEmpty,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Rückennummer *',
                  errorText: error,
                ),
                onChanged: (v) {
                  // Namen vorschlagen, solange er nicht von Hand geändert wurde
                  final known = suggestName(int.tryParse(v.trim()) ?? -1);
                  if (!nameEdited) nameController.text = known ?? '';
                  setDialogState(() => error = null);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name (optional)'),
                onChanged: (_) => nameEdited = true,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Abbrechen'),
          ),
          ElevatedButton(
            onPressed: () {
              final jersey = int.tryParse(jerseyController.text.trim());
              if (jersey == null || jersey <= 0) {
                setDialogState(() => error = 'Gültige Nummer eingeben');
                return;
              }
              final name = nameController.text.trim();
              onSaved(jersey, name.isEmpty ? null : name);
              Navigator.pop(dialogContext);
            },
            child: const Text('Hinzufügen'),
          ),
        ],
      ),
    ),
  );
}
