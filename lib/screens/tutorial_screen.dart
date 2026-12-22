import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'sport_selection_screen.dart';

/// Schlüssel für "Tutorial nicht mehr anzeigen" in shared_preferences.
const tutorialHiddenKey = 'tutorial_hidden';

/// Slides der Anleitung. Bei neuen Funktionen hier ergänzen/anpassen
/// (siehe anforderung.md, Abschnitt 4.10).
const _slides = <_Slide>[
  _Slide(
    Icons.sports,
    'Willkommen bei Anpfiff',
    'Spielstände für Fußball, Basketball und Handball erfassen und teilen – alles offline auf deinem Gerät.',
  ),
  _Slide(
    Icons.sports_soccer,
    'Sportart wählen',
    'Wähle Fußball, Basketball oder Handball; die zuletzt gewählte Sportart ist beim nächsten Start vorausgewählt.',
    image: 'assets/tutorial/01_sportauswahl.png',
  ),
  _Slide(
    Icons.people,
    'Kader anlegen (optional)',
    'Lege Teams und Spieler mit Rückennummern an, dann schlägt dir die App Teamnamen beim Einrichten vor. Per CSV kannst du den Kader sichern und wieder einspielen – ohne Kader geht es genauso.',
    image: 'assets/tutorial/02_kader.png',
  ),
  _Slide(
    Icons.tune,
    'Spiel einrichten',
    'Lege Teamnamen, Anzahl und Dauer der Abschnitte sowie die Pause fest; deine letzten Werte merkt sich die App.',
    image: 'assets/tutorial/03_setup.png',
  ),
  _Slide(
    Icons.timer,
    'Spiel live erfassen',
    'Starte die Uhr, erfasse Tore, Karten, Strafen oder Fouls mit Rückennummer (mit „Rückgängig“ bei Fehlern), teile den Zwischenstand, starte bei Bedarf die Verlängerung und beende das Spiel zum Speichern.',
    image: 'assets/tutorial/04_live.png',
  ),
  _Slide(
    Icons.settings,
    'Einstellungen und gespeicherte Spiele',
    'Schalte optional Vibration und Nachspielzeit ein. Beendete Spiele samt Protokoll kannst du jederzeit ansehen, teilen oder löschen (nach links wischen).',
    image: 'assets/tutorial/05_einstellungen.png',
  ),
];

class _Slide {
  final IconData icon;
  final String title;
  final String text;
  final String? image; // optionaler Screenshot, sonst wird das Icon gezeigt
  const _Slide(this.icon, this.title, this.text, {this.image});
}

class TutorialScreen extends StatefulWidget {
  /// true beim automatischen Start: danach geht es zur Sportauswahl,
  /// sonst (Aufruf aus dem Menü) zurück zur vorherigen Seite.
  final bool firstStart;

  const TutorialScreen({super.key, this.firstStart = false});

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  final _controller = PageController();
  int _page = 0;
  bool _hide = true; // vorausgewählt

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _hide = p.getBool(tutorialHiddenKey) ?? true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(tutorialHiddenKey, _hide);
    if (!mounted) return;
    if (widget.firstStart) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SportSelectionScreen()),
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == _slides.length - 1;
    final color = Theme.of(context).colorScheme.primary;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: _finish, child: const Text('Überspringen')),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  for (final s in _slides)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(32, 8, 32, 8),
                      child: Column(
                        children: [
                          Expanded(
                            child: Center(
                              child: s.image == null
                                  ? Icon(s.icon, size: 120, color: color)
                                  : Image.asset(
                                      s.image!,
                                      fit: BoxFit.contain,
                                      // Screenshot fehlt (noch) -> Icon
                                      errorBuilder: (_, __, ___) =>
                                          Icon(s.icon, size: 120, color: color),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            s.title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            s.text,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _slides.length; i++)
                  Container(
                    margin: const EdgeInsets.all(4),
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == _page ? color : Colors.grey.shade400,
                    ),
                  ),
              ],
            ),
            CheckboxListTile(
              value: _hide,
              onChanged: (v) => setState(() => _hide = v ?? true),
              title: const Text('Beim nächsten Start nicht mehr anzeigen'),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: last
                      ? _finish
                      : () => _controller.nextPage(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                          ),
                  child: Text(last ? "Los geht's" : 'Weiter'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
