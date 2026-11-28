import '../data/game_data.dart';
import 'models.dart';
import 'rules.dart';

/// Shared condition evaluator for events, dialogues and travel dialogue.
///
/// [locationId] overrides the place the player stands on, e.g. while moving.
/// Place checks (`locationId`, `locationIds`, `locationTypes`) use the place;
/// `minLocationId` and `maxLocationId` use the road position (`Rules.position`).
/// [extraFlags] are story flags set earlier in a conversation that has not
/// been committed yet.
bool evalConditions(
  Conditions c,
  GameState g, {
  String? dialogueId,
  String? companionId,
  int? locationId,
  Set<String> extraFlags = const {},
}) {
  final here = Rules.here(g);
  final loc = locationId ?? here;
  final pos = locationId == null || locationId == here ? Rules.position(g) : locationId.toDouble();
  bool hasFlag(String f) => g.storyFlags.contains(f) || extraFlags.contains(f);

  if (c.minDay != null && g.dayNumber < c.minDay!) return false;
  if (c.maxDay != null && g.dayNumber > c.maxDay!) return false;
  if (c.minLocationId != null && pos < c.minLocationId!) return false;
  if (c.maxLocationId != null && pos > c.maxLocationId!) return false;
  if (c.dayRange case final List<int> r) {
    if (g.dayNumber < r[0] || g.dayNumber > r[1]) return false;
  }
  if (c.dayParity != null && (g.dayNumber.isOdd ? 'odd' : 'even') != c.dayParity) return false;
  if (c.locationId != null && loc != c.locationId) return false;
  if (c.locationIds != null && !c.locationIds!.contains(loc)) return false;
  if (c.locationTypes != null && !c.locationTypes!.contains(GameData.instance.location(loc).type)) {
    return false;
  }
  if (c.requiredWeather != null && !c.requiredWeather!.contains(g.weather)) return false;
  if (c.requiredStatusEffects != null && !c.requiredStatusEffects!.every(g.hasStatus)) return false;
  if (c.forbiddenStatusEffects != null && c.forbiddenStatusEffects!.any(g.hasStatus)) return false;

  if (c.minFood != null && g.food < c.minFood!) return false;
  if (c.maxFood != null && g.food > c.maxFood!) return false;
  if (c.minGold != null && g.gold < c.minGold!) return false;

  if (c.minReputation != null && g.reputation < c.minReputation!) return false;
  if (c.maxReputation != null && g.reputation > c.maxReputation!) return false;
  if (c.minMorale != null && g.morale < c.minMorale!) return false;
  if (c.maxMorale != null && g.morale > c.maxMorale!) return false;
  if (c.minPlayerLevel != null && g.level < c.minPlayerLevel!) return false;

  if (c.requiredAnyCompanion && g.companions.isEmpty) return false;
  if (c.requiredCompanionCount != null && g.companions.length < c.requiredCompanionCount!) {
    return false;
  }
  if (c.requiredCompanionId != null && !g.hasCompanion(c.requiredCompanionId!)) return false;
  if (c.requiredCompanionArchetype != null &&
      !g.companions.any((x) => x.def.archetype == c.requiredCompanionArchetype)) {
    return false;
  }
  // Loyalty is the named companion's when there is one, otherwise anyone's.
  final loyal = c.requiredCompanionId == null
      ? g.companions
      : g.companions.where((x) => x.id == c.requiredCompanionId);
  if (c.minCompanionLoyalty != null && !loyal.any((x) => x.loyalty >= c.minCompanionLoyalty!)) {
    return false;
  }
  if (c.maxCompanionLoyalty != null && !loyal.any((x) => x.loyalty <= c.maxCompanionLoyalty!)) {
    return false;
  }
  if (c.forbiddenCompanionId != null && g.hasCompanion(c.forbiddenCompanionId!)) return false;

  if (c.requiredFlag != null && !hasFlag(c.requiredFlag!)) return false;
  if (c.forbiddenFlag != null && hasFlag(c.forbiddenFlag!)) return false;

  if (c.requiredConversationId != null) {
    final id = c.requiredCompanionId ?? companionId;
    final had = id != null
        ? (g.companionById(id)?.conversationsHad.contains(c.requiredConversationId!) ?? false)
        : g.companions.any((x) => x.conversationsHad.contains(c.requiredConversationId!));
    if (!had) return false;
  }

  if (c.notAlreadyMet && dialogueId != null) {
    if (g.firedEventIds.contains('${dialogueId}_loc$loc')) return false;
  }
  return true;
}
