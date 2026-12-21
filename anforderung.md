# Anforderungsdokument – Android Score App

## 1. Ziel
Entwicklung einer Android-App zur Erfassung und Anzeige von Spielständen (Score) für verschiedene Sportarten, beginnend mit Fußball. Die App soll Zwischenstände über Messenger teilen können und grundlegende Spiel- sowie Eventdaten (Tore, Karten, Zeitstrafen) erfassen.

## 2. Zielgruppe
Sportfans, Trainer oder Betreuer, die während eines Spiels den Stand und wichtige Ereignisse schnell erfassen und teilen möchten.

## 3. Plattform
- Android (Smartphone, optional Tablet)
- Entwicklungssprache/Framework: noch zu bestimmen (z. B. Kotlin + Android Studio, Flutter, React Native)

## 4. Funktionale Anforderungen

### 4.1 Sportart-Auswahl
- Beim ersten Start (oder bei neuer Sitzung) muss eine Sportart ausgewählt werden.
- Auswahl idealerweise über Symbole/Icons (z. B. Fußball-Symbol).
- Die zuletzt gewählte Sportart wird gespeichert und beim nächsten Start vorausgewählt.
- Erster Schwerpunkt: Fußball.

### 4.2 Kader-Verwaltung (optional, sportartabhängig)
- Optional kann ein Kader pro Team gepflegt werden.
- Mindestens: Rückennummer und Name pro Spieler.
- Optional: Position, Foto.

### 4.3 Spiel-Einrichtung (vor Spielstart)
Folgende Daten müssen vor Spielbeginn erfasst werden:
- Anzahl der Halbzeiten.
- Dauer pro Halbzeit (in Minuten).
- Optional: Pausendauer zwischen den Halbzeiten.

### 4.4 Spiel-Durchführung (live)
- Anzeige des aktuellen Scores pro Team.
- Anzeige der verbleibenden Spielzeit der aktuellen Halbzeit.
- Ereignisse während eines laufenden Spiels erfassen:
  - Tor
  - Gelbe Karte
  - Rote Karte
  - Zeitstrafe
- Zu jedem Ereignis:
  - Rückennummer des Spielers (pflicht).
  - Name des Spielers (optional, falls im Kader vorhanden automatisch vorgeschlagen).
- Zeitstopp / Pause während des Spiels möglich.

### 4.5 Zwischenstände teilen
- Aktuellen Spielstand als Text über verschiedene Android-Messenger versenden (z. B. WhatsApp, Telegram, SMS, E-Mail) über den Android-Share-Mechanismus.

### 4.6 Spiel beenden
- Spielstand final speichern.
- Optional: Spielprotokoll mit allen Ereignissen einsehbar.

## 5. Nicht-funktionale Anforderungen

- **Offline-fähig:** Alle Daten werden lokal auf dem Gerät gespeichert (keine zwingende Internetverbindung erforderlich).
- **Performance:** Ereignis-Erfassung soll mit wenigen Klicks möglich sein (bedienbar während eines laufenden Spiels).
- **Datenschutz:** Keine personenbezogenen Daten verlassen das Gerät ohne ausdrückliche Weitergabe durch den Nutzer (Share-Funktion).
- **Bedienbarkeit:** Große, gut lesbare Buttons für den Einsatz während des Spiels.

## 6. Out of Scope (für erste Version)
- Live-Ticker im Internet.
- Benutzerkonten / Cloud-Synchronisation.
- Mehrsprachigkeit (erst Deutsch).
- Mehrere Spiele parallel.

## 7. Meilensteine / Vorgehen (vorgeschlagen)
1. Grundgerüst der App + Sportart-Auswahl (Fußball voreingestellt).
2. Spiel-Einrichtung (Halbzeiten, Dauer, Pause).
3. Live-Score-Anzeige + Uhr.
4. Ereigniserfassung (Tor, Gelb, Rot, Zeitstrafe) mit Rückennummer/Name.
5. Kader-Verwaltung optional.
6. Teilen per Messenger.

---

*Status: Entwurf – abzustimmen mit dem Entwicklungsteam.*