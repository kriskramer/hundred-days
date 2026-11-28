import 'dart:math' as math;

import '../data/game_data.dart';
import 'models.dart';
import 'rng.dart';
import 'rules.dart';

/// Companion personal quests.
abstract final class Quests {
  static ActiveQuest? activeFor(GameState g, String companionId) {
    for (final q in g.quests) {
      if (q.companionId == companionId && q.isActive) return q;
    }
    return null;
  }

  /// Quests whose current step can be played at the player's location.
  static List<ActiveQuest> allHere(GameState g) => [
    for (final q in g.quests)
      if (playableHere(g, q)) q,
  ];

  /// Steps open by road position, on any route that passes their range, but
  /// not inside a delve: a cave is not the road.
  static bool playableHere(GameState g, ActiveQuest q) =>
      q.isActive && !Rules.inDelve(g) && (q.step?.coversLocation(Rules.position(g)) ?? false);

  static ActiveQuest? here(GameState g) => allHere(g).firstOrNull;

  static ActiveQuest? byDialogue(GameState g, String dialogueId) {
    for (final q in g.quests) {
      final step = q.step;
      if (!q.isActive || step == null) continue;
      if ((step.type == QuestStepType.dialogue || step.type == QuestStepType.visit) &&
          step.dialogueId == dialogueId) {
        return q;
      }
    }
    return null;
  }

  static String actionLabel(ActiveQuest q) {
    final name = GameData.instance.companion(q.companionId)?.name ?? 'Companion';
    return switch (q.step?.type) {
      QuestStepType.search => 'Search with $name',
      QuestStepType.miniboss => 'Confront: ${q.variant.title}',
      _ => "$name's Quest",
    };
  }

  static void onRecruited(GameState g, String companionId) {
    if (g.quests.any((q) => q.companionId == companionId)) return;
    // Only offer quests whose first window has not already closed.
    final variants = GameData.instance
        .questVariantsFor(companionId)
        .where((v) => v.openAt(Rules.position(g)))
        .toList();
    if (variants.isEmpty) return;
    final roll = nextMulberry32(g.rngState ^ imul32(companionId.length, 0x9e3779b1)).value;
    g.quests.add(ActiveQuest(variants[(roll * variants.length).floor()]));
  }

  static void advance(GameState g, ActiveQuest q) {
    if (!q.isActive) return;
    q.stepIndex++;
    if (q.stepIndex < q.variant.steps.length) return;
    q.status = QuestStatus.completed;
    g.storyFlags.addAll(q.variant.completeFlags);
    final companion = g.companionById(q.companionId);
    companion?.changeLoyalty(q.variant.completeLoyalty);
    if (companion != null) Rules.grantCompanionXp(companion, q.variant.completeCompanionXp);
    if (q.variant.completeMorale != 0) g.changeMorale(q.variant.completeMorale);
  }

  /// Fails the quest and returns the narrative to show.
  static String fail(GameState g, ActiveQuest q) {
    if (!q.isActive) return '';
    q.status = QuestStatus.failed;
    g.storyFlags.add('${q.companionId}_quest_failed');
    if (q.variant.failType == 'companion_departure') {
      g.companions.removeWhere((c) => c.id == q.companionId);
      if (q.variant.failEpilogueFlag != null) g.storyFlags.add(q.variant.failEpilogueFlag!);
    } else {
      g.companionById(q.companionId)?.changeLoyalty(-q.variant.failAmount);
    }
    return q.variant.failNarrative;
  }

  /// Drops the quest of a companion who left the party for other reasons.
  static void onDeparted(GameState g, String companionId) {
    g.quests.removeWhere((q) => q.companionId == companionId && q.isActive);
  }

  /// [previous] and [current] are road positions.
  static List<String> checkDeadlines(GameState g, num previous, num current) {
    if (current <= previous) return const [];
    final out = <String>[];
    for (final q in [...g.quests]) {
      final deadline = q.step?.maxLocationId;
      if (!q.isActive || deadline == null) continue;
      if (current > deadline) {
        final text = fail(g, q);
        if (text.isNotEmpty) out.add(text);
      } else if (previous < deadline - 2 && current >= deadline - 2) {
        final name = GameData.instance.companion(q.companionId)?.name ?? 'Your companion';
        out.add('$name grows restless — the trail is going cold.');
      }
    }
    return out;
  }

  /// Loyalty erodes while the party lingers past the start of a quest step.
  static void applyNeglect(GameState g) {
    for (final q in g.quests) {
      final step = q.step;
      if (!q.isActive || step == null || Rules.position(g) <= step.locationId) continue;
      g.companionById(q.companionId)?.changeLoyalty(-1);
    }
  }

  /// [resolved] is false when the search may simply be tried again.
  static ({bool success, bool resolved, String narrative}) search(
    GameState g,
    ActiveQuest q,
    double roll,
  ) {
    final companion = g.companionById(q.companionId);
    final bonus = (companion?.def.passive.foragingBonus ?? 0) * 0.05;
    final name = companion?.name ?? 'Your companion';
    if (roll < math.min(0.95, 0.55 + bonus)) {
      advance(g, q);
      return (success: true, resolved: true, narrative: '$name finds what you were searching for.');
    }
    if (q.variant.stakes == 'high') {
      final text = fail(g, q);
      return (success: false, resolved: true, narrative: text.isEmpty ? 'The search fails.' : text);
    }
    companion?.changeLoyalty(-q.variant.stepFailLoyalty);
    return (success: false, resolved: false, narrative: 'The search turns up nothing useful.');
  }
}
