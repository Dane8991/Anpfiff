import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:score_app/models.dart';
import 'package:score_app/roster_csv.dart';

void main() {
  test('Export und Import ergeben denselben Kader (Umlaute, Semikolon im Namen)', () {
    final teams = [
      Team(id: '1', name: 'FC Müller; Süd', sport: Sport.soccer, players: [
        Player(jerseyNumber: 10, name: 'Jörg "Kuli" Weiß'),
        Player(jerseyNumber: 1, name: 'Max'),
      ]),
      Team(id: '2', name: 'Bulls', sport: Sport.basketball, players: [Player(jerseyNumber: 23, name: 'Alex')]),
    ];
    final bytes = encodeCsv(rosterToCsv(teams));
    final parsed = parseRosterCsv(decodeCsvBytes(bytes));
    expect(parsed.rows.length, 3);
    expect(parsed.needsSport, isFalse);
    final restored = <Team>[];
    mergeRoster(restored, parsed.rows, Sport.soccer);
    expect(restored.length, 2);
    expect(restored.first.name, 'FC Müller; Süd');
    expect(restored.first.players.map((p) => p.jerseyNumber), [1, 10]);
    expect(restored.first.players.last.name, 'Jörg "Kuli" Weiß');
    expect(restored.last.sport, Sport.basketball);
  });

  test('Vorlage ist importierbar', () {
    final parsed = parseRosterCsv(rosterTemplateCsv());
    expect(parsed.rows.length, 3);
    expect(parsed.skipped, 0);
  });

  test('Nur drei Spalten, Komma-Trennung und Windows-ANSI werden verstanden', () {
    final ansi = Uint8List.fromList(latin1.encode('Mannschaft,Rückennummer,Name\r\nTSV,7,Jürgen\r\nTSV,x,Fehler\r\n'));
    final parsed = parseRosterCsv(decodeCsvBytes(ansi));
    expect(parsed.rows.single.name, 'Jürgen');
    expect(parsed.skipped, 1);
    expect(parsed.needsSport, isTrue);
  });

  test('Merge überschreibt Namen, ergänzt Neues und löscht nichts', () {
    final existing = [
      Team(id: '1', name: 'TSV', sport: Sport.soccer, players: [
        Player(jerseyNumber: 7, name: 'Alt'),
        Player(jerseyNumber: 9, name: 'Bleibt'),
      ]),
    ];
    final rows = parseRosterCsv('Mannschaft;Rückennummer;Name\ntsv;7;Neu\ntsv;11;Dazu\nAndere;1;X').rows;
    final r = mergeRoster(existing, rows, Sport.soccer);
    expect((r.teamsAdded, r.playersAdded, r.playersUpdated), (1, 2, 1));
    expect(existing.first.players.map((p) => '${p.jerseyNumber}:${p.name}'), ['7:Neu', '9:Bleibt', '11:Dazu']);
  });
}
