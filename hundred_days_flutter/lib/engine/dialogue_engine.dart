import '../data/game_data.dart';
import 'conditions.dart';
import 'models.dart';

class VisibleChoice {
  VisibleChoice(this.choice, this.blockedReason);
  final DialogueChoice choice;

  /// Non-null when the player cannot pay for this choice.
  final String? blockedReason;
  bool get enabled => blockedReason == null;
}

/// Runs a single conversation. Nothing is applied to the game until the
/// conversation ends and the caller commits [outcome].
class DialogueSession {
  DialogueSession(this.dialogue, this.game, {this.companionId})
    : outcome = DialogueOutcome(dialogue.id) {
    _goTo(dialogue.rootNodeId);
  }

  final Dialogue dialogue;
  final GameState game;
  final String? companionId;
  final DialogueOutcome outcome;

  DialogueNode? node;
  bool isComplete = false;

  /// Result text of the last choice, shown alongside the next line.
  String? lastOutcomeText;

  List<VisibleChoice> get choices {
    final n = node;
    if (n == null || isComplete) return const [];
    return [
      for (final c in n.choices)
        if (c.conditions == null ||
            evalConditions(
              c.conditions!,
              game,
              dialogueId: dialogue.id,
              companionId: companionId,
              extraFlags: outcome.flagsSet,
            ))
          VisibleChoice(c, _blocked(c)),
    ];
  }

  String? _blocked(DialogueChoice c) {
    final effect = c.outcome.companionEffect;
    if (effect != null && effect.type == CompanionEffectType.recruit) {
      final reason = GameData.instance
          .companion(effect.companionId)
          ?.recruitBlocked(game.reputation);
      if (reason != null) return reason;
    }
    if (c.outcome.gold < 0 && game.gold + outcome.gold + c.outcome.gold < 0) {
      return 'Needs ${-c.outcome.gold} gold';
    }
    if (c.outcome.food < 0 && game.food + outcome.food + c.outcome.food < 0) {
      return 'Needs ${fmtNum(-c.outcome.food)} food';
    }
    return null;
  }

  /// True when the player can only continue: auto-advance nodes, and nodes
  /// whose every choice is hidden or unaffordable (prevents soft-locks).
  bool get canContinue => !isComplete && choices.every((c) => !c.enabled);

  void choose(DialogueChoice choice) {
    if (isComplete) return;
    outcome.add(choice.outcome);
    lastOutcomeText = choice.outcome.outcomeText;
    final next = choice.outcome.nextNodeId;
    if (next == null) {
      isComplete = true;
    } else {
      _goTo(next);
    }
  }

  void advance() {
    if (isComplete) return;
    lastOutcomeText = null;
    final next = node?.autoAdvance == true ? node?.autoAdvanceToId : null;
    if (next == null) {
      isComplete = true;
    } else {
      _goTo(next);
    }
  }

  void _goTo(String id) {
    final n = dialogue.nodes[id];
    if (n == null) {
      isComplete = true;
      return;
    }
    node = n;
  }
}

abstract final class Dialogues {
  static Dialogue? get(String id) => GameData.instance.dialogue(id);

  static bool canSteal(String id) => get(id)?.canSteal ?? true;

  static String displayName(String id) {
    final d = get(id);
    if (d == null) return titleCase(id);
    if (d.displayName != null) return d.displayName!;
    final root = d.nodes[d.rootNodeId];
    if (root != null && root.speakerName != 'Narrator') return root.speakerName;
    return d.title.split(',').first;
  }

  static bool _recruitsExisting(Dialogue d, GameState g) {
    if (g.companions.isEmpty) return false;
    return d.nodes.values.any(
      (n) => n.choices.any((c) {
        final e = c.outcome.companionEffect;
        return e != null && e.type == CompanionEffectType.recruit && g.hasCompanion(e.companionId);
      }),
    );
  }

  static Dialogue? forLocation(GameState g) {
    for (final d in GameData.instance.dialogues) {
      if (d.triggerType != DialogueTrigger.locationEnter) continue;
      if (!evalConditions(d.triggerConditions, g, dialogueId: d.id)) continue;
      if (_recruitsExisting(d, g)) continue;
      return d;
    }
    return null;
  }

  /// Next thing a companion wants to say: serialised chapters, then one-off
  /// contextual lines, then repeatable chatter. Quest scenes are started from
  /// the road instead.
  static Dialogue? forCompanion(String companionId, GameState g) {
    final companion = g.companionById(companionId);
    if (companion == null) return null;
    final candidates = [
      for (final d in GameData.instance.dialogues)
        if (d.triggerType == DialogueTrigger.playerInitiated &&
            d.tags.contains(companionId) &&
            !d.tags.contains('companion_quest') &&
            (d.repeatable || !companion.conversationsHad.contains(d.id)) &&
            evalConditions(d.triggerConditions, g, dialogueId: d.id, companionId: companionId))
          d,
    ];
    final serial = candidates.where((d) => !d.repeatable && d.chapterOrder != null).toList()
      ..sort((a, b) => a.chapterOrder!.compareTo(b.chapterOrder!));
    if (serial.isNotEmpty) return serial.first;
    for (final d in candidates) {
      if (!d.repeatable) return d;
    }
    return candidates.isEmpty ? null : candidates.first;
  }

  static Dialogue? forShop(GameState g) {
    for (final d in GameData.instance.dialogues) {
      if (d.triggerType != DialogueTrigger.playerInitiated) continue;
      if (!d.tags.contains('shopkeeper')) continue;
      if (!d.repeatable && g.firedEventIds.contains(d.id)) continue;
      if (evalConditions(d.triggerConditions, g, dialogueId: d.id)) return d;
    }
    return null;
  }

  static Dialogue? forInn(GameState g) {
    for (final d in GameData.instance.dialogues) {
      if (d.triggerType != DialogueTrigger.playerInitiated &&
          d.triggerType != DialogueTrigger.eventFired) {
        continue;
      }
      if (!d.tags.contains('rumor') && !d.tags.contains('town')) continue;
      if (!d.repeatable && g.firedEventIds.contains(d.id)) continue;
      if (evalConditions(d.triggerConditions, g, dialogueId: d.id)) return d;
    }
    return null;
  }
}
