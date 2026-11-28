import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/combat_engine.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/quests.dart';
import 'package:hundred_days/engine/turn_engine.dart';

import '../helpers/test_game.dart';

void main() {
  late GameData d;
  setUpAll(() async => d = await loadData());

  ActiveQuest quest(String variantId, {int step = 0}) =>
      ActiveQuest(d.questVariants.firstWhere((v) => v.id == variantId))..stepIndex = step;

  group('recruitment assigns at most one quest, never an expired one', () {
    test('recruiting adds exactly one quest for that companion', () {
      final g = newGame(1);
      placeAt(g, 19);
      addCompanion(g, 'dain');
      Quests.onRecruited(g, 'dain');
      expect(g.quests.length, 1);
      expect(g.quests.single.companionId, 'dain');
      expect(g.quests.single.isActive, isTrue);
      expect(g.quests.single.stepIndex, 0);
    });

    test('calling it again (re-recruit, reload) never adds a second quest', () {
      final g = newGame(1);
      placeAt(g, 19);
      Quests.onRecruited(g, 'dain');
      Quests.onRecruited(g, 'dain');
      Quests.onRecruited(g, 'dain');
      expect(g.quests.length, 1);
    });

    test('a failed or finished quest is not re-issued either', () {
      final g = newGame(1);
      placeAt(g, 19);
      Quests.onRecruited(g, 'dain');
      Quests.fail(g, g.quests.single);
      Quests.onRecruited(g, 'dain');
      expect(g.quests.length, 1);
      expect(g.quests.single.status, QuestStatus.failed);
    });

    test('Lefty recruited at 64 IS assigned a quest (his windows open at 67-78)', () {
      final g = newGame(1);
      placeAt(g, 64);
      Quests.onRecruited(g, 'lefty_the_crook');
      expect(g.quests.length, 1);
      final first = g.quests.single.variant.steps.first;
      expect(first.locationId, greaterThan(64));
      expect(first.maxLocationId ?? first.locationId, greaterThanOrEqualTo(64));
    });

    test('no quest is assigned whose first window already closed (Emmy at 60)', () {
      final g = newGame(1);
      placeAt(g, 60);
      Quests.onRecruited(g, 'emmy');
      expect(g.quests, isEmpty);
    });

    test('Lefty recruited past both windows gets nothing', () {
      final g = newGame(1);
      placeAt(g, 79);
      Quests.onRecruited(g, 'lefty_the_crook');
      expect(g.quests, isEmpty);
    });

    test('only variants whose window is still open are candidates', () {
      // Emmy: rare_herb window ends at 52, sick_child at 54.
      for (final e in {41: 2, 50: 2, 53: 1, 54: 1, 55: 0}.entries) {
        final g = newGame(1);
        placeAt(g, e.key);
        final open = d
            .questVariantsFor('emmy')
            .where((v) => (v.steps.first.maxLocationId ?? v.steps.first.locationId) >= e.key)
            .length;
        expect(open, e.value, reason: 'precondition @${e.key}');
        Quests.onRecruited(g, 'emmy');
        expect(g.quests.length, e.value == 0 ? 0 : 1, reason: '@${e.key}');
        if (g.quests.isNotEmpty) {
          final first = g.quests.single.variant.steps.first;
          expect(first.maxLocationId ?? first.locationId, greaterThanOrEqualTo(e.key));
        }
      }
    });

    test('a companion id with no authored quests gets none', () {
      final g = newGame(1);
      placeAt(g, 5);
      Quests.onRecruited(g, 'nobody_at_all');
      expect(g.quests, isEmpty);
    });

    test('recruiting Dain through the dialogue engine yields one quest and a hint', () {
      final g = newGame(1);
      placeAt(g, 19);
      final h = EngineHarness(g);
      final o = DialogueOutcome('dain_recruitment')
        ..companionEffects.add(
          CompanionEffect.fromJson({'type': 'recruit', 'companionId': 'dain', 'magnitude': 1}),
        );
      h.engine.applyDialogue(o);
      expect(g.quests.length, 1);
      expect(g.turnHistory.last.narrative, contains(g.quests.single.variant.recruitHint!));
    });
  });

  group('quest windows', () {
    test('steps are playable anywhere inside [locationId, maxLocationId]', () {
      final q = quest('dain_heirloom'); // search 38..48
      final step = q.step!;
      expect([step.locationId, step.maxLocationId], [38, 48]);
      for (var loc = 30; loc <= 55; loc++) {
        expect(step.coversLocation(loc), loc >= 38 && loc <= 48, reason: 'loc $loc');
        final g = newGame(1)
          ..quests = [q]
          ..locationId = loc;
        expect(Quests.here(g), loc >= 38 && loc <= 48 ? q : isNull, reason: 'here @$loc');
      }
    });

    test('a step without maxLocationId only covers its own tile', () {
      final step = QuestStep.fromJson({'type': 'visit', 'locationId': 20});
      expect(step.coversLocation(20), isTrue);
      expect(step.coversLocation(19), isFalse);
      expect(step.coversLocation(21), isFalse);
    });

    test('finished and failed quests are never offered on the road', () {
      final q = quest('dain_heirloom')..status = QuestStatus.completed;
      final g = newGame(1)
        ..quests = [q]
        ..locationId = 40;
      expect(Quests.here(g), isNull);
      q.status = QuestStatus.failed;
      expect(Quests.here(g), isNull);
    });

    test('leaving the window fails the quest; the deadline warning comes two tiles early', () {
      final g = newGame(1);
      addCompanion(g, 'emmy');
      final q = quest('emmy_rare_herb'); // search 42..52, low stakes
      g.quests.add(q);
      final warn = Quests.checkDeadlines(g, 49, 50);
      expect(warn.single, contains('grows restless'));
      expect(q.isActive, isTrue);
      expect(Quests.checkDeadlines(g, 50, 51), isEmpty, reason: 'warns only once');
      final failed = Quests.checkDeadlines(g, 52, 53);
      expect(q.status, QuestStatus.failed);
      expect(failed, hasLength(lessThanOrEqualTo(1)));
      expect(g.storyFlags, contains('emmy_quest_failed'));
    });

    test('standing still or moving backwards never expires a quest', () {
      final g = newGame(1);
      final q = quest('emmy_rare_herb');
      g.quests.add(q);
      expect(Quests.checkDeadlines(g, 60, 60), isEmpty);
      expect(Quests.checkDeadlines(g, 60, 55), isEmpty);
      expect(q.isActive, isTrue);
    });

    test('dialogue lookup finds the active quest whose step uses that scene', () {
      final g = newGame(1);
      final q = quest('dain_hunt_deserter');
      g.quests.add(q);
      expect(Quests.byDialogue(g, 'dain_quest_deserter_1'), q);
      expect(Quests.byDialogue(g, 'something_else'), isNull);
      q.stepIndex = 1; // miniboss step: not a dialogue/visit step
      expect(Quests.byDialogue(g, 'dain_quest_deserter_1'), isNull);
    });
  });

  group('completion', () {
    test('completion flags and rewards only apply on the final step', () {
      final g = newGame(1);
      final dain = addCompanion(g, 'dain', loyalty: 50);
      final q = quest('dain_hunt_deserter'); // dialogue -> miniboss
      g.quests.add(q);
      final morale = g.morale;
      Quests.advance(g, q);
      expect(q.stepIndex, 1);
      expect(q.isActive, isTrue);
      expect(
        g.storyFlags,
        isNot(contains('dain_quest_complete')),
        reason: 'flag must not be set mid-quest',
      );
      expect(dain.loyalty, 50);
      expect(g.morale, morale);
      Quests.advance(g, q);
      expect(q.status, QuestStatus.completed);
      expect(g.storyFlags, contains('dain_quest_complete'));
      expect(dain.loyalty, 65);
      expect(g.morale, morale + 5);
    });

    test('advancing a finished quest is a no-op', () {
      final g = newGame(1);
      addCompanion(g, 'dain', loyalty: 50);
      final q = quest('dain_heirloom');
      g.quests.add(q);
      Quests.advance(g, q);
      expect(q.status, QuestStatus.completed);
      final loyalty = g.companionById('dain')!.loyalty;
      Quests.advance(g, q);
      expect(g.companionById('dain')!.loyalty, loyalty);
      expect(q.stepIndex, 1);
    });

    test('a two-step dialogue quest only completes after both scenes are committed', () {
      final g = newGame(1);
      placeAt(g, 55);
      addCompanion(g, 'lefty_the_crook', loyalty: 50);
      final q = quest('lefty_old_partner');
      g.quests.add(q);
      final h = EngineHarness(g);
      final first = q.step!.dialogueId!;
      h.engine.applyDialogue(DialogueOutcome(first));
      expect(q.stepIndex, 1);
      expect(q.isActive, isTrue);
      final second = q.step!.dialogueId!;
      h.engine.applyDialogue(DialogueOutcome(second));
      expect(q.status, QuestStatus.completed);
      expect(g.storyFlags, containsAll(q.variant.completeFlags));
    });
  });

  group('failure', () {
    test(
      'high-stakes companion_departure failure removes the companion and sets the epilogue flag',
      () {
        final g = newGame(1);
        addCompanion(g, 'dain');
        final q = quest('dain_hunt_deserter');
        g.quests.add(q);
        final text = Quests.fail(g, q);
        expect(text, isNotEmpty);
        expect(q.status, QuestStatus.failed);
        expect(g.hasCompanion('dain'), isFalse);
        expect(g.storyFlags, containsAll(['dain_quest_failed', 'dain_quest_failed_departed']));
      },
    );

    test('loyalty-loss failure keeps the companion but costs loyalty', () {
      final v = d.questVariants.firstWhere((v) => v.failType == 'loyalty_loss');
      final g = newGame(1);
      final c = addCompanion(g, v.companionId, loyalty: 60);
      final q = ActiveQuest(v);
      g.quests.add(q);
      Quests.fail(g, q);
      expect(g.hasCompanion(v.companionId), isTrue);
      expect(c.loyalty, 60 - v.failAmount);
    });

    test('failing twice does not double-penalise', () {
      final v = d.questVariants.firstWhere((v) => v.failType == 'loyalty_loss');
      final g = newGame(1);
      final c = addCompanion(g, v.companionId, loyalty: 60);
      final q = ActiveQuest(v);
      Quests.fail(g, q);
      final after = c.loyalty;
      expect(Quests.fail(g, q), '');
      expect(c.loyalty, after);
    });

    test('a companion who leaves for other reasons drops their active quest only', () {
      final g = newGame(1);
      final a = quest('dain_heirloom');
      final b = quest('emmy_rare_herb')..status = QuestStatus.completed;
      g.quests.addAll([a, b]);
      Quests.onDeparted(g, 'dain');
      Quests.onDeparted(g, 'emmy');
      expect(g.quests, [b], reason: 'finished quests stay as history');
    });

    test('lingering past the start of a step erodes loyalty by 1 per turn', () {
      final g = newGame(1);
      final dain = addCompanion(g, 'dain', loyalty: 50);
      g.quests.add(quest('dain_heirloom')); // search starts at 38
      g.locationId = 38;
      Quests.applyNeglect(g);
      expect(dain.loyalty, 50, reason: 'at the start tile there is no neglect');
      g.locationId = 40;
      Quests.applyNeglect(g);
      expect(dain.loyalty, 49);
    });
  });

  group('search steps', () {
    test('success below the threshold advances; low-stakes failure is retryable', () {
      final v = d.questVariants.firstWhere((v) => v.id == 'emmy_rare_herb');
      final g = newGame(1);
      final emmy = addCompanion(g, 'emmy', loyalty: 50);
      final q = ActiveQuest(v);
      g.quests.add(q);
      final bad = Quests.search(g, q, 0.99);
      expect(bad.success, isFalse);
      expect(bad.resolved, isFalse);
      expect(q.isActive, isTrue);
      expect(emmy.loyalty, 50 - v.stepFailLoyalty);
      final ok = Quests.search(g, q, 0.0);
      expect(ok.success, isTrue);
      expect(q.status, QuestStatus.completed);
    });

    test('a failed high-stakes search fails the quest outright', () {
      final v = QuestVariant.fromJson({
        'id': 'synthetic_high',
        'companionId': 'dain',
        'title': 'Synthetic',
        'stakes': {
          'level': 'high',
          'onQuestFail': {'type': 'loyalty_loss', 'amount': 10, 'narrative': 'It is lost.'},
        },
        'steps': [
          {'type': 'search', 'locationId': 10, 'maxLocationId': 20},
        ],
      });
      final g = newGame(1);
      final dain = addCompanion(g, 'dain', loyalty: 50);
      final q = ActiveQuest(v);
      final r = Quests.search(g, q, 0.99);
      expect(r.success, isFalse);
      expect(r.resolved, isTrue);
      expect(r.narrative, 'It is lost.');
      expect(q.status, QuestStatus.failed);
      expect(dain.loyalty, 40);
    });
  });

  group('quest steps through the turn engine', () {
    test('a search can be played at the END of its window, not just the first tile', () {
      final g = newGame(1);
      clearLayout(g);
      addCompanion(g, 'dain');
      final q = quest('dain_heirloom'); // 38..48
      g.quests.add(q);
      placeAt(g, 48);
      final h = EngineHarness(g, rng: scripted([0.0])); // search roll 0.0 succeeds
      h.engine.submit(TurnAction.forage(quest: q));
      expect(q.status, QuestStatus.completed);
      expect(g.storyFlags, containsAll(q.variant.completeFlags));
      expect(g.currentTurn, isNull);
      expect(g.dayNumber, 2);
    });

    test(
      'outside the window the same action is an ordinary forage and does not touch the quest',
      () {
        final g = newGame(1);
        clearLayout(g);
        addCompanion(g, 'dain');
        final q = quest('dain_heirloom');
        g.quests.add(q);
        for (final loc in [37, 49]) {
          placeAt(g, loc);
          final before = g.food;
          EngineHarness(g, rng: scripted([0.0])).engine.submit(TurnAction.forage(quest: q));
          expect(q.stepIndex, 0, reason: 'loc $loc');
          expect(q.isActive, isTrue);
          expect(g.turnHistory.last.narrative, contains('foraging'), reason: 'loc $loc');
          expect(g.food, isNot(before));
        }
      },
    );

    test('completion flags are only set after the last step has actually been played', () {
      final g = newGame(1);
      clearLayout(g);
      addCompanion(g, 'dain');
      final q = quest('dain_hunt_deserter');
      g.quests.add(q);
      placeAt(g, 42);
      final h = EngineHarness(g);
      // Step 0 is a dialogue: foraging does not play it.
      h.engine.submit(TurnAction.forage(quest: q));
      expect(q.stepIndex, 0);
      expect(g.storyFlags, isNot(contains('dain_quest_complete')));
      // Playing the scene advances to the miniboss but sets no flag.
      h.engine.applyDialogue(DialogueOutcome(q.step!.dialogueId!), companionId: 'dain');
      expect(q.stepIndex, 1);
      expect(g.storyFlags, isNot(contains('dain_quest_complete')));
    });

    test('Encounters builds the quest foe for a companion duel', () {
      final g = newGame(1);
      clearLayout(g);
      addCompanion(g, 'dain');
      final q = quest('dain_hunt_deserter', step: 1);
      g.quests.add(q);
      placeAt(g, 42);
      g.pendingQuestCombat = q;
      final ev = GameEvent(
        id: 'quest_dain_deserter_fight',
        type: EventType.combat,
        name: 'duel',
        description: '',
        tags: const ['combat', 'companion_quest_boss'],
      );
      expect(Encounters.build(g, ev, scripted([])).single.def.id, 'deserter_soldier');
    });

    test(
      'a LOST quest duel leaves the player at >=1 HP, fails the quest and does not end the run',
      () {
        final g = newGame(1);
        clearLayout(g);
        addCompanion(g, 'dain');
        final q = quest('dain_hunt_deserter', step: 1); // miniboss 40..45
        g.quests.add(q);
        placeAt(g, 42);
        final h = EngineHarness(g);
        h.engine.submit(TurnAction.forage(quest: q));
        expect(h.awaitingCombat, isTrue);
        expect(h.combatEvents.single.tags, contains('companion_quest_boss'));
        expect(g.pendingQuestCombat, q);

        // The duel would be fatal: far more damage than the player has.
        h.engine.resolveCombat(defeat(health: -999));

        expect(g.isComplete, isFalse, reason: 'losing a personal duel must not end the run');
        expect(g.outcome, isNull);
        expect(g.health, greaterThanOrEqualTo(1));
        expect(q.status, QuestStatus.failed);
        expect(g.storyFlags, contains('dain_quest_failed'));
        expect(g.pendingQuestCombat, isNull);
        expect(h.engine.pendingDialogues, contains(q.variant.steps[1].failDialogueId));
        expect(g.currentTurn, isNull, reason: 'the turn should have finished');
      },
    );

    test('a WON quest duel advances and completes the quest, but never clears the tile', () {
      final g = newGame(1);
      clearLayout(g);
      addCompanion(g, 'dain', loyalty: 50);
      final q = quest('dain_hunt_deserter', step: 1);
      g.quests.add(q);
      placeAt(g, 42);
      final h = EngineHarness(g);
      h.engine.submit(TurnAction.forage(quest: q));
      h.engine.resolveCombat(victory(xp: 10));
      expect(q.status, QuestStatus.completed);
      expect(g.storyFlags, contains('dain_quest_complete'));
      expect(g.clearedLocations, isNot(contains(42)));
      expect(g.isComplete, isFalse);
      expect(h.engine.pendingDialogues, contains(q.variant.steps[1].successDialogueId));
    });

    test('control: an ordinary (non-quest, non-boss) lethal defeat DOES end the run', () {
      final g = newGame(1);
      clearLayout(g);
      placeAt(g, 12);
      final h = EngineHarness(g);
      h.engine.resolveCombat(defeat(health: -999));
      expect(g.isComplete, isTrue);
      expect(g.outcome, RunOutcome.defeat);
    });
  });
}
