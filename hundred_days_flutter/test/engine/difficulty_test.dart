import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/combat_engine.dart';
import 'package:hundred_days/engine/inventory.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/rules.dart';
import 'package:hundred_days/engine/save_engine.dart';
import 'package:hundred_days/engine/turn_engine.dart';
import 'package:hundred_days/state/game_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_game.dart';

void main() {
  late GameData d;
  setUpAll(() async => d = await loadData());

  GameState tierGame(int tier, {int seed = 1, int? loc}) {
    final g = Rules.newGame(seed: seed, difficulty: tier);
    clearLayout(g);
    if (loc != null) placeAt(g, loc);
    return g;
  }

  Future<SaveEngine> saves([Map<String, Object> initial = const {}]) async {
    SharedPreferences.setMockInitialValues(initial);
    return SaveEngine(await SharedPreferences.getInstance());
  }

  GameState finished(String runId, {required int tier, MetaProgress? meta, bool won = true}) {
    final g =
        GameState.fromJson({
            ...Rules.newGame(seed: 3, difficulty: tier).toJson(),
            'runId': runId,
          }, d)
          ..isComplete = true
          ..outcome = won ? RunOutcome.victory : RunOutcome.defeat
          ..metaProgress = meta;
    return g;
  }

  group('new game', () {
    test('every tier starts with its food and gold offsets (never below zero)', () {
      for (final t in d.difficultyTiers) {
        final g = Rules.newGame(seed: 1, difficulty: t.tier);
        expect(g.difficulty, t.tier);
        expect(
          g.food,
          (d.startFood + t.startFood).clamp(0, double.infinity),
          reason: 'tier ${t.tier}',
        );
        expect(g.gold, (d.startGold + t.startGold).clamp(0, 1 << 30), reason: 'tier ${t.tier}');
        expect(Rules.tier(g), same(t));
      }
    });

    test('default is the first journey, and out-of-range tiers clamp', () {
      expect(Rules.newGame(seed: 1).difficulty, 0);
      expect(Rules.newGame(seed: 1, difficulty: 99).difficulty, d.difficultyTiers.last.tier);
      expect(Rules.newGame(seed: 1, difficulty: -4).difficulty, 0);
    });

    test('higher tiers start with less', () {
      final easy = Rules.newGame(seed: 1), hard = Rules.newGame(seed: 1, difficulty: 4);
      expect(hard.food, lessThan(easy.food));
      expect(hard.gold, lessThan(easy.gold));
    });

    test('the run layout depends on the seed alone, not the tier', () {
      expect(
        jsonEncode(Rules.newGame(seed: 5, difficulty: 3).runLayout.toJson()),
        jsonEncode(Rules.newGame(seed: 5).runLayout.toJson()),
      );
    });
  });

  group('multipliers', () {
    test('ordinary enemies: hp and attack scale, defense does not', () {
      final def = d.enemy('wolves')!;
      final base = EnemyCombatant.scaled(def, 10);
      for (final t in d.difficultyTiers) {
        final e = EnemyCombatant.scaled(def, 10, t);
        expect(e.maxHp, (base.maxHp * t.enemyHp).floor(), reason: 'hp tier ${t.tier}');
        expect(
          e.attack,
          (base.attack * t.enemyAttack).floorToDouble(),
          reason: 'atk tier ${t.tier}',
        );
        expect(e.defense, base.defense);
        expect(e.speed, base.speed);
      }
    });

    test('Encounters.build applies the run tier to ordinary foes', () {
      final plain = Encounters.build(tierGame(0, loc: 20), d.event('bandit_ambush'), scripted([]));
      final hard = Encounters.build(tierGame(4, loc: 20), d.event('bandit_ambush'), scripted([]));
      expect(hard.single.maxHp, greaterThan(plain.single.maxHp));
      expect(hard.single.attack, greaterThan(plain.single.attack));
    });

    test('bosses scale with the tier too, on top of their level scaling', () {
      for (final loc in [32, 65, 93, 125]) {
        final plain = Encounters.build(tierGame(0, loc: loc), null, scripted([])).single;
        for (final t in d.difficultyTiers.skip(1)) {
          final g = tierGame(t.tier, loc: loc);
          final boss = Encounters.build(g, null, scripted([])).single;
          expect(boss.def.isBoss, isTrue);
          expect(boss.maxHp, greaterThan(plain.maxHp), reason: 'boss $loc tier ${t.tier}');
          expect(
            boss.attack,
            greaterThanOrEqualTo(plain.attack),
            reason: 'boss $loc tier ${t.tier}',
          );
          expect(boss.defense, plain.defense, reason: 'bosses keep their armour');
        }
      }
    });

    test('boss hp is exactly (base + level growth) x tier hp', () {
      final def = d.enemy('lich_of_vorishy')!;
      for (final t in d.difficultyTiers) {
        final b = EnemyCombatant.boss(def, 4, tier: t);
        expect(b.maxHp, ((def.baseHP + 4 * 6) * t.enemyHp).round(), reason: 'tier ${t.tier}');
        expect(b.attack, ((def.baseAttack + 4 * 0.75) * t.enemyAttack).roundToDouble());
      }
    });

    test('reinforcements called mid-fight carry the tier as well', () {
      EnemyCombatant calledOrc(int tier) {
        final g = tierGame(tier, loc: 32)
          ..stats.maxHealth = 9999
          ..health = 9999;
        final boss = Encounters.build(g, null, scripted([])).single;
        final c = combatOf(g, [boss], scripted([0.99, 0.5, 0.0]));
        c.defend();
        expect(c.enemies.length, 2, reason: 'war drum called the orcs');
        return c.enemies.last;
      }

      final plain = calledOrc(0), hard = calledOrc(4);
      final t4 = d.difficulty(4);
      expect(plain.def.id, 'orcs');
      expect(hard.maxHp, (plain.maxHp * t4.enemyHp).floor());
      expect(hard.attack, (plain.attack * t4.enemyAttack).floorToDouble());
    });

    test('earned boss advantages and the tier multiply together', () {
      final g = tierGame(4, loc: 125)..reputation = 85;
      final def = d.enemy('dread_sovereign')!;
      final t = d.difficulty(4);
      final boss = Encounters.build(g, null, scripted([])).single;
      final adv = Rules.advantagesAgainst(g, 125);
      expect(adv, isNotEmpty);
      final hpMult = adv.fold(1.0, (m, a) => m * a.hp);
      expect(boss.maxHp, ((def.baseHP + g.level * 6) * t.enemyHp * hpMult).round());
    });

    test('shop prices follow the tier (rounded down), the ring discount stacks', () {
      final def = d.item('healing_potion')!;
      for (final t in d.difficultyTiers) {
        final g = tierGame(t.tier);
        expect(
          Shops.price(g, def),
          (def.shopPrice! * t.shopPrice).floor(),
          reason: 'tier ${t.tier}',
        );
      }
      final g = tierGame(4);
      final before = Shops.price(g, def);
      giveItem(g, 'merchants_ring');
      Inventory.equip(g, 'merchants_ring');
      expect(Shops.price(g, def), lessThan(before));
      expect(Shops.price(g, def), (def.shopPrice! * d.difficulty(4).shopPrice * 0.8).floor());
    });

    test('travel food cost follows the tier', () {
      final base = Rules.moveFoodCost(tierGame(0));
      for (final t in d.difficultyTiers) {
        expect(Rules.moveFoodCost(tierGame(t.tier)), closeTo(base * t.foodCost, 1e-9));
      }
      expect(Rules.moveFoodCost(tierGame(4)), greaterThan(base));
      final a = tierGame(4), b = tierGame(0);
      expect(
        Rules.moveFoodCost(a, forcedMarch: true) / Rules.moveFoodCost(b, forcedMarch: true),
        closeTo(d.difficulty(4).foodCost, 1e-9),
      );
    });

    test('daily regeneration follows the tier', () {
      int healed(int tier) {
        final g = tierGame(tier, loc: 5)
          ..health = 50
          ..morale = 65;
        EngineHarness(g).engine.submit(const TurnAction.move());
        return g.health - 50;
      }

      final t0 = healed(0), t2 = healed(2), t3 = healed(3);
      expect(t0 - t2, d.difficulty(0).dailyRegen - d.difficulty(2).dailyRegen);
      expect(t0 - t3, d.difficulty(0).dailyRegen - d.difficulty(3).dailyRegen);
      expect(d.difficulty(3).dailyRegen, 0);
      expect(t3, 0, reason: 'nothing heals on its own at the Black Road');
    });

    test('ambushes become likelier with the aggro multiplier (same rolls, more triggers)', () {
      int ambushes(int tier) {
        var n = 0;
        for (var seed = 1; seed <= 300; seed++) {
          final g = tierGame(tier, seed: seed, loc: 50);
          final h = EngineHarness(g, useGameRng: true);
          h.engine.submit(TurnAction.rest());
          if (h.combatEvents.any((e) => e.id.startsWith('ambush_'))) n++;
        }
        return n;
      }

      final calm = ambushes(0), wild = ambushes(4);
      expect(wild, greaterThan(calm));
      expect(calm, greaterThan(0), reason: 'precondition: ambushes happen at all here');
    });
  });

  group('victory unlocks the next tier', () {
    int unlockedAfterWin(int tier, {int already = 0}) {
      final g = tierGame(tier, loc: 125)..metaProgress = MetaProgress(ngPlusLevel: already);
      EngineHarness(g).engine.resolveCombat(victory());
      expect(g.outcome, RunOutcome.victory);
      return g.metaProgress!.ngPlusLevel;
    }

    test('winning at tier N unlocks N+1', () {
      for (final t in [0, 1, 2, 3]) {
        expect(unlockedAfterWin(t, already: t), t + 1, reason: 'tier $t');
      }
    });

    test('the very first victory creates the meta record', () {
      final g = tierGame(0, loc: 125);
      expect(g.metaProgress, isNull);
      EngineHarness(g).engine.resolveCombat(victory());
      expect(g.metaProgress!.ngPlusLevel, 1);
      expect(g.metaProgress!.victoriesCount, 1);
    });

    test('is capped at the top tier', () {
      final top = d.difficultyTiers.length - 1;
      expect(unlockedAfterWin(top, already: top), top);
      expect(unlockedAfterWin(top - 1, already: top - 1), top);
    });

    test('winning a lower tier never lowers what is unlocked', () {
      expect(unlockedAfterWin(0, already: 3), 3);
      expect(unlockedAfterWin(1, already: 3), 3);
      expect(unlockedAfterWin(2, already: 3), 3);
    });

    test('victories are counted, defeats and timeouts unlock nothing', () {
      final g = tierGame(2, loc: 125)
        ..metaProgress = MetaProgress(victoriesCount: 4, ngPlusLevel: 2);
      EngineHarness(g).engine.resolveCombat(victory());
      expect(g.metaProgress!.victoriesCount, 5);

      final lost = tierGame(2, loc: 125)..metaProgress = MetaProgress(ngPlusLevel: 2);
      EngineHarness(lost).engine.resolveCombat(defeat(health: -1));
      expect(lost.outcome, RunOutcome.defeat);
      expect(lost.metaProgress!.ngPlusLevel, 2);
      expect(lost.metaProgress!.victoriesCount, 0);
    });

    test('a mid-road boss kill is not a victory', () {
      final g = tierGame(0, loc: 65)..metaProgress = MetaProgress();
      EngineHarness(g).engine.resolveCombat(victory());
      expect(g.isComplete, isFalse);
      expect(g.metaProgress!.ngPlusLevel, 0);
    });
  });

  group('persistence', () {
    test('difficulty round-trips in the save', () {
      for (final t in [0, 2, 4]) {
        final g = tierGame(t, seed: 9);
        final back = GameState.fromJson(
          jsonDecode(jsonEncode(g.toJson())) as Map<String, dynamic>,
          d,
        );
        expect(back.difficulty, t);
        expect(jsonEncode(back.toJson()), jsonEncode(g.toJson()));
      }
    });

    test('an old save without difficulty loads as the first journey', () {
      final j = jsonDecode(jsonEncode(tierGame(3).toJson())) as Map<String, dynamic>
        ..remove('difficulty');
      expect(GameState.fromJson(j, d).difficulty, 0);
    });

    test('difficulty survives save and load through SaveEngine', () async {
      final s = await saves();
      final g = tierGame(3, seed: 11);
      await s.saveRun(g);
      expect(s.loadRun().state!.difficulty, 3);
    });

    test('difficulty round-trips in run history; old entries read as 0', () async {
      final s = await saves();
      await s.saveRun(finished('run_a', tier: 3));
      expect(s.history.single.difficulty, 3);
      final entry = s.history.single.toJson()..remove('difficulty');
      expect(RunHistoryEntry.fromJson(entry).difficulty, 0);
    });

    test('meta is kept apart from history and outlives its trimming', () async {
      final s = await saves();
      await s.saveRun(
        finished('run_win', tier: 0, meta: MetaProgress(victoriesCount: 1, ngPlusLevel: 1)),
      );
      for (var i = 0; i < SaveEngine.maxHistory + 3; i++) {
        await s.saveRun(finished('run_loss_$i', tier: 0, meta: null, won: false));
      }
      expect(s.history.map((h) => h.runId), isNot(contains('run_win')), reason: 'trimmed');
      expect(s.meta.ngPlusLevel, 1);
      expect(s.meta.victoriesCount, 1);
      final p = await SharedPreferences.getInstance();
      expect(p.getString('meta_progress'), isNotNull);
    });

    test('meta only ever grows', () async {
      final s = await saves();
      await s.saveRun(
        finished('r1', tier: 2, meta: MetaProgress(victoriesCount: 3, ngPlusLevel: 3)),
      );
      await s.saveRun(
        finished('r2', tier: 0, meta: MetaProgress(victoriesCount: 1, ngPlusLevel: 1)),
      );
      expect(s.meta.ngPlusLevel, 3);
      expect(s.meta.victoriesCount, 3);
      await s.saveRun(
        finished('r3', tier: 3, meta: MetaProgress(victoriesCount: 4, ngPlusLevel: 4)),
      );
      expect(s.meta.ngPlusLevel, 4);
      expect(s.meta.victoriesCount, 4);
    });

    test('an unfinished run does not touch meta', () async {
      final s = await saves();
      await s.saveRun(tierGame(1)..metaProgress = MetaProgress(victoriesCount: 9, ngPlusLevel: 4));
      expect(s.meta.ngPlusLevel, 0);
    });

    test('with no stored meta it falls back to what history remembers', () async {
      final s = await saves();
      await s.saveRun(
        finished('r1', tier: 1, meta: MetaProgress(victoriesCount: 2, ngPlusLevel: 2)),
      );
      final p = await SharedPreferences.getInstance();
      await p.remove('meta_progress');
      expect(s.meta.ngPlusLevel, 2);
      expect(s.meta.victoriesCount, 2);
    });

    test('corrupt meta falls back to history, and nothing at all means zero', () async {
      final s = await saves();
      expect(s.meta.ngPlusLevel, 0);
      expect(s.meta.victoriesCount, 0);
      await s.saveRun(
        finished('r1', tier: 0, meta: MetaProgress(victoriesCount: 1, ngPlusLevel: 1)),
      );
      final p = await SharedPreferences.getInstance();
      await p.setString('meta_progress', '{{nope');
      expect(s.meta.ngPlusLevel, 1);
    });

    test('abandoned runs leave meta alone', () async {
      final s = await saves();
      await s.saveRun(
        finished('r1', tier: 0, meta: MetaProgress(victoriesCount: 1, ngPlusLevel: 2)),
      );
      await s.abandonRun(tierGame(1, seed: 4));
      expect(s.meta.ngPlusLevel, 2);
    });
  });

  group('GameController.startNewRun', () {
    Future<GameController> controller(int unlocked) async {
      final s = await saves({
        'meta_progress': jsonEncode(
          MetaProgress(victoriesCount: unlocked, ngPlusLevel: unlocked).toJson(),
        ),
      });
      return GameController(s);
    }

    test('starts the requested tier when it is unlocked', () async {
      final c = await controller(3);
      await c.startNewRun(seed: 5, difficulty: 2);
      expect(c.game.difficulty, 2);
      expect(c.game.metaProgress!.ngPlusLevel, 3, reason: 'the run carries the meta record');
    });

    test('clamps a request above what is unlocked', () async {
      final c = await controller(1);
      await c.startNewRun(seed: 5, difficulty: 4);
      expect(c.game.difficulty, 1);
    });

    test('nothing unlocked means the first journey whatever is asked', () async {
      final c = await controller(0);
      await c.startNewRun(seed: 5, difficulty: 3);
      expect(c.game.difficulty, 0);
      await c.startNewRun(seed: 5);
      expect(c.game.difficulty, 0);
    });

    test('negative requests clamp to zero', () async {
      final c = await controller(2);
      await c.startNewRun(seed: 5, difficulty: -2);
      expect(c.game.difficulty, 0);
    });

    test('the new run is saved with its tier', () async {
      final c = await controller(4);
      await c.startNewRun(seed: 5, difficulty: 4);
      expect(c.saves.loadRun().state!.difficulty, 4);
    });

    test('a win through the controller unlocks the next tier for the next run', () async {
      final c = await controller(1);
      await c.startNewRun(seed: 5, difficulty: 1);
      c.game.locationId = 125;
      c.game.visitedLocationIds.add(125);
      c.engine.resolveCombat(victory());
      await Future<void>.delayed(Duration.zero);
      expect(c.game.isComplete, isTrue);
      expect(c.saves.meta.ngPlusLevel, 2);
      await c.startNewRun(seed: 6, difficulty: 2);
      expect(c.game.difficulty, 2);
    });
  });
}
