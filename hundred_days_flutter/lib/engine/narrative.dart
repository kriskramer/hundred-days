import 'dart:math' as math;

import '../data/game_data.dart';
import 'balance.dart';
import 'bosses.dart';
import 'conditions.dart';
import 'models.dart';
import 'rules.dart';
import 'run_layout.dart';

abstract final class Narrative {
  static const _epilogueLines = <String, String>{
    'dain_quest_complete':
        'Dain found closure on the road — and chose to stand with you at the end.',
    'dain_quest_failed_departed':
        'Dain left to hunt the deserter alone. You heard later he caught his quarry, but never rejoined your march.',
    'coron_arc_complete': "Coron's blessing followed you through the darkest miles.",
    'helped_wounded_stranger':
        'The stranger you helped sent word ahead — allies remembered your mercy.',
    'wounded_stranger_ignored':
        'Some on the road still whisper about the traveler who passed a dying man.',
    'detour_marsh_abbey':
        'The abbey ruins haunt your memory — a detour that cost time but spared your conscience.',
    'detour_refugee_trail': 'The refugee trail taught you what the main road hides.',
    'saga_courier_complete':
        "The missing courier's satchel reached its destination because of you.",
    'saga_lights_complete':
        'You never solved the strange lights in the marsh — but you survived them.',
  };

  static String epilogue(GameState g) {
    final region = Rules.region(g).name;
    final left = Rules.locationsToEnd(g);
    final frame = switch (g.outcome) {
      RunOutcome.victory =>
        'On day ${g.dayNumber}, you reached Roachak and broke his hold on the world.',
      RunOutcome.defeat => 'Your journey ended in $region on day ${g.dayNumber}.',
      RunOutcome.timeout =>
        'The last day found you at ${GameData.instance.location(Rules.here(g)).name} — $left ${left == 1 ? 'mile' : 'miles'} short.',
      _ => 'The road claimed your journey at $region, day ${g.dayNumber}.',
    };

    // Companion quest endings first; flag lines for quests with their own
    // epilogue would repeat the same beat.
    final questLines = [
      for (final q in g.quests)
        if (q.status == QuestStatus.completed && q.variant.epilogueComplete != null)
          q.variant.epilogueComplete!
        else if (q.status == QuestStatus.failed && q.variant.epilogueFailedDeparted != null)
          q.variant.epilogueFailedDeparted!,
    ];
    final coveredFlags = {
      for (final q in g.quests) ...{...q.variant.completeFlags, q.variant.failEpilogueFlag},
    };
    final highlights = [
      ...questLines,
      for (final e in _epilogueLines.entries)
        if (g.storyFlags.contains(e.key) && !coveredFlags.contains(e.key)) e.value,
    ];
    final party = g.companions.isEmpty
        ? 'You walked the final miles alone.'
        : 'Those who walked with you: ${g.companions.map((c) => c.name).join(', ')}.';
    final n = g.usedShortcutKeys.length;
    final route = n > 0
        ? 'You took $n hidden path${n == 1 ? '' : 's'} others might have missed.'
        : '';
    return [frame, ...highlights.take(3), party, route].where((s) => s.isNotEmpty).join(' ');
  }

  static bool canShowNpcSlot(GameState g, NpcSlot slot) {
    if (g.firedEventIds.contains(slot.firedKey)) return false;
    if (g.hasCompanion(slot.npcEventId)) return false;
    if (GameData.instance.dialogue(slot.dialogueId) == null) return false;
    bool done(int stage) => g.storyFlags.contains('${slot.npcEventId}_stage_${stage}_done');
    // Already met through a road event.
    if (done(slot.arcStage)) return false;
    if (slot.arcStage <= 1) return true;
    return done(slot.arcStage - 1);
  }

  static ({String id, String text})? pickTownRumor(GameState g, double roll) {
    final pos = Rules.position(g);
    bool ahead(int? loc, String rumorId) =>
        loc != null &&
        loc > pos &&
        loc - pos <= GameBalance.rumorRange &&
        !g.revealedRumorIds.contains(rumorId);
    final candidates = <({String id, String text})>[
      for (final s in g.runLayout.activeShortcuts)
        if (!g.revealedRumorIds.contains(s.rumorId) && pos < s.from)
          (
            id: s.rumorId,
            text:
                'At the inn, they whisper about "${s.label}" — somewhere near '
                'location ${s.from}. Now you know where to look.',
          ),
      for (final d in g.runLayout.activeDetours)
        if (!g.revealedRumorIds.contains('rumor_detour_${d.threadId}') && pos < d.forkAt)
          (id: 'rumor_detour_${d.threadId}', text: d.rumor),
      for (final c in GameData.instance.companions)
        if (c.recruitRumor != null &&
            !g.hasCompanion(c.id) &&
            ahead(c.recruitLocationId, c.rumorId))
          (id: c.rumorId, text: c.recruitRumor!),
      for (final b in GameData.instance.bossAdvantages)
        if (ahead(b.bossLocationId, b.rumorId)) (id: b.rumorId, text: b.hint),
    ];
    if (candidates.isEmpty) return null;
    return candidates[math.min((roll * candidates.length).floor(), candidates.length - 1)];
  }

  static String? sampleSagaEventId(GameState g, double roll) {
    // Saga beats belong to the main road.
    if (roll > 0.35 || Rules.onBranch(g)) return null;
    for (final thread in RunLayoutGenerator.sagas) {
      if (!g.runLayout.sagaThreadIds.contains(thread.threadId)) continue;
      for (final b in thread.beats) {
        if (g.locationId < b.minLoc || g.locationId > b.maxLoc) continue;
        if (b.requiredFlag != null && !g.storyFlags.contains(b.requiredFlag)) continue;
        if (g.firedEventIds.contains(b.eventId)) continue;
        return b.eventId;
      }
    }
    return null;
  }

  // ── Travel chatter ──

  static const _baseChance = 0.08;
  static const _maxChance = 0.25;

  /// [loc] is the place arrived at.
  static double travelDialogueChance(GameState g, int loc) {
    final location = GameData.instance.location(loc);
    var chance = _baseChance;
    if (g.companions.isNotEmpty) chance += 0.01;
    if (g.morale <= 35 || g.morale >= 80) chance += 0.04;
    if (g.reputation <= 25 || g.reputation >= 75) chance += 0.03;
    if (g.companions.any((c) => c.loyalty <= c.def.complainsBelow + 5)) chance += 0.07;
    if (location.isTown || location.type == 'settlement') chance += 0.03;
    final pos = loc == Rules.here(g) ? Rules.position(g) : loc;
    return math.min(_maxChance, chance * Rules.encounterMultipliers(pos).npc);
  }

  static TravelDialogue? sampleTravelDialogue(
    GameState g,
    int loc,
    double gateRoll,
    double pickRoll,
  ) {
    if (Bosses.isBlocked(loc, g.clearedLocations)) return null;
    final location = GameData.instance.location(loc);
    if (location.hostileMobs.isNotEmpty && !g.clearedLocations.contains(loc)) return null;

    final history = g.turnHistory;
    final recent6 = history.reversed.take(6).map((t) => t.travelDialogue).nonNulls.toList();
    final recent2 = history.reversed.take(2).map((t) => t.travelDialogue).nonNulls.toList();
    final candidates = <(TravelDialogue, double)>[];
    for (final e in GameData.instance.travelDialogues) {
      final cond = e.conditions;
      if (!evalConditions(cond, g, locationId: loc)) continue;
      if (!e.repeatable && history.any((t) => t.travelDialogue?.sourceId == e.id)) continue;
      if (e.isNpc) {
        if (recent6.any((t) => t.id == e.id)) continue;
        candidates.add((
          TravelDialogue(
            id: e.id,
            sourceId: e.id,
            speakerName: e.speakerName ?? 'Traveler',
            text: e.text,
          ),
          e.weight,
        ));
        continue;
      }
      for (final c in g.companions) {
        if (e.speakerId != null && e.speakerId != c.id) continue;
        if (e.speakerArchetype != null && e.speakerArchetype != c.def.archetype) continue;
        if (cond.minCompanionLoyalty != null && c.loyalty < cond.minCompanionLoyalty!) continue;
        if (cond.maxCompanionLoyalty != null && c.loyalty > cond.maxCompanionLoyalty!) continue;
        if (cond.requiredCompanionArchetype != null &&
            cond.requiredCompanionArchetype != c.def.archetype) {
          continue;
        }
        final id = '${e.id}:${c.id}';
        if (recent2.any((t) => t.speakerId == c.id) || recent6.any((t) => t.id == id)) continue;
        candidates.add((
          TravelDialogue(
            id: id,
            sourceId: e.id,
            speakerName: c.name,
            speakerId: c.id,
            text: c.def.archetype == CompanionArchetype.animal ? '${c.name} ${e.text}' : e.text,
          ),
          e.weight,
        ));
      }
    }
    if (candidates.isEmpty || gateRoll >= travelDialogueChance(g, loc)) return null;
    var cursor = pickRoll * candidates.fold(0.0, (s, c) => s + c.$2);
    for (final (entry, weight) in candidates) {
      cursor -= weight;
      if (cursor <= 0) return entry;
    }
    return candidates.last.$1;
  }
}
