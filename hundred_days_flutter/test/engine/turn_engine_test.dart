import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/balance.dart';
import 'package:hundred_days/engine/bosses.dart';
import 'package:hundred_days/engine/inventory.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/rules.dart';
import 'package:hundred_days/engine/turn_engine.dart';

import '../helpers/test_game.dart';

/// A fresh game on a quiet tile (below location 10 no story event has p=1).
GameState quietGame({int loc = 5, int seed = 1}) {
  final g = newGame(seed);
  clearLayout(g);
  placeAt(g, loc);
  return g;
}

void main() {
  late GameData d;
  setUpAll(() async => d = await loadData());

  group('movement', () {
    test('a quiet move: one tile, one day, one food, history and save', () {
      final g = quietGame(loc: 1);
      final h = EngineHarness(g);
      h.engine.submit(const TurnAction.move());
      expect(g.locationId, 2);
      expect(g.dayNumber, 2);
      expect(g.food, closeTo(d.startFood - 1, 1e-9));
      expect(g.currentTurn, isNull);
      expect(g.turnHistory.single.action, PlayerAction.move);
      expect(g.turnHistory.single.moved, isTrue);
      expect(g.visitedLocationIds, containsAll([1, 2]));
      expect(h.saves, 1);
      expect(h.engine.isBusy, isFalse);
    });

    test('a forced march covers two tiles for 1.5 food and drains morale', () {
      final g = quietGame();
      final h = EngineHarness(g, rng: scripted([0.99]));
      final morale = g.morale;
      h.engine.submit(const TurnAction.move(forcedMarch: true));
      expect(g.locationId, 7);
      expect(g.food, closeTo(d.startFood - 1.5, 1e-9));
      expect(g.consecutiveForcedMarches, 1);
      expect(g.morale, lessThan(morale));
    });

    test('a lucky forced march covers three tiles', () {
      final g = quietGame();
      final h = EngineHarness(g, rng: scripted([0.0]));
      h.engine.submit(const TurnAction.move(forcedMarch: true));
      expect(g.locationId, 8);
    });

    test('a forced march without the food is downgraded to a normal step', () {
      final g = quietGame()..food = 1.0;
      EngineHarness(g).engine.submit(const TurnAction.move(forcedMarch: true));
      expect(g.locationId, 6);
      expect(g.consecutiveForcedMarches, 0);
    });

    test('severe weather cancels a forced march and costs a flat 1 food', () {
      final g = quietGame()..weather = WeatherType.severe;
      EngineHarness(g).engine.submit(const TurnAction.move(forcedMarch: true));
      expect(g.locationId, 6);
      expect(g.food, closeTo(d.startFood - 1, 1e-9));
    });

    test('companions add their upkeep to the march', () {
      final g = quietGame();
      addCompanion(g, 'dain'); // 1.2 food/turn
      EngineHarness(g).engine.submit(const TurnAction.move());
      expect(g.food, closeTo(d.startFood - (1 + 1.2), 1e-9));
    });

    test('a move never goes beyond location 125', () {
      final g = quietGame(loc: 124);
      g.clearedLocations.addAll([32, 65, 93, 125]);
      EngineHarness(
        g,
        rng: scripted([0.0]),
      ).engine.submit(const TurnAction.move(forcedMarch: true));
      expect(g.locationId, 125);
    });

    test('moves are rejected while a turn is unresolved or the run is over', () {
      final g = quietGame(loc: 20);
      g.runLayout.eliteSpawns.add(EliteSpawn(20, 'Ogres'));
      final h = EngineHarness(g);
      h.engine.submit(TurnAction.rest());
      expect(h.awaitingCombat, isTrue);
      expect(h.engine.isBusy, isTrue);
      final day = g.dayNumber, loc = g.locationId, hist = g.turnHistory.length;
      h.engine.submit(const TurnAction.move());
      expect(g.locationId, loc);
      expect(g.dayNumber, day);
      expect(g.turnHistory.length, hist);
      expect(h.combatEvents.length, 1);

      g.isComplete = true;
      h.engine.submit(TurnAction.camp);
      expect(g.turnHistory.length, hist);
    });
  });

  group('bosses block the road', () {
    test('a forced march stops at the first uncleared boss', () {
      final g = quietGame(loc: 31);
      EngineHarness(
        g,
        rng: scripted([0.0]),
      ).engine.submit(const TurnAction.move(forcedMarch: true));
      expect(g.locationId, 32);
      expect(g.turnHistory.last.narrative, isNotEmpty);
    });

    test('arriving at a boss ends the day without a fight', () {
      final g = quietGame(loc: 31);
      final h = EngineHarness(g);
      h.engine.submit(const TurnAction.move());
      expect(g.locationId, 32);
      expect(h.combatEvents, isEmpty);
      expect(g.currentTurn, isNull);
      expect(Rules.bossNearby(g), isTrue);
    });

    test('a shortcut over a boss is cut short at the boss', () {
      final g = quietGame(loc: 28)..stats.perception = 10;
      g.runLayout.activeShortcuts.add(
        const PathShortcut(28, 34, "The Old Smuggler's Pass", 5, 'smugglers_pass'),
      );
      EngineHarness(g).engine.submit(const TurnAction.move(shortcutTo: 34));
      expect(g.locationId, 32);
      expect(g.turnHistory.last.narrative, contains('stopped at location 32'));
    });

    test('acting at an uncleared boss tile starts the boss fight and never moves on', () {
      final g = quietGame(loc: 32);
      final h = EngineHarness(g);
      h.engine.submit(const TurnAction.move());
      expect(g.locationId, 32);
      expect(h.awaitingCombat, isTrue);
      expect(h.combatEvents.single.isBoss, isTrue);
      expect(h.combatEvents.single.id, 'boss_orc_warchief');
    });

    test('winning the boss fight clears the tile and the road opens', () {
      final g = quietGame(loc: 32);
      final h = EngineHarness(g);
      h.engine.submit(TurnAction.rest());
      h.engine.resolveCombat(victory(xp: 5));
      expect(g.isComplete, isFalse);
      expect(g.clearedLocations, contains(32));
      expect(g.firedEventIds, contains('boss_orc_warchief'));
      expect(g.currentTurn, isNull);
      h.engine.submit(const TurnAction.move());
      expect(g.locationId, 33);
    });

    for (final b in Bosses.eventByLocation.keys) {
      test('losing to the boss at $b ends the run in defeat (in a turn)', () {
        final g = quietGame(loc: b);
        final h = EngineHarness(g);
        h.engine.submit(TurnAction.rest());
        expect(h.awaitingCombat, isTrue);
        h.engine.resolveCombat(defeat(health: -5));
        expect(g.isComplete, isTrue);
        expect(g.outcome, RunOutcome.defeat);
        expect(g.endNarrative, Bosses.defeatText[b]);
      });

      test('losing to the boss at $b outside a turn also ends the run', () {
        final g = quietGame(loc: b);
        EngineHarness(g).engine.resolveCombat(defeat(health: -1));
        expect(g.isComplete, isTrue);
        expect(g.outcome, RunOutcome.defeat);
      });

      test('fleeing the boss fight at $b (should it ever resolve so) is not a free pass', () {
        final g = quietGame(loc: b);
        EngineHarness(g).engine.resolveCombat(fled());
        expect(g.isComplete, isTrue);
        expect(g.outcome, RunOutcome.defeat);
        expect(g.clearedLocations, isNot(contains(b)));
      });
    }

    test('beating the final boss via resolveCombat OUTSIDE a turn wins the run at once', () {
      final g = quietGame(loc: 125);
      final h = EngineHarness(g);
      expect(Rules.bossNearby(g), isTrue);
      h.engine.resolveCombat(victory(xp: 50));
      expect(g.isComplete, isTrue);
      expect(g.outcome, RunOutcome.victory);
      expect(g.clearedLocations, contains(125));
      expect(g.metaProgress?.victoriesCount, 1);
      expect(g.endNarrative, isNotEmpty);
      expect(h.engine.levelUpChoices, isNull);
    });

    test('beating the final boss inside a turn also wins the run', () {
      final g = quietGame(loc: 125);
      final h = EngineHarness(g);
      h.engine.submit(TurnAction.rest());
      expect(h.combatEvents.single.id, 'boss_dread_sovereign');
      h.engine.resolveCombat(victory());
      expect(g.outcome, RunOutcome.victory);
      expect(g.currentTurn, isNull);
    });

    test('beating a middle boss outside a turn clears it but does not end the run', () {
      for (final b in [32, 65, 93]) {
        final g = quietGame(loc: b);
        EngineHarness(g).engine.resolveCombat(victory());
        expect(g.isComplete, isFalse, reason: 'boss $b');
        expect(g.clearedLocations, contains(b));
      }
    });

    test('fleeing an ORDINARY fight at an already-cleared boss tile does not end the run', () {
      for (final b in [32, 65, 93, 125]) {
        final g = quietGame(loc: b);
        g.clearedLocations.add(b);
        EngineHarness(g).engine.resolveCombat(fled());
        expect(g.isComplete, isFalse, reason: 'cleared boss tile $b');
      }
    });

    test('a defeat on an ordinary tile with health left still ends the run, a flee does not', () {
      final g = quietGame(loc: 12);
      EngineHarness(g).engine.resolveCombat(fled());
      expect(g.isComplete, isFalse);
      final g2 = quietGame(loc: 12);
      EngineHarness(g2).engine.resolveCombat(defeat(health: -1));
      expect(g2.isComplete, isTrue);
    });

    test('elite fights: victory clears the tile; a flee leaves it dangerous', () {
      final g = quietGame(loc: 20);
      g.runLayout.eliteSpawns.add(EliteSpawn(20, 'Ogres'));
      final h = EngineHarness(g);
      h.engine.submit(TurnAction.rest());
      expect(h.combatEvents.single.tags, contains('location_ambush'));
      h.engine.resolveCombat(fled());
      expect(g.clearedLocations, isNot(contains(20)));
      expect(Rules.dangerNearby(g), isTrue);
      h.engine.submit(TurnAction.rest());
      h.engine.resolveCombat(victory());
      expect(g.clearedLocations, contains(20));
      expect(Rules.dangerNearby(g), isFalse);
    });
  });

  group('combat results are applied', () {
    test('gold, xp, food, health, morale and loot land on the player', () {
      final g = quietGame(loc: 20)
        ..health = 80
        ..gold = 10;
      g.runLayout.eliteSpawns.add(EliteSpawn(20, 'Ogres'));
      final h = EngineHarness(g);
      h.engine.submit(TurnAction.rest());
      h.engine.resolveCombat(
        CombatResult(
          outcome: CombatOutcome.victory,
          xpGained: 12,
          goldGained: 15,
          foodGained: 2,
          healthDelta: -20,
          moraleDelta: 8,
          lootedItems: const ['healing_potion'],
          itemsConsumed: const [],
        ),
      );
      expect(g.xp, 12 + 3 * 0); // xp banked at cleanup
      expect(g.gold, greaterThanOrEqualTo(25));
      expect(Inventory.count(g, 'healing_potion'), 1);
      expect(g.storyFlags, contains('battle_won_recently'));
      expect(g.currentTurn, isNull);
    });

    test('loot that does not fit is left behind and mentioned', () {
      final g = quietGame(loc: 20);
      for (final id in [
        'travelers_blade',
        'hunters_bow',
        'silver_blade',
        'leather_armor',
        'chainmail',
        'warm_cloak',
        'scout_kit',
        'lucky_coin',
      ]) {
        giveItem(g, id);
      }
      g.runLayout.eliteSpawns.add(EliteSpawn(20, 'Ogres'));
      final h = EngineHarness(g);
      h.engine.submit(TurnAction.rest());
      h.engine.resolveCombat(victory(items: ['healing_potion']));
      expect(Inventory.count(g, 'healing_potion'), 0);
      expect(g.turnHistory.last.narrative, contains('left behind'));
    });

    test('consecutive fighting days apply growing morale fatigue', () {
      final g = quietGame(loc: 12);
      final h = EngineHarness(g);
      h.engine.resolveCombat(victory());
      final m1 = g.morale;
      h.engine.resolveCombat(victory());
      final m2 = g.morale;
      expect(g.consecutiveCombatDays, 2);
      // Second fight: +8 victory, -3 fatigue.
      expect(m2 - m1, closeTo(5, 1e-9));
    });

    test('used combat items are removed from the pack', () {
      final g = quietGame(loc: 12);
      giveItem(g, 'healing_potion', 2);
      EngineHarness(g).engine.resolveCombat(
        CombatResult(outcome: CombatOutcome.victory, itemsConsumed: const ['healing_potion']),
      );
      expect(Inventory.count(g, 'healing_potion'), 1);
    });
  });

  group('actions', () {
    test('forage yields food scaled by the location and costs half a ration', () {
      final g = quietGame(loc: 1)..food = 2;
      final h = EngineHarness(g, rng: scripted([0.0]));
      final yieldMod = d.location(1).huntYield ?? 1.0;
      h.engine.submit(TurnAction.forage());
      final gained = (1 * yieldMod).round().toDouble();
      expect(g.food, closeTo(2 + gained - 0.5, 1e-9));
      expect(g.xp, 3);
      expect(g.locationId, 1);
    });

    test('hunting beats foraging for the same roll', () {
      double food(bool hunt) {
        final g = quietGame(loc: 1)..food = 0.5;
        EngineHarness(g, rng: scripted([0.9])).engine.submit(TurnAction.forage(hunt: hunt));
        return g.food;
      }

      expect(food(true), greaterThanOrEqualTo(food(false)));
    });

    test('rest at camp heals 10, at an inn 25 for 10 gold', () {
      final camp = quietGame()..health = 50;
      EngineHarness(camp).engine.submit(TurnAction.rest());
      expect(camp.health, 50 + 10 + 2);

      final inn = quietGame()
        ..health = 40
        ..gold = 30;
      EngineHarness(inn).engine.submit(TurnAction.rest(atInn: true));
      expect(inn.gold, 30 - GameBalance.innGoldCost);
      expect(inn.health, 40 + 25 + 2);
    });

    test('an inn without gold falls back to camping and keeps the gold', () {
      final g = quietGame()
        ..health = 40
        ..gold = 3;
      EngineHarness(g).engine.submit(TurnAction.rest(atInn: true));
      expect(g.gold, 3);
      expect(g.health, 40 + 10 + 2);
    });

    test('rally raises morale by 10 + 2x leadership and boosts companion loyalty', () {
      final g = quietGame()..morale = 40;
      final rex = addCompanion(g, 'rex_the_dog', loyalty: 50);
      EngineHarness(g).engine.submit(TurnAction.rally(targetCompanionId: 'rex_the_dog'));
      expect(g.morale, greaterThanOrEqualTo(40 + 10 + g.stats.leadership * 2));
      expect(rex.loyalty, greaterThan(50));
    });

    test('camp heals and restores a little morale', () {
      final g = quietGame()
        ..health = 60
        ..morale = 50;
      EngineHarness(g).engine.submit(TurnAction.camp);
      expect(g.health, 72);
      expect(g.morale, greaterThanOrEqualTo(53));
    });

    test('stealing: success pays gold and raises the skill; failure costs reputation', () {
      final ok = quietGame()..gold = 0;
      EngineHarness(ok, rng: scripted([0.0, 0.0, 0.0])).engine.submit(TurnAction.steal);
      expect(ok.gold, 5);
      expect(ok.stats.stealing, 6);
      expect(ok.reputation, 45);

      final bad = quietGame();
      EngineHarness(bad, rng: scripted([0.99])).engine.submit(TurnAction.steal);
      expect(bad.reputation, 40);
      expect(bad.gold, d.startGold);
      expect(bad.stats.stealing, 5);
    });

    test('a broken-morale party may refuse to march at all', () {
      final g = quietGame()..morale = 5;
      final h = EngineHarness(g, rng: scripted([0.0]));
      h.engine.submit(const TurnAction.move());
      expect(g.locationId, 5);
      expect(g.dayNumber, 2);
      expect(g.turnHistory.last.narrative, contains('refuses'));
    });

    test('dread lowers morale each turn once time is running out', () {
      double morale(int day) {
        final g = quietGame(loc: 10)..dayNumber = day;
        EngineHarness(g).engine.submit(TurnAction.camp);
        return g.morale;
      }

      expect(Rules.isDreadActive(quietGame(loc: 10)..dayNumber = 90), isTrue);
      expect(Rules.isDreadActive(quietGame(loc: 115)..dayNumber = 90), isFalse);
      expect(morale(60) - morale(90), closeTo(GameBalance.dreadMoralePenaltyPerTurn, 1e-9));
    });

    test('a companion at the desertion threshold leaves during the turn', () {
      final g = quietGame();
      addCompanion(g, 'dain', loyalty: 5);
      g.quests.add(ActiveQuest(d.questVariantsFor('dain').first));
      EngineHarness(g).engine.submit(TurnAction.camp);
      expect(g.hasCompanion('dain'), isFalse);
      expect(g.quests.where((q) => q.isActive), isEmpty);
    });

    test('trade journal lines merge within the same day and place', () {
      final g = quietGame();
      final h = EngineHarness(g);
      h.engine.journalTrade('Bought a potion.');
      h.engine.journalTrade('Sold a blade.');
      expect(g.turnHistory.length, 1);
      expect(g.turnHistory.single.narrative, 'Bought a potion.\nSold a blade.');
      expect(g.dayNumber, 1, reason: 'trading takes no time');
    });
  });

  group('starvation', () {
    test('a hungry march does not reset the starvation counter', () {
      final g = quietGame()
        ..food = 0.5
        ..starvationTurns = 2;
      EngineHarness(g).engine.submit(const TurnAction.move());
      expect(g.locationId, 6);
      expect(g.starvationTurns, 3, reason: 'marching on 0.5 food is still starving');
      expect(g.food, 0);
    });

    test('consecutive hungry marches escalate the toll', () {
      final g = quietGame()..food = 0;
      final h = EngineHarness(g);
      final hp0 = g.health;
      h.engine.submit(const TurnAction.move());
      final first = hp0 - g.health;
      final hp1 = g.health;
      h.engine.submit(const TurnAction.move());
      final second = hp1 - g.health;
      expect(g.starvationTurns, 2);
      expect(second, greaterThan(first));
    });

    test('eating again resets the counter', () {
      final g = quietGame()
        ..food = 20
        ..starvationTurns = 4;
      EngineHarness(g).engine.submit(TurnAction.camp);
      expect(g.starvationTurns, 0);
    });

    test('starving while idle (no food at all) counts a turn and hurts', () {
      final g = quietGame()..food = 0;
      EngineHarness(g).engine.submit(TurnAction.camp);
      expect(g.starvationTurns, 1);
      expect(g.health, lessThan(100));
    });

    test('starvation lowers companion loyalty by exactly their starvation penalty', () {
      double loyaltyAfter(double food) {
        final g = quietGame()..food = food;
        final c = addCompanion(g, 'rex_the_dog', loyalty: 50);
        EngineHarness(g).engine.submit(TurnAction.camp);
        return c.loyalty;
      }

      final fed = loyaltyAfter(20);
      final starving = loyaltyAfter(0);
      expect(fed - starving, closeTo(d.companion('rex_the_dog')!.lossStarvation, 1e-9));
    });

    test('starvation can kill', () {
      final g = quietGame()
        ..food = 0
        ..health = 5;
      // Foraging banks no food until the turn ends, so the party still starves.
      EngineHarness(g, rng: scripted([0.0])).engine.submit(TurnAction.forage());
      expect(g.isComplete, isTrue);
      expect(g.outcome, RunOutcome.defeat);
    });

    test('starting a turn with zero health ends the run immediately', () {
      final g = quietGame()..health = 0;
      EngineHarness(g).engine.submit(const TurnAction.move());
      expect(g.outcome, RunOutcome.defeat);
      expect(g.locationId, 5);
    });
  });

  group('day limit', () {
    test('the run times out right after day 100 has been spent', () {
      final g = quietGame(loc: 10)..dayNumber = 100;
      final h = EngineHarness(g);
      h.engine.submit(TurnAction.camp);
      expect(g.dayNumber, 101);
      expect(g.isComplete, isTrue);
      expect(g.outcome, RunOutcome.timeout);
      expect(g.turnHistory.last.dayNumber, 100, reason: 'day 100 was playable');
    });

    test('day 99 is not the end', () {
      final g = quietGame(loc: 10)..dayNumber = 99;
      EngineHarness(g).engine.submit(TurnAction.camp);
      expect(g.isComplete, isFalse);
      expect(g.dayNumber, 100);
    });

    test('a turn started past day 100 away from the final boss times out at once', () {
      final g = quietGame(loc: 50)..dayNumber = 101;
      EngineHarness(g).engine.submit(const TurnAction.move());
      expect(g.outcome, RunOutcome.timeout);
      expect(g.locationId, 50);
    });

    test('reaching 125 on day 100 does not time out while the boss lives', () {
      final g = quietGame(loc: 124)..dayNumber = 100;
      final h = EngineHarness(g);
      h.engine.submit(const TurnAction.move());
      expect(g.locationId, 125);
      expect(g.dayNumber, 101);
      expect(g.isComplete, isFalse, reason: 'the final fight is still allowed');
      expect(Rules.bossNearby(g), isTrue);
    });

    test('standing at 125 with the boss unbeaten, even past day 100, the fight can be fought', () {
      final g = quietGame(loc: 125)..dayNumber = 105;
      final h = EngineHarness(g);
      h.engine.submit(TurnAction.camp);
      expect(g.isComplete, isFalse);
      expect(h.awaitingCombat, isTrue);
      h.engine.resolveCombat(victory());
      expect(g.outcome, RunOutcome.victory);
    });

    test('losing the final fight on the last day is a defeat, not a timeout', () {
      final g = quietGame(loc: 125)..dayNumber = 100;
      final h = EngineHarness(g);
      h.engine.submit(TurnAction.camp);
      h.engine.resolveCombat(defeat(health: -5));
      expect(g.outcome, RunOutcome.defeat);
    });

    test('short of 125, or with the final boss already cleared, past day 100 is a timeout', () {
      final a = quietGame(loc: 124)..dayNumber = 101;
      EngineHarness(a).engine.submit(TurnAction.camp);
      expect(a.outcome, RunOutcome.timeout);

      final b = quietGame(loc: 125)
        ..dayNumber = 101
        ..clearedLocations.add(125);
      EngineHarness(b).engine.submit(TurnAction.camp);
      expect(b.outcome, RunOutcome.timeout);
    });

    test('a forced march that falls short of 125 on day 100 times out', () {
      final g = quietGame(loc: 120)..dayNumber = 100;
      EngineHarness(
        g,
        rng: scripted([0.99]),
      ).engine.submit(const TurnAction.move(forcedMarch: true));
      expect(g.locationId, 122);
      expect(g.outcome, RunOutcome.timeout);
    });
  });

  group('level-ups', () {
    test('XP earned this very turn is considered, and levels can chain', () {
      final g = quietGame(loc: 5)..xp = 72; // forage gives +3 -> 75 = level 3 threshold
      final h = EngineHarness(g);
      h.engine.submit(TurnAction.forage());
      expect(g.level, 2);
      expect(h.engine.levelUpChoices, hasLength(3));
      expect(h.engine.isBusy, isTrue);
      expect(h.levelUps, hasLength(1));
      expect(g.currentTurn?.phase, TurnPhase.awaitingLevelUp);

      // The day cannot move on while a choice is pending.
      final day = g.dayNumber;
      h.engine.submit(const TurnAction.move());
      expect(g.dayNumber, day);

      h.engine.submitLevelUpChoice(h.engine.levelUpChoices!.first);
      expect(g.level, 3, reason: 'banked 72 + pending 3 = 75 also clears the next threshold');
      expect(h.engine.levelUpChoices, hasLength(3));
      expect(h.levelUps, hasLength(2));

      h.engine.submitLevelUpChoice(h.engine.levelUpChoices!.first);
      expect(h.engine.levelUpChoices, isNull);
      expect(g.level, 3);
      expect(g.xp, 75);
      expect(g.currentTurn, isNull);
      expect(g.dayNumber, day + 1);
      expect(g.turnHistory.last.levelUpOccurred, isTrue);
    });

    test('combat XP in a turn triggers a level-up before the day ends', () {
      final g = quietGame(loc: 20);
      g.runLayout.eliteSpawns.add(EliteSpawn(20, 'Ogres'));
      final h = EngineHarness(g);
      h.engine.submit(TurnAction.rest());
      h.engine.resolveCombat(victory(xp: 40));
      expect(g.level, 2);
      expect(h.engine.levelUpChoices, isNotNull);
      h.engine.submitLevelUpChoice(h.engine.levelUpChoices!.first);
      expect(g.currentTurn, isNull);
      expect(g.xp, 40);
    });

    test('a level-up grants +8 max HP and +1 attack, and the chosen stat', () {
      final g = quietGame(loc: 5)..xp = 28;
      final h = EngineHarness(g);
      h.engine.submit(TurnAction.forage()); // +3 xp -> 31 >= 30
      final choice = h.engine.levelUpChoices!.firstWhere(
        (c) => c.stat != 'maxHealth',
        orElse: () => h.engine.levelUpChoices!.first,
      );
      final before = g.stats.get(choice.stat);
      h.engine.submitLevelUpChoice(choice);
      expect(g.stats.maxHealth, 108 + (choice.stat == 'maxHealth' ? choice.bonus : 0));
      expect(g.stats.get(choice.stat) - before, choice.bonus + (choice.stat == 'attack' ? 0 : 0));
      expect(g.stats.attack, 9 + (choice.stat == 'attack' ? choice.bonus : 0));
    });

    test('choices are offered outside a turn too: dialogue XP', () {
      final g = quietGame();
      final h = EngineHarness(g);
      h.engine.applyDialogue(DialogueOutcome('talk')..xp = 35);
      expect(g.level, 2);
      expect(h.engine.levelUpChoices, hasLength(3));
      expect(h.levelUps, hasLength(1));
      expect(h.engine.isBusy, isTrue);
      h.engine.submit(const TurnAction.move());
      expect(g.locationId, 5, reason: 'no turn while a level-up is pending');
      h.engine.submitLevelUpChoice(h.engine.levelUpChoices!.first);
      expect(h.engine.levelUpChoices, isNull);
      expect(h.engine.isBusy, isFalse);
    });

    test('and chain outside a turn', () {
      final g = quietGame();
      final h = EngineHarness(g);
      h.engine.applyDialogue(DialogueOutcome('talk')..xp = 80);
      expect(g.level, 2);
      h.engine.submitLevelUpChoice(h.engine.levelUpChoices!.first);
      expect(g.level, 3);
      expect(h.engine.levelUpChoices, isNotNull);
      h.engine.submitLevelUpChoice(h.engine.levelUpChoices!.first);
      expect(h.engine.levelUpChoices, isNull);
    });

    test('combat XP outside a turn also offers a level-up', () {
      final g = quietGame(loc: 12);
      final h = EngineHarness(g);
      h.engine.resolveCombat(victory(xp: 45));
      expect(g.level, 2);
      expect(h.engine.levelUpChoices, isNotNull);
    });

    test('no level-up beyond the cap', () {
      final g = quietGame()
        ..level = GameBalance.maxPlayerLevel
        ..xp = 5000;
      final h = EngineHarness(g);
      h.engine.applyDialogue(DialogueOutcome('talk')..xp = 5000);
      expect(h.engine.levelUpChoices, isNull);
      expect(g.level, GameBalance.maxPlayerLevel);
    });

    test('choice with no pending level-up is ignored', () {
      final g = quietGame();
      final h = EngineHarness(g);
      final attack = g.stats.attack;
      h.engine.submitLevelUpChoice(d.levelUpChoices.first);
      expect(g.stats.attack, attack);
    });
  });

  group('weather and statuses', () {
    test('a storm ending by duration clears severe weather', () {
      final g = quietGame()..weather = WeatherType.severe;
      g.statusEffects.add(StatusEffect('in_storm', 1));
      EngineHarness(g).engine.submit(TurnAction.camp);
      expect(g.weather, isNot(WeatherType.severe));
      expect(g.hasStatus('in_storm'), isFalse);
      expect(g.turnHistory.last.narrative, contains('storm blows itself out'));
    });

    test('a storm with time left keeps the weather', () {
      final g = quietGame()..weather = WeatherType.severe;
      g.statusEffects.add(StatusEffect('in_storm', 3));
      EngineHarness(g).engine.submit(TurnAction.camp);
      expect(g.weather, WeatherType.severe);
      expect(g.statusEffects.single.durationTurns, 2);
    });

    test('a storm ending does not touch non-severe weather', () {
      final g = quietGame()..weather = WeatherType.good;
      g.statusEffects.add(StatusEffect('in_storm', 1));
      EngineHarness(g).engine.submit(TurnAction.camp);
      expect(g.weather, WeatherType.good);
    });

    test(
      'a warm cloak downgrades severe weather to poor: the forced march goes ahead, without luck',
      () {
        final g = quietGame()..weather = WeatherType.severe;
        giveItem(g, 'warm_cloak');
        Inventory.equip(g, 'warm_cloak');
        expect(Rules.effectiveWeather(g), WeatherType.poor);
        // A 0.0 roll would be lucky in good weather; poor weather forbids the bonus tile.
        EngineHarness(
          g,
          rng: scripted([0.0]),
        ).engine.submit(const TurnAction.move(forcedMarch: true));
        expect(g.locationId, 5 + 2);
        expect(g.food, closeTo(d.startFood - GameBalance.forcedMarchFoodMultiplier, 1e-9));
      },
    );

    test('status durations tick down and expire', () {
      final g = quietGame();
      g.addStatus('well_fed', 2);
      final h = EngineHarness(g);
      h.engine.submit(TurnAction.camp);
      expect(g.statusEffects.single.durationTurns, 1);
      h.engine.submit(TurnAction.camp);
      expect(g.hasStatus('well_fed'), isFalse);
    });
  });

  group('road fights (resolveCombat with roadEvent) are not boss fights', () {
    test('a victory on an uncleared boss tile neither clears it nor fires the boss', () {
      final g = quietGame(loc: 32);
      final h = EngineHarness(g);
      h.engine.resolveCombat(victory(xp: 3), roadEvent: d.event('bandit_ambush'));
      expect(g.clearedLocations, isNot(contains(32)));
      expect(g.firedEventIds, isNot(contains('boss_orc_warchief')));
      expect(g.isComplete, isFalse);
      expect(Rules.bossNearby(g), isTrue, reason: 'the Warchief is still waiting');
    });

    test('without a roadEvent the same victory IS the boss fight and clears the tile', () {
      final g = quietGame(loc: 32);
      EngineHarness(g).engine.resolveCombat(victory());
      expect(g.clearedLocations, contains(32));
      expect(g.firedEventIds, contains('boss_orc_warchief'));
    });

    test('fleeing a road fight at a boss tile is just a flee, not a lost boss fight', () {
      for (final b in Bosses.eventByLocation.keys) {
        final g = quietGame(loc: b);
        EngineHarness(g).engine.resolveCombat(fled(), roadEvent: d.event('wolf_attack'));
        expect(g.isComplete, isFalse, reason: 'boss $b');
        expect(g.clearedLocations, isNot(contains(b)), reason: 'boss $b');
      }
    });

    test('winning one at the last boss tile does not win the game', () {
      final g = quietGame(loc: 125);
      EngineHarness(g).engine.resolveCombat(victory(), roadEvent: d.event('bandit_ambush'));
      expect(g.isComplete, isFalse);
      expect(g.outcome, isNull);
      expect(g.clearedLocations, isNot(contains(125)));
    });

    test('a road fight on an ordinary tile still pays out and offers no clearing side effect', () {
      final g = quietGame(loc: 12)..gold = 0;
      EngineHarness(g).engine.resolveCombat(victory(gold: 9), roadEvent: d.event('bandit_ambush'));
      expect(g.gold, 9);
      expect(g.clearedLocations, isNot(contains(12)));
    });

    test('losing a road fight at a boss tile is still a defeat', () {
      final g = quietGame(loc: 32);
      EngineHarness(
        g,
      ).engine.resolveCombat(defeat(health: -1), roadEvent: d.event('bandit_ambush'));
      expect(g.outcome, RunOutcome.defeat);
      expect(g.endNarrative, isNot(Bosses.defeatText[32]), reason: 'it was not the boss that won');
    });
  });

  group('journal: companions uneasy about your reputation', () {
    // Dain's preferred reputation is 40 or higher. A failed theft costs 10.
    String? uneasyLine(GameState g) {
      final h = EngineHarness(g, rng: scripted([0.99]));
      h.engine.submit(TurnAction.steal);
      return g.turnHistory.last.narrative;
    }

    test('a turn that pushes reputation out of range logs it', () {
      final g = quietGame()..reputation = 45;
      addCompanion(g, 'dain');
      expect(d.companion('dain')!.reputationInRange(45), isTrue);
      final line = uneasyLine(g)!;
      expect(g.reputation, 35);
      expect(line, contains('Dain is uneasy with the name you are making for yourself.'));
    });

    test('only the companions who were happy before and are not now', () {
      final g = quietGame()..reputation = 45;
      addCompanion(g, 'dain'); // min 40: leaves range
      addCompanion(g, 'emmy'); // min 20: stays in range
      addCompanion(g, 'rex_the_dog'); // no preference at all
      final line = uneasyLine(g)!;
      expect(line, contains('Dain is uneasy'));
      expect(line, isNot(contains('Emmy is uneasy')));
      expect(line, isNot(contains('Rex')));
    });

    test('no line when they were already unhappy, or nothing crossed a boundary', () {
      final low = quietGame()..reputation = 30;
      addCompanion(low, 'dain');
      expect(uneasyLine(low), isNot(contains('uneasy')), reason: 'already out of range');

      final steady = quietGame()..reputation = 90;
      addCompanion(steady, 'dain');
      expect(uneasyLine(steady), isNot(contains('uneasy')), reason: 'still in range');
    });

    test('an upper bound works the same way (Scarface dislikes a rising name)', () {
      final g = quietGame(loc: 32)..reputation = 38;
      addCompanion(g, 'scarface'); // max 40
      expect(d.companion('scarface')!.reputationInRange(38), isTrue);
      final h = EngineHarness(g);
      h.engine.submit(TurnAction.rest());
      expect(h.awaitingCombat, isTrue);
      h.engine.resolveCombat(
        CombatResult(outcome: CombatOutcome.victory, reputationDelta: 5, moraleDelta: 8),
      );
      expect(g.reputation, 43);
      expect(g.turnHistory.last.narrative, contains('Scarface is uneasy'));
    });

    test('with several companions each one gets its own line', () {
      final g = quietGame()..reputation = 45;
      addCompanion(g, 'dain'); // min 40
      addCompanion(g, 'velma'); // min 55 : already out, silent
      addCompanion(g, 'joe'); // 25..75 : in range after -10 (35)
      final line = uneasyLine(g)!;
      expect('is uneasy'.allMatches(line), hasLength(1));
      expect(line, contains('Dain is uneasy'));
    });
  });

  group('determinism', () {
    String snapshot(GameState g) {
      final j = g.toJson()..remove('runId');
      return jsonEncode(j);
    }

    String play(int seed) {
      final g = newGame(seed);
      final h = EngineHarness(g, useGameRng: true);
      for (var i = 0; i < 40 && !g.isComplete; i++) {
        if (h.engine.levelUpChoices != null) {
          h.engine.submitLevelUpChoice(h.engine.levelUpChoices!.first);
        } else if (h.awaitingCombat) {
          h.engine.resolveCombat(victory(xp: 4, gold: 2));
        } else {
          h.engine.submit(i % 3 == 2 ? TurnAction.forage() : const TurnAction.move());
        }
      }
      return snapshot(g);
    }

    test('the same seed and the same inputs reproduce the same run exactly', () {
      expect(play(4242), play(4242));
    });

    test('different seeds diverge', () {
      expect(play(4242), isNot(play(4243)));
    });
  });
}
