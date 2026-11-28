import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/balance.dart';
import 'package:hundred_days/engine/combat_engine.dart';
import 'package:hundred_days/engine/inventory.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/rules.dart';
import 'package:hundred_days/engine/turn_engine.dart';

import '../helpers/test_game.dart';

GameState quietGame({int loc = 5, int seed = 1}) {
  final g = newGame(seed);
  clearLayout(g);
  placeAt(g, loc);
  return g;
}

/// Runs one action with a scripted RNG (quiet fallback); returns the harness.
EngineHarness run(GameState g, TurnAction a, [List<double> rolls = const []]) {
  final h = EngineHarness(g, rng: scripted(rolls));
  h.engine.submit(a);
  return h;
}

void main() {
  late GameData d;
  setUpAll(() async => d = await loadData());

  group('fatigue tiers', () {
    test('0-2 rested, 3-5 fatigued, 6+ exhausted', () {
      final g = newGame();
      const expected = {0: 0, 1: 0, 2: 0, 3: 1, 4: 1, 5: 1, 6: 2, 7: 2, 8: 2, 9: 2};
      for (final e in expected.entries) {
        g.fatigue = e.key;
        expect(Rules.fatigueTier(g), e.value, reason: 'fatigue ${e.key}');
      }
      g.fatigue = 2;
      expect(Rules.fatigueLabel(g), 'Rested');
      g.fatigue = 4;
      expect(Rules.fatigueLabel(g), 'Fatigued');
      g.fatigue = 7;
      expect(Rules.fatigueLabel(g), 'Exhausted');
      expect(Rules.isExhausted(g), isTrue);
      g.fatigue = 5;
      expect(Rules.isExhausted(g), isFalse);
    });

    test('changeFatigue clamps to 0..9', () {
      final g = newGame();
      g.changeFatigue(-5);
      expect(g.fatigue, 0);
      g.changeFatigue(50);
      expect(g.fatigue, 9);
    });

    test('penalties are 2 per tier', () {
      final g = newGame();
      expect(Rules.fatigueAttackPenalty(g), 0);
      g.fatigue = 3;
      expect(Rules.fatigueAttackPenalty(g), 2);
      expect(Rules.fatigueSpeedPenalty(g), 2);
      g.fatigue = 6;
      expect(Rules.fatigueAttackPenalty(g), 4);
      expect(Rules.fatigueSpeedPenalty(g), 4);
    });
  });

  group('fatigue gain and recovery', () {
    test('hunting adds 3 fatigue', () {
      final g = quietGame();
      run(g, const TurnAction.forage(hunt: true));
      expect(g.fatigue, 3);
    });

    test('plain forage adds none and recovers 1', () {
      final g = quietGame()..fatigue = 4;
      run(g, const TurnAction.forage());
      expect(g.fatigue, 3);
      final r = quietGame();
      run(r, const TurnAction.forage());
      expect(r.fatigue, 0);
    });

    test('a move recovers 1', () {
      final g = quietGame()..fatigue = 4;
      run(g, const TurnAction.move());
      expect(g.fatigue, 3);
    });

    test('camp and rest recover 3', () {
      final a = quietGame()..fatigue = 8;
      run(a, TurnAction.camp);
      expect(a.fatigue, 5);
      final b = quietGame()..fatigue = 8;
      run(b, const TurnAction.rest());
      expect(b.fatigue, 5);
    });

    test('inn rest with enough gold clears fatigue', () {
      final g = quietGame()
        ..fatigue = 9
        ..gold = GameBalance.innGoldCost;
      run(g, const TurnAction.rest(atInn: true));
      expect(g.fatigue, 0);
    });

    test('inn rest without gold falls back to camping (recovers 3)', () {
      final g = quietGame()
        ..fatigue = 9
        ..gold = 0;
      run(g, const TurnAction.rest(atInn: true));
      expect(g.fatigue, 6);
    });
  });

  group('exhaustion', () {
    test('cannot hunt or force march when exhausted', () {
      final g = newGame()
        ..fatigue = 6
        ..food = 20;
      expect(Rules.canHunt(g), isFalse);
      expect(Rules.canForceMarch(g), isFalse);
      g.fatigue = 5;
      expect(Rules.canHunt(g), isTrue);
      expect(Rules.canForceMarch(g), isTrue);
    });

    test('a hunt request falls back to foraging', () {
      final g = quietGame()
        ..fatigue = 7
        ..food = 10;
      run(g, const TurnAction.forage(hunt: true));
      // No hunt toll is added (note: the fallback day does not recover 1 either).
      expect(g.fatigue, lessThanOrEqualTo(7));
      expect(g.turnHistory.last.narrative, contains('too exhausted to hunt'));
      expect(g.turnHistory.last.narrative, contains('foraging'));
    });

    test('a forced march moves only one location when exhausted', () {
      final g = quietGame(loc: 5)
        ..fatigue = 8
        ..food = 20;
      run(g, const TurnAction.move(forcedMarch: true), [0.0]);
      expect(g.locationId, 6);
      expect(g.turnHistory.last.narrative, contains('too exhausted to force march'));
    });

    test('a rested forced march still moves two', () {
      final g = quietGame(loc: 5)..food = 20;
      run(g, const TurnAction.move(forcedMarch: true), [0.99]);
      expect(g.locationId, 7);
    });
  });

  group('hunt injury', () {
    test('a low roll costs health, a high roll does not', () {
      final hurt = quietGame()..health = 50;
      final safe = quietGame()..health = 50;
      // Rolls: yield, injury (< 0.30), damage, mishap text.
      run(hurt, const TurnAction.forage(hunt: true), [0.5, 0.0, 0.0, 0.0]);
      run(safe, const TurnAction.forage(hunt: true), [0.5, 0.99]);
      expect(hurt.health, lessThan(safe.health));
      // Minimum damage is 3.
      expect(safe.health - hurt.health, greaterThanOrEqualTo(3));
      expect(hurt.turnHistory.last.narrative, contains('HP)'));
      expect(safe.turnHistory.last.narrative, isNot(contains('HP)')));
    });

    test('a plain forage never injures even with low rolls', () {
      final g = quietGame()..health = 50;
      run(g, const TurnAction.forage(), [0.5, 0.0, 0.0, 0.0]);
      expect(g.turnHistory.last.narrative, isNot(contains('HP)')));
    });
  });

  group('combat penalties', () {
    test('player attack and speed drop 2 per tier', () {
      Combatant at(int fatigue) {
        final g = newGame()..fatigue = fatigue;
        return combatOf(g, [enemyOf('wolves')]).player;
      }

      final fresh = at(0);
      final tired = at(3);
      final spent = at(6);
      expect(tired.attack, fresh.attack - 2);
      expect(tired.speed, fresh.speed - 2);
      expect(spent.attack, fresh.attack - 4);
      expect(spent.speed, fresh.speed - 4);
    });
  });

  group('daily morale', () {
    test('an identical turn costs 2 more morale per tier', () {
      double after(int fatigue) {
        final g = quietGame()
          ..morale = 50
          ..fatigue = fatigue;
        run(g, const TurnAction.move());
        return g.morale;
      }

      final rested = after(0);
      // A move recovers 1 fatigue first: 4 -> 3 (tier 1), 7 -> 6 (tier 2).
      expect(after(4), closeTo(rested - 2, 1e-9));
      expect(after(7), closeTo(rested - 4, 1e-9));
    });
  });

  group('fatigued status', () {
    test('addStatus adds fatigue, not a status effect', () {
      final g = newGame();
      g.addStatus('fatigued', 5);
      expect(g.fatigue, 3);
      expect(g.hasStatus('fatigued'), isFalse);
      g.addStatus('fatigued', 5);
      expect(g.fatigue, 6);
    });

    test('removeStatus clears fatigue', () {
      final g = newGame()..fatigue = 8;
      g.removeStatus('fatigued');
      expect(g.fatigue, 0);
    });

    test('a spirit tonic on the road clears fatigue', () {
      final g = newGame()..fatigue = 7;
      giveItem(g, 'spirit_tonic');
      expect(Inventory.useOnRoad(g, 'spirit_tonic'), isNull);
      expect(g.fatigue, 0);
    });
  });

  group('fatigue persistence', () {
    test('survives a JSON round trip', () {
      final g = newGame()..fatigue = 5;
      final back = GameState.fromJson(
        jsonDecode(jsonEncode(g.toJson())) as Map<String, dynamic>,
        d,
      );
      expect(back.fatigue, 5);
    });

    test('a save without the field loads as 0', () {
      final j = (newGame()..fatigue = 5).toJson()..remove('fatigue');
      expect(GameState.fromJson(j, d).fatigue, 0);
    });
  });

  group('theft', () {
    int firstLocation(bool Function(Location) test) =>
        d.locations.firstWhere((l) => l.id > 27 && test(l)).id;

    String spawnTag(EngineHarness h) {
      final e = h.combatEvents.single;
      expect(e.tags, contains('theft_fight'));
      return e.tags.firstWhere((t) => t.startsWith('spawn:'));
    }

    // Steal roll 0.99 = caught; fight roll 0.0 = fight; then the share roll.
    test('caught on the East Senin Road with a low share roll: highwaymen', () {
      final g = quietGame(loc: 10);
      final h = run(g, TurnAction.steal, [0.99, 0.0, 0.0]);
      expect(h.awaitingCombat, isTrue);
      expect(spawnTag(h), 'spawn:highwaymen');
      expect(g.locationId, 10);
    });

    test('on the road with a high share roll: not highwaymen', () {
      final g = quietGame(loc: 10);
      final h = run(g, TurnAction.steal, [0.99, 0.0, 0.9]);
      expect(h.awaitingCombat, isTrue);
      expect(spawnTag(h), anyOf('spawn:town_guard', 'spawn:angry_mark'));
      expect(g.locationId, 10);
    });

    test('past location 27 outside a town: angry mark', () {
      final id = firstLocation((l) => !l.isTown && l.type != 'settlement');
      final g = quietGame(loc: id);
      final h = run(g, TurnAction.steal, [0.99, 0.0]);
      expect(h.awaitingCombat, isTrue);
      expect(spawnTag(h), 'spawn:angry_mark');
      expect(g.locationId, id);
    });

    test('past location 27 in a town: town guard', () {
      final id = firstLocation((l) => l.isTown);
      final g = quietGame(loc: id);
      final h = run(g, TurnAction.steal, [0.99, 0.0]);
      expect(h.awaitingCombat, isTrue);
      expect(spawnTag(h), 'spawn:town_guard');
      expect(g.locationId, id);
    });

    test('no fight when the follow-up roll is high', () {
      final g = quietGame(loc: 10);
      final h = run(g, TurnAction.steal, [0.99, 0.99]);
      expect(h.combatEvents, isEmpty);
      expect(g.locationId, 10);
    });

    test('a clean theft draws a fight only on a very low roll', () {
      final g = quietGame(loc: 10);
      // Success, gold-or-item, amount, fight roll under 0.15, share roll.
      final h = run(g, TurnAction.steal, [0.0, 0.0, 0.0, 0.05, 0.0]);
      expect(h.awaitingCombat, isTrue);
      expect(spawnTag(h), 'spawn:highwaymen');
    });
  });

  group('highwaymen patrol', () {
    test('chance is 0 at reputation >= 40 or beyond location 27', () {
      final g = newGame()..locationId = 5;
      g.reputation = 40;
      expect(Rules.highwaymenPatrolChance(g), 0);
      g.reputation = 100;
      expect(Rules.highwaymenPatrolChance(g), 0);
      g.reputation = 0;
      g.locationId = 28;
      expect(Rules.highwaymenPatrolChance(g), 0);
      expect(Rules.onHighwaymenRoad(g), isFalse);
      g.locationId = 27;
      expect(Rules.onHighwaymenRoad(g), isTrue);
    });

    test('rises from just over 0.08 under 40 to 0.25 at reputation 0', () {
      final g = newGame()..locationId = 5;
      g.reputation = 39;
      expect(Rules.highwaymenPatrolChance(g), closeTo(0.08 + 0.17 / 40, 1e-9));
      g.reputation = 0;
      expect(Rules.highwaymenPatrolChance(g), closeTo(0.25, 1e-9));
      g.reputation = 20;
      expect(Rules.highwaymenPatrolChance(g), closeTo(0.165, 1e-9));
    });

    test('a move with a forced low patrol roll queues a highwaymen_patrol fight', () {
      GameState fresh() => quietGame(loc: 5)..reputation = 0;
      // The patrol roll is one call in the turn; slide a 0.0 through an
      // otherwise quiet script until it lands on it.
      EngineHarness? hit;
      for (var k = 0; k < 40 && hit == null; k++) {
        final h = run(fresh(), const TurnAction.move(), [for (var i = 0; i < k; i++) 0.99, 0.0]);
        if (h.combatEvents.any((e) => e.tags.contains('highwaymen_patrol'))) hit = h;
      }
      expect(hit, isNotNull, reason: 'no roll position produced a patrol');
      final e = hit!.combatEvents.single;
      expect(e.tags, containsAll(['combat', 'highwaymen_patrol', 'spawn:highwaymen']));
    });

    test('no patrol at good reputation however low the rolls', () {
      final g = quietGame(loc: 5)..reputation = 80;
      final h = EngineHarness(g, rng: () => 0.0);
      h.engine.submit(const TurnAction.move());
      expect(h.combatEvents.where((e) => e.tags.contains('highwaymen_patrol')), isEmpty);
    });
  });

  group('New Game+ legacy', () {
    test('base stats with null or zero wins', () {
      for (final meta in [null, MetaProgress()]) {
        final g = Rules.newGame(seed: 1, metaProgress: meta);
        expect(g.stats.maxHealth, d.startHealth);
        expect(g.health, d.startHealth);
        expect(g.stats.attack, 8);
      }
    });

    test('each win adds 5 max HP and 1 attack, capped at 5 wins', () {
      for (final n in [1, 2, 5, 6, 12]) {
        final w = n < 5 ? n : 5;
        final g = Rules.newGame(seed: 1, metaProgress: MetaProgress(victoriesCount: n));
        expect(g.stats.maxHealth, d.startHealth + 5 * w, reason: 'n=$n');
        expect(g.health, g.stats.maxHealth, reason: 'n=$n');
        expect(g.stats.attack, 8 + w, reason: 'n=$n');
      }
    });

    test('legacyText is null for no wins and mentions the bonus otherwise', () {
      expect(Rules.legacyText(MetaProgress()), isNull);
      final one = Rules.legacyText(MetaProgress(victoriesCount: 1))!;
      expect(one, contains('+5 max HP'));
      expect(one, contains('+1 attack'));
      expect(one, contains('1 victory'));
      final three = Rules.legacyText(MetaProgress(victoriesCount: 3))!;
      expect(three, contains('+15 max HP'));
      expect(three, contains('+3 attack'));
      final capped = Rules.legacyText(MetaProgress(victoriesCount: 9))!;
      expect(capped, contains('+25 max HP'));
      expect(capped, contains('most it grows'));
    });
  });

  group('theft enemies', () {
    const ids = ['highwaymen', 'town_guard', 'angry_mark'];

    test('carry the no_roam tag', () {
      for (final id in ids) {
        expect(d.enemy(id)!.tags, contains('no_roam'), reason: id);
      }
    });

    test('never appear in an ordinary fight with no spawn tag', () {
      for (var loc = 1; loc <= 125; loc++) {
        final g = newGame()..locationId = loc;
        for (final rng in [scripted([]), () => 0.0]) {
          final foes = Encounters.build(g, null, rng);
          for (final f in foes) {
            expect(ids, isNot(contains(f.def.id)), reason: 'location $loc');
          }
        }
      }
    });

    test('a spawn tag does build them', () {
      final g = newGame()..locationId = 10;
      final ev = GameEvent(
        id: 'x',
        type: EventType.combat,
        name: 'x',
        description: 'x',
        tags: const ['combat', 'spawn:highwaymen'],
      );
      final foes = Encounters.build(g, ev, scripted([]));
      expect(foes.single.def.id, 'highwaymen');
    });
  });
}
