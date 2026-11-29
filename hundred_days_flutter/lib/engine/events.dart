import 'dart:math' as math;

import '../data/game_data.dart';
import 'balance.dart';
import 'conditions.dart';
import 'models.dart';
import 'rules.dart';

abstract final class Events {
  /// Up to two events plus, if there is room, one road NPC.
  static List<GameEvent> sampleForTurn(GameState g, double Function() rng) {
    final data = GameData.instance;
    final location = data.location(Rules.here(g));
    final pool = location.eventPool?.toSet() ?? data.eventPoolsByType[location.type];
    final mitigated = {for (final c in g.companions) ...c.def.passive.eventMitigation};
    final mult = Rules.encounterMultipliers(Rules.position(g));

    final fired = <GameEvent>[];
    for (final e in data.events) {
      // Bosses and saga beats have dedicated triggers.
      if (e.isBoss || e.tags.contains('saga')) continue;
      if (mitigated.contains(e.id)) continue;
      if (!e.repeatable && g.firedEventIds.contains(e.id)) continue;
      // Met earlier as a roaming NPC.
      if (g.storyFlags.contains('${e.id}_stage_1_done')) continue;
      if (!evalConditions(e.conditions, g)) continue;
      if (pool != null && e.conditions.locationTypes != null && !pool.contains(e.id)) continue;
      // Interactive dialogue events need a dialogue to show.
      if (e.isOptionalDialogue && data.dialogue(e.id) == null) continue;

      var p = e.conditions.probability;
      if (e.isCombat) {
        p *= Rules.combatChanceMult(g);
      } else if (e.type == EventType.npcEncounter || e.tags.contains('npc_encounter')) {
        p *= mult.npc;
      }
      if (e.id == 'find_hidden_stash' && Rules.revealsHidden(g)) {
        p *= GameBalance.revealCacheMultiplier;
      }
      if (rng() < math.min(1.0, p)) {
        fired.add(e);
        if (fired.length >= 2) break;
      }
    }
    if (fired.length < 2) {
      final npc = sampleNpc(g, rng);
      if (npc != null) fired.add(npc);
    }
    return fired;
  }

  static GameEvent? sampleNpc(GameState g, double Function() rng) {
    final data = GameData.instance;
    final pos = Rules.position(g);
    final list = data.npcArchetypes.where((a) => pos >= a.start && pos <= a.end).toList();
    for (var i = list.length - 1; i > 0; i--) {
      final j = (rng() * (i + 1)).floor();
      final t = list[i];
      list[i] = list[j];
      list[j] = t;
    }
    final mult = Rules.encounterMultipliers(pos).npc;
    for (final a in list) {
      if (rng() > a.baseProbability * mult || a.dialoguePool.isEmpty) continue;
      final start = (rng() * a.dialoguePool.length).floor();
      for (var i = 0; i < a.dialoguePool.length; i++) {
        final id = a.dialoguePool[(start + i) % a.dialoguePool.length];
        final d = data.dialogue(id);
        if (d == null) continue;
        if (!d.repeatable && g.firedEventIds.contains(id)) continue;
        if (!evalConditions(d.triggerConditions, g, dialogueId: id)) continue;
        return GameEvent(
          id: id,
          type: EventType.npcEncounter,
          name: a.name,
          description: 'You encounter a ${a.name.toLowerCase()} on the road.',
          handlerId: 'dialogue_handler',
          repeatable: true,
          tags: ['npc_encounter', ...a.tags],
        );
      }
    }
    return null;
  }

  static StatDelta passiveDelta(GameState g, GameEvent e, PassiveOutcome o) => StatDelta(
    'event:${e.id}',
    food: o.food,
    gold: o.gold > 0 ? (o.gold * Rules.goldFindMultiplier(g)).floor() : o.gold,
    health: o.health,
    morale: o.morale,
    statusEffectsAdded: o.statusEffectsAdded,
    statusEffectsRemoved: o.statusEffectsRemoved,
    weatherOverride: o.weatherOverride,
    narrative: o.narrativeText,
  );
}
