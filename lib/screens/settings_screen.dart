import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../vibrate.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _vibration = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _vibration = prefs.getBool('vibration_enabled') ?? false);
  }

  Future<void> _save(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vibration_enabled', value);
    if (!mounted) return;
    setState(() => _vibration = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Einstellungen')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.vibration),
            title: const Text('Vibration bei Halbzeitende'),
            subtitle: const Text('Smartphone vibriert wie ein Halbzeitpfiff'),
            trailing: Switch(value: _vibration, onChanged: _save),
          ),
          ListTile(
            leading: const Icon(Icons.play_arrow),
            title: const Text('Vibration testen'),
            onTap: playWhistleVibration,
          ),
        ],
      ),
    );
  }
}
