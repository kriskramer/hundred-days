import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/balance.dart';
import 'package:hundred_days/engine/bosses.dart';
import 'package:hundred_days/engine/combat_engine.dart';
import 'package:hundred_days/engine/inventory.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/rules.dart';

import '../helpers/test_game.dart';

int _dmgOf(CombatLogEntry e) => int.parse(RegExp(r'(\d+) damage').firstMatch(e.text)!.group(1)!);

Iterable<CombatLogEntry> _by(CombatEngine c, ActorKind k) => c.log.where((e) => e.actorKind == k);

void main() {
  late GameData d;
  setUpAll(() async => d = await loadData());

  group('damage and round flow', () {
    test('player strike uses (attack - defense/2) * variance and is deterministic', () {
      final g = newGame(1);
      final rats = enemyOf('small_rats');
      // surprise(no), variance 0.5 -> x1.0, crit(no)
      final c = combatOf(g, [rats], scripted([0.99, 0.5, 0.99]));
      c.attack(rats);
      // (8 - 1*0.5) * 1.0 = 7.5 -> 7
      expect(rats.hp, rats.maxHp - 7);
      expect(c.log.first.text, contains('strike Small Rats for 7 damage'));
    });

    test('critical hits multiply damage by 1.75', () {
      final g = newGame(1);
      final rats = enemyOf('wolves', 10)..hp = 999;
      final c = combatOf(g, [rats], scripted([0.99, 0.5, 0.0]));
      c.attack(rats);
      // wolves def 3: (8 - 1.5) * 1.0 * 1.75 = 11.375 -> 11
      expect(999 - rats.hp, 11);
      expect(c.log.first.isCritical, isTrue);
    });

    test('killing the last enemy ends the fight before the enemy can act', () {
      final g = newGame(1);
      final rats = enemyOf('small_rats')..hp = 1;
      final c = combatOf(g, [rats], scripted([0.99, 0.5, 0.99]));
      c.attack(rats);
      expect(c.isFinished, isTrue);
      expect(c.result!.outcome, CombatOutcome.victory);
      expect(_by(c, ActorKind.enemy), isEmpty);
      expect(c.result!.healthDelta, 0);
      expect(c.result!.xpGained, d.enemy('small_rats')!.xpReward);
      expect(c.result!.goldGained, d.enemy('small_rats')!.goldReward);
      expect(c.result!.moraleDelta, 8);
    });

    test('defending cuts incoming damage by 40%', () {
      int hit(void Function(CombatEngine, EnemyCombatant) act) {
        final g = newGame(1)..stats.maxHealth = 300;
        g.health = 300;
        final ogre = enemyOf('ogres', 62);
        final c = combatOf(g, [ogre]);
        act(c, ogre);
        return _dmgOf(_by(c, ActorKind.enemy).first);
      }

      final plain = hit((c, e) => c.attack(e));
      final guarded = hit((c, _) => c.defend());
      // Variance fixed at 0.99 -> x1.196. (18-2)*1.196 = 19.1 ; (18*0.6-2)*1.196 = 10.5
      expect(plain, 19);
      expect(guarded, 10);
    });

    test('the player going down ends the fight in defeat', () {
      final g = newGame(1)..health = 1;
      final ogre = enemyOf('ogres', 62);
      final c = combatOf(g, [ogre]);
      c.defend();
      expect(c.isFinished, isTrue);
      expect(c.result!.outcome, CombatOutcome.defeat);
      expect(c.result!.moraleDelta, -12);
      expect(c.result!.healthDelta, -1);
    });

    test('actions after the fight is over are ignored', () {
      final g = newGame(1);
      final rats = enemyOf('small_rats')..hp = 1;
      final c = combatOf(g, [rats], scripted([0.99, 0.5, 0.99]));
      c.attack(rats);
      final rounds = c.result!.roundsFought;
      final logLen = c.log.length;
      c.attack(rats);
      c.defend();
      c.flee();
      expect(c.log.length, logLen);
      expect(c.result!.roundsFought, rounds);
    });

    test('a faster enemy can open with a surprise round', () {
      final g = newGame(1);
      final rats = enemyOf('small_rats'); // speed 6 vs 5 -> 4% chance
      final c = combatOf(g, [rats], scripted([0.01]));
      expect(c.surpriseRound, isTrue);
      expect(c.log.first.text, contains('strikes before you are ready'));
      expect(g.health - c.player.hp, greaterThan(0));
      expect(c.round, 1);
      expect(c.phase, CombatPhase.awaitingInput);
    });

    test('opportunists flee below 30% HP: victory pays 5 XP per fugitive and +5 reputation', () {
      final g = newGame(1);
      final bandit = enemyOf('bandits', 6)..hp = 6;
      // variance 0.0 -> x0.8: (8-2)*0.8 = 4.8 -> 4 dmg, leaving 2/22 HP.
      final c = combatOf(g, [bandit], scripted([0.99, 0.0, 0.99]));
      c.attack(bandit);
      expect(c.isFinished, isTrue);
      expect(c.result!.outcome, CombatOutcome.victory);
      expect(c.result!.xpGained, 5);
      expect(c.result!.reputationDelta, 5);
      expect(c.result!.goldGained, 0, reason: 'fugitives drop nothing');
    });

    test('equipped attack and defense bonuses feed into combat stats', () {
      final g = newGame(1);
      giveItem(g, 'silver_blade');
      giveItem(g, 'chainmail');
      Inventory.equip(g, 'silver_blade');
      Inventory.equip(g, 'chainmail');
      final c = combatOf(g, [enemyOf('small_rats')]);
      expect(c.player.attack, 13);
      expect(c.player.defense, 12);
    });
  });

  group('companions in combat', () {
    test('a bard adds +1 attack to the player and does not attack itself', () {
      int strike(bool bard) {
        final g = newGame(1);
        if (bard) addCompanion(g, 'jenn');
        final rats = enemyOf('wolves', 10)..hp = 500;
        final c = combatOf(g, [rats], scripted([0.99, 0.5, 0.99]));
        c.attack(rats);
        expect(_by(c, ActorKind.companion).where((e) => e.text.contains('attacks')), isEmpty);
        return 500 - rats.hp;
      }

      // wolves def 3 -> (8-1.5)=6.5 ; (9-1.5)=7.5
      expect(strike(false), 6);
      expect(strike(true), 7);
    });

    test('companions never attack enemies that are already dead', () {
      final g = newGame(1);
      addCompanion(g, 'dain');
      addCompanion(g, 'joe');
      addCompanion(g, 'rex_the_dog');
      final rats = enemyOf('small_rats')..hp = 1;
      final spiders = enemyOf('giant_spiders')..hp = 500;
      // Player hits spiders; first companion kills the rats (alive.first),
      // later companions must move on to the spiders.
      final c = combatOf(g, [rats, spiders], scripted([0.99, 0.5, 0.99]));
      c.attack(spiders);
      final defeatedAt = c.log.indexWhere((e) => e.text == 'Small Rats has been defeated.');
      expect(defeatedAt, greaterThanOrEqualTo(0));
      final after = c.log.skip(defeatedAt + 1);
      expect(
        after.where((e) => e.actorKind == ActorKind.companion && e.text.contains('Small Rats')),
        isEmpty,
        reason: 'no companion may target the dead enemy',
      );
      expect(
        after.where((e) => e.actorKind == ActorKind.companion && e.text.contains('Giant Spiders')),
        isNotEmpty,
        reason: 'later companions should attack the survivor',
      );
    });

    test('once the last enemy is dead the remaining companions stay idle', () {
      final g = newGame(1);
      addCompanion(g, 'dain');
      addCompanion(g, 'joe');
      final rats = enemyOf('small_rats')..hp = 1;
      final c = combatOf(g, [rats], scripted([0.99, 0.5, 0.99]));
      c.attack(rats);
      expect(c.result!.outcome, CombatOutcome.victory);
      expect(_by(c, ActorKind.companion), isEmpty);
    });

    test('downed companions never act', () {
      final g = newGame(1);
      addCompanion(g, 'dain');
      final rats = enemyOf('wolves', 10)..hp = 500;
      final c = combatOf(g, [rats]);
      c.companions.single.hp = 0;
      c.defend();
      expect(_by(c, ActorKind.companion).where((e) => e.text.contains('attacks')), isEmpty);
    });

    test('a healer mends the wounded player instead of attacking', () {
      final g = newGame(1)..health = 30;
      addCompanion(g, 'emmy');
      final wolves = enemyOf('wolves', 10)..hp = 500;
      final c = combatOf(g, [wolves]);
      c.defend();
      final heal = c.log.firstWhere((e) => e.text.startsWith('heals you'));
      expect(heal.text, 'heals you for 11 HP.');
    });

    test('desperate morale can make a companion hesitate', () {
      final g = newGame(1)..morale = 30; // desperate
      addCompanion(g, 'dain');
      final wolves = enemyOf('wolves', 10)..hp = 500;
      // surprise(no), defend, then the hesitation roll 0.0 < 0.15
      final c = combatOf(g, [wolves], scripted([0.99, 0.0]));
      c.defend();
      expect(c.log.any((e) => e.text.contains('too desperate to fight')), isTrue);
      expect(_by(c, ActorKind.companion).where((e) => e.text.contains('attacks')), isEmpty);
    });
  });

  group('fleeing and smoke bombs', () {
    test('a successful flee ends the round: enemies do not act afterwards', () {
      final g = newGame(1);
      addCompanion(g, 'dain');
      final rats = enemyOf('small_rats');
      // fleeChance = 0.4 + (5-6)*0.05 = 0.35 ; roll 0.0 succeeds
      final c = combatOf(g, [rats], scripted([0.99, 0.0]));
      expect(c.fleeChance, closeTo(0.35, 1e-9));
      c.flee();
      expect(c.isFinished, isTrue);
      expect(c.result!.outcome, CombatOutcome.fled);
      expect(_by(c, ActorKind.enemy), isEmpty, reason: 'enemies must not strike after escape');
      expect(_by(c, ActorKind.companion).where((e) => e.text.contains('attacks')), isEmpty);
      expect(c.player.hp, g.health);
      expect(c.result!.healthDelta, 0);
      expect(c.result!.moraleDelta, -3);
    });

    test('a failed flee costs the round: the enemy retaliates', () {
      final g = newGame(1);
      final rats = enemyOf('small_rats');
      final c = combatOf(g, [rats], scripted([0.99, 0.99]));
      c.flee();
      expect(c.isFinished, isFalse);
      expect(c.round, 2);
      expect(c.log.any((e) => e.text.contains("can't get away")), isTrue);
      expect(_by(c, ActorKind.enemy), isNotEmpty);
    });

    test('smoke bomb escapes immediately and the enemy never acts', () {
      final g = newGame(1);
      giveItem(g, 'smoke_bomb');
      addCompanion(g, 'dain');
      final rats = enemyOf('small_rats');
      final c = combatOf(g, [rats]);
      c.useItem(d.item('smoke_bomb')!);
      expect(c.isFinished, isTrue);
      expect(c.result!.outcome, CombatOutcome.fled);
      expect(c.result!.itemsConsumed, ['smoke_bomb']);
      expect(_by(c, ActorKind.enemy), isEmpty);
      expect(_by(c, ActorKind.companion).where((e) => e.text.contains('attacks')), isEmpty);
      expect(c.player.hp, g.health);
    });

    for (final boss in [
      ('orc_warchief', 32),
      ('lich_of_vorishy', 65),
      ('white_horseman', 93),
      ('dread_sovereign', 125),
    ]) {
      test('cannot flee or smoke-bomb away from ${boss.$1}', () {
        final g = newGame(1);
        giveItem(g, 'smoke_bomb');
        final rng = ScriptedRng([]);
        final c = combatOf(g, [bossOf(boss.$1)], rng.fn);
        final drawsBefore = rng.used;
        expect(c.canFlee, isFalse);
        expect(c.fleeChance, 0);
        c.flee();
        expect(c.round, 1);
        expect(c.log, isEmpty, reason: 'flee must be a no-op');
        expect(rng.used, drawsBefore, reason: 'flee must not consume the round or rolls');
        final smoke = d.item('smoke_bomb')!;
        expect(c.itemBlockedReason(smoke), isNotNull);
        c.useItem(smoke);
        expect(c.itemsConsumed, isEmpty);
        expect(c.round, 1);
        expect(c.isFinished, isFalse);
        expect(Inventory.count(g, 'smoke_bomb'), 1);
      });
    }

    test('a boss mixed into a group still forbids fleeing', () {
      final g = newGame(1);
      final c = combatOf(g, [enemyOf('small_rats'), bossOf('orc_warchief')]);
      expect(c.canFlee, isFalse);
    });
  });

  group('combat items', () {
    test('items are limited by the quantity owned', () {
      final g = newGame(1)..health = 40;
      giveItem(g, 'flash_powder'); // no per-battle limit, owned: 1
      final c = combatOf(g, [enemyOf('wolves', 10)..hp = 500]);
      final fp = d.item('flash_powder')!;
      expect(c.itemBlockedReason(fp), isNull);
      c.useItem(fp);
      expect(c.itemsConsumed, ['flash_powder']);
      expect(c.itemsLeft('flash_powder'), 0);
      expect(c.itemBlockedReason(fp), 'None left');
      final round = c.round;
      c.useItem(fp);
      expect(c.itemsConsumed.length, 1, reason: 'second use must be refused');
      expect(c.round, round, reason: 'a refused item must not burn a round');
      expect(c.usableItems.map((i) => i.id), isNot(contains('flash_powder')));
    });

    test('combatUsesPerBattle caps use even when more are owned', () {
      final g = newGame(1)..health = 40;
      giveItem(g, 'healing_potion', 3); // limit 2 per battle
      final c = combatOf(g, [enemyOf('wolves', 10)..hp = 500]);
      final hp = d.item('healing_potion')!;
      c.useItem(hp);
      c.useItem(hp);
      expect(c.itemBlockedReason(hp), startsWith('Limit reached'));
      final round = c.round;
      c.useItem(hp);
      expect(c.itemsConsumed.length, 2);
      expect(c.round, round);
      expect(c.itemsLeft('healing_potion'), 1);
    });

    test('a limit of 1 allows exactly one even with two owned', () {
      final g = newGame(1);
      giveItem(g, 'battle_draught', 2);
      final c = combatOf(g, [enemyOf('wolves', 10)..hp = 500]);
      c.useItem(d.item('battle_draught')!);
      c.useItem(d.item('battle_draught')!);
      expect(c.itemsConsumed, ['battle_draught']);
    });

    test('consumed items are removed from the pack when the result is applied', () {
      final g = newGame(1);
      giveItem(g, 'healing_potion', 2);
      final c = combatOf(g, [enemyOf('small_rats')..hp = 1]);
      c.useItem(d.item('healing_potion')!);
      c.attack(c.enemies.first);
      expect(c.isFinished, isTrue);
      final h = EngineHarness(g);
      h.engine.resolveCombat(c.result!);
      expect(Inventory.count(g, 'healing_potion'), 1);
    });

    test('healing potion heals the player in combat, capped at max HP', () {
      final g = newGame(1)..health = 90;
      giveItem(g, 'healing_potion');
      final c = combatOf(g, [enemyOf('wolves', 10)..hp = 500]);
      c.useItem(d.item('healing_potion')!);
      final heal = c.log.firstWhere((e) => e.text.contains('recover') && e.text.contains('HP'));
      expect(heal.text, 'recover 10 HP.');
    });

    test('battle draught buff lasts exactly its 3 rounds after the round it is drunk', () {
      final g = newGame(1)..stats.maxHealth = 300;
      g.health = 300;
      giveItem(g, 'battle_draught');
      final ogre = enemyOf('ogres', 62)..hp = 1000;
      final c = combatOf(g, [ogre]);
      c.useItem(d.item('battle_draught')!); // round 1
      final dmg = <int>[];
      for (var i = 0; i < 4; i++) {
        c.attack(ogre); // rounds 2..5
        dmg.add(
          _dmgOf(
            c.log.lastWhere((e) => e.actorKind == ActorKind.player && e.text.startsWith('strike')),
          ),
        );
      }
      // ogre def 10: buffed (14-5)*1.196=10.7 -> 10 ; unbuffed (8-5)*1.196=3.6 -> 3
      expect(dmg, [10, 10, 10, 3]);
    });

    test('holy water only harms undead and spectral foes', () {
      final g = newGame(1);
      giveItem(g, 'holy_water', 2);
      final orcs = enemyOf('orcs', 32);
      final wraith = enemyOf('wraiths', 46);
      final c = combatOf(g, [orcs, wraith]);
      final orcHp = orcs.hp, wraithHp = wraith.hp;
      c.useItem(d.item('holy_water')!);
      expect(orcs.hp, orcHp);
      expect(wraith.hp, wraithHp - 30);
    });

    test('flash powder stuns every active enemy for a round', () {
      final g = newGame(1);
      giveItem(g, 'flash_powder');
      final wolves = enemyOf('wolves', 10)..hp = 500;
      final c = combatOf(g, [wolves]);
      c.useItem(d.item('flash_powder')!);
      expect(c.log.any((e) => e.text.contains('is stunned and cannot act')), isTrue);
      expect(g.health - c.player.hp, 0, reason: 'a stunned enemy deals no damage');
    });
  });

  group('encounter selection', () {
    test('boss tile with an uncleared boss always yields that boss', () {
      for (final e in {
        32: 'orc_warchief',
        65: 'lich_of_vorishy',
        93: 'white_horseman',
        125: 'dread_sovereign',
      }.entries) {
        final g = newGame(1);
        placeAt(g, e.key);
        final enemies = Encounters.build(g, null, scripted([]));
        expect(enemies.single.def.id, e.value);
        expect(enemies.single.def.isBoss, isTrue);
      }
    });

    test('boss event picks the boss for the player level and scales it', () {
      final g = newGame(1)..level = 4;
      placeAt(g, 32);
      final ev = d.event('boss_orc_warchief')!;
      final boss = Encounters.build(g, ev, scripted([])).single;
      final def = boss.def;
      final scale = def.fixedStats ? 0 : 4;
      expect(boss.maxHp, def.baseHP + scale * 15);
      expect(boss.attack, (def.baseAttack + scale * 2).toDouble());
    });

    test('uncleared elite replaces the ambush; cleared elite does not', () {
      final g = newGame(1);
      clearLayout(g);
      g.runLayout.eliteSpawns.add(EliteSpawn(20, 'Ogres'));
      placeAt(g, 20);
      expect(Encounters.build(g, null, scripted([])).single.def.id, 'ogres');
      g.clearedLocations.add(20);
      final after = Encounters.build(g, null, scripted([]));
      expect(
        d.location(20).mobs.any((m) => m.enemyId == 'ogres'),
        isFalse,
        reason: 'precondition: ogres are not native to location 20',
      );
      expect(
        after.map((e) => e.def.id),
        isNot(contains('ogres')),
        reason: 'cleared elites no longer force the elite fight',
      );
    });

    test('tagged events force their foe', () {
      final g = newGame(1);
      clearLayout(g);
      placeAt(g, 20);
      expect(Encounters.build(g, d.event('bandit_ambush'), scripted([])).single.def.id, 'bandits');
      expect(Encounters.build(g, d.event('wolf_attack'), scripted([])).single.def.id, 'wolves');
    });

    test('every location yields a non-empty, valid encounter for any roll', () {
      final g = newGame(1);
      clearLayout(g);
      for (var loc = 1; loc <= 125; loc++) {
        g.locationId = loc;
        g.clearedLocations
          ..clear()
          ..addAll([32, 65, 93, 125]);
        for (final r in [0.0, 0.3, 0.99]) {
          final es = Encounters.build(g, null, scripted([], fallback: r));
          expect(es, isNotEmpty, reason: 'loc $loc roll $r');
          expect(es.length, lessThanOrEqualTo(3));
          for (final e in es) {
            expect(e.hp, greaterThan(0));
            expect(e.attack, greaterThan(0));
          }
        }
      }
    });

    test('boss scaling honours fixedStats and uses the GameBalance per-level constants', () {
      for (final def in d.enemies.where((e) => e.isBoss)) {
        final b = EnemyCombatant.boss(def, 7);
        final s = def.fixedStats ? 0 : 7;
        expect(b.maxHp, (def.baseHP + s * GameBalance.bossHpPerLevel).round(), reason: def.id);
        expect(
          b.attack,
          (def.baseAttack + s * GameBalance.bossAttackPerLevel).roundToDouble(),
          reason: def.id,
        );
        expect(
          b.defense,
          (def.baseDefense + s * GameBalance.bossDefensePerLevel).roundToDouble(),
          reason: def.id,
        );
      }
    });

    test('fixedStats bosses ignore level entirely', () {
      final def = d.enemies.firstWhere((e) => e.isBoss && e.fixedStats);
      final lo = EnemyCombatant.boss(def, 1);
      final hi = EnemyCombatant.boss(def, 10);
      expect([lo.maxHp, lo.attack, lo.defense], [hi.maxHp, hi.attack, hi.defense]);
    });

    test('levelling never lets a boss outgrow the player', () {
      // One more level gives the player +8 max HP and +1 attack at the least.
      expect(GameBalance.bossHpPerLevel, lessThan(8));
      expect(GameBalance.bossAttackPerLevel, lessThan(1));
      expect(GameBalance.bossDefensePerLevel, lessThan(1));
      for (final def in d.enemies.where((e) => e.isBoss && !e.fixedStats)) {
        for (var lv = 1; lv < GameBalance.maxPlayerLevel; lv++) {
          final a = EnemyCombatant.boss(def, lv);
          final b = EnemyCombatant.boss(def, lv + 1);
          expect(b.maxHp - a.maxHp, lessThan(8), reason: '${def.id} hp @$lv');
          expect(b.attack - a.attack, lessThan(1.01), reason: '${def.id} atk @$lv');
          expect(b.maxHp, greaterThanOrEqualTo(a.maxHp), reason: def.id);
        }
      }
    });

    test('boss base stats are rebased (non-trivial and ordered by depth)', () {
      final bosses = [
        for (final l in [32, 65, 93, 125]) d.enemy(Bosses.enemyByLocation[l]!)!,
      ];
      for (final b in bosses) {
        expect(b.baseHP, greaterThan(100), reason: b.id);
      }
      expect(bosses.last.baseHP, greaterThan(bosses.first.baseHP));
    });
  });

  group('boss advantages in combat', () {
    GameState at(int loc) {
      final g = newGame(1);
      clearLayout(g);
      placeAt(g, loc);
      return g;
    }

    BossAdvantage adv(String bossId, String id) {
      return d.bossAdvantages.expand((b) => b.advantages).firstWhere((a) => a.id == id);
    }

    List<BossAdvantage> against(GameState g, int loc) => Rules.advantagesAgainst(g, loc);

    test('nothing earned means no advantages and unmodified stats', () {
      final g = at(32);
      g.reputation = 50;
      expect(against(g, 32), isEmpty);
      final b = Encounters.build(g, null, scripted([])).single;
      final plain = EnemyCombatant.boss(d.enemy('orc_warchief')!, g.level, tier: Rules.tier(g));
      expect([b.maxHp, b.attack, b.defense], [plain.maxHp, plain.attack, plain.defense]);
      expect(b.effect('stunned'), isNull);
      expect(b.canCallPack, isTrue);
    });

    test('companion condition: Dain stuns the Warchief for a round', () {
      final g = at(32)..reputation = 50;
      addCompanion(g, 'dain');
      expect(against(g, 32).map((a) => a.id), ['warchief_dain']);
      final b = Encounters.build(g, null, scripted([])).single;
      expect(b.effect('stunned')?.rounds, 1);
    });

    test('flag + reputation conditions stack; each is judged on its own condition', () {
      final g = at(32)..reputation = 20;
      g.storyFlags.add('rex_bandit_tip');
      expect(against(g, 32).map((a) => a.id), ['warchief_camp', 'warchief_feared']);
      g.reputation = 70;
      g.storyFlags.remove('rex_bandit_tip');
      expect(against(g, 32).map((a) => a.id), ['warchief_loved']);
    });

    test('advantages only apply to the boss at that location', () {
      final g = at(32)..reputation = 70;
      addCompanion(g, 'dain');
      expect(against(g, 32), isNotEmpty);
      // Dain's edge is a Warchief edge, never a Lich edge.
      expect(against(g, 65).map((a) => a.id), isNot(contains('warchief_dain')));
      expect(against(g, 99), isEmpty, reason: 'no boss, no advantages');
      // Engine side: stand at 65 with the Warchief's edges earned.
      g.locationId = 65;
      final lich = Encounters.build(g, null, scripted([])).single;
      expect(lich.def.id, 'lich_of_vorishy');
      expect(lich.effect('stunned'), isNull);
    });

    test('requiredMet needs the dialogue to have been completed', () {
      final g = at(125)..reputation = 50;
      final a = adv('dread_sovereign', 'roachak_brannik');
      expect(a.requiredMet, 'branniks_tent');
      expect(against(g, 125).map((x) => x.id), isNot(contains(a.id)));
      g.firedEventIds.add('branniks_tent');
      expect(against(g, 125).map((x) => x.id), contains(a.id));
    });

    test('hp / attack / defense multipliers multiply the rebased numbers', () {
      // Reputation 70 sits between every reputation-gated Roachak advantage.
      final g = at(125)..reputation = 70;
      expect(against(g, 125), isEmpty);
      g.firedEventIds.add('branniks_tent'); // defense x0.8
      final def = d.enemy('dread_sovereign')!;
      final base = EnemyCombatant.boss(def, g.level);
      final b = Encounters.build(g, null, scripted([])).single;
      expect(b.defense, (base.defense * 0.8).roundToDouble());
      expect(b.maxHp, base.maxHp);
      expect(b.attack, base.attack);

      g.reputation = 85; // hero: attack x0.86, hp x0.92
      final hero = Encounters.build(g, null, scripted([])).single;
      expect(hero.maxHp, (base.maxHp * 0.92).round());
      final rawAttack = def.baseAttack + g.level * GameBalance.bossAttackPerLevel;
      expect(hero.attack, (rawAttack * 0.86).roundToDouble());
    });

    test('resistance multiplier is applied to physical resistance', () {
      final g = at(65)..reputation = 50;
      addCompanion(g, 'velma');
      final def = d.enemy('lich_of_vorishy')!;
      final b = Encounters.build(g, null, scripted([])).single;
      expect(b.resistance, closeTo(def.physicalResistance * 0.4, 1e-9));
      expect(b.resistance, lessThan(def.physicalResistance));
    });

    test('noReinforcements: the Warchief calls for backup but none comes', () {
      final def = d.enemy('orc_warchief')!;
      expect(def.abilities.map((a) => a.id), contains('war_drum'), reason: 'precondition');
      for (final noBackup in [false, true]) {
        final g = at(32)..reputation = noBackup ? 20 : 50;
        final boss = Encounters.build(g, null, scripted([])).single;
        expect(boss.canCallPack, !noBackup);
        g.stats.maxHealth = 5000;
        g.health = 5000;
        // surprise roll (quiet), then skip Warchief Strike (p .3) and hit War Drum (p .25).
        final c = combatOf(g, [boss], scripted([0.99, 0.5, 0.0]));
        c.defend();
        expect(c.log.any((e) => e.text.contains('War Drum')), isTrue, reason: 'drum was played');
        expect(c.enemies.length > 1, !noBackup, reason: 'noBackup=$noBackup');
        expect(c.log.any((e) => e.text.contains('none comes')), noBackup);
        expect(c.log.any((e) => e.text.contains('joins the fight')), !noBackup);
      }
    });

    test('stunned boss skips its first action and acts once the stun expires', () {
      final g = at(32)..reputation = 50;
      g.stats.maxHealth = 5000;
      g.health = 5000;
      addCompanion(g, 'dain'); // 1 stun round
      final boss = Encounters.build(g, null, scripted([])).single..hp = 100000;
      final c = combatOf(g, [boss], scripted([]));
      c.defend(); // round 1: boss stunned
      expect(
        c.log.where((e) => e.actorKind == ActorKind.enemy && e.text.contains('stunned')),
        hasLength(1),
      );
      expect(_by(c, ActorKind.enemy).where((e) => e.text.contains('attacks')), isEmpty);
      expect(boss.effect('stunned'), isNull, reason: 'stun ticks away after round 1');
      c.defend(); // round 2: boss acts
      expect(_by(c, ActorKind.enemy).where((e) => e.text.contains('attacks')), isNotEmpty);
    });

    test('a two-round stun holds for exactly two rounds', () {
      final def = d.enemy('dread_sovereign')!;
      final adv2 = d.bossAdvantages
          .expand((b) => b.advantages)
          .firstWhere((a) => a.stunRounds == 2);
      final boss = EnemyCombatant.boss(def, 1, advantages: [adv2])..hp = 100000;
      final g = at(125)..stats.maxHealth = 5000;
      g.health = 5000;
      final c = combatOf(g, [boss], scripted([]));
      c.defend();
      c.defend();
      expect(_by(c, ActorKind.enemy).where((e) => e.text.contains('stunned')), hasLength(2));
      expect(_by(c, ActorKind.enemy).where((e) => e.text.contains('attacks')), isEmpty);
      c.defend();
      expect(_by(c, ActorKind.enemy).where((e) => e.text.contains('attacks')), isNotEmpty);
    });

    test('a fully stunned enemy side cannot surprise the player', () {
      final g = at(32)..reputation = 50;
      addCompanion(g, 'dain');
      final boss = Encounters.build(g, null, scripted([])).single;
      expect(boss.effect('stunned'), isNotNull);
      // Roll 0.0 would beat any non-zero surprise chance.
      var c = combatOf(g, [boss], scripted([0.0]));
      expect(c.surpriseRound, isFalse);
      // Control: the same fast foe, un-stunned, does ambush on that roll.
      final fast = enemyOf('small_rats');
      c = combatOf(g, [fast], scripted([0.0]));
      expect(c.surpriseRound, isTrue);
      // A partly stunned side still can.
      final stunnedRat = enemyOf('small_rats')..effects.add(CombatEffect('stunned', 1));
      c = combatOf(g, [stunnedRat, enemyOf('small_rats')], scripted([0.0]));
      expect(c.surpriseRound, isTrue);
    });

    test('combat logs each earned advantage text at the start of a boss fight', () {
      final g = at(32)..reputation = 50;
      addCompanion(g, 'dain');
      final c = combatOf(g, Encounters.build(g, null, scripted([])), scripted([]));
      final texts = c.log.where((e) => e.actorKind == ActorKind.system).map((e) => e.text);
      expect(texts, contains(adv('orc_warchief', 'warchief_dain').text));
    });

    test('the UI-facing label and hint exist for every advantage', () {
      for (final b in d.bossAdvantages) {
        expect(b.hint, isNotEmpty);
        for (final a in b.advantages) {
          expect(a.label, isNotEmpty, reason: a.id);
          expect(a.text, isNotEmpty, reason: a.id);
        }
      }
    });
  });

  group('combat balance rules', () {
    test('companion attack = base + combatPower*ratio + per-level + loyalty bonus', () {
      for (final def in d.companions) {
        final g = newGame(1);
        final comp = addCompanion(g, def.id, loyalty: 50);
        final c = CompanionCombatant(comp);
        final expected =
            GameBalance.companionAttackBase +
            def.combatPower * GameBalance.companionPowerRatio +
            (comp.level - 1) * GameBalance.companionAttackPerLevel;
        expect(c.attack, expected, reason: def.id);
      }
    });

    test('companion attack grows with level and with high loyalty (>80: +3)', () {
      final g = newGame(1);
      final comp = addCompanion(g, 'dain', loyalty: 50);
      final base = CompanionCombatant(comp).attack;
      comp.level = 4;
      expect(
        CompanionCombatant(comp).attack - base,
        3 * GameBalance.companionAttackPerLevel.toDouble(),
      );
      comp.level = 1;
      comp.loyalty = 80;
      expect(CompanionCombatant(comp).attack, base, reason: '80 is not above 80');
      comp.loyalty = 81;
      expect(CompanionCombatant(comp).attack, base + 3);
    });

    test('a stronger fighter (higher combatPower) hits harder at the same level', () {
      final byPower = [...d.companions]..sort((a, b) => a.combatPower.compareTo(b.combatPower));
      expect(byPower.first.combatPower, lessThan(byPower.last.combatPower));
      final g = newGame(1);
      final weak = CompanionCombatant(addCompanion(g, byPower.first.id, loyalty: 50));
      final strong = CompanionCombatant(addCompanion(g, byPower.last.id, loyalty: 50));
      expect(strong.attack, greaterThan(weak.attack));
    });

    test('silver blade: +3 more attack against undead and spectral only (crafted foes)', () {
      EnemyDefinition foe(String behavior) => EnemyDefinition.fromJson({
        'id': 'dummy_$behavior',
        'name': 'Dummy',
        'baseHP': 9999,
        'baseAttack': 1,
        'baseDefense': 0,
        'baseSpeed': 1,
        'behavior': behavior,
        'physicalResistance': 0.0,
      });
      int hit(String behavior, {required bool silver}) {
        final g = newGame(1);
        if (silver) {
          giveItem(g, 'silver_blade');
          Inventory.equip(g, 'silver_blade');
        }
        final e = EnemyCombatant.scaled(foe(behavior), 1);
        final c = combatOf(g, [e], scripted([0.99, 0.5, 0.99]));
        c.attack(e);
        return e.maxHp - e.hp;
      }

      // Variance 1.0, no defense: damage == floor(attack). Player attack is 8.
      expect(hit('aggressive', silver: false), 8);
      expect(hit('aggressive', silver: true), 8 + 5, reason: 'living: flat +5 only');
      expect(hit('pack', silver: true), 8 + 5);
      expect(hit('undead', silver: true), 8 + 5 + 3);
      expect(hit('spectral', silver: true), 8 + 5 + 3);
      expect(hit('undead', silver: false), 8, reason: 'no blade, no bonus');
    });

    test('flash powder does not stun undead, but does stun the living and spectral', () {
      int stunned(String enemyId, int loc) {
        final g = newGame(1);
        giveItem(g, 'flash_powder');
        final foe = enemyOf(enemyId, loc)..hp = 9999;
        final c = combatOf(g, [foe]);
        final healthBefore = c.player.hp;
        c.useItem(d.item('flash_powder')!);
        final acted = c.log.any(
          (e) => e.actorKind == ActorKind.enemy && e.text.contains('attacks'),
        );
        final skipped = c.log.any((e) => e.text.contains('stunned and cannot act'));
        expect(acted != skipped, isTrue, reason: '$enemyId either acts or is stunned');
        expect(c.player.hp <= healthBefore, isTrue);
        return skipped ? 1 : 0;
      }

      expect(stunned('zombies', 67), 0, reason: 'undead: no effect');
      expect(stunned('wolves', 10), 1);
      expect(stunned('wraiths', 46), 1, reason: 'spectral is not undead');
    });
  });

  group('engine hand-off', () {
    test('boss defeat applied via TurnEngine ends the run (smoke test of the seam)', () {
      final g = newGame(1);
      placeAt(g, 32);
      final h = EngineHarness(g);
      h.engine.resolveCombat(defeat());
      expect(g.isComplete, isTrue);
      expect(g.outcome, RunOutcome.defeat);
    });
  });
}
