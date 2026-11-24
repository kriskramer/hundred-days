import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/balance.dart';
import 'package:hundred_days/engine/conditions.dart';
import 'package:hundred_days/engine/events.dart';
import 'package:hundred_days/engine/inventory.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/narrative.dart';
import 'package:hundred_days/engine/rng.dart';
import 'package:hundred_days/engine/rules.dart';
import 'package:hundred_days/engine/run_layout.dart';
import 'package:hundred_days/engine/turn_engine.dart';

import '../helpers/test_game.dart';

void main() {
  late GameData d;
  setUpAll(() async => d = await loadData());

  group('condition evaluation', () {
    Conditions c(Map<String, dynamic> j) => Conditions.fromJson(j);

    test('numeric gates are inclusive on the permitted side', () {
      final g = newGame(1)
        ..dayNumber = 10
        ..gold = 20
        ..food = 5
        ..morale = 50
        ..reputation = 50;
      placeAt(g, 30);
      expect(evalConditions(c({'minDay': 10}), g), isTrue);
      expect(evalConditions(c({'minDay': 11}), g), isFalse);
      expect(evalConditions(c({'maxDay': 10}), g), isTrue);
      expect(evalConditions(c({'maxDay': 9}), g), isFalse);
      expect(evalConditions(c({'minLocationId': 30, 'maxLocationId': 30}), g), isTrue);
      expect(evalConditions(c({'minLocationId': 31}), g), isFalse);
      expect(evalConditions(c({'minGold': 20}), g), isTrue);
      expect(evalConditions(c({'minGold': 21}), g), isFalse);
      expect(evalConditions(c({'minFood': 5, 'maxFood': 5}), g), isTrue);
      expect(evalConditions(c({'minMorale': 51}), g), isFalse);
      expect(evalConditions(c({'maxReputation': 49}), g), isFalse);
      expect(
        evalConditions(
          c({
            'dayRange': [5, 10],
          }),
          g,
        ),
        isTrue,
      );
      expect(
        evalConditions(
          c({
            'dayRange': [11, 20],
          }),
          g,
        ),
        isFalse,
      );
    });

    test('location lists and types', () {
      final g = newGame(1);
      placeAt(g, 3);
      expect(
        evalConditions(
          c({
            'locationIds': [2, 3, 4],
          }),
          g,
        ),
        isTrue,
      );
      expect(
        evalConditions(
          c({
            'locationIds': [5],
          }),
          g,
        ),
        isFalse,
      );
      expect(evalConditions(c({'locationId': 3}), g), isTrue);
      final type = d.location(3).type;
      expect(
        evalConditions(
          c({
            'locationTypes': [type],
          }),
          g,
        ),
        isTrue,
      );
      expect(
        evalConditions(
          c({
            'locationTypes': ['nonexistent'],
          }),
          g,
        ),
        isFalse,
      );
      // An explicit location overrides the player's position.
      expect(evalConditions(c({'locationId': 9}), g, locationId: 9), isTrue);
    });

    test('flags, including uncommitted dialogue flags', () {
      final g = newGame(1)..storyFlags.add('a');
      expect(evalConditions(c({'requiredFlag': 'a'}), g), isTrue);
      expect(evalConditions(c({'requiredFlag': 'b'}), g), isFalse);
      expect(evalConditions(c({'requiredFlag': 'b'}), g, extraFlags: {'b'}), isTrue);
      expect(evalConditions(c({'forbiddenFlag': 'a'}), g), isFalse);
      expect(evalConditions(c({'forbiddenFlag': 'b'}), g, extraFlags: {'b'}), isFalse);
    });

    test('companion gates', () {
      final g = newGame(1);
      expect(evalConditions(c({'requiredAnyCompanion': true}), g), isFalse);
      addCompanion(g, 'dain', loyalty: 70);
      expect(evalConditions(c({'requiredAnyCompanion': true}), g), isTrue);
      expect(evalConditions(c({'requiredCompanionId': 'dain'}), g), isTrue);
      expect(evalConditions(c({'requiredCompanionId': 'joe'}), g), isFalse);
      expect(evalConditions(c({'forbiddenCompanionId': 'dain'}), g), isFalse);
      expect(evalConditions(c({'requiredCompanionArchetype': 'warrior'}), g), isTrue);
      expect(evalConditions(c({'requiredCompanionArchetype': 'bard'}), g), isFalse);
      expect(evalConditions(c({'minCompanionLoyalty': 70}), g), isTrue);
      expect(evalConditions(c({'minCompanionLoyalty': 71}), g), isFalse);
      expect(evalConditions(c({'maxCompanionLoyalty': 69}), g), isFalse);
      expect(evalConditions(c({'requiredCompanionCount': 2}), g), isFalse);
    });

    test('required conversation is checked against the right companion', () {
      final g = newGame(1);
      final dain = addCompanion(g, 'dain');
      addCompanion(g, 'joe');
      dain.conversationsHad.add('chat_x');
      expect(evalConditions(c({'requiredConversationId': 'chat_x'}), g), isTrue);
      expect(
        evalConditions(c({'requiredConversationId': 'chat_x'}), g, companionId: 'dain'),
        isTrue,
      );
      expect(
        evalConditions(c({'requiredConversationId': 'chat_x'}), g, companionId: 'joe'),
        isFalse,
      );
    });

    test('notAlreadyMet keys off dialogue id and location', () {
      final g = newGame(1);
      placeAt(g, 7);
      final cond = c({'notAlreadyMet': true});
      expect(evalConditions(cond, g, dialogueId: 'x'), isTrue);
      g.firedEventIds.add('x_loc8');
      expect(evalConditions(cond, g, dialogueId: 'x'), isTrue);
      g.firedEventIds.add('x_loc7');
      expect(evalConditions(cond, g, dialogueId: 'x'), isFalse);
    });

    test('status and weather gates', () {
      final g = newGame(1)..weather = WeatherType.severe;
      g.addStatus('in_storm', 3);
      expect(
        evalConditions(
          c({
            'requiredWeather': ['severe', 'poor'],
          }),
          g,
        ),
        isTrue,
      );
      expect(
        evalConditions(
          c({
            'requiredWeather': ['ideal'],
          }),
          g,
        ),
        isFalse,
      );
      expect(
        evalConditions(
          c({
            'requiredStatusEffects': ['in_storm'],
          }),
          g,
        ),
        isTrue,
      );
      expect(
        evalConditions(
          c({
            'forbiddenStatusEffects': ['in_storm'],
          }),
          g,
        ),
        isFalse,
      );
    });
  });

  group('event sampling', () {
    test('a quiet roll fires nothing; a zero roll fires at most two events', () {
      final g = newGame(1);
      // Story events with probability 1.0 start at location 10, so stay below it.
      placeAt(g, 5);
      g.dayNumber = 5;
      expect(Events.sampleForTurn(g, scripted([])), isEmpty);
      final fired = Events.sampleForTurn(g, scripted([], fallback: 0.0));
      expect(fired.length, inInclusiveRange(1, 2));
      for (final e in fired) {
        expect(e.isBoss, isFalse);
        expect(e.tags, isNot(contains('saga')));
      }
    });

    test('bosses and saga beats never come from random sampling', () {
      final g = newGame(1)..dayNumber = 50;
      for (final loc in [12, 20, 36, 52, 62, 76, 94]) {
        placeAt(g, loc);
        final rng = SeededRng(loc);
        for (var i = 0; i < 300; i++) {
          for (final e in Events.sampleForTurn(g, rng.next)) {
            expect(e.isBoss, isFalse, reason: e.id);
            expect(e.tags, isNot(contains('saga')), reason: e.id);
          }
        }
      }
    });

    test('every sampled event has its conditions satisfied', () {
      final g = newGame(1)
        ..dayNumber = 40
        ..weather = WeatherType.good;
      for (final loc in [3, 25, 60, 99]) {
        placeAt(g, loc);
        final rng = SeededRng(loc * 7);
        for (var i = 0; i < 200; i++) {
          for (final e in Events.sampleForTurn(g, rng.next)) {
            if (e.tags.contains('npc_encounter') && d.event(e.id) == null) continue; // NPC pool
            expect(evalConditions(e.conditions, g), isTrue, reason: '${e.id} @$loc');
          }
        }
      }
    });

    test('non-repeatable events fire once only', () {
      final g = newGame(1)..dayNumber = 5;
      placeAt(g, 40);
      final once = d.events.where((e) => !e.repeatable && !e.isBoss && !e.tags.contains('saga'));
      for (final e in once) {
        g.firedEventIds.add(e.id);
      }
      final rng = SeededRng(5);
      for (var i = 0; i < 300; i++) {
        for (final e in Events.sampleForTurn(g, rng.next)) {
          expect(once.map((o) => o.id), isNot(contains(e.id)));
        }
      }
    });

    test('companion event mitigation prevents the mitigated event (Dain vs bandit ambush)', () {
      int count(bool withDain) {
        final g = newGame(1)..dayNumber = 10;
        placeAt(g, 12);
        if (withDain) addCompanion(g, 'dain');
        final rng = SeededRng(99);
        var n = 0;
        for (var i = 0; i < 2000; i++) {
          n += Events.sampleForTurn(g, rng.next).where((e) => e.id == 'bandit_ambush').length;
        }
        return n;
      }

      expect(count(false), greaterThan(0), reason: 'precondition: bandit ambush can fire');
      expect(count(true), 0);
    });

    test('combat event chance scales with the location multiplier', () {
      int count(int loc) {
        final g = newGame(1)..dayNumber = 10;
        placeAt(g, loc);
        final rng = SeededRng(5);
        var n = 0;
        for (var i = 0; i < 4000; i++) {
          n += Events.sampleForTurn(g, rng.next).where((e) => e.id == 'wolf_attack').length;
        }
        return n;
      }

      // Both locations are wilderness-eligible; late road has the higher combat multiplier.
      final early = Rules.encounterMultipliers(14).combat;
      final late = Rules.encounterMultipliers(100).combat;
      expect(late, greaterThan(early));
      final loc14 = d.location(14).type, loc100 = d.location(100).type;
      if (loc14 == 'wilderness' && loc100 == 'wilderness') {
        expect(count(100), greaterThan(count(14)));
      }
    });

    test('hidden-cache events are 2.5x likelier while something reveals hidden places', () {
      int count(bool reveal) {
        final g = newGame(1)..dayNumber = 10;
        placeAt(g, 30);
        if (reveal) {
          giveItem(g, 'scout_kit');
          Inventory.equip(g, 'scout_kit');
        }
        expect(Rules.revealsHidden(g), reveal);
        final rng = SeededRng(21);
        var n = 0;
        for (var i = 0; i < 6000; i++) {
          n += Events.sampleForTurn(g, rng.next).where((e) => e.id == 'find_hidden_stash').length;
        }
        return n;
      }

      final base = count(false), boosted = count(true);
      expect(base, greaterThan(20));
      expect(boosted / base, greaterThan(1.8));
    });

    test('passive gold finds are multiplied by gold-find bonuses, losses are not', () {
      final g = newGame(1);
      giveItem(g, 'merchants_ring');
      Inventory.equip(g, 'merchants_ring');
      final gain = GameEvent(
        id: 'x',
        type: EventType.resourceFind,
        name: 'x',
        description: '',
        isInteractive: false,
        passiveOutcome: PassiveOutcome.fromJson({
          'resourceDelta': {'gold': 100},
        }),
      );
      final loss = GameEvent(
        id: 'y',
        type: EventType.resourceLoss,
        name: 'y',
        description: '',
        isInteractive: false,
        passiveOutcome: PassiveOutcome.fromJson({
          'resourceDelta': {'gold': -100},
        }),
      );
      expect(Events.passiveDelta(g, gain, gain.passiveOutcome!).gold, 103);
      expect(Events.passiveDelta(g, loss, loss.passiveOutcome!).gold, -100);
    });

    test('road NPCs only appear inside their region range and are real dialogues', () {
      final g = newGame(1);
      var found = 0;
      for (var loc = 1; loc <= 125; loc++) {
        placeAt(g, loc);
        final npc = Events.sampleNpc(g, scripted([], fallback: 0.0));
        expect(Events.sampleNpc(g, scripted([])), isNull, reason: 'quiet roll @$loc');
        if (npc == null) continue;
        found++;
        expect(npc.type, EventType.npcEncounter);
        expect(d.dialogue(npc.id), isNotNull);
        expect(npc.isOptionalDialogue, isTrue);
        final inRange = d.npcArchetypes.any(
          (a) => loc >= a.start && loc <= a.end && a.dialoguePool.contains(npc.id),
        );
        expect(inRange, isTrue, reason: '${npc.id} @$loc');
      }
      expect(found, greaterThan(20));
    });
  });

  group('saga events fire only for the run saga threads', () {
    test('Narrative.sampleSagaEventId respects the run threads, windows, flags and roll', () {
      final g = newGame(1);
      g.runLayout.sagaThreadIds
        ..clear()
        ..add('missing_courier');
      placeAt(g, 15);
      expect(Narrative.sampleSagaEventId(g, 0.0), 'saga_courier_1');
      expect(Narrative.sampleSagaEventId(g, 0.36), isNull, reason: 'roll above 35% never fires');

      // Bell beat 20..40 is NOT in this run's threads, so it must not fire.
      placeAt(g, 25);
      expect(Narrative.sampleSagaEventId(g, 0.0), 'saga_courier_1');
      placeAt(g, 38);
      expect(
        Narrative.sampleSagaEventId(g, 0.0),
        isNull,
        reason: 'courier_1 window closed, courier_2 needs the flag, bell is not active',
      );
      g.storyFlags.add('saga_courier_1_done');
      expect(Narrative.sampleSagaEventId(g, 0.0), 'saga_courier_2');

      g.runLayout.sagaThreadIds
        ..clear()
        ..add('strange_lights');
      placeAt(g, 15);
      expect(Narrative.sampleSagaEventId(g, 0.0), isNull);
      placeAt(g, 55);
      expect(Narrative.sampleSagaEventId(g, 0.0), 'saga_lights_1');
    });

    test('a beat is not offered again once engaged with', () {
      final g = newGame(1);
      g.runLayout.sagaThreadIds
        ..clear()
        ..add('broken_bell');
      placeAt(g, 30);
      expect(Narrative.sampleSagaEventId(g, 0.0), 'saga_bell_1');
      g.firedEventIds.add('saga_bell_1');
      expect(Narrative.sampleSagaEventId(g, 0.0), isNull);
    });

    test('through the turn engine: inactive sagas never reach the player', () {
      for (final threads in [
        ['missing_courier'],
        ['strange_lights'],
        ['broken_bell'],
      ]) {
        final g = newGame(1);
        clearLayout(g);
        g.runLayout.sagaThreadIds
          ..clear()
          ..addAll(threads);
        g.dayNumber = 5;
        placeAt(g, 24); // courier_1 (12-28) and bell_1 (20-40) windows both cover 24
        final h = EngineHarness(g, rng: scripted([], fallback: 0.0));
        h.engine.submit(TurnAction.rally());
        final seen = <String>{
          ...h.optionalDialogues.map((e) => e.id),
          ...g.currentTurn?.triggeredEventIds ?? <String>[],
          ...g.turnHistory.expand((t) => t.eventsTriggered),
        }.where((id) => id.startsWith('saga_')).toSet();
        final expected = {
          'missing_courier': 'saga_courier_1',
          'broken_bell': 'saga_bell_1',
        }[threads.single];
        expect(seen, expected == null ? isEmpty : {expected}, reason: threads.join());
      }
    });

    test('sagas generated by the layout are always exactly two of the three', () {
      final all = RunLayoutGenerator.sagas.map((s) => s.threadId).toSet();
      for (var seed = 0; seed < 100; seed++) {
        final ids = RunLayoutGenerator.generate(seed).sagaThreadIds;
        expect(ids.length, 2);
        expect(ids.toSet().length, 2);
        expect(all, containsAll(ids));
      }
    });
  });

  group('shortcuts become usable', () {
    PathShortcut sc() => const PathShortcut(12, 16, 'The Hidden Forest Path', 4, '12_16');

    GameState setup() {
      final g = newGame(1);
      clearLayout(g);
      g.runLayout.activeShortcuts.add(sc());
      placeAt(g, 12);
      return g;
    }

    test('hidden by default (perception 3 < threshold 4)', () {
      final g = setup();
      expect(Rules.knowsShortcut(g, sc()), isFalse);
      expect(Rules.shortcutsHere(g), isEmpty);
    });

    test('perception at or above the threshold reveals it', () {
      final g = setup()..stats.perception = 4;
      expect(Rules.shortcutsHere(g).single.to, 16);
      g.stats.perception = 3;
      expect(Rules.shortcutsHere(g), isEmpty);
    });

    test('a reveal item (scout kit) adds perception', () {
      final g = setup();
      giveItem(g, 'scout_kit');
      Inventory.equip(g, 'scout_kit');
      expect(Rules.effectivePerception(g), 3 + GameBalance.revealPerceptionBonus);
      expect(Rules.shortcutsHere(g), hasLength(1));
      Inventory.unequip(g, 'scout_kit');
      expect(Rules.shortcutsHere(g), isEmpty);
    });

    test('a revealing companion adds perception too', () {
      final g = setup();
      addCompanion(g, 'velma');
      expect(Rules.shortcutsHere(g), hasLength(1));
    });

    test('an inn rumor reveals it permanently even for low perception', () {
      final g = setup();
      g.revealedRumorIds.add(sc().rumorId);
      expect(Rules.shortcutsHere(g), hasLength(1));
    });

    test('resting at an inn picks a rumor that makes a later shortcut usable', () {
      final g = newGame(1)..gold = 50;
      clearLayout(g);
      g.runLayout.activeShortcuts.add(sc());
      g.runLayout.activeDetours.clear();
      placeAt(g, 5);
      final h = EngineHarness(g, rng: scripted([0.0]));
      h.engine.submit(TurnAction.rest(atInn: true));
      expect(g.revealedRumorIds, contains(sc().rumorId));
      placeAt(g, 12);
      expect(Rules.shortcutsHere(g), hasLength(1));
    });

    test('shortcuts are only listed at their entrance tile', () {
      final g = setup()..stats.perception = 10;
      placeAt(g, 13);
      expect(Rules.shortcutsHere(g), isEmpty);
    });

    test('taking a shortcut moves to its far end for the shortcut food cost', () {
      final g = setup()..stats.perception = 10;
      final food = g.food;
      final h = EngineHarness(g);
      h.engine.submit(const TurnAction.move(shortcutTo: 16));
      expect(g.locationId, 16);
      expect(g.usedShortcutKeys, contains('12_16'));
      expect(food - g.food, closeTo(GameBalance.shortcutFoodCost, 1e-9));
    });
  });
}
