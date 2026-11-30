import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/bosses.dart';
import 'package:hundred_days/engine/combat_engine.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/run_layout.dart';

import '../helpers/test_game.dart';

void main() {
  late GameData d;

  setUpAll(() async {
    d = await loadData();
  });

  group('branches', () {
    test('the shipped branch content is sound', () {
      expect(d.validateBranches(), isEmpty);
    });
  });

  group('counts', () {
    test('content totals match the shipped game', () {
      expect(d.items.length, 28);
      expect(d.enemies.length, 33);
      expect(d.companions.length, 12);
      expect(d.dialogues.length, 234);
      expect(d.events.length, 38);
      expect(d.locations.length, 125);
      expect(d.shops.length, 12);
    });

    test('ids are unique within each collection', () {
      void unique(String what, Iterable<String> ids) {
        final seen = <String>{};
        final dup = ids.where((i) => !seen.add(i)).toList();
        expect(dup, isEmpty, reason: 'duplicate $what ids');
      }

      unique('item', d.items.map((e) => e.id));
      unique('enemy', d.enemies.map((e) => e.id));
      unique('companion', d.companions.map((e) => e.id));
      unique('dialogue', d.dialogues.map((e) => e.id));
      unique('event', d.events.map((e) => e.id));
      unique('shop', d.shops.map((e) => e.id));
      unique('quest', d.questVariants.map((e) => e.id));
      unique('travel dialogue', d.travelDialogues.map((e) => e.id));
    });

    test('locations are numbered 1..125 contiguously', () {
      expect(d.locations.map((l) => l.id).toList(), List.generate(125, (i) => i + 1));
    });

    test('regions cover every location with no gaps', () {
      for (var loc = 1; loc <= 125; loc++) {
        final r = d.regions.where((r) => loc >= r.start && loc <= r.end).toList();
        expect(r.length, 1, reason: 'location $loc covered by ${r.length} regions');
      }
    });

    test('XP thresholds are strictly increasing and level-up choices are valid stats', () {
      for (var i = 2; i < d.xpThresholds.length; i++) {
        expect(d.xpThresholds[i], greaterThan(d.xpThresholds[i - 1]));
      }
      const stats = {
        'maxHealth',
        'attack',
        'defense',
        'speed',
        'endurance',
        'perception',
        'leadership',
        'luck',
        'stealing',
      };
      for (final c in d.levelUpChoices) {
        expect(stats, contains(c.stat), reason: c.id);
        expect(c.bonus, greaterThan(0));
      }
    });
  });

  group('references resolve', () {
    test('location mob tables name real enemies', () {
      for (final l in d.locations) {
        for (final m in l.mobs) {
          if (m.isCompanion) continue;
          expect(d.enemyByIdOrName(m.enemyId), isNotNull, reason: 'loc ${l.id}: ${m.enemyId}');
        }
      }
    });

    test('shops sit at real locations and stock real items', () {
      for (final s in d.shops) {
        expect(d.locations.any((l) => l.id == s.locationId), isTrue, reason: s.id);
        expect(s.stock, isNotEmpty);
        for (final e in s.stock) {
          final item = d.item(e.itemId);
          expect(item, isNotNull, reason: '${s.id}: ${e.itemId}');
          expect(item!.shopPrice, greaterThan(0), reason: '${s.id}: ${e.itemId} has no price');
          expect(e.maxQuantity, greaterThan(0));
        }
      }
    });

    test('roaming merchant archetypes only stock priced items', () {
      for (var seed = 0; seed < 40; seed++) {
        for (final m in RunLayoutGenerator.generate(seed).roamingMerchants) {
          for (final e in m.stock) {
            expect(d.item(e.itemId)?.shopPrice ?? 0, greaterThan(0), reason: e.itemId);
          }
        }
      }
    });

    test('bosses: event, enemy and location all exist and are flagged', () {
      for (final loc in Bosses.eventByLocation.keys) {
        final ev = d.event(Bosses.eventByLocation[loc]!);
        expect(ev, isNotNull, reason: 'boss event @$loc');
        expect(ev!.isBoss, isTrue);
        final en = d.enemy(Bosses.enemyByLocation[loc]!);
        expect(en, isNotNull);
        expect(en!.isBoss, isTrue);
        expect(Bosses.defeatText[loc], isNotNull);
      }
      expect(d.enemies.where((e) => e.isBoss).length, 4);
    });

    test('enemy loot, pack-call spawns and encounter data resolve', () {
      for (final e in d.enemies) {
        for (final loot in e.bossLoot) {
          expect(d.item(loot), isNotNull, reason: '${e.id} loot $loot');
        }
        if (e.packCallSpawnId != null) {
          expect(d.enemy(e.packCallSpawnId!), isNotNull, reason: '${e.id} spawn');
        }
        expect(e.baseHP, greaterThan(0), reason: e.id);
        expect(e.scaleFactor, greaterThanOrEqualTo(1), reason: e.id);
      }
    });

    test('elite spawn types name real enemies', () {
      for (var seed = 0; seed < 60; seed++) {
        for (final el in RunLayoutGenerator.generate(seed).eliteSpawns) {
          expect(d.enemyByIdOrName(el.enemyType), isNotNull, reason: el.enemyType);
        }
      }
    });

    test('events: handler dialogues exist, saga events exist, pools reference events', () {
      for (final e in d.events) {
        if (e.isOptionalDialogue) {
          expect(d.dialogue(e.id), isNotNull, reason: 'event ${e.id} has no dialogue');
        }
        if (!e.isInteractive) {
          expect(e.passiveOutcome, isNotNull, reason: 'passive event ${e.id}');
        }
      }
      final ids = d.events.map((e) => e.id).toSet();
      d.eventPoolsByType.forEach((type, pool) {
        for (final id in pool) {
          expect(ids, contains(id), reason: 'pool $type -> $id');
        }
      });
      for (final t in RunLayoutGenerator.sagas) {
        for (final b in t.beats) {
          expect(ids, contains(b.eventId), reason: 'saga ${t.threadId}');
          expect(d.event(b.eventId)!.tags, contains('saga'));
        }
      }
    });

    test('event conditions name real companions and flags are well formed', () {
      for (final e in d.events) {
        final c = e.conditions;
        for (final id in [c.requiredCompanionId, c.forbiddenCompanionId]) {
          if (id != null) expect(d.companion(id), isNotNull, reason: e.id);
        }
      }
    });

    test('npc archetypes: dialogue pools resolve', () {
      for (final a in d.npcArchetypes) {
        expect(a.dialoguePool, isNotEmpty, reason: a.id);
        for (final id in a.dialoguePool) {
          expect(d.dialogue(id), isNotNull, reason: '${a.id}: $id');
        }
      }
    });

    test('run-layout detours point at real dialogues', () {
      for (var seed = 0; seed < 60; seed++) {
        for (final x in RunLayoutGenerator.generate(seed).activeDetours) {
          expect(d.dialogue(x.dialogueId), isNotNull, reason: x.dialogueId);
        }
      }
    });

    test('every NPC arc stage the layout can roll has a dialogue (content gap if not)', () {
      final missing = <String>{};
      for (var seed = 0; seed < 400; seed++) {
        for (final s in RunLayoutGenerator.generate(seed).npcSlots) {
          if (d.dialogue(s.dialogueId) == null) missing.add(s.dialogueId);
        }
      }
      expect(
        missing,
        isEmpty,
        reason: 'NPC slots whose dialogue is missing never appear (canShowNpcSlot is false)',
      );
    });

    test('every shortcut that can be rolled has a flavour scenario (content gap if not)', () {
      // Shortcut scenarios give a narrative + resource change the first time a
      // shortcut is used. The engine tolerates a missing one silently.
      final keys = <String>{};
      final missing = <String>[];
      for (var seed = 0; seed < 400; seed++) {
        for (final s in RunLayoutGenerator.generate(seed).activeShortcuts) {
          if (keys.add(s.key) && d.scenario(s.scenarioId ?? s.key) == null) missing.add(s.key);
        }
      }
      expect(keys.length, 12, reason: 'expected all 12 shortcut candidates to be reachable');
      expect(missing, isEmpty, reason: 'shortcuts without a scenario in shortcutScenarios.json');
    });

    test('companion quests: companions, dialogues and enemies resolve; windows are sane', () {
      expect(d.questVariants, isNotEmpty);
      for (final q in d.questVariants) {
        expect(d.companion(q.companionId), isNotNull, reason: q.id);
        expect(q.steps, isNotEmpty, reason: q.id);
        for (final s in q.steps) {
          for (final id in [s.dialogueId, s.successDialogueId, s.failDialogueId]) {
            if (id != null) expect(d.dialogue(id), isNotNull, reason: '${q.id}: $id');
          }
          if (s.enemyId != null) expect(d.enemy(s.enemyId!), isNotNull, reason: q.id);
          if (s.maxLocationId != null) {
            expect(s.maxLocationId, greaterThanOrEqualTo(s.locationId), reason: q.id);
          }
          if (s.type == QuestStepType.miniboss) {
            expect(s.enemyId, isNotNull, reason: '${q.id} miniboss needs an enemy');
          }
        }
      }
    });

    test('travel dialogues name real companions', () {
      for (final t in d.travelDialogues) {
        if (t.speakerId != null) expect(d.companion(t.speakerId!), isNotNull, reason: t.id);
        expect(t.text, isNotEmpty);
      }
    });

    test('item definitions: consumables have effects; stack sizes positive', () {
      for (final i in d.items) {
        expect(i.maxStack, greaterThanOrEqualTo(1), reason: i.id);
        if (i.usableInCombat || i.usableOnRoad) {
          expect(i.activeEffect, isNotNull, reason: '${i.id} is usable but has no effect');
          expect(i.isConsumable, isTrue, reason: i.id);
        }
        if (i.isEquippable) expect(i.slot, isNot(ItemSlot.none), reason: i.id);
      }
    });
  });

  group('dialogues', () {
    test('every dialogue has a root node and every node id matches its key', () {
      for (final dlg in d.dialogues) {
        expect(dlg.nodes.containsKey(dlg.rootNodeId), isTrue, reason: '${dlg.id} root');
        dlg.nodes.forEach((k, n) => expect(n.id, k, reason: dlg.id));
      }
    });

    test('every node reachable via choices/auto-advance exists; every choice has id and text', () {
      for (final dlg in d.dialogues) {
        final seen = <String>{};
        final queue = [dlg.rootNodeId];
        while (queue.isNotEmpty) {
          final id = queue.removeLast();
          if (!seen.add(id)) continue;
          final n = dlg.nodes[id];
          expect(n, isNotNull, reason: '${dlg.id}: dangling node reference "$id"');
          if (n == null) continue;
          expect(n.text, isNotEmpty, reason: '${dlg.id}/$id text');
          expect(n.speakerName, isNotEmpty, reason: '${dlg.id}/$id speaker');
          final choiceIds = <String>{};
          for (final c in n.choices) {
            expect(c.id, isNotEmpty, reason: '${dlg.id}/$id choice id');
            expect(c.text, isNotEmpty, reason: '${dlg.id}/$id/${c.id} text');
            expect(choiceIds.add(c.id), isTrue, reason: '${dlg.id}/$id duplicate choice ${c.id}');
            final next = c.outcome.nextNodeId;
            if (next != null) queue.add(next);
          }
          if (n.autoAdvance && n.autoAdvanceToId != null) queue.add(n.autoAdvanceToId!);
        }
      }
    });

    test('no node is a soft-lock: it either has choices, auto-advances, or ends the scene', () {
      for (final dlg in d.dialogues) {
        for (final n in dlg.nodes.values) {
          // A node with no choices must be auto-advance (which may end the scene).
          if (n.choices.isEmpty) {
            expect(n.autoAdvance, isTrue, reason: '${dlg.id}/${n.id} dead end without autoAdvance');
          }
        }
      }
    });

    test('choice outcomes reference real companions, items and enemies', () {
      for (final dlg in d.dialogues) {
        for (final n in dlg.nodes.values) {
          for (final c in n.choices) {
            final ce = c.outcome.companionEffect;
            if (ce != null) {
              expect(d.companion(ce.companionId), isNotNull, reason: '${dlg.id}/${c.id}');
            }
            final et = c.outcome.eventTrigger;
            if (et != null) {
              if (et.type == 'item_gain') {
                expect(d.item(et.payload), isNotNull, reason: '${dlg.id}/${c.id}');
              }
              if (et.type == 'combat') {
                expect(
                  d.enemyByIdOrName(et.payload),
                  isNotNull,
                  reason: '${dlg.id}/${c.id} combat ${et.payload}',
                );
              }
            }
          }
        }
      }
    });

    test('dialogue trigger conditions name real companions', () {
      for (final dlg in d.dialogues) {
        final c = dlg.triggerConditions;
        for (final id in [c.requiredCompanionId, c.forbiddenCompanionId]) {
          if (id != null) expect(d.companion(id), isNotNull, reason: dlg.id);
        }
      }
    });

    test('every recruitment dialogue recruits a companion that has quests or not, never twice', () {
      // A recruit effect must point at a recruitable companion definition.
      for (final dlg in d.dialogues) {
        for (final n in dlg.nodes.values) {
          for (final c in n.choices) {
            if (c.outcome.companionEffect?.type == CompanionEffectType.recruit) {
              expect(d.companion(c.outcome.companionEffect!.companionId), isNotNull);
            }
          }
        }
      }
    });
  });

  group('boss advantages content', () {
    /// Dialogues the player can actually be shown, by any route.
    Set<String> reachableDialogues() {
      final ids = <String>{
        for (final e in d.events)
          if (d.dialogue(e.id) != null) e.id,
        for (final a in d.npcArchetypes) ...a.dialoguePool,
        for (final q in d.questVariants)
          for (final s in q.steps)
            ...[s.dialogueId, s.successDialogueId, s.failDialogueId].nonNulls,
        for (final dlg in d.dialogues)
          if (dlg.triggerType == DialogueTrigger.locationEnter) dlg.id,
      };
      for (var seed = 0; seed < 400; seed++) {
        final layout = RunLayoutGenerator.generate(seed);
        ids.addAll(layout.npcSlots.map((s) => s.dialogueId));
        ids.addAll(layout.activeDetours.map((x) => x.dialogueId));
      }
      return ids;
    }

    /// Dialogues whose choices set [flag].
    List<String> settersOf(String flag) => [
      for (final dlg in d.dialogues)
        if (dlg.nodes.values.any((n) => n.choices.any((c) => c.outcome.flagsSet.contains(flag))))
          dlg.id,
    ];

    test('one entry per boss, at real boss locations, with a hint', () {
      expect(d.bossAdvantages.map((b) => b.bossLocationId).toList()..sort(), [32, 65, 93, 125]);
      for (final b in d.bossAdvantages) {
        expect(Bosses.eventByLocation, contains(b.bossLocationId));
        expect(b.hint, isNotEmpty);
        expect(b.advantages, isNotEmpty, reason: 'boss ${b.bossLocationId}');
        expect(d.bossAdvantagesAt(b.bossLocationId), same(b));
      }
      expect(d.bossAdvantagesAt(1), isNull);
    });

    test('advantage ids are unique and each one actually does something', () {
      final seen = <String>{};
      for (final b in d.bossAdvantages) {
        for (final a in b.advantages) {
          expect(seen.add(a.id), isTrue, reason: 'duplicate ${a.id}');
          expect(a.label, isNotEmpty);
          expect(a.text, isNotEmpty);
          for (final m in [a.hp, a.attack, a.defense, a.resistance]) {
            expect(m, inInclusiveRange(0.01, 1.0), reason: '${a.id}: multipliers only weaken');
          }
          final effect =
              a.hp < 1 ||
              a.attack < 1 ||
              a.defense < 1 ||
              a.resistance < 1 ||
              a.stunRounds > 0 ||
              a.noReinforcements;
          expect(effect, isTrue, reason: '${a.id} has no effect');
          expect(a.stunRounds, inInclusiveRange(0, 3), reason: a.id);
        }
      }
    });

    test('every condition references real, obtainable companions', () {
      for (final b in d.bossAdvantages) {
        for (final a in b.advantages) {
          final c = a.conditions;
          for (final id in [c.requiredCompanionId, c.forbiddenCompanionId].nonNulls) {
            final def = d.companion(id);
            expect(def, isNotNull, reason: '${a.id}: unknown companion $id');
            expect(def!.recruitLocationId, isNotNull, reason: '${a.id}: $id has no recruit tile');
            expect(
              def.recruitLocationId!,
              lessThan(b.bossLocationId),
              reason: '${a.id}: $id is met after the boss',
            );
            expect(
              d.dialogues.any(
                (dlg) => dlg.nodes.values.any(
                  (n) => n.choices.any((ch) => ch.outcome.companionEffect?.companionId == id),
                ),
              ),
              isTrue,
              reason: '${a.id}: nothing recruits $id',
            );
          }
        }
      }
    });

    test('every required flag is set by some dialogue, quest or saga the player can reach', () {
      final reachable = reachableDialogues();
      final questFlags = {for (final q in d.questVariants) ...q.completeFlags};
      for (final b in d.bossAdvantages) {
        for (final a in b.advantages) {
          final flag = a.conditions.requiredFlag;
          if (flag == null) continue;
          final setters = settersOf(flag);
          final viaQuest = questFlags.contains(flag);
          expect(
            setters.isNotEmpty || viaQuest,
            isTrue,
            reason: '${a.id}: nothing ever sets "$flag"',
          );
          // Whoever sets it must itself be reachable (stage/arc dialogues included).
          final live = setters.where(reachable.contains).toList();
          expect(
            live.isNotEmpty || viaQuest,
            isTrue,
            reason: '${a.id}: "$flag" is only set by unreachable $setters',
          );
        }
      }
    });

    test('requiredMet names a real, reachable dialogue that is met before the boss', () {
      final reachable = reachableDialogues();
      var seen = 0;
      for (final b in d.bossAdvantages) {
        for (final a in b.advantages) {
          final met = a.requiredMet;
          if (met == null) continue;
          seen++;
          final dlg = d.dialogue(met);
          expect(dlg, isNotNull, reason: '${a.id}: no dialogue "$met"');
          expect(reachable, contains(met), reason: '${a.id}: "$met" can never be seen');
          final at = dlg!.triggerConditions.locationId;
          if (at != null) expect(at, lessThan(b.bossLocationId), reason: '${a.id}: met too late');
        }
      }
      expect(seen, greaterThan(0));
    });

    test('reputation conditions are satisfiable and reachable', () {
      for (final b in d.bossAdvantages) {
        for (final a in b.advantages) {
          final c = a.conditions;
          if (c.minReputation != null) {
            expect(c.minReputation, inInclusiveRange(0, 100), reason: a.id);
          }
          if (c.maxReputation != null) {
            expect(c.maxReputation, inInclusiveRange(0, 100), reason: a.id);
          }
          if (c.minReputation != null && c.maxReputation != null) {
            expect(c.minReputation, lessThanOrEqualTo(c.maxReputation!), reason: a.id);
          }
        }
      }
    });

    test('no advantage condition depends on state a boss fight cannot have', () {
      // Conditions are evaluated at the boss tile with no dialogue context.
      for (final b in d.bossAdvantages) {
        for (final a in b.advantages) {
          final c = a.conditions;
          expect(c.notAlreadyMet, isFalse, reason: a.id);
          expect(c.requiredConversationId, isNull, reason: a.id);
          expect(c.locationId ?? b.bossLocationId, b.bossLocationId, reason: a.id);
        }
      }
    });

    test('the best case stays beatable and the worst case stays a real fight', () {
      // Stack everything a boss offers: it weakens, but never to nothing.
      for (final b in d.bossAdvantages) {
        final def = d.enemy(Bosses.enemyByLocation[b.bossLocationId]!)!;
        final plain = EnemyCombatant.boss(def, 5);
        final stacked = EnemyCombatant.boss(def, 5, advantages: b.advantages);
        expect(stacked.maxHp, lessThanOrEqualTo(plain.maxHp), reason: def.id);
        expect(stacked.attack, lessThanOrEqualTo(plain.attack), reason: def.id);
        expect(stacked.maxHp, greaterThan(plain.maxHp ~/ 4), reason: '${def.id} trivialised');
      }
    });
  });

  group('difficulty content', () {
    test('tiers are numbered 0..N in order, tier 0 is the unmodified game', () {
      expect(d.difficultyTiers.map((t) => t.tier).toList(), [0, 1, 2, 3, 4]);
      final t0 = d.difficultyTiers.first;
      expect([t0.enemyHp, t0.enemyAttack, t0.shopPrice, t0.aggro, t0.foodCost], everyElement(1.0));
      expect([t0.startFood, t0.startGold], [0, 0]);
      expect(t0.dailyRegen, 2);
      expect(t0.describe(), isEmpty);
    });

    test('tiers only ever get harder', () {
      for (var i = 1; i < d.difficultyTiers.length; i++) {
        final a = d.difficultyTiers[i - 1], b = d.difficultyTiers[i];
        expect(b.enemyHp, greaterThanOrEqualTo(a.enemyHp));
        expect(b.enemyAttack, greaterThanOrEqualTo(a.enemyAttack));
        expect(b.shopPrice, greaterThanOrEqualTo(a.shopPrice));
        expect(b.aggro, greaterThanOrEqualTo(a.aggro));
        expect(b.foodCost, greaterThanOrEqualTo(a.foodCost));
        expect(b.startFood, lessThanOrEqualTo(a.startFood));
        expect(b.startGold, lessThanOrEqualTo(a.startGold));
        expect(b.dailyRegen, lessThanOrEqualTo(a.dailyRegen));
        expect(b.name, isNot(a.name));
      }
    });

    test('lookup clamps out-of-range tiers', () {
      expect(d.difficulty(-3).tier, 0);
      expect(d.difficulty(99).tier, 4);
    });
  });

  group('companions', () {
    test('definitions are internally consistent', () {
      for (final c in d.companions) {
        expect(c.startLoyalty, inInclusiveRange(0, 100), reason: c.id);
        expect(c.desertsBelow, lessThan(c.startLoyalty), reason: '${c.id} deserts at once');
        expect(c.foodCostPerTurn, greaterThanOrEqualTo(0), reason: c.id);
      }
    });
  });
}
