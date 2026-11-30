import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/combat_engine.dart';
import 'package:hundred_days/engine/models.dart';

import '../helpers/test_game.dart';

GameState _at(int loc) {
  final g = newGame();
  clearLayout(g);
  placeAt(g, loc);
  return g;
}

void main() {
  setUpAll(() async {
    await loadData();
  });

  group('Encounters.odds agrees with Encounters.build', () {
    // 1 mob: 3, 5; 2 mobs: 10, 13, 17, 21; 3 mobs: 29, 33, 38.
    for (final loc in [3, 5, 10, 13, 17, 21, 29, 33, 38]) {
      test('location $loc: simulated frequencies match odds', () {
        final g = _at(loc);
        final odds = Encounters.odds(g);
        final byId = {for (final o in odds) o.enemy.id: o.chance};
        final rng = Random(1000 + loc);
        const n = 20000;
        final counts = <String, int>{};
        for (var i = 0; i < n; i++) {
          final foes = Encounters.build(g, null, rng.nextDouble);
          final ids = foes.map((f) => f.def.id).toSet();
          for (final id in ids) {
            counts[id] = (counts[id] ?? 0) + 1;
          }
        }
        for (final id in counts.keys) {
          expect(byId.containsKey(id), isTrue, reason: '$id appeared in build but not in odds');
        }
        for (final e in byId.entries) {
          final freq = (counts[e.key] ?? 0) / n;
          expect(freq, closeTo(e.value, 0.015), reason: 'loc $loc enemy ${e.key}');
        }
      });
    }
  });

  test('two mobs at 20% and 20% (location 17)', () {
    final g = _at(17);
    final mobs = GameData.instance.location(17).mobs.where((m) => !m.isCompanion).toList();
    expect(mobs.map((m) => m.aggroPct), [20, 20]);
    final odds = Encounters.odds(g);
    expect(odds, hasLength(2));
    for (final o in odds) {
      expect(o.chance, greaterThanOrEqualTo(0.2));
    }
    // 0.2 + 0.2 + 0.64 (the none-roll fallback goes to one of them).
    expect(odds[0].chance + odds[1].chance, closeTo(1.04, 1e-9));
  });

  test('uncleared elite at the location: single entry at 1.0', () {
    final g = _at(10);
    g.runLayout.eliteSpawns.add(EliteSpawn(10, 'orcs'));
    final odds = Encounters.odds(g);
    expect(odds, hasLength(1));
    expect(odds.single.enemy.id, GameData.instance.enemyByIdOrName('orcs')!.id);
    expect(odds.single.chance, 1.0);
    final foes = Encounters.build(g, null, Random(1).nextDouble);
    expect(foes.map((f) => f.def.id), [odds.single.enemy.id]);

    // Cleared elite: falls back to the mob table.
    g.clearedLocations.add(10);
    final after = Encounters.odds(g);
    expect(after, isNotEmpty);
    expect(after.map((o) => o.enemy.id), isNot(contains(odds.single.enemy.id)));
  });

  test('uncleared boss location 32: single boss entry at 1.0', () {
    final g = _at(32);
    final odds = Encounters.odds(g);
    expect(odds, hasLength(1));
    expect(odds.single.enemy.id, 'orc_warchief');
    expect(odds.single.chance, 1.0);
  });

  test('sorted descending and chances in (0, 1] across all locations', () {
    for (var loc = 1; loc <= 125; loc++) {
      final g = _at(loc);
      final odds = Encounters.odds(g);
      expect(odds, isNotEmpty, reason: 'loc $loc');
      for (var i = 0; i < odds.length; i++) {
        expect(odds[i].chance, greaterThan(0), reason: 'loc $loc');
        expect(odds[i].chance, lessThanOrEqualTo(1.0), reason: 'loc $loc');
        if (i > 0) {
          expect(odds[i].chance, lessThanOrEqualTo(odds[i - 1].chance), reason: 'loc $loc');
        }
      }
    }
  });
}
