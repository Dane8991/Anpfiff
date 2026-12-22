# Anforderungsdokument – Android Score App

## 1. Ziel
Entwicklung einer Android-App zur Erfassung und Anzeige von Spielständen (Score) für verschiedene Sportarten (Fußball, Basketball, Handball). Die App soll Zwischenstände über Messenger teilen können und grundlegende Spiel- sowie Eventdaten (Tore, Karten, Zeitstrafen, Fouls) erfassen. Alle Daten werden lokal gespeichert.

## 2. Zielgruppe
Sportfans, Trainer oder Betreuer, die während eines Spiels den Stand und wichtige Ereignisse schnell erfassen und teilen möchten.

## 3. Plattform
- Android (Smartphone, optional Tablet)
- Entwicklungssprache/Framework: Flutter (Dart)

## 4. Funktionale Anforderungen

### 4.1 Sportart-Auswahl
- Beim Start muss eine Sportart ausgewählt werden: Fußball, Basketball oder Handball. **(implementiert, lauffähig)**
- Auswahl über Icons mit Sportart-spezifischen Farben. **(implementiert, lauffähig)**
- Die zuletzt gewählte Sportart wird gespeichert und beim nächsten Start vorausgewählt. **(implementiert, lauffähig)**

### 4.2 Sportart-spezifische Regeln
- Fußball: 2 Halbzeiten, Tore, Gelbe Karte, Rote Karte. **(implementiert, lauffähig)**
- Handball: 2 Halbzeiten, Tore, Gelbe Karte, Zeitstrafe, Rote Karte. **(implementiert, lauffähig)**
- Basketball: 4 Viertel, Punkte (+1, +2, +3), Foul. **(implementiert, lauffähig)**

### 4.3 Kader-Verwaltung (Teams und Spieler)
- Teams können angelegt werden (Name, Sportart). **(implementiert, lauffähig)**
- Pro Team können Spieler einzeln oder masseweise (Anzahl + Start-Rückennummer) angelegt werden. **(implementiert, lauffähig)**
- Rückennummern werden inkrementell durchnummeriert. **(implementiert, lauffähig)**
- Teams und Spieler können entfernt werden (Papierkorb-Button oder Wischen, mit Rückfrage). **(implementiert, lauffähig)**
- Rückennummer und Name jedes Spielers sind nachträglich anpassbar. **(implementiert, lauffähig)**
- Alle Teams und Spieler werden lokal in `shared_preferences` gespeichert. **(implementiert, lauffähig)**

### 4.4 Navigation (Burger-Menü)
- Ein Burger-Menü (Drawer) ist über alle Hauptscreens erreichbar. **(implementiert, lauffähig)**
- Menüeinträge: Sportübersicht, Kaderübersicht, Einstellungen, Spiel verlassen. **(implementiert, lauffähig)**
- Der explizite Zurück-Button entfällt; Navigation erfolgt über das Menü bzw. systemweite Zurück-Geste. **(implementiert, lauffähig)**
- Beim Verlassen eines laufenden Spiels erfolgt eine Warnung mit Bestätigungsabfrage (Zurück-Geste und Menüpunkt „Sportübersicht“). **(implementiert, lauffähig)** – via `PopScope` bzw. `AppDrawer.confirmLeave`
- Kaderübersicht, Einstellungen und Anleitung öffnen sich über dem laufenden Spiel; die Spieluhr läuft im Hintergrund weiter, der Spielstand bleibt erhalten. **(implementiert, lauffähig)**

### 4.5 Spiel-Einrichtung (vor Spielstart)
Folgende Daten müssen vor Spielbeginn erfasst und pro Sportart gespeichert werden:
- Anzahl der Halbzeiten / Viertel. **(implementiert, lauffähig)**
- Dauer pro Abschnitt in Minuten. **(implementiert, lauffähig)**
- Pausendauer zwischen den Abschnitten. **(implementiert, lauffähig)**
- Teamnamen für Team A und Team B (editierbar). **(implementiert, lauffähig)**

### 4.6 Spiel-Durchführung (live)
- Anzeige des aktuellen Scores pro Team. **(implementiert, lauffähig)**
- Anzeige des aktuellen Abschnitts und der verbleibenden Spielzeit. **(implementiert, lauffähig)**
- Start / Stopp / Reset der Spieluhr. **(implementiert, lauffähig)**
- Ereignisse während eines laufenden Spiels erfassen:
  - Tor (bzw. Punkte bei Basketball) **(implementiert, lauffähig)**
  - Gelbe Karte **(implementiert, lauffähig)**
  - Rote Karte **(implementiert, lauffähig)**
  - Zeitstrafe (Handball) **(implementiert, lauffähig)**
  - Foul (Basketball) **(implementiert, lauffähig)**
- Zu jedem Ereignis:
  - Rückennummer des Spielers (pflicht). **(implementiert, lauffähig)**
  - Name des Spielers (optional; bekannter Name wird automatisch vorgeschlagen). **(implementiert, lauffähig)**
- Schnellauswahl bisheriger Torschützen pro Team. **(implementiert, lauffähig)**
- Automatisches Lernen des Kaders: bei jedem Ereignis wird Rückennummer mit Name gespeichert und für spätere Vorschläge wiederverwendet. **(implementiert, lauffähig)**
- Bei Halbzeitende vibriert das Smartphone (falls in den Einstellungen aktiv), ähnlich einem Halbzeitpfiff (sportartabhängig, siehe `lib/vibrate.dart`: Fußball Pause 2 Pfiffe / Schlusspfiff 3 Pfiffe; Basketball und Handball ein langes Signal wie ein Horn – auf dem Gerät getestet und für passend befunden). **(implementiert, lauffähig, auf Gerät getestet)** – `vibration`-Paket (Android + iOS), Logik in `lib/vibrate.dart`; ohne Vibrationsmotor Fallback auf `HapticFeedback`

### 4.7 Einstellungen
- Allgemeine Einstellungen sind über das Burger-Menü erreichbar. **(implementiert, lauffähig)**
- Vibration bei Halbzeitende kann ein- und ausgeschaltet werden, mit Button „Vibration testen“. **(implementiert, lauffähig)**

### 4.8 Zwischenstände teilen
- Aktuellen Spielstand als Text über den Android-Share-Mechanismus versenden (WhatsApp, Telegram, SMS, E-Mail etc.). **(implementiert, lauffähig)**

### 4.9 Spiel beenden
- Rückfrage vor dem Beenden, damit ein laufendes Spiel nicht versehentlich verloren geht. **(implementiert, lauffähig)**
- Endstand und Spielprotokoll mit allen Ereignissen lokal speichern. **(implementiert, lauffähig)**
- Gespeicherte Spiele sind einsehbar. **(implementiert, lauffähig)**

### 4.10 Anleitung (Tutorial)
- Beim Start zeigt die App eine Anleitung als Slides (Screenshot bzw. Icon, Überschrift und ein erklärender Satz; optionale Funktionen wie der Kader sind als „optional“ gekennzeichnet): Willkommen, Sportart wählen, Kader anlegen (optional), Spiel einrichten, Spiel live erfassen, Einstellungen und gespeicherte Spiele. **(implementiert, lauffähig)**
- Screenshots liegen in `assets/tutorial/` (`01_sportauswahl.png` … `05_einstellungen.png`); fehlt eine Datei, wird das Icon gezeigt. Screenshots sind bewusst nicht vorgesehen, es werden die Icons verwendet. **(implementiert, lauffähig)**
- Checkbox "Beim nächsten Start nicht mehr anzeigen" (vorausgewählt), gespeichert in `shared_preferences` (`tutorial_hidden`). **(implementiert, lauffähig)**
- Über das Burger-Menü ("Anleitung") jederzeit erneut aufrufbar. **(implementiert, lauffähig)**
- **Pflege:** Bei neuen oder geänderten Funktionen müssen die Slides in `lib/screens/tutorial_screen.dart` (`_slides`) geprüft und ggf. angepasst werden.

## 5. Nicht-funktionale Anforderungen
- **Offline-fähig:** Alle Daten werden lokal auf dem Gerät gespeichert (keine zwingende Internetverbindung erforderlich). **(implementiert, lauffähig)**
- **Performance:** Ereignis-Erfassung soll mit wenigen Klicks möglich sein (bedienbar während eines laufenden Spiels). **(implementiert, lauffähig)**
- **Datenschutz:** Keine personenbezogenen Daten verlassen das Gerät ohne ausdrückliche Weitergabe durch den Nutzer (Share-Funktion). **(implementiert, lauffähig)**
- **Bedienbarkeit:** Große, gut lesbare Buttons für den Einsatz während des Spiels. **(implementiert, lauffähig)**

## 6. Out of Scope
- Live-Ticker im Internet.
- Benutzerkonten / Cloud-Synchronisation.
- Mehrere Spiele parallel.
- Mehrsprachigkeit (erst Deutsch).

## 7. Technische Umsetzung (aktueller Stand)
- `lib/main.dart` – App-Einstieg mit Material3-Theme. **(implementiert, lauffähig)**
- `lib/models.dart` – Sport-Enum mit Extension, `GameSettings`, `GameEvent`, `GameState`, `Player`, `Team`, `TeamStore` (lokaler Speicher). **(implementiert, lauffähig)**
- `lib/screens/sport_selection_screen.dart` – Sportart-Auswahl mit gespeicherter letzter Auswahl + Burger-Menü. **(implementiert, lauffähig)**
- `lib/screens/game_setup_screen.dart` – Spiel-Einrichtung (Abschnitte, Dauer, Pause, Teamnamen) + Burger-Menü. **(implementiert, lauffähig)**
- `lib/screens/game_screen.dart` – Live-Score, Uhr, Ereigniserfassung, Teilen, Beenden, Protokoll, PopScope-Schutz, Burger-Menü. **(implementiert, lauffähig)**
- `lib/screens/settings_screen.dart` – Allgemeine Einstellungen (Vibration ein/aus mit Test-Button). **(implementiert, lauffähig)**
- `lib/screens/roster_screen.dart` – Team-Verwaltung (anlegen, löschen, öffnen). **(implementiert, lauffähig)**
- `lib/screens/team_players_screen.dart` – Spieler pro Team verwalten (einzeln/masseweise hinzufügen, bearbeiten, löschen, Nummer inkrementell). **(implementiert, lauffähig)**
- `lib/screens/saved_games_screen.dart` – Liste gespeicherter Spiele. **(implementiert, lauffähig)**
- `lib/widgets/event_dialog.dart` – Dialog für Ereignis-Erfassung. **(implementiert, lauffähig)**
- `lib/widgets/app_drawer.dart` – Wiederverwendbares Burger-Menü. **(implementiert, lauffähig)**
- `lib/screens/tutorial_screen.dart` – Anleitung als Slides mit "nicht mehr anzeigen"; Startlogik (`_StartGate`) in `lib/main.dart`. **(implementiert, lauffähig)**
- Abhängigkeiten: `shared_preferences`, `share_plus`, `vibration`. **(implementiert, lauffähig)**
- Android: `android.permission.VIBRATE` im `AndroidManifest.xml` (für die Halbzeit-Vibration). **(implementiert, lauffähig)**
- `android/app/build.gradle.kts`: `compileSdk = 36` (wegen `shared_preferences_android`). **(implementiert, lauffähig)**

## 8. Bekannte Kompilierfehler
Keine. `flutter analyze` ohne Fehler, Smoke-Test grün.

---
*Status: Umgesetzt (erste Version), kompiliert.*
