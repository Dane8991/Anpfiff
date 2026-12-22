import 'dart:convert';
import 'dart:typed_data';
import 'models.dart';

/// CSV-Austausch für den Kader (Sichern/Wiederherstellen).
/// Spalten: A = Mannschaft, B = Rückennummer, C = Name, D = Sportart (optional).
/// Trennzeichen ";" (deutsches Excel); beim Import werden auch "," und Tab erkannt.
const rosterCsvHeader = ['Mannschaft', 'Rückennummer', 'Name', 'Sportart'];

class RosterRow {
  final String team;
  final int jersey;
  final String name;
  final Sport? sport; // null = in der Datei nicht angegeben
  const RosterRow(this.team, this.jersey, this.name, this.sport);
}

class RosterParseResult {
  final List<RosterRow> rows;
  final int skipped; // unlesbare Zeilen (z. B. ohne Rückennummer)
  const RosterParseResult(this.rows, this.skipped);

  /// Mindestens eine Zeile ohne Sportart: Beim Import muss eine gewählt werden.
  bool get needsSport => rows.any((r) => r.sport == null);
}

class RosterMergeResult {
  final int teamsAdded;
  final int playersAdded;
  final int playersUpdated;
  const RosterMergeResult(this.teamsAdded, this.playersAdded, this.playersUpdated);
}

String _quote(String v) => v.contains(';') || v.contains('"') || v.contains('\n') ? '"${v.replaceAll('"', '""')}"' : v;
String _line(List<String> cols) => cols.map(_quote).join(';');

/// Alle Teams als CSV-Text (eine Zeile pro Spieler, Teams ohne Spieler als Zeile ohne Nummer weggelassen).
String rosterToCsv(List<Team> teams) {
  final b = StringBuffer()..write(_line(rosterCsvHeader))..write('\r\n');
  for (final t in teams) {
    final players = [...t.players]..sort((a, c) => a.jerseyNumber.compareTo(c.jerseyNumber));
    for (final p in players) {
      b.write(_line([t.name, '${p.jerseyNumber}', p.name, t.sport.label]));
      b.write('\r\n');
    }
  }
  return b.toString();
}

/// Leere Vorlage mit Beispielzeilen zum Ausfüllen.
String rosterTemplateCsv() => '${_line(rosterCsvHeader)}\r\n'
    '${_line(['FC Beispiel', '1', 'Max Mustermann', 'Fußball'])}\r\n'
    '${_line(['FC Beispiel', '7', 'Erika Musterfrau', 'Fußball'])}\r\n'
    '${_line(['Beispiel-Basketballer', '23', 'Alex Beispiel', 'Basketball'])}\r\n';

/// Datei-Bytes als Text; UTF-8 (mit/ohne BOM), sonst Windows-ANSI (Latin-1) wie aus altem Excel.
String decodeCsvBytes(Uint8List bytes) {
  try {
    final text = utf8.decode(bytes);
    return text.startsWith('\uFEFF') ? text.substring(1) : text;
  } catch (_) {
    return latin1.decode(bytes);
  }
}

/// Bytes für die Export-Datei: UTF-8 mit BOM, damit Excel die Umlaute richtig anzeigt.
Uint8List encodeCsv(String text) => Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(text)]);

List<List<String>> _parse(String text, String sep) {
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  void endCell() {
    row.add(cell.toString().trim());
    cell.clear();
  }

  void endRow() {
    endCell();
    if (row.any((c) => c.isNotEmpty)) rows.add(row);
    row = <String>[];
  }

  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quoted) {
      if (c == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        cell.write(c);
      }
    } else if (c == '"') {
      quoted = true;
    } else if (c == sep) {
      endCell();
    } else if (c == '\n') {
      endRow();
    } else if (c != '\r') {
      cell.write(c);
    }
  }
  endRow();
  return rows;
}

Sport? _sportFrom(String s) {
  final v = s.trim().toLowerCase();
  if (v.isEmpty) return null;
  for (final sp in Sport.values) {
    if (v == sp.label.toLowerCase() || v == sp.prefKey) return sp;
  }
  if (v.startsWith('fu')) return Sport.soccer;
  return null;
}

RosterParseResult parseRosterCsv(String text) {
  final firstLine = text.split('\n').firstWhere((l) => l.trim().isNotEmpty, orElse: () => '');
  final sep = [';', ',', '\t'].reduce((a, b) => b.allMatches(firstLine).length > a.allMatches(firstLine).length ? b : a);
  final table = _parse(text, sep);
  final rows = <RosterRow>[];
  var skipped = 0;
  for (var i = 0; i < table.length; i++) {
    final c = table[i];
    final jersey = c.length > 1 ? int.tryParse(c[1].replaceAll('#', '')) : null;
    if (jersey == null || c[0].isEmpty) {
      if (i > 0) skipped++; // erste Zeile = Überschrift
      continue;
    }
    rows.add(RosterRow(c[0], jersey, c.length > 2 ? c[2] : '', c.length > 3 ? _sportFrom(c[3]) : null));
  }
  return RosterParseResult(rows, skipped);
}

/// Führt die Zeilen mit [existing] zusammen (Team = Name + Sportart, ohne Groß-/Kleinschreibung):
/// bekannte Rückennummern bekommen den neuen Namen, neue Spieler/Teams werden ergänzt.
/// Bestehende Daten werden nie gelöscht. Verändert [existing] und gibt die Bilanz zurück.
RosterMergeResult mergeRoster(List<Team> existing, List<RosterRow> rows, Sport fallbackSport) {
  var teamsAdded = 0, playersAdded = 0, playersUpdated = 0;
  final stamp = DateTime.now().microsecondsSinceEpoch;
  for (final r in rows) {
    final sport = r.sport ?? fallbackSport;
    var team = existing.where((t) => t.sport == sport && t.name.toLowerCase() == r.team.toLowerCase()).firstOrNull;
    if (team == null) {
      team = Team(id: '$stamp-${existing.length}', name: r.team, sport: sport, players: []);
      existing.add(team);
      teamsAdded++;
    }
    final player = team.players.where((p) => p.jerseyNumber == r.jersey).firstOrNull;
    if (player == null) {
      team.players = [...team.players, Player(jerseyNumber: r.jersey, name: r.name)];
      playersAdded++;
    } else if (player.name != r.name) {
      player.name = r.name;
      playersUpdated++;
    }
  }
  for (final t in existing) {
    t.players.sort((a, b) => a.jerseyNumber.compareTo(b.jerseyNumber));
  }
  return RosterMergeResult(teamsAdded, playersAdded, playersUpdated);
}
