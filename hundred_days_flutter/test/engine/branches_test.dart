import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/balance.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/quests.dart';
import 'package:hundred_days/engine/rules.dart';
import 'package:hundred_days/engine/save_engine.dart';
import 'package:hundred_days/engine/turn_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_game.dart';

Branch _b(String id, String kind, int fork, int rejoin) => Branch.fromJson({
  'id': id,
  'kind': kind,
  'name': id,
  'forkAt': fork,
  'rejoinAt': rejoin,
  'locations': [1, 2],
});

/// A quiet game standing on the main road at [loc].
GameState _quiet(int loc, {List<String> active = const []}) {
  final g = newGame(1);
  clearLayout(g);
  placeAt(g, loc);
  g
    ..weather = WeatherType.neutral
    ..food = 20
    ..morale = 70;
  g.runLayout.activeBranchIds
    ..clear()
    ..addAll(active);
  return g;
}

/// A quiet game standing on [branchId] at [step].
GameState _onBranch(String branchId, int step) {
  final b = GameData.instance.branch(branchId)!;
  final g = _quiet(b.forkAt);
  g
    ..branchId = branchId
    ..branchStep = step;
  g.visitedLocationIds.add(Rules.here(g));
  return g;
}

void main() {
  late GameData d;
  setUpAll(() async => d = await loadDataWithBranches());

  group('validation and overlap', () {
    test('the fixture branches are sound', () {
      expect(d.validateBranches(), isEmpty);
    });

    test('overlap detection on hand-built cases', () {
      final side = _b('side', 'side', 36, 41);
      expect(side.overlaps(_b('delve_in', 'cave', 38, 38)), isTrue);
      expect(_b('delve_in', 'cave', 38, 38).overlaps(side), isTrue);
      expect(side.overlaps(_b('delve_at_start', 'cave', 36, 36)), isTrue);
      expect(side.overlaps(_b('next', 'side', 41, 46)), isFalse);
      expect(_b('d1', 'cave', 20, 20).overlaps(_b('d2', 'cave', 20, 20)), isTrue);
      expect(_b('d1', 'cave', 20, 20).overlaps(_b('d3', 'cave', 21, 21)), isFalse);
      expect(side.overlaps(_b('late', 'side', 40, 45)), isTrue);
      expect(side.overlaps(_b('far', 'side', 60, 65)), isFalse);
    });

    test('a delve at the rejoin point of a side route does not overlap it', () {
      final side = _b('side', 'side', 36, 41);
      expect(side.overlaps(_b('delve_at_end', 'cave', 41, 41)), isFalse);
      expect(_b('delve_at_end', 'cave', 41, 41).overlaps(side), isFalse);
    });

    test('fixture overlap facts', () {
      final side = d.branch('test_side')!;
      expect(side.overlaps(d.branch('test_through')!), isFalse);
      expect(d.branch('test_delve')!.isDelve, isTrue);
      expect(side.isDelve, isFalse);
      expect(side.length, 5);
    });
  });

  group('position, place and distance', () {
    test('a split step 1 sits between fork and rejoin', () {
      final g = _onBranch('test_split', 1);
      expect(Rules.position(g), closeTo(94 + 18 * 1 / 4, 1e-9));
      expect(Rules.position(g), closeTo(98.5, 1e-9));
      expect(Rules.here(g), 9001);
      expect(Rules.locationsToEnd(g), (3 - 1 + 1) + (125 - 112));
      expect(Rules.locationsToEnd(g), 16);
      expect(g.locationId, 94);
    });

    test('a delve stays at its fork', () {
      final g = _onBranch('test_delve', 2);
      expect(Rules.position(g), 20.0);
      expect(Rules.here(g), 9202);
      expect(Rules.inDelve(g), isTrue);
    });

    test('the main road is unchanged', () {
      final g = _quiet(50);
      expect(Rules.position(g), 50.0);
      expect(Rules.here(g), 50);
      expect(Rules.locationsToEnd(g), 75);
      expect(Rules.onBranch(g), isFalse);
      expect(Rules.inDelve(g), isFalse);
    });
  });

  group('branchesHere', () {
    test('a split is offered at its fork without any activation', () {
      final g = _quiet(94);
      expect(g.runLayout.activeBranchIds, isEmpty);
      expect(Rules.branchesHere(g).map((b) => b.id), ['test_split']);
    });

    test('an optional branch is offered only when active this run', () {
      expect(Rules.branchesHere(_quiet(36)), isEmpty);
      expect(Rules.branchesHere(_quiet(36, active: ['test_side'])).map((b) => b.id), [
        'test_side',
      ]);
      expect(Rules.branchesHere(_quiet(37, active: ['test_side'])), isEmpty);
    });

    test('nothing is offered while on a branch', () {
      final g = _onBranch('test_side', 2)..runLayout.activeBranchIds.add('test_side');
      expect(Rules.branchesHere(g), isEmpty);
    });
  });

  group('entering', () {
    test('entering an offered branch takes a day and lands on step 1', () {
      final g = _quiet(36, active: ['test_side']);
      final day = g.dayNumber;
      EngineHarness(g).engine.submit(const TurnAction.move(branchId: 'test_side'));
      expect(g.branchId, 'test_side');
      expect(g.branchStep, 1);
      expect(g.locationId, 36);
      expect(g.dayNumber, day + 1);
      expect(g.visitedLocationIds, contains(9101));
    });

    test('entering never force marches', () {
      final g = _quiet(36, active: ['test_side']);
      EngineHarness(
        g,
      ).engine.submit(const TurnAction.move(branchId: 'test_side', forcedMarch: true));
      expect(g.branchStep, 1);
      expect(g.consecutiveForcedMarches, 0);
    });

    test('a branch that is not offered is an ordinary move', () {
      final g = _quiet(36);
      EngineHarness(g).engine.submit(const TurnAction.move(branchId: 'test_side'));
      expect(g.branchId, isNull);
      expect(g.branchStep, 0);
      expect(g.locationId, 37);
    });

    test('a split is entered without activation', () {
      final g = _quiet(94);
      EngineHarness(g).engine.submit(const TurnAction.move(branchId: 'test_split'));
      expect(g.branchId, 'test_split');
      expect(g.branchStep, 1);
      expect(g.locationId, 94);
    });
  });

  group('stepping and exiting', () {
    test('a normal move on a branch is one step', () {
      final g = _onBranch('test_side', 1);
      EngineHarness(g).engine.submit(const TurnAction.move());
      expect(g.branchStep, 2);
      expect(g.branchId, 'test_side');
      expect(g.locationId, 36);
      expect(Rules.here(g), 9102);
    });

    test('moving past the last step rejoins the main road', () {
      final g = _onBranch('test_side', 5);
      EngineHarness(g).engine.submit(const TurnAction.move());
      expect(g.locationId, 41);
      expect(g.branchId, isNull);
      expect(g.branchStep, 0);
    });

    test('a forced march from the second to last step exits and does not overshoot', () {
      final g = _onBranch('test_side', 4);
      EngineHarness(g).engine.submit(const TurnAction.move(forcedMarch: true));
      expect(g.locationId, 41);
      expect(g.branchId, isNull);
      expect(g.branchStep, 0);
    });

    test('a forced march from step 1 reaches step 3', () {
      final g = _onBranch('test_side', 1);
      EngineHarness(g).engine.submit(const TurnAction.move(forcedMarch: true));
      expect(g.branchStep, 3);
      expect(g.branchId, 'test_side');
    });

    test('a split rejoins at its rejoin point', () {
      final g = _onBranch('test_split', 3);
      EngineHarness(g).engine.submit(const TurnAction.move());
      expect(g.locationId, 112);
      expect(g.branchId, isNull);
    });
  });

  group('hard march costs', () {
    test('canForceMarch needs 2.5 food on a hard branch', () {
      final g = _onBranch('test_side', 1)..food = 2.0;
      expect(Rules.canForceMarch(g), isFalse);
      g.food = 3.0;
      expect(Rules.canForceMarch(g), isTrue);
    });

    test('a forced march adds two fatigue over a normal move', () {
      final normal = _onBranch('test_side', 1);
      final forced = _onBranch('test_side', 1);
      EngineHarness(normal).engine.submit(const TurnAction.move());
      EngineHarness(forced).engine.submit(const TurnAction.move(forcedMarch: true));
      expect(forced.fatigue - normal.fatigue, GameBalance.branchForcedMarchFatigue);
      expect(GameBalance.branchForcedMarchFatigue, 2);
    });

    test('the first forced march costs 7.5 morale on a hard branch, 5 on the main road', () {
      double marchCost(GameState Function() make) {
        final n = make();
        final f = make();
        EngineHarness(n).engine.submit(const TurnAction.move());
        EngineHarness(f).engine.submit(const TurnAction.move(forcedMarch: true));
        return n.morale - f.morale;
      }

      expect(marchCost(() => _onBranch('test_side', 1)), closeTo(7.5, 1e-9));
      expect(marchCost(() => _quiet(5)), closeTo(5.0, 1e-9));
    });

    test('food: 2.5 base on a hard branch versus 1.5 on the main road', () {
      final branch = _onBranch('test_side', 1);
      final road = _quiet(5);
      final onBranch = Rules.moveFoodCost(branch, forcedMarch: true);
      final onRoad = Rules.moveFoodCost(road, forcedMarch: true);
      expect(onBranch / onRoad, closeTo(2.5 / 1.5, 1e-9));
      expect(onBranch, closeTo(2.5, 1e-9));
    });

    test('a forced march on a hard branch spends the food', () {
      final g = _onBranch('test_side', 1);
      EngineHarness(g).engine.submit(const TurnAction.move(forcedMarch: true));
      expect(g.food, closeTo(20 - 2.5, 1e-9));
    });
  });

  group('no lucky march on hard routes', () {
    test('the main road outside any split still has the lucky third step', () {
      final g = _quiet(50);
      EngineHarness(g, rng: scripted([0.0])).engine.submit(const TurnAction.move(forcedMarch: true));
      expect(g.locationId, 53);
    });

    test('a hard branch moves two steps, never three', () {
      final g = _onBranch('test_side', 1);
      EngineHarness(g, rng: scripted([0.0])).engine.submit(const TurnAction.move(forcedMarch: true));
      expect(g.branchStep, 3);
    });

    test('main-road positions inside a split are hard too', () {
      final g = _quiet(100);
      expect(Rules.marchRule(g), MarchRule.hard);
      EngineHarness(g, rng: scripted([0.0])).engine.submit(const TurnAction.move(forcedMarch: true));
      expect(g.locationId, 102);
    });

    test('the split march rule spans fork to just before the rejoin', () {
      expect(Rules.marchRule(_quiet(94)), MarchRule.hard);
      expect(Rules.marchRule(_quiet(111)), MarchRule.hard);
      expect(Rules.marchRule(_quiet(112)), MarchRule.normal);
      expect(Rules.marchRule(_quiet(93)), MarchRule.normal);
    });
  });

  group('caves', () {
    test('a forced march in a cave is one step', () {
      final g = _onBranch('test_delve', 1);
      EngineHarness(g, rng: scripted([0.0])).engine.submit(const TurnAction.move(forcedMarch: true));
      expect(g.branchStep, 2);
      expect(g.branchId, 'test_delve');
      expect(g.consecutiveForcedMarches, 0);
      expect(Rules.canForceMarch(g), isFalse);
    });

    test('leaving the last chamber returns to the mouth', () {
      final g = _onBranch('test_delve', 2);
      EngineHarness(g).engine.submit(const TurnAction.move());
      expect(g.locationId, 20);
      expect(g.branchId, isNull);
      expect(g.branchStep, 0);
    });

    test('a through-cave comes out at its rejoin', () {
      final g = _onBranch('test_through', 3);
      EngineHarness(g).engine.submit(const TurnAction.move());
      expect(g.locationId, 46);
      expect(g.branchId, isNull);
    });
  });

  group('main-road features are ignored on a branch', () {
    test('known shortcuts at the fork are not offered while on a branch', () {
      final g = _quiet(36, active: ['test_side']);
      g.runLayout.activeShortcuts.add(const PathShortcut(36, 40, 'Test cut', 1, null));
      g.stats.perception = 99;
      expect(Rules.shortcutsHere(g), hasLength(1));
      g
        ..branchId = 'test_side'
        ..branchStep = 2;
      expect(Rules.shortcutsHere(g), isEmpty);
    });

    test('a shortcut request on a branch is just a step', () {
      final g = _onBranch('test_side', 1);
      g.runLayout.activeShortcuts.add(const PathShortcut(36, 40, 'Test cut', 1, null));
      g.stats.perception = 99;
      EngineHarness(g).engine.submit(const TurnAction.move(shortcutTo: 40));
      expect(g.branchId, 'test_side');
      expect(g.branchStep, 2);
      expect(g.locationId, 36);
    });
  });

  group('quests', () {
    test('a step covering the mouth is not playable inside a delve', () {
      QuestVariant? variant;
      int? stepIndex;
      for (final v in d.questVariants) {
        for (var i = 0; i < v.steps.length; i++) {
          if (variant == null && v.steps[i].coversLocation(20)) {
            variant = v;
            stepIndex = i;
          }
        }
      }
      expect(variant, isNotNull, reason: 'need a quest step covering location 20');
      final q = ActiveQuest(variant!)..stepIndex = stepIndex!;
      final g = _quiet(20)..quests.add(q);
      expect(Quests.playableHere(g, q), isTrue);
      g
        ..branchId = 'test_delve'
        ..branchStep = 1;
      expect(Quests.playableHere(g, q), isFalse);
    });
  });

  group('saving', () {
    Future<SaveEngine> engine() async {
      SharedPreferences.setMockInitialValues({});
      return SaveEngine(await SharedPreferences.getInstance());
    }

    test('a mid-branch round trip keeps the branch and step', () async {
      final s = await engine();
      final g = _onBranch('test_side', 3);
      await s.saveRun(g);
      final back = s.loadRun().state!;
      expect(back.branchId, 'test_side');
      expect(back.branchStep, 3);
      expect(back.locationId, 36);
      expect(Rules.here(back), 9103);
      expect(jsonEncode(back.toJson()), jsonEncode(g.toJson()));
    });

    test('a save on an unknown branch goes back to the fork', () async {
      final s = await engine();
      final g = _onBranch('test_side', 3);
      await s.saveRun(g);
      final p = await SharedPreferences.getInstance();
      final j = jsonDecode(p.getString('active_run')!) as Map<String, dynamic>;
      (j['gameState'] as Map<String, dynamic>)['branchId'] = 'nope';
      await p.setString('active_run', jsonEncode(j));
      final back = s.loadRun().state!;
      expect(back.branchId, isNull);
      expect(back.branchStep, 0);
      expect(back.locationId, 36);
    });

    test('a save with the wrong fork or an out of range step resets to the main road', () async {
      final s = await engine();
      final g = _onBranch('test_side', 3);
      await s.saveRun(g);
      final p = await SharedPreferences.getInstance();
      for (final tweak in <void Function(Map<String, dynamic>)>[
        (st) => st['branchStep'] = 99,
        (st) => st['branchStep'] = 0,
        (st) => st['locationId'] = 50,
      ]) {
        final j = jsonDecode(p.getString('active_run')!) as Map<String, dynamic>;
        tweak(j['gameState'] as Map<String, dynamic>);
        await p.setString('active_run', jsonEncode(j));
        final back = s.loadRun().state!;
        expect(back.branchId, isNull);
        expect(back.branchStep, 0);
        // restore for the next tweak
        await s.saveRun(g);
      }
    });
  });
}
