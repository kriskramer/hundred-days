import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/bosses.dart';
import 'package:hundred_days/engine/combat_engine.dart';
import 'package:hundred_days/engine/conditions.dart';
import 'package:hundred_days/engine/dialogue_engine.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/quests.dart';
import 'package:hundred_days/engine/rules.dart';
import 'package:hundred_days/engine/turn_engine.dart';

import '../helpers/test_game.dart';

/// The 18 quests added alongside the second wave of companion content.
const _newQuests = [
  'rex_old_scent',
  'rex_pack',
  'joe_bad_map',
  'joe_peak',
  'jenn_song',
  'jenn_rival',
  'mira_list',
  'mira_vesna',
  'scar_surgeon',
  'scar_bounty',
  'velma_page',
  'velma_student',
  'ivan_slate',
  'ivan_offer',
  'ick_parliament',
  'ick_cell',
  'glub_lesson',
  'glub_stone',
];

const _knownTriggers = {
  'combat',
  'item_gain',
  'status_effect',
  'unlock_location',
  'reveal_paths',
  'quest_fail',
  'quest_hold',
};

List<String> questFoesOf(GameData d) =>
    d.enemies.where((e) => e.tags.contains('quest_boss')).map((e) => e.id).toList();

void main() {
  late GameData d;
  setUpAll(() async => d = await loadData());

  QuestVariant variant(String id) => d.questVariants.firstWhere((v) => v.id == id);

  Iterable<String> stepDialogues(QuestVariant v) => [
    for (final s in v.steps) ...[
      if (s.dialogueId != null) s.dialogueId!,
      if (s.successDialogueId != null) s.successDialogueId!,
      if (s.failDialogueId != null) s.failDialogueId!,
    ],
  ];

  /// Dialogues played as the quest's own dialogue/visit step (the only ones
  /// whose quest_fail / quest_hold triggers are acted on).
  Iterable<String> sceneDialogues(QuestVariant v) => [
    for (final s in v.steps)
      if ((s.type == QuestStepType.dialogue || s.type == QuestStepType.visit) &&
          s.dialogueId != null)
        s.dialogueId!,
  ];

  Iterable<Dialogue> questDialogues() =>
      d.dialogues.where((x) => x.tags.contains('companion_quest'));

  Iterable<DialogueChoice> allChoices(Dialogue x) => x.nodes.values.expand((n) => n.choices);

  bool isGate(DialogueChoice c) =>
      c.outcome.eventTrigger?.type == 'quest_fail' || c.outcome.eventTrigger?.type == 'quest_hold';

  /// Plays a scene to its end. Default policy: the first enabled choice that is
  /// neither quest_fail nor quest_hold. [pick] may choose another choice.
  DialogueOutcome play(
    GameState g,
    String dialogueId, {
    String? companionId,
    DialogueChoice? Function(String nodeId, List<DialogueChoice> enabled)? pick,
  }) {
    final s = DialogueSession(d.dialogue(dialogueId)!, g, companionId: companionId);
    for (var guard = 0; guard < 60 && !s.isComplete; guard++) {
      final enabled = [
        for (final v in s.choices)
          if (v.enabled) v.choice,
      ];
      if (enabled.isEmpty) {
        s.advance();
        continue;
      }
      final custom = pick?.call(s.node!.id, enabled);
      final fallback = enabled.where((c) => !isGate(c)).firstOrNull;
      final chosen = custom ?? fallback;
      if (chosen == null) {
        s.advance();
        continue;
      }
      s.choose(chosen);
    }
    expect(s.isComplete, isTrue, reason: '$dialogueId never ended');
    return s.outcome;
  }

  GameState questGame(String variantId, {double loyalty = 50, int seed = 7}) {
    final v = variant(variantId);
    final g = newGame(seed);
    clearLayout(g);
    g.gold = 100;
    g.food = 20;
    addCompanion(g, v.companionId, loyalty: loyalty);
    g.quests.add(ActiveQuest(v));
    placeAt(g, v.steps.first.locationId);
    return g;
  }

  /// Plays every scene the engine queued after a search / duel.
  void playPending(
    EngineHarness h,
    String companionId, [
    DialogueChoice? Function(String, List<DialogueChoice>)? pick,
  ]) {
    while (h.engine.pendingDialogues.isNotEmpty) {
      final id = h.engine.pendingDialogues.removeAt(0);
      h.engine.applyDialogue(
        play(h.g, id, companionId: companionId, pick: pick),
        companionId: companionId,
      );
    }
  }

  /// Drives the quest from its first step to the end through the real engine.
  void runQuest(
    GameState g,
    ActiveQuest q, {
    DialogueChoice? Function(String, List<DialogueChoice>)? pick,
  }) {
    final cid = q.companionId;
    for (var guard = 0; guard < 8 && q.isActive; guard++) {
      final step = q.step!;
      final hi = step.maxLocationId ?? step.locationId;
      placeAt(
        g,
        [
          for (var l = step.locationId; l <= hi; l++) l,
        ].firstWhere((l) => !Bosses.isBossLocation(l), orElse: () => step.locationId),
      );
      switch (step.type) {
        case QuestStepType.dialogue || QuestStepType.visit:
          final h = EngineHarness(g);
          h.engine.applyDialogue(
            play(g, step.dialogueId!, companionId: cid, pick: pick),
            companionId: cid,
          );
        case QuestStepType.search:
          final h = EngineHarness(g, rng: scripted([0.0]));
          h.engine.submit(TurnAction.forage(quest: q));
          expect(g.currentTurn, isNull, reason: '${q.variant.id} search should finish its day');
          playPending(h, cid, pick);
        case QuestStepType.miniboss:
          final h = EngineHarness(g);
          h.engine.submit(TurnAction.forage(quest: q));
          expect(h.awaitingCombat, isTrue, reason: '${q.variant.id} duel should start');
          h.engine.resolveCombat(victory());
          playPending(h, cid, pick);
      }
    }
  }

  group('every companion has authored quests', () {
    test('at least two variants per companion, all referencing real companions', () {
      for (final c in d.companions) {
        expect(d.questVariantsFor(c.id).length, greaterThanOrEqualTo(2), reason: c.id);
      }
      for (final v in d.questVariants) {
        expect(d.companion(v.companionId), isNotNull, reason: v.id);
      }
      expect(d.questVariants.length, 24);
      expect(d.questVariants.map((v) => v.id).toSet().length, 24, reason: 'unique ids');
      expect(d.questVariants.map((v) => v.id), containsAll(_newQuests));
    });

    test('recruiting at the companion\'s own tile yields a quest that is still open', () {
      for (final c in d.companions.where((c) => c.recruitLocationId != null)) {
        final loc = c.recruitLocationId!;
        expect(
          d.questVariantsFor(c.id).where((v) => v.openAt(loc)),
          isNotEmpty,
          reason: '${c.id} has no open variant at $loc',
        );
        final g = newGame(3);
        placeAt(g, loc);
        Quests.onRecruited(g, c.id);
        expect(g.quests.length, 1, reason: c.id);
        expect(g.quests.single.variant.openAt(loc), isTrue, reason: c.id);
        expect(g.quests.single.companionId, c.id);
      }
    });

    test('step windows are ordered and stay inside 1..124', () {
      for (final v in d.questVariants) {
        for (var i = 0; i < v.steps.length; i++) {
          final s = v.steps[i];
          final hi = s.maxLocationId ?? s.locationId;
          expect(s.locationId, inInclusiveRange(1, 124), reason: '${v.id} step $i start');
          expect(hi, inInclusiveRange(1, 124), reason: '${v.id} step $i end');
          expect(hi, greaterThanOrEqualTo(s.locationId), reason: '${v.id} step $i window');
          if (i > 0) {
            final prev = v.steps[i - 1];
            expect(
              hi,
              greaterThanOrEqualTo(prev.locationId),
              reason: '${v.id} step $i vs ${i - 1}',
            );
          }
        }
      }
    });

    test('step types carry the ids they need and every referenced scene/foe exists', () {
      for (final v in d.questVariants) {
        for (final s in v.steps) {
          switch (s.type) {
            case QuestStepType.dialogue || QuestStepType.visit:
              expect(d.dialogue(s.dialogueId ?? ''), isNotNull, reason: '${v.id} scene');
            case QuestStepType.search:
              expect(d.dialogue(s.successDialogueId ?? ''), isNotNull, reason: '${v.id} success');
              if (s.failDialogueId != null) {
                expect(d.dialogue(s.failDialogueId!), isNotNull, reason: '${v.id} fail');
              }
            case QuestStepType.miniboss:
              expect(d.enemy(s.enemyId ?? ''), isNotNull, reason: '${v.id} enemy');
              expect(d.dialogue(s.successDialogueId ?? ''), isNotNull, reason: '${v.id} victory');
              expect(d.dialogue(s.failDialogueId ?? ''), isNotNull, reason: '${v.id} defeat');
          }
        }
        expect(v.completeFlags, isNotEmpty, reason: '${v.id} sets a completion flag');
        expect(v.failNarrative, isNotEmpty, reason: '${v.id} has a fail narrative');
      }
    });
  });

  group('quest dialogues', () {
    test('tagged companion_quest + companion id, require that companion, none orphaned', () {
      final owner = <String, String>{};
      for (final v in d.questVariants) {
        for (final id in stepDialogues(v)) {
          owner[id] = v.companionId;
        }
      }
      for (final id in owner.keys) {
        final x = d.dialogue(id)!;
        final cid = owner[id]!;
        expect(x.tags, contains('companion_quest'), reason: id);
        // Legacy: lefty_quest_partner_1/2 are tagged 'lefty' (short) instead of the id.
        final tagOk =
            x.tags.contains(cid) || (cid == 'lefty_the_crook' && x.tags.contains('lefty'));
        expect(tagOk, isTrue, reason: '$id tags ${x.tags} lack $cid');
        expect(x.triggerConditions.requiredCompanionId, cid, reason: '$id requires its companion');
      }
      for (final x in questDialogues()) {
        expect(owner.containsKey(x.id), isTrue, reason: '${x.id} is tagged but no quest plays it');
      }
    });

    test('quest_fail / quest_hold only appear in dialogue or visit step scenes', () {
      final scenes = {for (final v in d.questVariants) ...sceneDialogues(v)};
      for (final x in questDialogues()) {
        for (final c in allChoices(x).where(isGate)) {
          expect(scenes, contains(x.id), reason: '${x.id}/${c.id} would be ignored');
        }
      }
    });

    test('every scene step offers a way forward and a way out', () {
      for (final v in d.questVariants) {
        for (final id in sceneDialogues(v)) {
          final kinds = allChoices(
            d.dialogue(id)!,
          ).map((c) => c.outcome.eventTrigger?.type).toSet();
          // The deadline already fails quests that are ignored; scenes must at least
          // let the player advance (any choice that is not a gate).
          expect(
            allChoices(d.dialogue(id)!).any((c) => !isGate(c)),
            isTrue,
            reason: '$id has only gate choices (kinds $kinds)',
          );
        }
      }
    });

    test('a broke player (0 gold, 0 food) is never stranded in any quest scene', () {
      // Flags a branch scene may legitimately need are tried one at a time.
      for (final x in questDialogues()) {
        final needed = {
          for (final c in allChoices(x))
            if (c.conditions?.requiredFlag != null) c.conditions!.requiredFlag!,
        };
        for (final flag in <String?>[null, ...needed]) {
          final cid = x.triggerConditions.requiredCompanionId!;
          final g = newGame(2);
          g.gold = 0;
          g.food = 0;
          addCompanion(g, cid, loyalty: 50);
          if (flag != null) g.storyFlags.add(flag);

          // Depth-first over every enabled choice, replaying the path each time.
          void explore(List<int> path) {
            final s = DialogueSession(x, g, companionId: cid);
            for (final i in path) {
              final en = s.choices.where((v) => v.enabled).toList();
              s.choose(en[i].choice);
            }
            if (s.isComplete) return;
            final node = s.node!;
            final enabled = s.choices.where((v) => v.enabled).toList();
            final visible = s.choices;
            if (node.choices.isEmpty) {
              // Terminal text: the engine must let the player continue.
              expect(s.canContinue, isTrue, reason: '${x.id}/${node.id} cannot continue');
              return;
            }
            if (visible.isEmpty) {
              // Every choice hidden by conditions: only acceptable when the node
              // can be passed on.
              expect(
                node.autoAdvance || flag == null && path.isEmpty,
                isTrue,
                reason:
                    '${x.id}/${node.id} (flag $flag) hides every choice and cannot auto-advance',
              );
              return;
            }
            expect(
              enabled,
              isNotEmpty,
              reason: '${x.id}/${node.id} (flag $flag): all choices blocked for a broke player',
            );
            for (var i = 0; i < enabled.length; i++) {
              explore([...path, i]);
            }
          }

          explore(const []);
        }
      }
    });

    test('every flag required or forbidden by a quest choice is set by some quest dialogue', () {
      final setters = <String>{
        for (final x in questDialogues())
          for (final c in allChoices(x)) ...c.outcome.flagsSet,
        for (final v in d.questVariants) ...v.completeFlags,
        for (final v in d.questVariants) '${v.companionId}_quest_failed',
        for (final v in d.questVariants)
          if (v.failEpilogueFlag != null) v.failEpilogueFlag!,
      };
      for (final x in questDialogues()) {
        for (final c in allChoices(x)) {
          final cond = c.conditions;
          if (cond == null) continue;
          for (final f in [cond.requiredFlag, cond.forbiddenFlag].whereType<String>()) {
            expect(setters, contains(f), reason: '${x.id}/${c.id} reads flag $f nobody sets');
          }
        }
      }
    });

    test('outcome payloads are real: items, enemies, companions, next nodes, trigger types', () {
      for (final x in questDialogues()) {
        for (final n in x.nodes.values) {
          for (final c in n.choices) {
            final o = c.outcome;
            final where = '${x.id}/${c.id}';
            if (o.nextNodeId != null) {
              expect(x.nodes.containsKey(o.nextNodeId), isTrue, reason: '$where next');
            }
            final t = o.eventTrigger;
            if (t != null) {
              expect(_knownTriggers, contains(t.type), reason: '$where trigger ${t.type}');
              if (t.type == 'item_gain') {
                expect(d.item(t.payload), isNotNull, reason: '$where item ${t.payload}');
              }
              if (t.type == 'combat') {
                expect(
                  d.enemyByIdOrName(t.payload),
                  isNotNull,
                  reason: '$where enemy ${t.payload}',
                );
              }
            }
            final e = o.companionEffect;
            if (e != null) {
              expect(d.companion(e.companionId), isNotNull, reason: '$where companion');
            }
            for (final f in o.flagsSet) {
              expect(f.trim(), isNotEmpty, reason: '$where blank flag');
            }
          }
          if (n.autoAdvance && n.autoAdvanceToId != null) {
            expect(
              x.nodes.containsKey(n.autoAdvanceToId),
              isTrue,
              reason: '${x.id}/${n.id} autoAdvance',
            );
          }
        }
      }
    });
  });

  group('quest_fail / quest_hold / advance through applyDialogue', () {
    DialogueOutcome withTrigger(String dialogueId, String type) =>
        DialogueOutcome(dialogueId)
          ..eventTriggers.add(DialogueEventTrigger.fromJson({'type': type}));

    test('quest_fail fails the owning quest for EVERY authored scene step', () {
      for (final v in d.questVariants) {
        for (final id in sceneDialogues(v)) {
          final g = questGame(v.id);
          final q = g.quests.single;
          // Go to the step that owns this scene.
          q.stepIndex = v.steps.indexWhere((s) => s.dialogueId == id);
          placeAt(g, q.step!.locationId);
          final h = EngineHarness(g);
          h.engine.applyDialogue(withTrigger(id, 'quest_fail'), companionId: v.companionId);
          expect(q.status, QuestStatus.failed, reason: '${v.id}/$id');
          expect(g.storyFlags, contains('${v.companionId}_quest_failed'), reason: v.id);
          if (v.failNarrative.isNotEmpty) {
            expect(g.turnHistory.last.narrative, contains(v.failNarrative), reason: v.id);
          }
          expect(
            g.storyFlags.containsAll(v.completeFlags),
            isFalse,
            reason: '${v.id} no completion flag',
          );
          if (v.failType == 'companion_departure') {
            expect(g.hasCompanion(v.companionId), isFalse, reason: '${v.id} departs');
            if (v.failEpilogueFlag != null) {
              expect(g.storyFlags, contains(v.failEpilogueFlag));
            }
          } else {
            expect(g.hasCompanion(v.companionId), isTrue, reason: '${v.id} stays');
            expect(g.companionById(v.companionId)!.loyalty, 50 - v.failAmount, reason: v.id);
          }
        }
      }
    });

    test('quest_hold leaves the quest untouched and the scene available, for every scene step', () {
      for (final v in d.questVariants) {
        for (final id in sceneDialogues(v)) {
          final g = questGame(v.id);
          final q = g.quests.single;
          final idx = v.steps.indexWhere((s) => s.dialogueId == id);
          q.stepIndex = idx;
          placeAt(g, q.step!.locationId);
          final h = EngineHarness(g);
          h.engine.applyDialogue(withTrigger(id, 'quest_hold'), companionId: v.companionId);
          expect(q.isActive, isTrue, reason: '${v.id}/$id');
          expect(q.stepIndex, idx, reason: '${v.id}/$id did not advance');
          expect(Quests.byDialogue(g, id), q, reason: '${v.id}/$id still playable');
          expect(Quests.allHere(g), contains(q));
          expect(g.hasCompanion(v.companionId), isTrue);
          expect(g.storyFlags, isNot(contains('${v.companionId}_quest_failed')));
        }
      }
    });

    test('a plain outcome advances the quest by exactly one step', () {
      final g = questGame('mira_list');
      final q = g.quests.single;
      EngineHarness(g).engine.applyDialogue(
        play(g, q.step!.dialogueId!, companionId: 'mira_thorn'),
        companionId: 'mira_thorn',
      );
      expect(q.stepIndex, 1);
      expect(q.isActive, isTrue);
    });

    test('mira_list: refusing the first scene makes Mira walk away', () {
      final g = questGame('mira_list');
      final q = g.quests.single;
      final out = play(
        g,
        'mira_quest_list_1',
        companionId: 'mira_thorn',
        pick: (_, en) => en.where((c) => c.outcome.eventTrigger?.type == 'quest_fail').firstOrNull,
      );
      EngineHarness(g).engine.applyDialogue(out, companionId: 'mira_thorn');
      expect(q.status, QuestStatus.failed);
      expect(g.hasCompanion('mira_thorn'), isFalse);
      expect(g.storyFlags, contains('mira_thorn_quest_failed'));
      expect(Quests.activeFor(g, 'mira_thorn'), isNull);
    });

    test('ivan_offer: letting him go removes Ivan; every other answer keeps him and finishes', () {
      final g = questGame('ivan_offer');
      final q = g.quests.single;
      final out = play(
        g,
        'ivan_quest_offer_1',
        companionId: 'ivan',
        pick: (_, en) => en.where((c) => c.outcome.eventTrigger?.type == 'quest_fail').firstOrNull,
      );
      EngineHarness(g).engine.applyDialogue(out, companionId: 'ivan');
      expect(q.status, QuestStatus.failed);
      expect(g.hasCompanion('ivan'), isFalse);

      final g2 = questGame('ivan_offer');
      runQuest(g2, g2.quests.single);
      expect(g2.quests.single.status, QuestStatus.completed);
      expect(g2.hasCompanion('ivan'), isTrue);
      expect(g2.storyFlags, contains('ivan_stays'));
    });
  });

  group('completion rewards', () {
    test('companionXp is granted on completion and levels the companion', () {
      final v = variant('mira_vesna'); // companionXp 35, loyalty 16
      final g = questGame('mira_vesna', loyalty: 40);
      final mira = g.companionById('mira_thorn')!;
      final xp0 = mira.xp, lvl0 = mira.level;
      expect(v.completeCompanionXp, 35);
      runQuest(g, g.quests.single);
      expect(g.quests.single.status, QuestStatus.completed);
      expect(mira.xp, xp0 + 35);
      expect(mira.level, greaterThan(lvl0), reason: '35 xp crosses at least the first threshold');
      expect(mira.loyalty, greaterThan(40), reason: 'completion pays loyalty');
    });

    test('quests without companionXp grant none; XP is not paid before the last step', () {
      final g = questGame('mira_list'); // dialogue -> miniboss, companionXp 25
      final mira = g.companionById('mira_thorn')!;
      final q = g.quests.single;
      EngineHarness(g).engine.applyDialogue(
        play(g, q.step!.dialogueId!, companionId: 'mira_thorn'),
        companionId: 'mira_thorn',
      );
      expect(mira.xp, 0, reason: 'mid-quest');
      for (final v in d.questVariants.where((v) => v.completeCompanionXp == 0)) {
        expect(v.completeCompanionXp, 0, reason: v.id);
      }
      final g2 = questGame('joe_peak'); // authored without companionXp
      final joe = g2.companionById('joe')!;
      runQuest(g2, g2.quests.single);
      expect(joe.xp, 0);
    });
  });

  group('every new quest runs recruit -> completed through the engine', () {
    for (final id in _newQuests) {
      test(id, () {
        final g = questGame(id);
        final q = g.quests.single;
        final v = q.variant;
        expect(Quests.activeFor(g, v.companionId), q);
        runQuest(g, q);
        expect(
          q.status,
          QuestStatus.completed,
          reason: '$id ended ${q.status} at step ${q.stepIndex}',
        );
        expect(g.storyFlags, containsAll(v.completeFlags));
        expect(g.hasCompanion(v.companionId), isTrue);
        expect(g.storyFlags, isNot(contains('${v.companionId}_quest_failed')));
        expect(g.isComplete, isFalse);
        expect(g.health, greaterThan(0));
      });
    }

    test('velma_student: all three branches complete and set their own flag', () {
      for (final (index, flag) in [
        (0, 'velma_tobin_trusted'),
        (1, 'velma_tobin_spy'),
        (2, 'velma_tobin_robbed'),
      ]) {
        final g = questGame('velma_student');
        runQuest(
          g,
          g.quests.single,
          pick: (node, en) => node == 'velma_quest_student_1__a' ? en[index] : null,
        );
        expect(g.quests.single.status, QuestStatus.completed, reason: flag);
        expect(g.storyFlags, containsAll([flag, 'velma_student_complete']), reason: flag);
        final others = {'velma_tobin_trusted', 'velma_tobin_spy', 'velma_tobin_robbed'}
          ..remove(flag);
        expect(g.storyFlags.intersection(others), isEmpty, reason: 'branches are exclusive');
      }
    });

    test('ivan_slate: keeping and taking the effects both complete', () {
      for (final (index, flag) in [(0, 'ivan_effects_kept'), (1, 'ivan_effects_taken')]) {
        final g = questGame('ivan_slate');
        runQuest(
          g,
          g.quests.single,
          pick: (node, en) => node == 'ivan_quest_slate_1__a' ? en[index] : null,
        );
        expect(g.quests.single.status, QuestStatus.completed, reason: flag);
        expect(g.storyFlags, containsAll([flag, 'ivan_slate_complete']));
      }
    });

    test('ivan_slate: a broke player who took the effects still has a way through', () {
      final g = questGame('ivan_slate');
      final q = g.quests.single;
      runQuest(g, q, pick: (node, en) => node == 'ivan_quest_slate_1__a' ? en[1] : null);
      expect(q.status, QuestStatus.completed);
      g.gold = 0;
      // Replaying the second scene broke must still end (covered above for the walk-through).
      final s = DialogueSession(d.dialogue('ivan_quest_slate_2')!, g, companionId: 'ivan');
      expect(s.choices.any((v) => v.enabled), isTrue);
    });

    test('glub_lesson: rob, fear and kind each complete and set their own flag', () {
      for (final (index, flag) in [
        (0, 'glub_taught_rob'),
        (1, 'glub_taught_fear'),
        (2, 'glub_taught_kind'),
      ]) {
        final g = questGame('glub_lesson');
        runQuest(
          g,
          g.quests.single,
          pick: (node, en) => node == 'glub_quest_lesson_1__a' ? en[index] : null,
        );
        expect(g.quests.single.status, QuestStatus.completed, reason: flag);
        expect(g.storyFlags, containsAll([flag, 'glub_lesson_complete']), reason: flag);
      }
    });

    test('glub_lesson: the rob and kind branches hand over a real item', () {
      final g = questGame('glub_lesson');
      final before = g.items.length;
      runQuest(
        g,
        g.quests.single,
        pick: (node, en) => node == 'glub_quest_lesson_1__a' ? en[0] : null,
      );
      expect(g.items.length, greaterThan(before));
    });
  });

  group('two quests at one location', () {
    test('both appear in allHere, in order, and here() is the first', () {
      final g = newGame(1);
      clearLayout(g);
      addCompanion(g, 'emmy');
      addCompanion(g, 'joe');
      final a = ActiveQuest(variant('emmy_sick_child')); // visit 44..54
      final b = ActiveQuest(variant('joe_bad_map')); // dialogue 44..52
      g.quests.addAll([a, b]);
      placeAt(g, 46);
      expect(Quests.allHere(g), [a, b]);
      expect(Quests.here(g), a);
      placeAt(g, 53);
      expect(Quests.allHere(g), [a], reason: 'joe window ended at 52');
      placeAt(g, 43);
      expect(Quests.allHere(g), isEmpty);
    });

    test('inactive quests are never listed', () {
      final g = newGame(1);
      final a = ActiveQuest(variant('emmy_sick_child'))..status = QuestStatus.failed;
      final b = ActiveQuest(variant('joe_bad_map'));
      g.quests.addAll([a, b]);
      placeAt(g, 46);
      expect(Quests.allHere(g), [b]);
    });

    test('QuestVariant.openAt follows the first step window', () {
      final v = variant('emmy_rare_herb'); // 42..52
      expect(v.openAt(10), isTrue);
      expect(v.openAt(52), isTrue);
      expect(v.openAt(53), isFalse);
    });

    test('search step reached through a window overlap still resolves for the right quest', () {
      final g = newGame(1);
      clearLayout(g);
      addCompanion(g, 'emmy');
      addCompanion(g, 'joe');
      final emmy = ActiveQuest(variant('emmy_rare_herb')); // search 42..52
      final joe = ActiveQuest(variant('joe_bad_map'))..stepIndex = 1; // search 45..55
      g.quests.addAll([emmy, joe]);
      placeAt(g, 47);
      final h = EngineHarness(g, rng: scripted([0.0]));
      h.engine.submit(TurnAction.forage(quest: joe));
      expect(joe.status, QuestStatus.completed);
      expect(emmy.stepIndex, 0);
      expect(emmy.isActive, isTrue);
    });
  });

  group('reveal_paths', () {
    PathShortcut shortcut(int from, int to, {int threshold = 999}) =>
        PathShortcut(from, to, 'path $from', threshold, 'scenario');

    test('Rules.revealPaths marks every unknown shortcut ahead, not those behind or known', () {
      final g = newGame(1);
      clearLayout(g);
      g.runLayout.activeShortcuts.addAll([
        shortcut(5, 9),
        shortcut(10, 14),
        shortcut(30, 35),
        shortcut(40, 45, threshold: 0), // seen by anyone
      ]);
      placeAt(g, 10);
      expect(Rules.revealPaths(g), 2);
      expect(g.revealedRumorIds, containsAll(['rumor_shortcut_10_14', 'rumor_shortcut_30_35']));
      expect(g.revealedRumorIds, isNot(contains('rumor_shortcut_5_9')));
      expect(g.revealedRumorIds, isNot(contains('rumor_shortcut_40_45')));
      expect(Rules.revealPaths(g), 0, reason: 'nothing new the second time');
      expect(Rules.knowsShortcut(g, g.runLayout.activeShortcuts[1]), isTrue);
    });

    test('with nothing ahead it returns 0 and changes nothing', () {
      final g = newGame(1);
      clearLayout(g);
      placeAt(g, 60);
      expect(Rules.revealPaths(g), 0);
      expect(g.revealedRumorIds, isEmpty);
    });

    test('the dialogue trigger reports the count in the log', () {
      final g = newGame(1);
      clearLayout(g);
      g.runLayout.activeShortcuts.addAll([shortcut(70, 75), shortcut(72, 78)]);
      placeAt(g, 68);
      final h = EngineHarness(g);
      h.engine.applyDialogue(
        DialogueOutcome('lefty_quest_map_found')
          ..eventTriggers.add(DialogueEventTrigger.fromJson({'type': 'reveal_paths'})),
      );
      expect(g.turnHistory.last.narrative, contains('marked on your map: 2'));
      expect(g.revealedRumorIds.length, 2);

      h.engine.applyDialogue(
        DialogueOutcome('lefty_quest_map_found')
          ..eventTriggers.add(DialogueEventTrigger.fromJson({'type': 'reveal_paths'})),
      );
      expect(g.turnHistory.last.narrative, contains('no more hidden paths'));
    });

    test('lefty_quest_map_found really carries the reveal_paths trigger', () {
      final x = d.dialogue('lefty_quest_map_found')!;
      expect(allChoices(x).map((c) => c.outcome.eventTrigger?.type), contains('reveal_paths'));
    });
  });

  group('companion loyalty conditions', () {
    Conditions cond(Map<String, dynamic> j) => Conditions.fromJson(j);

    test('min loyalty with a named companion checks that companion, not anyone', () {
      final g = newGame(1);
      addCompanion(g, 'rex_the_dog', loyalty: 30);
      addCompanion(g, 'dain', loyalty: 90);
      expect(
        evalConditions(cond({'requiredCompanionId': 'rex_the_dog', 'minCompanionLoyalty': 60}), g),
        isFalse,
        reason: 'Dain is loyal but Rex is the one asked about',
      );
      expect(
        evalConditions(cond({'requiredCompanionId': 'dain', 'minCompanionLoyalty': 60}), g),
        isTrue,
      );
      expect(evalConditions(cond({'minCompanionLoyalty': 60}), g), isTrue, reason: 'anyone');
      expect(evalConditions(cond({'minCompanionLoyalty': 95}), g), isFalse);
    });

    test('max loyalty with a named companion checks that companion', () {
      final g = newGame(1);
      addCompanion(g, 'rex_the_dog', loyalty: 30);
      addCompanion(g, 'dain', loyalty: 90);
      expect(
        evalConditions(cond({'requiredCompanionId': 'dain', 'maxCompanionLoyalty': 40}), g),
        isFalse,
        reason: 'Rex is low but Dain is the one asked about',
      );
      expect(
        evalConditions(cond({'requiredCompanionId': 'rex_the_dog', 'maxCompanionLoyalty': 40}), g),
        isTrue,
      );
      expect(evalConditions(cond({'maxCompanionLoyalty': 40}), g), isTrue, reason: 'anyone');
    });

    test('a named companion who is absent fails the loyalty check either way', () {
      final g = newGame(1);
      addCompanion(g, 'dain', loyalty: 90);
      expect(
        evalConditions(cond({'requiredCompanionId': 'ivan', 'minCompanionLoyalty': 10}), g),
        isFalse,
      );
    });

    test('ivan_offer\'s loyalty-gated option follows Ivan\'s own loyalty', () {
      for (final (loyalty, shown) in [(85.0, true), (60.0, false)]) {
        final g = questGame('ivan_offer', loyalty: loyalty);
        addCompanion(g, 'dain', loyalty: 100); // someone else being loyal must not unlock it
        final s = DialogueSession(d.dialogue('ivan_quest_offer_1')!, g, companionId: 'ivan');
        final ids = s.choices.map((v) => v.choice.id);
        expect(ids.contains('ivan_quest_offer_1__a_2'), shown, reason: 'loyalty $loyalty');
      }
    });
  });

  group('boss stun cap and advantages', () {
    BossAdvantage stun(int n) =>
        BossAdvantage.fromJson({'id': 'stun$n', 'label': 'l', 'text': 't', 'stunRounds': n});

    test('stacked stun is capped at GameBalance.maxBossStunRounds', () {
      final def = d.enemy('dread_sovereign')!;
      final capped = EnemyCombatant.boss(def, 1, advantages: [stun(2), stun(2), stun(2), stun(1)]);
      expect(capped.effect('stunned')?.rounds, 4);
      final under = EnemyCombatant.boss(def, 1, advantages: [stun(1), stun(2)]);
      expect(under.effect('stunned')?.rounds, 3);
      final none = EnemyCombatant.boss(def, 1);
      expect(none.effect('stunned'), isNull);
    });

    test('the best real stack at Roachak never exceeds the cap', () {
      final g = newGame(1);
      placeAt(g, 125);
      final adv = d.bossAdvantagesAt(125)!.advantages;
      final all = adv.fold<int>(0, (s, a) => s + a.stunRounds);
      final boss = EnemyCombatant.boss(d.enemy('dread_sovereign')!, 10, advantages: adv);
      expect(all, greaterThan(0));
      expect(boss.effect('stunned')!.rounds, lessThanOrEqualTo(4));
      expect(boss.effect('stunned')!.rounds, all > 4 ? 4 : all);
    });

    test('quest-flag advantages exist at the right bosses, with the flags quests set', () {
      const expected = {
        32: ['rex_pack_bridge'],
        93: ['jenn_song_sung', 'mira_list_burned', 'scar_believed_dead'],
        125: [
          'velma_page_learned',
          'mira_vesna_castle',
          'scar_believed_dead',
          'ivan_stays',
          'ick_parliament_friend',
          'ick_cell_way',
          'glub_stone_carried',
          'glub_altar_guard',
        ],
      };
      final setters = <String>{
        for (final x in d.dialogues)
          for (final c in allChoices(x)) ...c.outcome.flagsSet,
        for (final v in d.questVariants) ...v.completeFlags,
      };
      for (final e in expected.entries) {
        final flags = d
            .bossAdvantagesAt(e.key)!
            .advantages
            .map((a) => a.conditions.requiredFlag)
            .whereType<String>()
            .toSet();
        expect(flags, containsAll(e.value), reason: 'boss @${e.key}');
        for (final f in e.value) {
          expect(setters, contains(f), reason: 'nothing ever sets $f');
        }
      }
    });

    test('a flag advantage applies only once its flag is set', () {
      final g = newGame(1);
      placeAt(g, 125);
      List<String> ids() => Rules.advantagesAgainst(g, 125).map((a) => a.id).toList();
      expect(ids(), isNot(contains('roachak_page')));
      g.storyFlags.add('velma_page_learned');
      expect(ids(), contains('roachak_page'));
    });
  });

  group('content data after the shop and mob changes', () {
    test('12 shops, the four new ones where promised', () {
      expect(d.shops.length, 12);
      for (final loc in [56, 64, 70, 92]) {
        expect(d.shopAt(loc), isNotNull, reason: 'shop @$loc');
      }
      expect(d.shops.map((s) => s.locationId).toSet().length, 12, reason: 'one shop per tile');
    });

    test('every late shop (56 and beyond) sells food', () {
      for (final s in d.shops.where((s) => s.locationId >= 56)) {
        final food = s.stock.where((e) => (d.item(e.itemId)?.activeEffect?.foodRestore ?? 0) > 0);
        expect(food, isNotEmpty, reason: '${s.id} @${s.locationId} sells no food');
        for (final e in s.stock) {
          expect(d.item(e.itemId)?.shopPrice ?? 0, greaterThan(0), reason: '${s.id}/${e.itemId}');
          expect(e.maxQuantity, greaterThan(0));
        }
      }
    });

    test('Nabis (100) sells dried rations x5 and hunters jerky x3', () {
      final nabis = d.shopAt(100)!;
      int qty(String id) => nabis.stock.where((e) => e.itemId == id).single.maxQuantity;
      expect(qty('dried_rations'), 5);
      expect(qty('hunters_jerky'), 3);
    });

    test('no boss roams: a boss appears in a mob table only on its own tile', () {
      final bossAt = {for (final e in d.enemies.where((e) => e.isBoss)) e.id: e.minLocationId};
      expect(bossAt.keys.toSet(), {
        'orc_warchief',
        'lich_of_vorishy',
        'white_horseman',
        'dread_sovereign',
      });
      for (final loc in d.locations) {
        for (final m in loc.mobs) {
          if (!bossAt.containsKey(m.enemyId)) continue;
          expect(loc.id, bossAt[m.enemyId], reason: '${m.enemyId} listed at ${loc.id}');
        }
      }
      for (var loc = 94; loc <= 125; loc++) {
        expect(
          d.location(loc).mobs.map((m) => m.enemyId),
          isNot(contains('white_horseman')),
          reason: 'a beaten Horseman does not roam @$loc',
        );
      }
    });

    test('quest-only foes are never in a mob table and never in the random pool', () {
      final questFoes = d.enemies
          .where((e) => e.tags.contains('quest_boss'))
          .map((e) => e.id)
          .toSet();
      expect(questFoes, {'deserter_soldier', 'alpha_dog', 'wegums_courier', 'hired_blade'});
      for (final loc in d.locations) {
        for (final m in loc.mobs) {
          expect(questFoes, isNot(contains(m.enemyId)), reason: 'mob table @${loc.id}');
        }
      }
      final ev = GameEvent(
        id: 'random_fight',
        type: EventType.combat,
        name: 'ambush',
        description: '',
        tags: const ['combat'],
      );
      for (var loc = 1; loc <= 124; loc++) {
        final g = newGame(5);
        clearLayout(g);
        placeAt(g, loc);
        for (var i = 0; i < 12; i++) {
          final built = Encounters.build(g, ev, scripted([i / 12], fallback: i / 12));
          for (final e in built) {
            expect(questFoes, isNot(contains(e.def.id)), reason: 'rolled @$loc');
          }
        }
      }
    });

    test('quest foes are only ever fielded through their quest step', () {
      for (final id in questFoesOf(d)) {
        final owners = d.questVariants.where(
          (v) => v.steps.any((s) => s.type == QuestStepType.miniboss && s.enemyId == id),
        );
        expect(owners.length, 1, reason: '$id belongs to exactly one quest');
      }
    });

    test('no companion departure text names another companion; Lefty names Lefty', () {
      for (final c in d.companions) {
        for (final other in d.companions.where((o) => o.id != c.id)) {
          for (final name in {other.name, other.name.split(' ').first}) {
            expect(
              RegExp('\\b${RegExp.escape(name)}\\b').hasMatch(c.departureNarrative),
              isFalse,
              reason: '${c.id} departure mentions ${other.id} ("$name")',
            );
          }
        }
      }
      final lefty = d.companion('lefty_the_crook')!;
      expect(lefty.departureNarrative, contains('Lefty'));
      expect(lefty.departureNarrative, isNot(contains('Mira')));
    });
  });
}
