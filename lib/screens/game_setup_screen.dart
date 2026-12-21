import 'package:flutter/material.dart';
import '../models.dart';
import 'game_screen.dart';

class GameSetupScreen extends StatefulWidget {
  final Sport sport;

  const GameSetupScreen({super.key, required this.sport});

  @override
  State<GameSetupScreen> createState() => _GameSetupScreenState();
}

class _GameSetupScreenState extends State<GameSetupScreen> {
  int _halves = 2;
  int _halfDuration = 45;
  int _breakDuration = 15;

  final List<int> _halvesOptions = [1, 2, 3, 4, 5, 6, 7, 8];
  final List<int> _durationOptions = List.generate(120, (i) => i + 1);

  Widget _buildScrollPicker(String label, int selectedValue, List<int> options, void Function(int) onChanged) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: widget.sport.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(widget.sport.icon, color: widget.sport.color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: ListWheelScrollView.useDelegate(
              itemExtent: 46,
              physics: const FixedExtentScrollPhysics(),
              onSelectedItemChanged: (index) => onChanged(options[index]),
              childDelegate: ListWheelChildBuilderDelegate(
                builder: (context, index) {
                  final isSelected = options[index] == selectedValue;
                  return Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      transform: Matrix4.diagonal3Values(
                        isSelected ? 1.2 : 1.0,
                        isSelected ? 1.2 : 1.0,
                        1.0,
                      ),
                      child: Text(
                        '${options[index]}',
                        style: TextStyle(
                          fontSize: isSelected ? 34 : 24,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? widget.sport.color : Colors.grey.shade400,
                        ),
                      ),
                    ),
                  );
                },
                childCount: options.length,
              ),
            ),
          ),
          if (label.contains('Halbzeit'))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '${options.firstWhere((o) => o == selectedValue)} Halbzeit${selectedValue > 1 ? 'en' : ''}',
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        title: Text('Spiel einrichten – ${widget.sport.label}'),
        elevation: 0,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 16),
              _buildScrollPicker('Anzahl Halbzeiten', _halves, _halvesOptions, (v) => setState(() => _halves = v)),
              const SizedBox(height: 20),
              _buildScrollPicker('Dauer pro Halbzeit (Minuten)', _halfDuration, _durationOptions, (v) => setState(() => _halfDuration = v)),
              const SizedBox(height: 20),
              _buildScrollPicker('Pausendauer (Minuten)', _breakDuration, _durationOptions, (v) => setState(() => _breakDuration = v)),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.play_circle, size: 28),
                  label: const Text('Spiel starten', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  onPressed: () {
                    final settings = GameSettings(
                      sport: widget.sport,
                      halves: _halves,
                      halfDurationMinutes: _halfDuration,
                      breakMinutes: _breakDuration,
                    );
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => GameScreen(settings: settings)),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.sport.color,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}