import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models.dart';
import 'game_screen.dart';
import '../widgets/app_drawer.dart';

class GameSetupScreen extends StatefulWidget {
  final Sport sport;

  const GameSetupScreen({super.key, required this.sport});

  @override
  State<GameSetupScreen> createState() => _GameSetupScreenState();
}

/// Scroll-Popup; besitzt seinen Controller selbst (Freigabe nach Animation).
class _NumberPickerDialog extends StatefulWidget {
  final String title;
  final int value;
  final List<int> options;

  const _NumberPickerDialog({required this.title, required this.value, required this.options});

  @override
  State<_NumberPickerDialog> createState() => _NumberPickerDialogState();
}

class _NumberPickerDialogState extends State<_NumberPickerDialog> {
  late final FixedExtentScrollController _controller =
      FixedExtentScrollController(initialItem: widget.options.indexOf(widget.value));
  late int _selected = widget.value;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        height: 180,
        width: 120,
        child: ListWheelScrollView(
          controller: _controller,
          itemExtent: 44,
          physics: const FixedExtentScrollPhysics(),
          useMagnifier: true,
          magnification: 1.3,
          onSelectedItemChanged: (i) => _selected = widget.options[i],
          children: [
            for (final o in widget.options)
              Center(child: Text('$o', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
        ElevatedButton(onPressed: () => Navigator.pop(context, _selected), child: const Text('OK')),
      ],
    );
  }
}

class _GameSetupScreenState extends State<GameSetupScreen> {
  // Startwerte: zuletzt verwendet (pro Sportart gespeichert), sonst Sport-Standard
  late int _halves = widget.sport.defaultPeriods;
  late int _halfDuration = widget.sport.defaultMinutes;
  late int _breakDuration = widget.sport.defaultBreak;

  @override
  void initState() {
    super.initState();
    _loadSaved();
    _loadTeams();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final k = widget.sport.prefKey;
    if (!mounted) return;
    setState(() {
      _halves = prefs.getInt('halves_$k') ?? _halves;
      _halfDuration = prefs.getInt('half_minutes_$k') ?? _halfDuration;
      _breakDuration = prefs.getInt('break_minutes_$k') ?? _breakDuration;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final k = widget.sport.prefKey;
    await prefs.setInt('halves_$k', _halves);
    await prefs.setInt('half_minutes_$k', _halfDuration);
    await prefs.setInt('break_minutes_$k', _breakDuration);
  }

  final _nameA = TextEditingController(text: 'Team A');
  final _nameB = TextEditingController(text: 'Team B');
  final _focusA = FocusNode();
  final _focusB = FocusNode();

  static final _halvesOptions = List.generate(8, (i) => i + 1);
  static final _minuteOptions = List.generate(120, (i) => i + 1);

  List<String> _teamNames = [];

  Future<void> _loadTeams() async {
    final teams = await TeamStore.loadAll();
    if (!mounted) return;
    setState(() {
      _teamNames = [for (final t in teams) if (t.sport == widget.sport) t.name];
    });
  }

  /// Textfeld mit Vorschlägen aus dem Kader (nur Teams dieser Sportart).
  Widget _teamField(TextEditingController controller, FocusNode node, String label) {
    return RawAutocomplete<String>(
      textEditingController: controller,
      focusNode: node,
      optionsBuilder: (value) {
        final q = value.text.trim().toLowerCase();
        if (q.isEmpty) return const Iterable<String>.empty();
        return _teamNames.where((n) => n.toLowerCase().contains(q));
      },
      fieldViewBuilder: (context, ctrl, focus, onSubmit) => TextField(
        controller: ctrl,
        focusNode: focus,
        decoration: InputDecoration(labelText: label),
      ),
      optionsViewBuilder: (context, onSelected, options) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          elevation: 4,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 200, maxWidth: 220),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: [
                for (final o in options)
                  ListTile(title: Text(o), onTap: () => onSelected(o)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameA.dispose();
    _nameB.dispose();
    _focusA.dispose();
    _focusB.dispose();
    super.dispose();
  }

  /// Scroll-Popup (Wheel) zur Auswahl einer Zahl.
  Future<void> _pick(String title, int value, List<int> options, ValueChanged<int> onChanged) async {
    final result = await showDialog<int>(
      context: context,
      builder: (_) => _NumberPickerDialog(title: title, value: value, options: options),
    );
    if (result != null) onChanged(result);
  }

  Widget _valueRow(String label, int value, String unit, List<int> options, ValueChanged<int> onChanged) {
    final color = widget.sport.color;
    return ListTile(
      title: Text(label),
      trailing: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _pick(label, value, options, (v) {
          setState(() => onChanged(v));
          _saveSettings();
        }),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: color, width: 1.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            unit.isEmpty ? '$value' : '$value $unit',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Spiel einrichten – ${widget.sport.label}'),
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            tooltip: 'Menü',
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: const AppDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: _teamField(_nameA, _focusA, 'Team A'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _teamField(_nameB, _focusB, 'Team B'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _valueRow(widget.sport.periodsLabel == 'Viertel' ? 'Anzahl Viertel' : 'Halbzeiten', _halves, '', _halvesOptions, (v) => _halves = v),
          _valueRow('Dauer pro ${widget.sport.periodLabel}', _halfDuration, 'min', _minuteOptions, (v) => _halfDuration = v),
          _valueRow('Pause', _breakDuration, 'min', _minuteOptions, (v) => _breakDuration = v),
          const SizedBox(height: 32),
          SizedBox(
            height: 56,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.play_circle, size: 28),
              label: const Text('Spiel starten', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.sport.color,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final nameA = _nameA.text.trim();
                final nameB = _nameB.text.trim();
                final settings = GameSettings(
                  sport: widget.sport,
                  halves: _halves,
                  halfDurationMinutes: _halfDuration,
                  breakMinutes: _breakDuration,
                  teamAName: nameA.isEmpty ? 'Team A' : nameA,
                  teamBName: nameB.isEmpty ? 'Team B' : nameB,
                );
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => GameScreen(settings: settings)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
