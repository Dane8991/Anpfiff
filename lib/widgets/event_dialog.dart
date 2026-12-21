import 'package:flutter/material.dart';
import '../models.dart';

Future<void> showEventDialog({
  required BuildContext context,
  required String type,
  required String team,
  required void Function(int jersey, String? name) onSaved,
}) async {
  final jerseyController = TextEditingController();
  final nameController = TextEditingController();

  await showDialog(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(type == 'tor' ? 'Tor' : type == 'gelb' ? 'Gelbe Karte' : type == 'rot' ? 'Rote Karte' : 'Zeitstrafe'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: jerseyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Rückennummer *', hintText: 'z. B. 10'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Spielername (optional)', hintText: 'z. B. Müller'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Abbrechen')),
          ElevatedButton(
            onPressed: () {
              final jersey = int.tryParse(jerseyController.text.trim());
              if (jersey == null || jersey <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Gültige Rückennummer erforderlich')),
                );
                return;
              }
              onSaved(jersey, nameController.text.trim().isEmpty ? null : nameController.text.trim());
              Navigator.pop(dialogContext);
            },
            child: const Text('Hinzufügen'),
          ),
        ],
      );
    },
  );
}