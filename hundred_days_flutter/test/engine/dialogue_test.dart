import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/combat_engine.dart';
import 'package:hundred_days/engine/dialogue_engine.dart';
import 'package:hundred_days/engine/inventory.dart';
import 'package:hundred_days/engine/models.dart';

import '../helpers/test_game.dart';

/// Plays a dialogue always taking the first enabled choice.
DialogueOutcome playFirst(Dialogue dlg, GameState g, {String? companionId}) {
  final s = DialogueSession(dlg, g, companionId: companionId);
  var guard = 0;
  while (!s.isComplete && guard++ < 200) {
    final enabled = s.choices.where((c) => c.enabled).toList();
    if (enabled.isEmpty) {
      s.advance();
    } else {
      s.choose(enabled.first.choice);
    }
  }
  expect(s.isComplete, isTrue, reason: 'dialogue ${dlg.id} did not terminate');
  return s.outcome;
}

void main() {
  late GameData d;
  setUpAll(() async => d = await loadData());

  group('DialogueSession flow', () {
    test('starts at the root and shows its choices', () {
      final g = newGame(1);
      final dlg = dialogueFrom('flow', {
        'a': {
          'choices': [
            choice('go', {'nextNodeId': 'b'}),
            choice('stop', {}),
          ],
        },
        'b': {'choices': [], 'autoAdvance': true},
      }, 'a');
      final s = DialogueSession(dlg, g);
      expect(s.node!.id, 'a');
      expect(s.choices.map((c) => c.choice.id), ['go', 'stop']);
      expect(s.isComplete, isFalse);
      s.choose(s.choices.first.choice);
      expect(s.node!.id, 'b');
      expect(s.isComplete, isFalse);
      s.advance(); // autoAdvance without a target ends the scene
      expect(s.isComplete, isTrue);
      expect(s.choices, isEmpty);
    });

    test('a choice without nextNodeId ends the conversation', () {
      final g = newGame(1);
      final dlg = dialogueFrom('end', {
        'a': {
          'choices': [
            choice('x', {'outcomeText': 'Done.'}),
          ],
        },
      }, 'a');
      final s = DialogueSession(dlg, g);
      s.choose(s.choices.single.choice);
      expect(s.isComplete, isTrue);
      expect(s.lastOutcomeText, 'Done.');
    });

    test('a dangling nextNodeId ends the conversation instead of crashing', () {
      final g = newGame(1);
      final dlg = dialogueFrom('dangling', {
        'a': {
          'choices': [
            choice('x', {'nextNodeId': 'nowhere'}),
          ],
        },
      }, 'a');
      final s = DialogueSession(dlg, g);
      s.choose(s.choices.single.choice);
      expect(s.isComplete, isTrue);
    });

    test('choose and advance are ignored once complete', () {
      final g = newGame(1);
      final dlg = dialogueFrom('done', {
        'a': {
          'choices': [
            choice('x', {
              'resourceDelta': {'gold': 5},
            }),
          ],
        },
      }, 'a');
      final s = DialogueSession(dlg, g);
      final c = s.choices.single.choice;
      s.choose(c);
      s.choose(c);
      s.advance();
      expect(s.outcome.gold, 5, reason: 'must not be applied twice');
    });

    test('choices whose conditions fail are hidden; flags set earlier unlock later ones', () {
      final g = newGame(1);
      final dlg = dialogueFrom('cond', {
        'a': {
          'choices': [
            choice('flag', {
              'nextNodeId': 'b',
              'flagsSet': ['met_hermit'],
            }),
          ],
        },
        'b': {
          'choices': [
            choice('needs_flag', {}, conditions: {'requiredFlag': 'met_hermit'}),
            choice('needs_rich', {}, conditions: {'minGold': 9999}),
            choice('always', {}),
          ],
        },
      }, 'a');
      final s = DialogueSession(dlg, g);
      s.choose(s.choices.single.choice);
      // The flag is pending (uncommitted) yet already counts inside the scene.
      expect(g.storyFlags, isNot(contains('met_hermit')));
      expect(s.choices.map((c) => c.choice.id), ['needs_flag', 'always']);
    });

    test('a node with every choice hidden can still be continued (no soft-lock)', () {
      final g = newGame(1);
      final dlg = dialogueFrom('hidden', {
        'a': {
          'choices': [
            choice('secret', {}, conditions: {'minGold': 9999}),
          ],
        },
      }, 'a');
      final s = DialogueSession(dlg, g);
      expect(s.choices, isEmpty);
      expect(s.canContinue, isTrue);
      s.advance();
      expect(s.isComplete, isTrue);
    });
  });

  group('affordability and soft-locks', () {
    test('unaffordable gold choices are disabled with a reason', () {
      final g = newGame(1)..gold = 10;
      final dlg = dialogueFrom('pay', {
        'a': {
          'choices': [
            choice('pay', {
              'resourceDelta': {'gold': -50},
            }),
            choice('free', {}),
          ],
        },
      }, 'a');
      final s = DialogueSession(dlg, g);
      final pay = s.choices.firstWhere((c) => c.choice.id == 'pay');
      expect(pay.enabled, isFalse);
      expect(pay.blockedReason, 'Needs 50 gold');
      expect(s.choices.firstWhere((c) => c.choice.id == 'free').enabled, isTrue);
      expect(s.canContinue, isFalse, reason: 'an enabled choice exists');
    });

    test('unaffordable food choices are disabled', () {
      final g = newGame(1)..food = 1;
      final dlg = dialogueFrom('feed', {
        'a': {
          'choices': [
            choice('share', {
              'resourceDelta': {'food': -3},
            }),
          ],
        },
      }, 'a');
      final s = DialogueSession(dlg, g);
      expect(s.choices.single.enabled, isFalse);
      expect(s.choices.single.blockedReason, 'Needs 3 food');
    });

    test('costs accumulate across nodes: the second payment is blocked', () {
      final g = newGame(1)..gold = 25;
      final dlg = dialogueFrom('twice', {
        'a': {
          'choices': [
            choice('p1', {
              'nextNodeId': 'b',
              'resourceDelta': {'gold': -15},
            }),
          ],
        },
        'b': {
          'choices': [
            choice('p2', {
              'resourceDelta': {'gold': -15},
            }),
            choice('walk_away', {}),
          ],
        },
      }, 'a');
      final s = DialogueSession(dlg, g);
      s.choose(s.choices.single.choice);
      final p2 = s.choices.firstWhere((c) => c.choice.id == 'p2');
      expect(p2.enabled, isFalse, reason: '25 - 15 - 15 would go negative');
      expect(g.gold, 25, reason: 'nothing is applied yet');
    });

    test('a node whose only choices are unaffordable can be continued', () {
      final g = newGame(1)..gold = 0;
      final dlg = dialogueFrom('broke', {
        'a': {
          'choices': [
            choice('bribe', {
              'resourceDelta': {'gold': -20},
            }),
          ],
        },
      }, 'a');
      final s = DialogueSession(dlg, g);
      expect(s.canContinue, isTrue);
      s.advance();
      expect(s.isComplete, isTrue);
      expect(s.outcome.gold, 0);
    });

    test('rewards (positive deltas) are never blocked', () {
      final g = newGame(1)..gold = 0;
      final dlg = dialogueFrom('gift', {
        'a': {
          'choices': [
            choice('take', {
              'resourceDelta': {'gold': 20},
            }),
          ],
        },
      }, 'a');
      expect(DialogueSession(dlg, g).choices.single.enabled, isTrue);
    });

    test('every real dialogue can be played to completion taking only enabled/advance steps', () {
      for (final dlg in d.dialogues) {
        final g = newGame(3)
          ..gold = 0
          ..food = 0;
        playFirst(dlg, g); // asserts termination
      }
    });

    test('every real dialogue terminates when always picking the LAST enabled choice', () {
      for (final dlg in d.dialogues) {
        final g = newGame(3);
        final s = DialogueSession(dlg, g);
        var guard = 0;
        while (!s.isComplete && guard++ < 200) {
          final enabled = s.choices.where((c) => c.enabled).toList();
          enabled.isEmpty ? s.advance() : s.choose(enabled.last.choice);
        }
        expect(s.isComplete, isTrue, reason: dlg.id);
      }
    });
  });

  group('committing an outcome (TurnEngine.applyDialogue)', () {
    Dialogue kitchenSink() => dialogueFrom('sink', {
      'a': {
        'choices': [
          choice('big', {
            'nextNodeId': 'b',
            'resourceDelta': {'gold': 30, 'food': 2, 'health': -10, 'daysSpent': 0},
            'moraleDelta': 7,
            'reputationDelta': 4,
            'xpGained': 6,
            'flagsSet': ['sink_flag'],
            'companionEffect': {
              'type': 'loyalty_boost',
              'companionId': 'rex_the_dog',
              'magnitude': 10,
            },
          }),
        ],
      },
      'b': {
        'choices': [
          choice('more', {
            'nextNodeId': 'c',
            'companionEffect': {'type': 'loyalty_loss', 'companionId': 'dain', 'magnitude': 15},
            'eventTrigger': {'type': 'item_gain', 'payload': 'healing_potion'},
          }),
        ],
      },
      'c': {
        'choices': [
          choice('join', {
            'nextNodeId': 'd',
            'companionEffect': {'type': 'recruit', 'companionId': 'emmy'},
            'eventTrigger': {'type': 'status_effect', 'payload': 'inspired_by_test'},
          }),
        ],
      },
      'd': {
        'choices': [
          choice('fight', {
            'eventTrigger': {'type': 'combat', 'payload': 'bandits'},
          }),
        ],
      },
    }, 'a');

    test('nothing is applied until the outcome is committed', () {
      final g = newGame(1);
      addCompanion(g, 'rex_the_dog', loyalty: 50);
      addCompanion(g, 'dain', loyalty: 50);
      final before = g.toJson().toString();
      final o = playFirst(kitchenSink(), g);
      expect(g.toJson().toString(), before, reason: 'a session must not touch the game');
      expect(o.gold, 30);
      expect(o.companionEffects.length, 3);
      expect(o.eventTriggers.length, 3);
    });

    test('committing applies resources, loyalty, recruits, flags, items, statuses and combat', () {
      final g = newGame(1);
      final rex = addCompanion(g, 'rex_the_dog', loyalty: 50);
      final dain = addCompanion(g, 'dain', loyalty: 50);
      placeAt(g, 10);
      final h = EngineHarness(g);
      final goldBefore = g.gold, foodBefore = g.food, moraleBefore = g.morale;
      final o = playFirst(kitchenSink(), g);
      final fight = h.engine.applyDialogue(o);

      expect(g.gold, goldBefore + 30);
      expect(g.food, foodBefore + 2);
      expect(g.health, 90);
      expect(g.morale, moraleBefore + 7);
      expect(g.reputation, 54);
      expect(g.xp, 6);
      expect(g.storyFlags, contains('sink_flag'));
      expect(rex.loyalty, 60);
      expect(dain.loyalty, 35);
      expect(g.hasCompanion('emmy'), isTrue);
      expect(Inventory.count(g, 'healing_potion'), 1);
      expect(g.hasStatus('inspired_by_test'), isTrue);
      expect(g.firedEventIds, containsAll(['sink', 'sink_loc10']));
      expect(fight, isNotNull);
      expect(fight!.isCombat, isTrue);
      expect(fight.tags, contains('spawn:bandits'));
      expect(g.turnHistory.last.action, PlayerAction.talk);
      expect(h.saves, greaterThan(0));
      expect(Encounters.build(g, fight, scripted([])).single.def.id, 'bandits');
    });

    test('loyalty effects cannot push loyalty outside 0..100', () {
      final g = newGame(1);
      final rex = addCompanion(g, 'rex_the_dog', loyalty: 95);
      final o = DialogueOutcome('x')
        ..companionEffects.add(
          CompanionEffect.fromJson({
            'type': 'loyalty_boost',
            'companionId': 'rex_the_dog',
            'magnitude': 30,
          }),
        );
      EngineHarness(g).engine.applyDialogue(o);
      expect(rex.loyalty, 100);
      final o2 = DialogueOutcome('y')
        ..companionEffects.add(
          CompanionEffect.fromJson({
            'type': 'loyalty_loss',
            'companionId': 'rex_the_dog',
            'magnitude': 300,
          }),
        );
      EngineHarness(g).engine.applyDialogue(o2);
      expect(g.companionById('rex_the_dog')?.loyalty ?? 0, 0);
    });

    test('effects on companions who are not in the party are harmless', () {
      final g = newGame(1);
      final o = DialogueOutcome('ghost')
        ..companionEffects.add(
          CompanionEffect.fromJson({
            'type': 'loyalty_boost',
            'companionId': 'dain',
            'magnitude': 5,
          }),
        )
        ..companionEffects.add(
          CompanionEffect.fromJson({'type': 'dismiss', 'companionId': 'joe', 'magnitude': 1}),
        );
      EngineHarness(g).engine.applyDialogue(o);
      expect(g.companions, isEmpty);
    });

    test('dismiss removes the companion and drops their active quest', () {
      final g = newGame(1);
      placeAt(g, 20);
      addCompanion(g, 'dain');
      g.quests.add(ActiveQuest(d.questVariantsFor('dain').first));
      final o = DialogueOutcome('bye')
        ..companionEffects.add(
          CompanionEffect.fromJson({'type': 'dismiss', 'companionId': 'dain', 'magnitude': 1}),
        );
      EngineHarness(g).engine.applyDialogue(o);
      expect(g.hasCompanion('dain'), isFalse);
      expect(g.quests.where((q) => q.isActive), isEmpty);
    });

    test('recruiting the same companion twice does not duplicate party or quest', () {
      final g = newGame(1);
      placeAt(g, 19);
      final h = EngineHarness(g);
      final recruit = d.dialogue('dain_recruitment')!;
      final o = playFirst(recruit, g);
      h.engine.applyDialogue(o);
      expect(g.companions.where((c) => c.id == 'dain').length, 1);
      expect(g.quests.where((q) => q.companionId == 'dain').length, 1);
      h.engine.applyDialogue(playFirst(recruit, g));
      expect(g.companions.where((c) => c.id == 'dain').length, 1);
      expect(g.quests.where((q) => q.companionId == 'dain').length, 1);
    });

    test('conversationsHad records the dialogue only for the speaking companion', () {
      final g = newGame(1);
      final rex = addCompanion(g, 'rex_the_dog');
      final dain = addCompanion(g, 'dain');
      final joe = addCompanion(g, 'joe');
      final dlg = dialogueFrom('chat_1', {
        'a': {
          'choices': [choice('ok', {})],
        },
      }, 'a');
      final h = EngineHarness(g);
      h.engine.applyDialogue(playFirst(dlg, g, companionId: 'dain'), companionId: 'dain');
      expect(dain.conversationsHad, {'chat_1'});
      expect(rex.conversationsHad, isEmpty);
      expect(joe.conversationsHad, isEmpty);
      // A non-companion conversation records nothing on anyone.
      h.engine.applyDialogue(playFirst(dlg, g));
      expect(rex.conversationsHad, isEmpty);
      expect(joe.conversationsHad, isEmpty);
      expect(dain.conversationsHad, {'chat_1'});
    });

    test('daysSpent advances the calendar; death or timeout during a scene ends the run', () {
      var g = newGame(1);
      final h = EngineHarness(g);
      h.engine.applyDialogue(DialogueOutcome('rest')..daysSpent = 3);
      expect(g.dayNumber, 4);

      g = newGame(1)..health = 5;
      EngineHarness(g).engine.applyDialogue(DialogueOutcome('dead')..health = -50);
      expect(g.isComplete, isTrue);
      expect(g.outcome, RunOutcome.defeat);

      g = newGame(1)..dayNumber = 99;
      EngineHarness(g).engine.applyDialogue(DialogueOutcome('late')..daysSpent = 5);
      expect(g.isComplete, isTrue);
      expect(g.outcome, RunOutcome.timeout);
    });

    test('a real dialogue combat choice (bandit_shakedown) hands back a bandit fight', () {
      final g = newGame(1)..gold = 100;
      placeAt(g, 10);
      final dlg = d.dialogue('bandit_shakedown')!;
      final s = DialogueSession(dlg, g);
      // Walk to the fight choice.
      DialogueChoice? fightChoice;
      var guard = 0;
      while (!s.isComplete && guard++ < 20 && fightChoice == null) {
        for (final c in s.choices) {
          if (c.choice.outcome.eventTrigger?.type == 'combat') fightChoice = c.choice;
        }
        if (fightChoice != null) break;
        final e = s.choices.where((c) => c.enabled).toList();
        e.isEmpty ? s.advance() : s.choose(e.first.choice);
      }
      expect(fightChoice, isNotNull);
      s.choose(fightChoice!);
      final fight = EngineHarness(g).engine.applyDialogue(s.outcome);
      expect(fight, isNotNull);
      expect(Encounters.build(g, fight, scripted([])).single.def.id, 'bandits');
    });
  });

  group('selectors', () {
    test('forLocation offers the Dain recruitment only at location 19, once', () {
      final g = newGame(1);
      placeAt(g, 18);
      expect(Dialogues.forLocation(g)?.id, isNot('dain_recruitment'));
      placeAt(g, 19);
      final dlg = Dialogues.forLocation(g);
      expect(dlg?.id, 'dain_recruitment');
      EngineHarness(g).engine.applyDialogue(DialogueOutcome(dlg!.id));
      expect(Dialogues.forLocation(g)?.id, isNot('dain_recruitment'));
    });

    test('recruitment dialogues respect reputation gates', () {
      final g = newGame(1)
        ..reputation = 80
        ..locationId = 64;
      expect(Dialogues.forLocation(g)?.id, isNot('lefty_recruitment'));
      g.reputation = 30;
      expect(Dialogues.forLocation(g)?.id, 'lefty_recruitment');
    });

    test('companion chatter: every offered dialogue is new and the supply is finite', () {
      final g = newGame(1);
      placeAt(g, 40);
      addCompanion(g, 'dain', loyalty: 90);
      final h = EngineHarness(g);
      final seen = <String>{};
      for (var i = 0; i < 60; i++) {
        final dlg = Dialogues.forCompanion('dain', g);
        if (dlg == null) break;
        if (!dlg.repeatable) {
          expect(seen.add(dlg.id), isTrue, reason: 'one-off ${dlg.id} offered twice');
        }
        h.engine.applyDialogue(playFirst(dlg, g, companionId: 'dain'), companionId: 'dain');
        if (dlg.repeatable) break; // repeatable chatter is the end of the queue
      }
      expect(Dialogues.forCompanion('nobody', g), isNull);
    });

    test('displayName falls back gracefully', () {
      expect(Dialogues.displayName('dain_recruitment'), 'Dain');
      expect(Dialogues.displayName('no_such_dialogue'), 'No Such Dialogue');
    });

    test('shop and inn selectors only return dialogues that exist and are eligible', () {
      final g = newGame(1);
      placeAt(g, 4);
      final shop = Dialogues.forShop(g);
      if (shop != null) expect(shop.tags, contains('shopkeeper'));
      final inn = Dialogues.forInn(g);
      if (inn != null) expect(inn.tags.any((t) => t == 'rumor' || t == 'town'), isTrue);
    });
  });
}
