import 'package:flutter_test/flutter_test.dart';
import 'package:mi_madrid/models/match.dart';
import 'package:mi_madrid/models/team.dart';

const _madrid = Team(
  id: Team.realMadridId,
  name: 'Real Madrid',
  shortName: 'Real Madrid',
  code: 'RMA',
);

const _rival = Team(id: 83, name: 'FC Barcelone', shortName: 'Barcelone', code: 'BAR');

Match _match({
  required bool madridAtHome,
  required int? homeScore,
  required int? awayScore,
  MatchStatus status = MatchStatus.finished,
}) {
  return Match(
    id: 1,
    home: madridAtHome ? _madrid : _rival,
    away: madridAtHome ? _rival : _madrid,
    kickoff: DateTime(2026, 9, 1, 21),
    status: status,
    competitionCode: 'esp.1',
    homeScore: homeScore,
    awayScore: awayScore,
  );
}

void main() {
  group('Point de vue Real Madrid', () {
    test('à domicile, le score du Real est celui de l\'équipe locale', () {
      final m = _match(madridAtHome: true, homeScore: 3, awayScore: 1);
      expect(m.madridAtHome, isTrue);
      expect(m.madridScore, 3);
      expect(m.opponentScore, 1);
      expect(m.opponent.code, 'BAR');
      expect(m.result, MadridResult.win);
    });

    test('à l\'extérieur, les scores sont inversés', () {
      final m = _match(madridAtHome: false, homeScore: 2, awayScore: 0);
      expect(m.madridAtHome, isFalse);
      expect(m.madridScore, 0);
      expect(m.opponentScore, 2);
      expect(m.result, MadridResult.loss);
    });

    test('un match nul est reconnu', () {
      final m = _match(madridAtHome: true, homeScore: 1, awayScore: 1);
      expect(m.result, MadridResult.draw);
    });

    test('un match non terminé n\'a pas d\'issue', () {
      final m = _match(
        madridAtHome: true,
        homeScore: 1,
        awayScore: 0,
        status: MatchStatus.live,
      );
      expect(m.result, MadridResult.none);
      expect(m.isLive, isTrue);
    });

    test('un match sans score n\'a pas d\'issue', () {
      final m = _match(madridAtHome: true, homeScore: null, awayScore: null);
      expect(m.result, MadridResult.none);
    });
  });
}
