import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../screens/sport_selection_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/roster_screen.dart';
import '../screens/tutorial_screen.dart';

class AppDrawer extends StatelessWidget {
  /// Wird vor Aktionen aufgerufen, die ein laufendes Spiel verwerfen
  /// (nur im GameScreen gesetzt). false = abbrechen.
  final Future<bool> Function()? confirmLeave;

  const AppDrawer({super.key, this.confirmLeave});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.blueGrey),
            child: Text('Anpfiff', style: TextStyle(color: Colors.white, fontSize: 24)),
          ),
          ListTile(
            leading: const Icon(Icons.sports),
            title: const Text('Sportübersicht'),
            onTap: () async {
              if (confirmLeave != null && !await confirmLeave!()) return;
              if (!context.mounted) return;
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SportSelectionScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('Kaderübersicht'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RosterScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Einstellungen'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Anleitung'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TutorialScreen()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Spiel verlassen'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          const Divider(),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              final info = snapshot.data;
              return ListTile(
                dense: true,
                leading: const Icon(Icons.info_outline),
                title: Text(info == null ? 'Version …' : 'Version ${info.version} (${info.buildNumber})'),
              );
            },
          ),
        ],
      ),
    );
  }
}
