/// Shared enums and models. Definitions (immutable content) come from the JSON
/// files in assets/data; runtime state is mutable and owned by the engines.
library;

import 'dart:math' as math;

import 'balance.dart';

typedef Json = Map<String, dynamic>;

T _enumFromId<T>(List<T> values, String Function(T) id, Object? raw, T fallback) {
  for (final v in values) {
    if (id(v) == raw) return v;
  }
  return fallback;
}

double _d(Object? v, [double fallback = 0]) => v is num ? v.toDouble() : fallback;
double? _dn(Object? v) => v is num ? v.toDouble() : null;
int _i(Object? v, [int fallback = 0]) => v is num ? v.toInt() : fallback;
int? _in(Object? v) => v is num ? v.toInt() : null;
List<String> _sl(Object? v) => v is List ? v.map((e) => e.toString()).toList() : <String>[];
List<String>? _sln(Object? v) => v is List ? v.map((e) => e.toString()).toList() : null;
Json _m(Object? v) => v is Map ? v.cast<String, dynamic>() : <String, dynamic>{};
List<Json> _ml(Object? v) => v is List ? v.map(_m).toList() : <Json>[];

// ───────────────────────── Enums ─────────────────────────

enum WeatherType {
  severe('Severe Storm'),
  poor('Poor Weather'),
  neutral('Overcast'),
  good('Good Weather'),
  ideal('Ideal Conditions');

  const WeatherType(this.label);
  final String label;
  static WeatherType from(Object? raw) =>
      _enumFromId(values, (v) => v.name, raw, WeatherType.neutral);
}

enum PlayerAction {
  move('Travelled'),
  hunt('Foraged'),
  rest('Rested'),
  trade('Traded'),
  rally('Rallied'),
  camp('Made Camp'),
  steal('Stole'),
  talk('Spoke'),
  fight('Fought');

  const PlayerAction(this.label);
  final String label;
  static PlayerAction from(Object? raw) =>
      _enumFromId(values, (v) => v.name, raw, PlayerAction.camp);
}

enum MoraleTier {
  inspired,
  steady,
  weary,
  desperate,
  broken;

  static MoraleTier of(double value) {
    if (value >= 85) return inspired;
    if (value >= 65) return steady;
    if (value >= 40) return weary;
    if (value >= 20) return desperate;
    return broken;
  }
}

enum ReputationTier {
  legendaryHero,
  honorable,
  neutral,
  disreputable,
  infamous;

  static ReputationTier of(double value) {
    if (value >= 85) return legendaryHero;
    if (value >= 65) return honorable;
    if (value >= 40) return neutral;
    if (value >= 20) return disreputable;
    return infamous;
  }
}

enum CompanionArchetype {
  warrior,
  scout,
  healer,
  rogue,
  sage,
  bard,
  mercenary,
  animal;

  static CompanionArchetype from(Object? raw) =>
      _enumFromId(values, (v) => v.name, raw, CompanionArchetype.warrior);
}

enum TurnPhase {
  validating,
  awaitingAction,
  resolvingAction,
  samplingEvents,
  resolvingEvents,
  awaitingPlayer,
  updatingStats,
  checkingLevelUp,
  awaitingLevelUp,
  checkingWinLoss,
  cleanup,
}

enum EventType {
  weatherChange('weather_change'),
  resourceFind('resource_find'),
  resourceLoss('resource_loss'),
  statusGain('status_gain'),
  moraleShift('morale_shift'),
  combat('combat'),
  dialogue('dialogue'),
  moralChoice('moral_choice'),
  companionMeet('companion_meet'),
  bossEncounter('boss_encounter'),
  npcEncounter('npc_encounter');

  const EventType(this.id);
  final String id;
  static EventType from(Object? raw) => _enumFromId(values, (v) => v.id, raw, EventType.dialogue);
}

enum ItemCategory {
  consumable('consumable'),
  weapon('weapon'),
  armor('armor'),
  gear('gear'),
  trinket('trinket'),
  questItem('quest_item');

  const ItemCategory(this.id);
  final String id;
  static ItemCategory from(Object? raw) => _enumFromId(values, (v) => v.id, raw, ItemCategory.gear);
}

enum ItemSlot {
  hand('Hand'),
  body('Body'),
  back('Back'),
  neck('Neck'),
  finger('Finger'),
  none('Consumable');

  const ItemSlot(this.label);
  final String label;
  static ItemSlot from(Object? raw) => _enumFromId(values, (v) => v.name, raw, ItemSlot.none);
}

enum Rarity {
  common(0xFF888780, 0xFFE8E8E0),
  uncommon(0xFF4A7C59, 0xFFE0E8E0),
  rare(0xFF2A4A8A, 0xFFE0E0F0),
  unique(0xFFB8860B, 0xFFF5E8C0);

  const Rarity(this.color, this.background);
  final int color;
  final int background;
  static Rarity from(Object? raw) => _enumFromId(values, (v) => v.name, raw, Rarity.common);
}

enum EnemyBehavior {
  aggressive('Aggro', 'Attacks every round without hesitation.'),
  opportunist('Opp.', 'Targets the weakest party member and flees when badly hurt.'),
  defensive('Def.', 'Fights cautiously behind a solid guard.'),
  pack('Pack', 'May call additional enemies into the fight.'),
  undead('Undead', 'Cannot be reasoned with.'),
  spectral('Spectral', 'Resists physical damage.');

  const EnemyBehavior(this.label, this.description);
  final String label;
  final String description;
  static EnemyBehavior from(Object? raw) =>
      _enumFromId(values, (v) => v.name, raw, EnemyBehavior.aggressive);
}

enum SpecialEffect {
  stealFood('steal_food'),
  stealGold('steal_gold'),
  moraleDamage('morale_damage'),
  stun('stun'),
  drainHealth('drain_health'),
  packCall('pack_call'),
  terrify('terrify');

  const SpecialEffect(this.id);
  final String id;
  static SpecialEffect? from(Object? raw) {
    for (final v in values) {
      if (v.id == raw) return v;
    }
    return null;
  }
}

enum ChoiceTone {
  heroic('Heroic', 0xFF4A8A5A),
  pragmatic('Pragmatic', 0xFF6B7C6E),
  cunning('Cunning', 0xFFB8860B),
  intimidating('Intimidating', 0xFFB04A20),
  villainous('Villainous', 0xFF8B1A1A),
  curious('Curious', 0xFF2A5A8A),
  humorous('Humorous', 0xFF8A5A2A);

  const ChoiceTone(this.label, this.color);
  final String label;
  final int color;
  static ChoiceTone from(Object? raw) =>
      _enumFromId(values, (v) => v.name, raw, ChoiceTone.pragmatic);
}

enum DialogueTrigger {
  locationEnter('location_enter'),
  eventFired('event_fired'),
  playerInitiated('player_initiated'),
  companionTrigger('companion_trigger'),
  combatPrecursor('combat_precursor');

  const DialogueTrigger(this.id);
  final String id;
  static DialogueTrigger from(Object? raw) =>
      _enumFromId(values, (v) => v.id, raw, DialogueTrigger.playerInitiated);
}

enum RunOutcome {
  victory,
  defeat,
  timeout,
  abandoned;

  static RunOutcome? from(Object? raw) {
    for (final v in values) {
      if (v.name == raw) return v;
    }
    return null;
  }
}

enum CombatOutcome { victory, defeat, fled, negotiated }

// ───────────────────────── Conditions ─────────────────────────

/// Unified condition set used by events, dialogues and travel dialogue.
class Conditions {
  Conditions.fromJson(Json j)
    : minDay = _in(j['minDay']),
      maxDay = _in(j['maxDay']),
      minLocationId = _in(j['minLocationId']),
      maxLocationId = _in(j['maxLocationId']),
      requiredWeather = (j['requiredWeather'] as List?)?.map(WeatherType.from).toSet(),
      requiredStatusEffects = _sln(j['requiredStatusEffects']),
      forbiddenStatusEffects = _sln(j['forbiddenStatusEffects']),
      minFood = _dn(j['minFood']),
      maxFood = _dn(j['maxFood']),
      locationTypes = _sln(j['locationTypes']),
      minReputation = _dn(j['minReputation']),
      maxReputation = _dn(j['maxReputation']),
      minMorale = _dn(j['minMorale']),
      maxMorale = _dn(j['maxMorale']),
      minPlayerLevel = _in(j['minPlayerLevel']),
      requiredAnyCompanion = j['requiredAnyCompanion'] == true,
      requiredCompanionCount = _in(j['requiredCompanionCount']),
      requiredCompanionId = j['requiredCompanionId'] as String?,
      requiredCompanionArchetype = j['requiredCompanionArchetype'] == null
          ? null
          : CompanionArchetype.from(j['requiredCompanionArchetype']),
      minCompanionLoyalty = _dn(j['minCompanionLoyalty']),
      maxCompanionLoyalty = _dn(j['maxCompanionLoyalty']),
      forbiddenCompanionId = j['forbiddenCompanionId'] as String?,
      minGold = _dn(j['minGold']),
      locationId = _in(j['locationId']),
      locationIds = (j['locationIds'] as List?)?.map((e) => _i(e)).toSet(),
      dayRange = (j['dayRange'] as List?)?.map((e) => _i(e)).toList(),
      notAlreadyMet = j['notAlreadyMet'] == true,
      dayParity = j['dayParity'] as String?,
      requiredFlag = j['requiredFlag'] as String?,
      forbiddenFlag = j['forbiddenFlag'] as String?,
      requiredConversationId = j['requiredConversationId'] as String?,
      probability = _d(j['probability'], 1);

  Conditions.always() : this.fromJson(const {});

  final int? minDay, maxDay, minLocationId, maxLocationId;
  final Set<WeatherType>? requiredWeather;
  final List<String>? requiredStatusEffects, forbiddenStatusEffects;
  final double? minFood, maxFood, minGold;
  final List<String>? locationTypes;
  final double? minReputation, maxReputation, minMorale, maxMorale;
  final int? minPlayerLevel, requiredCompanionCount;
  final bool requiredAnyCompanion, notAlreadyMet;

  /// 'odd' or 'even'; for people who keep alternate days.
  final String? dayParity;
  final String? requiredCompanionId, forbiddenCompanionId;
  final CompanionArchetype? requiredCompanionArchetype;
  final double? minCompanionLoyalty, maxCompanionLoyalty;
  final int? locationId;
  final Set<int>? locationIds;
  final List<int>? dayRange;
  final String? requiredFlag, forbiddenFlag, requiredConversationId;
  final double probability;
}

// ───────────────────────── Locations ─────────────────────────

class MobEncounter {
  MobEncounter.fromJson(Json j)
    : enemyId = j['enemyId'] as String,
      aggroPct = _d(j['aggroPct']),
      isCompanion = j['isCompanion'] == true;
  final String enemyId;
  final double aggroPct;
  final bool isCompanion;
}

class Location {
  Location.fromJson(Json j)
    : id = _i(j['id']),
      name = j['name'] as String,
      type = j['type'] as String,
      isTown = j['isTown'] == true,
      hasShop = j['hasShop'] == true,
      mobs = _ml(j['mobs']).map(MobEncounter.fromJson).toList(),
      canSteal = _m(j['actions'])['canSteal'] == true,
      huntYield = _dn(_m(j['actions'])['huntYield']),
      restQuality = _dn(_m(j['actions'])['restQuality']),
      bossLevel = _in(j['bossLevel']),
      locationText = (j['locationText'] as String?) ?? '',
      randomTexts = _sl(j['randomTexts']),
      eventPool = _sln(j['eventPool']),
      branchId = j['branchId'] as String?;

  final int id;
  final String name, type;

  /// Set on the locations of a branch route or cave (see [Branch]).
  final String? branchId;
  final bool isTown, hasShop, canSteal;
  final List<MobEncounter> mobs;
  final double? huntYield, restQuality;
  final int? bossLevel;
  final String locationText;
  final List<String> randomTexts;
  final List<String>? eventPool;

  Iterable<MobEncounter> get hostileMobs => mobs.where((m) => m.aggroPct > 0 && !m.isCompanion);
}

enum BranchKind {
  /// A required choice between the main road and a second route.
  split,

  /// An optional, harder road beside the main road.
  side,

  /// A cave: a through-cave comes out further on, a delve where it went in.
  cave;

  static BranchKind from(Object? v) => values.firstWhere((e) => e.name == v, orElse: () => side);
}

enum MarchRule {
  /// The main road's rules.
  normal,

  /// Forced marches cost more food, fatigue and morale, and are never lucky.
  hard,

  /// No forced march: one location a day.
  none;

  static MarchRule from(Object? v) => values.firstWhere((e) => e.name == v, orElse: () => normal);
}

/// A second way through a stretch of road. While on it, the party stands on
/// [locations] one step at a time and `GameState.locationId` stays at [forkAt].
class Branch {
  Branch.fromJson(Json j)
    : id = j['id'] as String,
      kind = BranchKind.from(j['kind']),
      name = j['name'] as String,
      forkAt = _i(j['forkAt']),
      rejoinAt = _i(j['rejoinAt']),
      locations = [for (final v in j['locations'] as List) _i(v)],
      march = MarchRule.from(j['march']),
      mainRoadMarch = MarchRule.from(_m(j['mainRoad'])['march']),
      rumor = j['rumor'] as String?,
      entryScene = j['entryScene'] as String?,
      exitScene = j['exitScene'] as String?,
      rewards = BranchRewards.fromJson(BranchKind.from(j['kind']), _m(j['rewards'])),
      guardianId = _m(j['guardian'])['enemyId'] as String?,
      guardianAt =
          _in(_m(j['guardian'])['at']) ?? (j['locations'] as List).map((v) => _i(v)).lastOrNull,
      prizeGold = _in(_m(j['guardian'])['prizeGold']);

  final String id, name;
  final BranchKind kind;
  final int forkAt, rejoinAt;
  final List<int> locations;

  /// March rule on the branch itself.
  final MarchRule march;

  /// For a split: the march rule on main-road positions forkAt..rejoinAt-1.
  final MarchRule mainRoadMarch;
  final String? rumor, entryScene, exitScene;
  final BranchRewards rewards;

  /// A guardian at [guardianAt] (the last location unless set). Beating it
  /// pays a prize: a loot roll one tier up, plus gold.
  final String? guardianId;
  final int? guardianAt;
  final int? prizeGold;

  int get length => locations.length;

  /// A cave that comes back out where it went in.
  bool get isDelve => rejoinAt == forkAt;

  /// Whether the two branches cover any of the same road. A delve covers
  /// only its mouth.
  bool overlaps(Branch o) {
    final lo = math.max(forkAt, o.forkAt);
    final hi = math.min(rejoinAt, o.rejoinAt);
    if (lo < hi) return true;
    if (lo > hi) return false;
    // Touching at one point: a clash only if a delve sits strictly inside the
    // other branch, or both fork at the same place. A delve at another
    // branch's rejoin can be taken after it.
    bool inside(Branch d, Branch b) => d.isDelve && d.forkAt > b.forkAt && d.forkAt < b.rejoinAt;
    return inside(this, o) || inside(o, this) || forkAt == o.forkAt;
  }
}

/// What a harder route pays (PLAN_BRANCH_ROUTES section 5). Defaults by kind;
/// a branch's `rewards` object overrides any of them.
class BranchRewards {
  BranchRewards.fromJson(BranchKind kind, Json j)
    : xpMult = _d(j['xpMult'], _defaults[kind]![0]),
      dropChance = _d(j['dropChance'], _defaults[kind]![1]),
      cacheChance = _d(j['cacheChance'], _defaults[kind]![2]),
      fightMult = _d(j['fightMult'], _defaults[kind]![3]);

  /// xpMult, dropChance, cacheChance, fightMult.
  static const _defaults = {
    BranchKind.split: [1.4, 0.30, 0.12, 1.35],
    BranchKind.side: [1.25, 0.20, 0.08, 1.2],
    BranchKind.cave: [1.3, 0.25, 0.15, 1.4],
  };

  /// Multiplies XP from fights.
  final double xpMult;

  /// Chance of an item after a won fight (rolled twice for an elite).
  final double dropChance;

  /// Chance of a cache on a day spent foraging or hunting.
  final double cacheChance;

  /// Multiplies the chance of a fight.
  final double fightMult;
}

/// Weighted item ids for branch drops, caches and prizes, by road tier.
class BranchLoot {
  BranchLoot.fromJson(Json j)
    : tiers = [
        for (final name in tierNames)
          [
            for (final e in _ml(_m(j['tiers'])[name]))
              (itemId: e['itemId'] as String, weight: _d(e['weight'], 1)),
          ],
      ];

  static const tierNames = ['early', 'middle', 'late'];

  /// Indexed by [tierAt].
  final List<List<({String itemId, double weight})>> tiers;

  /// 0 early (below 40), 1 middle (40 to 92), 2 late (93 on).
  static int tierAt(num position) => position < 40
      ? 0
      : position < 93
      ? 1
      : 2;

  /// One weighted pick from [tier] (clamped), or null if the tier is empty.
  String? pick(int tier, double roll) {
    final list = tiers[tier.clamp(0, tiers.length - 1)];
    if (list.isEmpty) return null;
    var cursor = roll * list.fold(0.0, (s, e) => s + e.weight);
    for (final e in list) {
      cursor -= e.weight;
      if (cursor < 0) return e.itemId;
    }
    return list.last.itemId;
  }
}

class Region {
  Region.fromJson(Json j)
    : name = j['name'] as String,
      start = _i((j['locationRange'] as List)[0]),
      end = _i((j['locationRange'] as List)[1]),
      description = (j['description'] as String?) ?? '',
      dangerLevel = _i(j['dangerLevel']);
  final String name, description;
  final int start, end, dangerLevel;
}

// ───────────────────────── Items ─────────────────────────

class ItemPassiveEffect {
  ItemPassiveEffect.fromJson(Json j)
    : attackBonus = _d(j['attackBonus']),
      defenseBonus = _d(j['defenseBonus']),
      speedBonus = _d(j['speedBonus']),
      unholyAttackBonus = _d(j['unholyAttackBonus']),
      physicalResistanceBonus = _d(j['physicalResistanceBonus']),
      forcedMarchCostReduction = _d(j['forcedMarchCostReduction']),
      weatherProtection = j['weatherProtection'] == true,
      foodCostReduction = _d(j['foodCostReduction']),
      foragingBonus = _d(j['foragingBonus']),
      goldFindBonus = _d(j['goldFindBonus']),
      luckModifier = _d(j['luckModifier']),
      moralePerTurn = _d(j['moralePerTurn']),
      immuneToTerrify = j['immuneToTerrify'] == true,
      revealHiddenLocations = j['revealHiddenLocations'] == true,
      companionLoyaltyBonus = _d(j['companionLoyaltyBonus']);

  ItemPassiveEffect.none() : this.fromJson(const {});

  /// Sum of several effects; booleans are OR-ed.
  factory ItemPassiveEffect.sum(Iterable<ItemPassiveEffect> effects) {
    double s(double Function(ItemPassiveEffect) f) => effects.fold(0.0, (a, e) => a + f(e));
    return ItemPassiveEffect.fromJson({
      'attackBonus': s((e) => e.attackBonus),
      'defenseBonus': s((e) => e.defenseBonus),
      'speedBonus': s((e) => e.speedBonus),
      'unholyAttackBonus': s((e) => e.unholyAttackBonus),
      'physicalResistanceBonus': s((e) => e.physicalResistanceBonus),
      'forcedMarchCostReduction': s((e) => e.forcedMarchCostReduction),
      'foodCostReduction': s((e) => e.foodCostReduction),
      'foragingBonus': s((e) => e.foragingBonus),
      'goldFindBonus': s((e) => e.goldFindBonus),
      'luckModifier': s((e) => e.luckModifier),
      'moralePerTurn': s((e) => e.moralePerTurn),
      'companionLoyaltyBonus': s((e) => e.companionLoyaltyBonus),
      'weatherProtection': effects.any((e) => e.weatherProtection),
      'immuneToTerrify': effects.any((e) => e.immuneToTerrify),
      'revealHiddenLocations': effects.any((e) => e.revealHiddenLocations),
    });
  }

  final double attackBonus, defenseBonus, speedBonus, physicalResistanceBonus;

  /// Extra attack against undead and spectral foes.
  final double unholyAttackBonus;
  final double forcedMarchCostReduction, foodCostReduction, foragingBonus;
  final double goldFindBonus, luckModifier, moralePerTurn, companionLoyaltyBonus;
  final bool weatherProtection, immuneToTerrify, revealHiddenLocations;

  /// Human-readable lines, shared by inventory, shop and character sheet.
  List<String> describe() {
    String pct(double v) => '${v > 0 ? '+' : ''}${(v * 100).round()}%';
    String n(double v) => '${v > 0 ? '+' : ''}${fmtNum(v)}';
    return [
      if (attackBonus != 0) '${n(attackBonus)} attack',
      if (defenseBonus != 0) '${n(defenseBonus)} defense',
      if (speedBonus != 0) '${n(speedBonus)} speed',
      if (unholyAttackBonus != 0) '${n(unholyAttackBonus)} more against undead and spectral foes',
      if (luckModifier != 0) '${pct(luckModifier)} luck threshold',
      if (foodCostReduction != 0) '${pct(-foodCostReduction)} food cost',
      if (foragingBonus != 0) '${n(foragingBonus)} food from foraging',
      if (moralePerTurn != 0) '${n(moralePerTurn)} morale/turn',
      if (companionLoyaltyBonus != 0) '${pct(companionLoyaltyBonus)} companion loyalty gains',
      if (forcedMarchCostReduction != 0) '${n(forcedMarchCostReduction)} forced march food',
      if (physicalResistanceBonus != 0)
        'Bypasses ${(physicalResistanceBonus * 100).round()}% physical resistance',
      if (goldFindBonus != 0) '${pct(goldFindBonus)} gold found',
      if (weatherProtection) 'Severe weather counts as Poor for movement',
      if (immuneToTerrify) 'Immune to Terrify',
      if (revealHiddenLocations) 'Reveals hidden caches and paths',
    ];
  }
}

class ItemActiveEffect {
  ItemActiveEffect.fromJson(Json j)
    : foodRestore = _d(j['foodRestore']),
      healthRestore = _i(j['healthRestore']),
      moraleRestore = _d(j['moraleRestore']),
      tempAttackBonus = _d(j['tempAttackBonus']),
      tempDefenseBonus = _d(j['tempDefenseBonus']),
      tempSpeedBonus = _d(j['tempSpeedBonus']),
      buffDurationRounds = _i(j['buffDurationRounds'], 3),
      clearsStatusEffect = j['clearsStatusEffect'] as String?,
      grantsStatusEffect = j['grantsStatusEffect'] as String?,
      statusDurationTurns = _i(j['statusDurationTurns'], 3),
      combatDamage = _i(j['combatDamage']),
      combatEffect = SpecialEffect.from(j['combatEffect']);

  final double foodRestore, moraleRestore;
  final int healthRestore;
  final double tempAttackBonus, tempDefenseBonus, tempSpeedBonus;
  final int buffDurationRounds, statusDurationTurns, combatDamage;
  final String? clearsStatusEffect, grantsStatusEffect;
  final SpecialEffect? combatEffect;

  List<String> describe() => [
    if (healthRestore > 0) 'Restore $healthRestore HP',
    if (foodRestore > 0) 'Restore ${fmtNum(foodRestore)} food',
    if (moraleRestore > 0) 'Restore ${fmtNum(moraleRestore)} morale',
    if (tempAttackBonus > 0) '+${fmtNum(tempAttackBonus)} attack for $buffDurationRounds rounds',
    if (tempDefenseBonus > 0) '+${fmtNum(tempDefenseBonus)} defense for $buffDurationRounds rounds',
    if (tempSpeedBonus > 0) '+${fmtNum(tempSpeedBonus)} speed for $buffDurationRounds rounds',
    if (clearsStatusEffect != null) 'Clears: ${titleCase(clearsStatusEffect!)}',
    if (grantsStatusEffect != null)
      'Grants: ${titleCase(grantsStatusEffect!)} ($statusDurationTurns turns)',
    if (combatDamage > 0) '$combatDamage combat damage',
    if (combatEffect != null) 'Effect: ${titleCase(combatEffect!.id)}',
  ];
}

class ItemDefinition {
  ItemDefinition.fromJson(Json j)
    : id = j['id'] as String,
      name = j['name'] as String,
      description = (j['description'] as String?) ?? '',
      category = ItemCategory.from(j['category']),
      slot = ItemSlot.from(j['slot']),
      passiveEffect = j['passiveEffect'] == null
          ? null
          : ItemPassiveEffect.fromJson(_m(j['passiveEffect'])),
      activeEffect = j['activeEffect'] == null
          ? null
          : ItemActiveEffect.fromJson(_m(j['activeEffect'])),
      isConsumable = j['isConsumable'] == true,
      shopPrice = _in(j['shopPrice']),
      maxStack = _i(j['maxStack'], 1),
      rarity = Rarity.from(j['rarity']),
      combatUsesPerBattle = _in(j['combatUsesPerBattle']),
      usableInCombat = j['usableInCombat'] == true,
      usableOnRoad = j['usableOnRoad'] == true,
      stealable = j['stealable'] == true;

  final String id, name, description;
  final ItemCategory category;
  final ItemSlot slot;
  final ItemPassiveEffect? passiveEffect;
  final ItemActiveEffect? activeEffect;
  final bool isConsumable, usableInCombat, usableOnRoad, stealable;
  final int? shopPrice, combatUsesPerBattle;
  final int maxStack;
  final Rarity rarity;

  bool get isEquippable => !isConsumable && slot != ItemSlot.none;
  bool get isSellable => (shopPrice ?? 0) > 0 && category != ItemCategory.questItem;
  int get salePrice => ((shopPrice ?? 0) * 0.5).floor();
}

class InventoryItem {
  InventoryItem(this.definitionId, {this.quantity = 1, this.isEquipped = false});
  InventoryItem.fromJson(Json j)
    : definitionId = j['definitionId'] as String,
      quantity = _i(j['quantity'], 1),
      isEquipped = j['isEquipped'] == true;

  final String definitionId;
  int quantity;
  bool isEquipped;

  Json toJson() => {'definitionId': definitionId, 'quantity': quantity, 'isEquipped': isEquipped};
}

class ShopStockEntry {
  ShopStockEntry(this.itemId, this.maxQuantity);
  ShopStockEntry.fromJson(Json j)
    : itemId = j['itemId'] as String,
      maxQuantity = _i(j['maxQuantity'], 1);
  final String itemId;
  final int maxQuantity;
  Json toJson() => {'itemId': itemId, 'maxQuantity': maxQuantity};
}

class ShopDefinition {
  ShopDefinition.fromJson(Json j)
    : id = j['id'] as String,
      locationId = _i(j['locationId']),
      merchantName = j['merchantName'] as String,
      stock = _ml(j['stock']).map(ShopStockEntry.fromJson).toList();
  final String id, merchantName;
  final int locationId;
  final List<ShopStockEntry> stock;
}

// ───────────────────────── Enemies ─────────────────────────

class EnemyAbility {
  EnemyAbility.fromJson(Json j)
    : id = j['id'] as String,
      name = j['name'] as String,
      probability = _d(j['probability']),
      damageMultiplier = _d(j['damageMultiplier']),
      specialEffect = SpecialEffect.from(j['specialEffect']),
      effectMagnitude = _i(j['effectMagnitude'], 8);
  final String id, name;
  final double probability, damageMultiplier;
  final SpecialEffect? specialEffect;
  final int effectMagnitude;
}

class EnemyDefinition {
  EnemyDefinition.fromJson(Json j)
    : id = j['id'] as String,
      name = j['name'] as String,
      baseHP = _i(j['baseHP']),
      baseAttack = _i(j['baseAttack']),
      baseDefense = _i(j['baseDefense']),
      baseSpeed = _i(j['baseSpeed']),
      behavior = EnemyBehavior.from(j['behavior']),
      minLocationId = _i(j['minLocationId'], 1),
      scaleFactor = _d(j['scaleFactor'], 1),
      abilities = _ml(j['abilities']).map(EnemyAbility.fromJson).toList(),
      packCallSpawnId = j['packCallSpawnId'] as String?,
      packCallSpawnMax = _in(j['packCallSpawnMaxPerCombat']) ?? 1,
      immuneToNegotiate = j['immuneToNegotiate'] == true,
      immuneToFlee = j['immuneToFlee'] == true,
      physicalResistance = _d(j['physicalResistance']),
      xpReward = _i(j['xpReward']),
      goldReward = _i(j['goldReward']),
      foodReward = _d(j['foodReward']),
      encounterTexts = _sl(j['encounterTexts']),
      isBoss = j['isBoss'] == true,
      bossLoot = _sl(j['bossLoot']),
      fixedStats = j['fixedStats'] == true,
      tags = _sl(j['tags']);

  final String id, name;
  final int baseHP, baseAttack, baseDefense, baseSpeed;
  final EnemyBehavior behavior;
  final int minLocationId;
  final double scaleFactor, physicalResistance, foodReward;
  final List<EnemyAbility> abilities;
  final String? packCallSpawnId;
  final int packCallSpawnMax, xpReward, goldReward;
  final bool immuneToNegotiate, immuneToFlee, isBoss, fixedStats;
  final List<String> encounterTexts, bossLoot, tags;
}

// ───────────────────────── Events ─────────────────────────

class PassiveOutcome {
  PassiveOutcome.fromJson(Json j)
    : food = _d(_m(j['resourceDelta'])['food']),
      gold = _i(_m(j['resourceDelta'])['gold']),
      health = _i(_m(j['resourceDelta'])['health']),
      morale = _d(_m(j['resourceDelta'])['morale']),
      statusEffectsAdded = _sl(j['statusEffectsAdded']),
      statusEffectsRemoved = _sl(j['statusEffectsRemoved']),
      weatherOverride = j['weatherOverride'] == null
          ? null
          : WeatherType.from(j['weatherOverride']),
      narrativeText = (j['narrativeText'] as String?) ?? '';
  final double food, morale;
  final int gold, health;
  final List<String> statusEffectsAdded, statusEffectsRemoved;
  final WeatherType? weatherOverride;
  final String narrativeText;
}

class GameEvent {
  GameEvent({
    required this.id,
    required this.type,
    required this.name,
    required this.description,
    this.isInteractive = true,
    this.handlerId,
    this.repeatable = false,
    this.tags = const [],
    Conditions? conditions,
    this.passiveOutcome,
  }) : conditions = conditions ?? Conditions.always();

  factory GameEvent.fromJson(Json j) => GameEvent(
    id: j['id'] as String,
    type: EventType.from(j['type']),
    name: j['name'] as String,
    description: (j['description'] as String?) ?? '',
    isInteractive: j['resolutionType'] == 'interactive',
    handlerId: j['interactiveHandlerId'] as String?,
    repeatable: j['repeatable'] == true,
    tags: _sl(j['tags']),
    conditions: Conditions.fromJson(_m(j['conditions'])),
    passiveOutcome: j['passiveOutcome'] == null
        ? null
        : PassiveOutcome.fromJson(_m(j['passiveOutcome'])),
  );

  final String id, name, description;
  final EventType type;
  final bool isInteractive, repeatable;
  final String? handlerId;
  final List<String> tags;
  final Conditions conditions;
  final PassiveOutcome? passiveOutcome;

  bool get isCombat =>
      type == EventType.combat ||
      type == EventType.bossEncounter ||
      handlerId == 'combat_handler' ||
      tags.contains('combat');

  /// Road dialogue the player may ignore; never blocks travel.
  bool get isOptionalDialogue => !isCombat && handlerId == 'dialogue_handler';
  bool get isBoss => tags.contains('boss');
}

// ───────────────────────── Dialogue ─────────────────────────

enum CompanionEffectType {
  recruit('recruit'),
  loyaltyBoost('loyalty_boost'),
  loyaltyLoss('loyalty_loss'),
  dismiss('dismiss');

  const CompanionEffectType(this.id);
  final String id;
  static CompanionEffectType from(Object? raw) =>
      _enumFromId(values, (v) => v.id, raw, CompanionEffectType.loyaltyBoost);
}

class CompanionEffect {
  CompanionEffect.fromJson(Json j)
    : type = CompanionEffectType.from(j['type']),
      companionId = j['companionId'] as String,
      magnitude = _d(j['magnitude'], 1);
  final CompanionEffectType type;
  final String companionId;
  final double magnitude;
}

class DialogueEventTrigger {
  DialogueEventTrigger.fromJson(Json j)
    : type = j['type'] as String,
      payload = (j['payload'] as String?) ?? '';

  /// combat | item_gain | status_effect | unlock_location | reveal_paths |
  /// quest_fail | quest_hold (the quest scene may be revisited later)
  final String type;
  final String payload;
}

class ChoiceOutcome {
  ChoiceOutcome.fromJson(Json j)
    : nextNodeId = j['nextNodeId'] as String?,
      // Some detour dialogues author deltas at the top level instead of in
      // resourceDelta; accept both.
      food = _d(_m(j['resourceDelta'])['food'], _d(j['foodDelta'])),
      gold = _i(_m(j['resourceDelta'])['gold'], _i(j['goldDelta'])),
      health = _i(_m(j['resourceDelta'])['health'], _i(j['healthDelta'])),
      daysSpent = _i(_m(j['resourceDelta'])['daysSpent']),
      reputationDelta = _d(j['reputationDelta']),
      moraleDelta = _d(j['moraleDelta']),
      xpGained = _i(j['xpGained']),
      companionEffect = j['companionEffect'] == null
          ? null
          : CompanionEffect.fromJson(_m(j['companionEffect'])),
      eventTrigger = j['eventTrigger'] == null
          ? null
          : DialogueEventTrigger.fromJson(_m(j['eventTrigger'])),
      flagsSet = _sl(j['flagsSet']),
      outcomeText = j['outcomeText'] as String?;

  final String? nextNodeId, outcomeText;
  final double food, reputationDelta, moraleDelta;
  final int gold, health, daysSpent, xpGained;
  final CompanionEffect? companionEffect;
  final DialogueEventTrigger? eventTrigger;
  final List<String> flagsSet;
}

class DialogueChoice {
  DialogueChoice.fromJson(Json j)
    : id = j['id'] as String,
      text = j['text'] as String,
      tone = ChoiceTone.from(j['tone']),
      conditions = j['conditions'] == null ? null : Conditions.fromJson(_m(j['conditions'])),
      outcome = ChoiceOutcome.fromJson(_m(j['outcome']));
  final String id, text;
  final ChoiceTone tone;
  final Conditions? conditions;
  final ChoiceOutcome outcome;
}

class DialogueNode {
  DialogueNode.fromJson(Json j)
    : id = j['id'] as String,
      speakerName = j['speakerName'] as String,
      text = j['text'] as String,
      choices = _ml(j['choices']).map(DialogueChoice.fromJson).toList(),
      autoAdvance = j['autoAdvance'] == true,
      autoAdvanceToId = j['autoAdvanceToId'] as String?;
  final String id, speakerName, text;
  final List<DialogueChoice> choices;
  final bool autoAdvance;
  final String? autoAdvanceToId;
}

class Dialogue {
  Dialogue.fromJson(Json j)
    : id = j['id'] as String,
      title = j['title'] as String,
      triggerType = DialogueTrigger.from(j['triggerType']),
      triggerConditions = Conditions.fromJson(_m(j['triggerConditions'])),
      rootNodeId = j['rootNodeId'] as String,
      nodes = {for (final e in _m(j['nodes']).entries) e.key: DialogueNode.fromJson(_m(e.value))},
      repeatable = j['repeatable'] == true,
      tags = _sl(j['tags']),
      displayName = j['displayName'] as String?,
      canSteal = j['canSteal'] as bool?,
      chapterOrder = _in(j['chapterOrder']);

  final String id, title, rootNodeId;
  final DialogueTrigger triggerType;
  final Conditions triggerConditions;
  final Map<String, DialogueNode> nodes;
  final bool repeatable;
  final List<String> tags;
  final String? displayName;
  final bool? canSteal;
  final int? chapterOrder;
}

/// Accumulated result of one conversation.
class DialogueOutcome {
  DialogueOutcome(this.dialogueId);
  final String dialogueId;
  double reputation = 0, morale = 0, food = 0;
  int xp = 0, gold = 0, health = 0, daysSpent = 0;
  final List<CompanionEffect> companionEffects = [];
  final List<DialogueEventTrigger> eventTriggers = [];
  final Set<String> flagsSet = {};

  void add(ChoiceOutcome o) {
    reputation += o.reputationDelta;
    morale += o.moraleDelta;
    xp += o.xpGained;
    food += o.food;
    gold += o.gold;
    health += o.health;
    daysSpent += o.daysSpent;
    if (o.companionEffect != null) companionEffects.add(o.companionEffect!);
    if (o.eventTrigger != null) eventTriggers.add(o.eventTrigger!);
    flagsSet.addAll(o.flagsSet);
  }

  List<(String, double)> get statLines => [
    ('Reputation', reputation),
    ('Morale', morale),
    ('XP', xp.toDouble()),
    ('Gold', gold.toDouble()),
    ('Food', food),
    ('Health', health.toDouble()),
    ('Days', daysSpent.toDouble()),
  ].where((e) => e.$2 != 0).toList();
}

class TravelDialogueEntry {
  TravelDialogueEntry.fromJson(Json j)
    : id = j['id'] as String,
      isNpc = j['speakerType'] == 'npc',
      speakerName = j['speakerName'] as String?,
      speakerId = j['speakerId'] as String?,
      speakerArchetype = j['speakerArchetype'] == null
          ? null
          : CompanionArchetype.from(j['speakerArchetype']),
      text = j['text'] as String,
      conditions = Conditions.fromJson(_m(j['conditions'])),
      weight = _d(j['weight'], 1),
      repeatable = j['repeatable'] == true;
  final String id, text;
  final bool isNpc, repeatable;
  final String? speakerName, speakerId;
  final CompanionArchetype? speakerArchetype;
  final Conditions conditions;
  final double weight;
}

class TravelDialogue {
  TravelDialogue({
    required this.id,
    required this.sourceId,
    required this.speakerName,
    required this.text,
    this.speakerId,
  });
  TravelDialogue.fromJson(Json j)
    : id = j['id'] as String,
      sourceId = j['sourceId'] as String,
      speakerName = j['speakerName'] as String,
      text = j['text'] as String,
      speakerId = j['speakerId'] as String?;
  final String id, sourceId, speakerName, text;
  final String? speakerId;
  Json toJson() => {
    'id': id,
    'sourceId': sourceId,
    'speakerName': speakerName,
    'text': text,
    if (speakerId != null) 'speakerId': speakerId,
  };
}

class NpcArchetype {
  NpcArchetype.fromJson(Json j)
    : id = j['id'] as String,
      name = j['name'] as String,
      tags = _sl(j['tags']),
      start = _i((j['regionRange'] as List)[0]),
      end = _i((j['regionRange'] as List)[1]),
      baseProbability = _d(j['baseProbability']),
      dialoguePool = _sl(j['dialoguePool']);
  final String id, name;
  final List<String> tags, dialoguePool;
  final int start, end;
  final double baseProbability;
}

class ShortcutScenario {
  ShortcutScenario.fromJson(Json j)
    : id = j['id'] as String,
      narrative = (j['narrative'] as String?) ?? '',
      morale = _d(j['moraleDelta']),
      food = _d(j['foodDelta']),
      gold = _i(j['goldDelta']),
      health = _i(j['healthDelta']);
  final String id, narrative;
  final double morale, food;
  final int gold, health;
}

// ───────────────────────── Companions ─────────────────────────

class CompanionPassive {
  CompanionPassive.fromJson(Json j)
    : luckModifier = _d(j['luckModifier']),
      foodCostModifier = _d(j['foodCostModifier'], 1),
      foragingBonus = _d(j['foragingBonus']),
      goldFindBonus = _d(j['goldFindBonus']),
      moralePerTurn = _d(j['moralePerTurn']),
      healthRegenPerTurn = _i(j['healthRegenPerTurn']),
      movementBonus = _d(j['movementBonus']),
      eventMitigation = _sl(j['eventMitigation']),
      revealHiddenLocations = j['revealHiddenLocations'] == true;

  final double luckModifier, foodCostModifier, foragingBonus, goldFindBonus;
  final double moralePerTurn, movementBonus;
  final int healthRegenPerTurn;
  final List<String> eventMitigation;
  final bool revealHiddenLocations;

  List<String> describe() => [
    if (moralePerTurn != 0) '+${fmtNum(moralePerTurn)} morale per turn',
    if (foragingBonus != 0) '+${fmtNum(foragingBonus)} food when foraging',
    if (luckModifier != 0) '+${(luckModifier * 100).round()}% luck',
    if (foodCostModifier != 1) '-${((1 - foodCostModifier) * 100).round()}% food cost',
    if (healthRegenPerTurn != 0) '+$healthRegenPerTurn health per turn',
    if (movementBonus != 0) '+${(movementBonus * 100).round()}% chance of extra distance',
    if (goldFindBonus != 0) '+${(goldFindBonus * 100).round()}% gold found',
    if (eventMitigation.isNotEmpty) 'Prevents: ${eventMitigation.map(titleCase).join(', ')}',
    if (revealHiddenLocations) 'Reveals hidden caches and paths',
  ];
}

class CompanionDefinition {
  CompanionDefinition.fromJson(Json j)
    : id = j['id'] as String,
      name = j['name'] as String,
      archetype = CompanionArchetype.from(j['archetype']),
      description = (j['description'] as String?) ?? '',
      startLoyalty = _d(_m(j['loyalty'])['value'], 50),
      desertsBelow = _d(_m(j['loyalty'])['desertsBelow']),
      complainsBelow = _d(_m(j['loyalty'])['complainsBelow']),
      startLevel = _i(_m(j['level'])['current'], 1),
      passive = CompanionPassive.fromJson(_m(j['passiveBonus'])),
      preferredRepMin = _dn(_m(j['preferredReputation'])['min']),
      preferredRepMax = _dn(_m(j['preferredReputation'])['max']),
      recruitRepMin = _dn(_m(j['recruitRequirements'])['minReputation']),
      recruitRepMax = _dn(_m(j['recruitRequirements'])['maxReputation']),
      recruitLocationId = _in(j['recruitLocationId']),
      recruitRumor = j['recruitRumor'] as String?,
      foodCostPerTurn = _d(j['foodCostPerTurn']),
      combatPower = _i(j['combatPower']),
      gainMoraleHigh = _d(_m(j['loyaltyGains'])['onMoraleHigh']),
      gainReputationMatch = _d(_m(j['loyaltyGains'])['onReputationMatch']),
      gainRally = _d(_m(j['loyaltyGains'])['onRally']),
      gainCombatVictory = _d(_m(j['loyaltyGains'])['onCombatVictory']),
      lossStarvation = _d(_m(j['loyaltyLosses'])['onStarvation']),
      lossMoraleLow = _d(_m(j['loyaltyLosses'])['onMoraleLow']),
      lossReputationMismatch = _d(_m(j['loyaltyLosses'])['onReputationMismatch']),
      departureNarrative = (j['departureNarrative'] as String?) ?? '',
      recruitNarrative = (j['recruitNarrative'] as String?) ?? '',
      guaranteedFleeAtLevel = _in(j['guaranteedFleeAtLevel']);

  final String id, name, description, departureNarrative, recruitNarrative;
  final CompanionArchetype archetype;
  final double startLoyalty, desertsBelow, complainsBelow;
  final int startLevel, combatPower;
  final CompanionPassive passive;
  final double? preferredRepMin, preferredRepMax, recruitRepMin, recruitRepMax;
  final int? recruitLocationId;
  final String? recruitRumor;
  final double foodCostPerTurn;

  String get rumorId => 'rumor_companion_$id';

  /// Why this person won't join someone of [rep], or null if they would.
  String? recruitBlocked(double rep) {
    if (recruitRepMin != null && rep < recruitRepMin!) {
      return 'Needs reputation ${fmtNum(recruitRepMin!)} or higher';
    }
    if (recruitRepMax != null && rep > recruitRepMax!) {
      return 'Needs reputation ${fmtNum(recruitRepMax!)} or lower';
    }
    return null;
  }

  final double gainMoraleHigh, gainReputationMatch, gainRally, gainCombatVictory;
  final double lossStarvation, lossMoraleLow, lossReputationMismatch;
  final int? guaranteedFleeAtLevel;

  bool get hasReputationPreference => preferredRepMin != null || preferredRepMax != null;
  bool reputationInRange(double rep) =>
      (preferredRepMin == null || rep >= preferredRepMin!) &&
      (preferredRepMax == null || rep <= preferredRepMax!);
}

/// A recruited companion. Static data lives in [def]; only this is saved.
class Companion {
  Companion.recruit(this.def)
    : loyalty = def.startLoyalty,
      level = def.startLevel,
      xp = 0,
      witnessedEvents = [],
      conversationsHad = {};

  Companion.fromJson(Json j, this.def)
    : loyalty = _d(j['loyalty'], def.startLoyalty),
      level = _i(j['level'], 1),
      xp = _i(j['xp']),
      witnessedEvents = _sl(j['witnessedEvents']),
      conversationsHad = _sl(j['conversationsHad']).toSet();

  final CompanionDefinition def;
  double loyalty;
  int level, xp;
  final List<String> witnessedEvents;
  final Set<String> conversationsHad;

  String get id => def.id;
  String get name => def.name;

  void changeLoyalty(double delta) => loyalty = (loyalty + delta).clamp(0, 100).toDouble();

  Json toJson() => {
    'id': id,
    'loyalty': loyalty,
    'level': level,
    'xp': xp,
    'witnessedEvents': witnessedEvents,
    'conversationsHad': conversationsHad.toList(),
  };
}

// ───────────────────────── Companion quests ─────────────────────────

enum QuestStepType {
  dialogue,
  search,
  visit,
  miniboss;

  static QuestStepType from(Object? raw) =>
      _enumFromId(values, (v) => v.name, raw, QuestStepType.dialogue);
}

class QuestStep {
  QuestStep.fromJson(Json j)
    : type = QuestStepType.from(j['type']),
      locationId = _i(j['locationId']),
      maxLocationId = _in(j['maxLocationId']),
      dialogueId = j['dialogueId'] as String?,
      label = j['label'] as String?,
      successDialogueId = (j['successDialogueId'] ?? j['victoryDialogueId']) as String?,
      failDialogueId = (j['failDialogueId'] ?? j['defeatDialogueId']) as String?,
      enemyId = j['enemyId'] as String?,
      eventId = j['eventId'] as String?;
  final QuestStepType type;
  final int locationId;
  final int? maxLocationId;
  final String? dialogueId, label, successDialogueId, failDialogueId, enemyId, eventId;

  /// [loc] is a road position.
  bool coversLocation(num loc) => loc >= locationId && loc <= (maxLocationId ?? locationId);
}

class QuestVariant {
  QuestVariant.fromJson(Json j)
    : id = j['id'] as String,
      companionId = j['companionId'] as String,
      title = j['title'] as String,
      recruitHint = j['recruitHint'] as String?,
      stakes = (_m(j['stakes'])['level'] as String?) ?? 'low',
      completeLoyalty = _d(_m(_m(j['stakes'])['onComplete'])['loyalty'], 5),
      completeMorale = _d(_m(_m(j['stakes'])['onComplete'])['morale']),
      completeCompanionXp = _i(_m(_m(j['stakes'])['onComplete'])['companionXp']),
      completeFlags = {
        ..._sl(_m(_m(j['stakes'])['onComplete'])['flags']),
        ..._sl(j['completionFlags']),
      },
      stepFailLoyalty = _d(_m(_m(j['stakes'])['onStepFail'])['loyalty'], 5),
      failType = (_m(_m(j['stakes'])['onQuestFail'])['type'] as String?) ?? 'loyalty_loss',
      failAmount = _d(_m(_m(j['stakes'])['onQuestFail'])['amount']),
      failNarrative =
          (_m(_m(j['stakes'])['onQuestFail'])['departureNarrative'] ??
                  _m(_m(j['stakes'])['onQuestFail'])['narrative'] ??
                  '')
              as String,
      failEpilogueFlag = _m(_m(j['stakes'])['onQuestFail'])['epilogueFlag'] as String?,
      steps = _ml(j['steps']).map(QuestStep.fromJson).toList(),
      epilogueComplete = j['epilogueComplete'] as String?,
      epilogueFailedDeparted = j['epilogueFailedDeparted'] as String?;

  final String id, companionId, title, stakes, failType, failNarrative;
  final String? recruitHint, failEpilogueFlag, epilogueComplete, epilogueFailedDeparted;
  final double completeLoyalty, completeMorale, stepFailLoyalty, failAmount;
  final int completeCompanionXp;
  final Set<String> completeFlags;
  final List<QuestStep> steps;

  /// Still winnable by someone standing at [loc].
  bool openAt(num loc) => (steps.first.maxLocationId ?? steps.first.locationId) >= loc;
}

enum QuestStatus {
  active,
  completed,
  failed;

  static QuestStatus from(Object? raw) =>
      _enumFromId(values, (v) => v.name, raw, QuestStatus.failed);
}

class ActiveQuest {
  ActiveQuest(this.variant) : stepIndex = 0, status = QuestStatus.active;
  ActiveQuest.fromJson(Json j, this.variant)
    : stepIndex = _i(j['stepIndex']),
      status = QuestStatus.from(j['status']);
  final QuestVariant variant;
  int stepIndex;
  QuestStatus status;

  String get companionId => variant.companionId;
  bool get isActive => status == QuestStatus.active;
  QuestStep? get step => stepIndex < variant.steps.length ? variant.steps[stepIndex] : null;

  Json toJson() => {'variantId': variant.id, 'stepIndex': stepIndex, 'status': status.name};
}

// ───────────────────────── Run layout ─────────────────────────

class PathShortcut {
  const PathShortcut(this.from, this.to, this.label, this.perceptionThreshold, this.scenarioId);
  PathShortcut.fromJson(Json j)
    : from = _i(j['from']),
      to = _i(j['to']),
      label = j['label'] as String,
      perceptionThreshold = _i(j['perceptionThreshold']),
      scenarioId = j['scenarioId'] as String?;
  final int from, to, perceptionThreshold;
  final String label;
  final String? scenarioId;
  String get key => '${from}_$to';
  String get rumorId => 'rumor_shortcut_$key';
  Json toJson() => {
    'from': from,
    'to': to,
    'label': label,
    'perceptionThreshold': perceptionThreshold,
    'scenarioId': scenarioId,
  };
}

class NpcSlot {
  NpcSlot(this.locationId, this.npcEventId, this.arcStage);
  NpcSlot.fromJson(Json j)
    : locationId = _i(j['locationId']),
      npcEventId = j['npcEventId'] as String,
      arcStage = _i(j['arcStage'], 1);
  final int locationId;
  final String npcEventId;
  final int arcStage;
  String get dialogueId => arcStage <= 1 ? npcEventId : '${npcEventId}_$arcStage';
  String get firedKey => '${dialogueId}_loc$locationId';
  Json toJson() => {'locationId': locationId, 'npcEventId': npcEventId, 'arcStage': arcStage};
}

class Detour {
  const Detour({
    required this.forkAt,
    required this.rejoinAt,
    required this.threadId,
    required this.label,
    required this.rumor,
    required this.dialogueId,
    required this.storyFlag,
    this.moraleDelta = 0,
    this.foodDelta = 0,
  });
  Detour.fromJson(Json j)
    : forkAt = _i(j['forkAt']),
      rejoinAt = _i(j['rejoinAt']),
      threadId = j['threadId'] as String,
      label = j['label'] as String,
      rumor = (j['rumor'] as String?) ?? '',
      dialogueId = j['dialogueId'] as String,
      storyFlag = j['storyFlag'] as String,
      moraleDelta = _d(j['moraleDelta']),
      foodDelta = _d(j['foodDelta']);
  final int forkAt, rejoinAt;
  final String threadId, label, rumor, dialogueId, storyFlag;
  final double moraleDelta, foodDelta;
  Json toJson() => {
    'forkAt': forkAt,
    'rejoinAt': rejoinAt,
    'threadId': threadId,
    'label': label,
    'rumor': rumor,
    'dialogueId': dialogueId,
    'storyFlag': storyFlag,
    'moraleDelta': moraleDelta,
    'foodDelta': foodDelta,
  };
}

class SagaBeat {
  const SagaBeat(this.minLoc, this.maxLoc, this.eventId, [this.requiredFlag]);
  final int minLoc, maxLoc;
  final String eventId;
  final String? requiredFlag;
}

class SagaThread {
  const SagaThread(this.threadId, this.label, this.beats);
  final String threadId, label;
  final List<SagaBeat> beats;
}

class RoamingMerchant {
  RoamingMerchant({
    required this.locationId,
    required this.merchantName,
    required this.archetypeId,
    required this.stock,
  });
  RoamingMerchant.fromJson(Json j)
    : locationId = _i(j['locationId']),
      merchantName = j['merchantName'] as String,
      archetypeId = j['archetypeId'] as String,
      stock = _ml(j['stock']).map(ShopStockEntry.fromJson).toList();
  final int locationId;
  final String merchantName, archetypeId;
  final List<ShopStockEntry> stock;
  Json toJson() => {
    'locationId': locationId,
    'merchantName': merchantName,
    'archetypeId': archetypeId,
    'stock': stock.map((s) => s.toJson()).toList(),
  };
}

class EliteSpawn {
  EliteSpawn(this.locationId, this.enemyType);
  EliteSpawn.fromJson(Json j)
    : locationId = _i(j['locationId']),
      enemyType = j['enemyType'] as String;
  final int locationId;
  final String enemyType;
  Json toJson() => {'locationId': locationId, 'enemyType': enemyType};
}

class RunLayout {
  RunLayout({
    required this.npcSlots,
    required this.roamingMerchants,
    required this.activeShortcuts,
    required this.eliteSpawns,
    required this.activeDetours,
    required this.sagaThreadIds,
    List<String>? activeBranchIds,
  }) : activeBranchIds = activeBranchIds ?? [];
  RunLayout.fromJson(Json j)
    : npcSlots = _ml(j['npcSlots']).map(NpcSlot.fromJson).toList(),
      roamingMerchants = _ml(j['roamingMerchants']).map(RoamingMerchant.fromJson).toList(),
      activeShortcuts = _ml(j['activeShortcuts']).map(PathShortcut.fromJson).toList(),
      eliteSpawns = _ml(j['eliteSpawns']).map(EliteSpawn.fromJson).toList(),
      activeDetours = _ml(j['activeDetours']).map(Detour.fromJson).toList(),
      sagaThreadIds = _sl(j['sagaThreadIds']),
      activeBranchIds = _sl(j['activeBranchIds']);

  final List<NpcSlot> npcSlots;
  final List<RoamingMerchant> roamingMerchants;
  final List<PathShortcut> activeShortcuts;
  final List<EliteSpawn> eliteSpawns;
  final List<Detour> activeDetours;
  final List<String> sagaThreadIds;

  /// Optional side routes and caves offered this run. Splits are always offered.
  final List<String> activeBranchIds;

  EliteSpawn? eliteAt(int loc) => _firstOrNull(eliteSpawns, (e) => e.locationId == loc);
  Detour? detourAt(int loc) => _firstOrNull(activeDetours, (d) => d.forkAt == loc);
  RoamingMerchant? merchantAt(int loc) =>
      _firstOrNull(roamingMerchants, (m) => m.locationId == loc);

  Json toJson() => {
    'npcSlots': npcSlots.map((e) => e.toJson()).toList(),
    'roamingMerchants': roamingMerchants.map((e) => e.toJson()).toList(),
    'activeShortcuts': activeShortcuts.map((e) => e.toJson()).toList(),
    'eliteSpawns': eliteSpawns.map((e) => e.toJson()).toList(),
    'activeDetours': activeDetours.map((e) => e.toJson()).toList(),
    'sagaThreadIds': sagaThreadIds,
    'activeBranchIds': activeBranchIds,
  };
}

T? _firstOrNull<T>(Iterable<T> items, bool Function(T) test) {
  for (final item in items) {
    if (test(item)) return item;
  }
  return null;
}

// ───────────────────────── Turn records ─────────────────────────

class StatDelta {
  StatDelta(
    this.source, {
    this.food = 0,
    this.gold = 0,
    this.health = 0,
    this.morale = 0,
    this.reputation = 0,
    this.xp = 0,
    this.companionLoyalty = const {},
    this.statusEffectsAdded = const [],
    this.statusEffectsRemoved = const [],
    this.weatherOverride,
    this.narrative,
    this.daysSpent = 0,
  });
  final String source;
  final double food, morale, reputation;
  final int gold, health, xp, daysSpent;
  final Map<String, double> companionLoyalty;
  final List<String> statusEffectsAdded, statusEffectsRemoved;
  final WeatherType? weatherOverride;
  final String? narrative;
}

class EventOutcome {
  EventOutcome(this.eventId, this.result, [this.summary]);
  EventOutcome.fromJson(Json j)
    : eventId = (j['eventId'] as String?) ?? '',
      result = (j['result'] as String?) ?? '',
      summary = j['summary'] as String?;

  /// victory | defeat | fled | negotiated | dialogue_complete
  final String eventId, result;
  final String? summary;
  Json toJson() => {'eventId': eventId, 'result': result, if (summary != null) 'summary': summary};
}

/// One journal entry. Net deltas are stored instead of the raw delta list.
class TurnRecord {
  TurnRecord({
    required this.dayNumber,
    required this.locationBefore,
    required this.locationAfter,
    required this.action,
    this.eventsTriggered = const [],
    this.eventOutcome,
    this.travelDialogue,
    this.levelUpOccurred = false,
    this.narrative = '',
    this.netFood = 0,
    this.netGold = 0,
    this.netHealth = 0,
    this.netMorale = 0,
  });
  TurnRecord.fromJson(Json j)
    : dayNumber = _i(j['dayNumber']),
      locationBefore = _i(j['locationBefore']),
      locationAfter = _i(j['locationAfter']),
      action = PlayerAction.from(j['action']),
      eventsTriggered = _sl(j['eventsTriggered']),
      eventOutcome = j['eventOutcome'] == null
          ? null
          : EventOutcome.fromJson(_m(j['eventOutcome'])),
      travelDialogue = j['travelDialogue'] == null
          ? null
          : TravelDialogue.fromJson(_m(j['travelDialogue'])),
      levelUpOccurred = j['levelUpOccurred'] == true,
      narrative = (j['narrative'] as String?) ?? '',
      netFood = _d(j['netFood']),
      netGold = _i(j['netGold']),
      netHealth = _i(j['netHealth']),
      netMorale = _d(j['netMorale']);

  final int dayNumber, locationBefore, locationAfter;
  final PlayerAction action;
  final List<String> eventsTriggered;
  final EventOutcome? eventOutcome;
  final TravelDialogue? travelDialogue;
  final bool levelUpOccurred;
  String narrative;
  final double netFood, netMorale;
  final int netGold, netHealth;

  bool get moved => locationBefore != locationAfter;
  bool get hasDelta =>
      netFood.abs() >= 0.1 || netGold != 0 || netHealth != 0 || netMorale.abs() >= 0.1;

  Json toJson() => {
    'dayNumber': dayNumber,
    'locationBefore': locationBefore,
    'locationAfter': locationAfter,
    'action': action.name,
    'eventsTriggered': eventsTriggered,
    if (eventOutcome != null) 'eventOutcome': eventOutcome!.toJson(),
    if (travelDialogue != null) 'travelDialogue': travelDialogue!.toJson(),
    'levelUpOccurred': levelUpOccurred,
    'narrative': narrative,
    'netFood': netFood,
    'netGold': netGold,
    'netHealth': netHealth,
    'netMorale': netMorale,
  };
}

/// Transient mid-turn state. Never persisted.
class TurnState {
  TurnState(this.action, this.locationBefore);
  final PlayerAction action;
  final int locationBefore;
  TurnPhase phase = TurnPhase.validating;
  bool executedForcedMarch = false;
  final List<GameEvent> eventsQueue = [];
  final List<String> triggeredEventIds = [];
  GameEvent? activeEvent;
  EventOutcome? eventOutcome;
  final List<StatDelta> pending = [];
  TravelDialogue? travelDialogue;
  bool levelUpOccurred = false;
  final List<String> log = [];

  double get projectedFoodDelta => pending.fold(0, (s, d) => s + d.food);
  int get projectedXp => pending.fold(0, (s, d) => s + d.xp);
}

// ───────────────────────── Player & game state ─────────────────────────

class PlayerStats {
  PlayerStats({
    this.maxHealth = 100,
    this.attack = 8,
    this.defense = 4,
    this.speed = 5,
    this.endurance = 3,
    this.perception = 3,
    this.leadership = 2,
    this.luck = 0,
    this.stealing = 5,
  });
  PlayerStats.fromJson(Json j)
    : maxHealth = _i(j['maxHealth'], 100),
      attack = _i(j['attack'], 8),
      defense = _i(j['defense'], 4),
      speed = _i(j['speed'], 5),
      endurance = _i(j['endurance'], 3),
      perception = _i(j['perception'], 3),
      leadership = _i(j['leadership'], 2),
      luck = _i(j['luck']),
      stealing = _i(j['stealing'], 5);

  int maxHealth, attack, defense, speed, endurance, perception, leadership, luck, stealing;

  int get(String stat) => switch (stat) {
    'maxHealth' => maxHealth,
    'attack' => attack,
    'defense' => defense,
    'speed' => speed,
    'endurance' => endurance,
    'perception' => perception,
    'leadership' => leadership,
    'luck' => luck,
    'stealing' => stealing,
    _ => 0,
  };

  void add(String stat, int amount) {
    switch (stat) {
      case 'maxHealth':
        maxHealth += amount;
      case 'attack':
        attack += amount;
      case 'defense':
        defense += amount;
      case 'speed':
        speed += amount;
      case 'endurance':
        endurance += amount;
      case 'perception':
        perception += amount;
      case 'leadership':
        leadership += amount;
      case 'luck':
        luck += amount;
      case 'stealing':
        stealing += amount;
    }
  }

  Json toJson() => {
    'maxHealth': maxHealth,
    'attack': attack,
    'defense': defense,
    'speed': speed,
    'endurance': endurance,
    'perception': perception,
    'leadership': leadership,
    'luck': luck,
    'stealing': stealing,
  };
}

class LevelUpChoice {
  LevelUpChoice.fromJson(Json j)
    : id = j['id'] as String,
      label = j['label'] as String,
      stat = j['stat'] as String,
      bonus = _i(j['bonus']);
  final String id, label, stat;
  final int bonus;

  static const _labels = {
    'maxHealth': 'Max HP',
    'attack': 'Attack',
    'defense': 'Defense',
    'speed': 'Speed',
    'endurance': 'Endurance',
    'perception': 'Perception',
    'leadership': 'Leadership',
    'luck': 'Luck',
    'stealing': 'Stealing',
  };
  String get statLabel => _labels[stat] ?? stat;
  String get description =>
      '+$bonus ${statLabel.toLowerCase() == 'max hp' ? 'max HP' : statLabel.toLowerCase()}.';
  String preview(PlayerStats s) => '$statLabel  ${s.get(stat)} to ${s.get(stat) + bonus}';
}

class StatusEffect {
  StatusEffect(this.id, this.durationTurns);
  StatusEffect.fromJson(Json j) : id = j['id'] as String, durationTurns = _i(j['durationTurns'], 1);
  final String id;
  int durationTurns;
  Json toJson() => {'id': id, 'durationTurns': durationTurns};
}

class MetaProgress {
  MetaProgress({this.victoriesCount = 0, this.ngPlusLevel = 0});
  MetaProgress.fromJson(Json j)
    : victoriesCount = _i(j['victoriesCount']),
      ngPlusLevel = _i(j['ngPlusLevel']);
  int victoriesCount;

  /// Highest New Game+ tier unlocked.
  int ngPlusLevel;
  Json toJson() => {'victoriesCount': victoriesCount, 'ngPlusLevel': ngPlusLevel};
}

/// A New Game+ tier. Tier 0 is the first journey.
class DifficultyTier {
  DifficultyTier.fromJson(Json j)
    : tier = _i(j['tier']),
      name = (j['name'] as String?) ?? 'The East Road',
      description = (j['description'] as String?) ?? '',
      enemyHp = _d(j['enemyHp'], 1),
      enemyAttack = _d(j['enemyAttack'], 1),
      shopPrice = _d(j['shopPrice'], 1),
      aggro = _d(j['aggro'], 1),
      foodCost = _d(j['foodCost'], 1),
      startFood = _d(j['startFood']),
      startGold = _i(j['startGold']),
      dailyRegen = _i(j['dailyRegen'], 2);
  final int tier, startGold, dailyRegen;
  final String name, description;
  final double enemyHp, enemyAttack, shopPrice, aggro, foodCost, startFood;

  static final base = DifficultyTier.fromJson(const {'tier': 0});

  /// What differs from the first journey, for the tier picker.
  List<String> describe() {
    String pct(double v) => '+${((v - 1) * 100).round()}%';
    return [
      if (enemyHp != 1) 'Enemy health ${pct(enemyHp)}',
      if (enemyAttack != 1) 'Enemy attack ${pct(enemyAttack)}',
      if (shopPrice != 1) 'Prices ${pct(shopPrice)}',
      if (aggro != 1) 'Ambushes ${pct(aggro)}',
      if (foodCost != 1) 'Travel food ${pct(foodCost)}',
      if (startFood != 0) '${fmtNum(startFood)} starting food',
      if (startGold != 0) '$startGold starting gold',
      if (dailyRegen != 2) dailyRegen == 0 ? 'No daily healing' : 'Daily healing $dailyRegen',
    ];
  }
}

/// Something the player did, or someone they brought, that weakens a boss.
class BossAdvantage {
  BossAdvantage.fromJson(Json j)
    : id = j['id'] as String,
      label = j['label'] as String,
      text = j['text'] as String,
      conditions = Conditions.fromJson(_m(j['conditions'])),
      requiredMet = j['requiredMet'] as String?,
      hp = _d(j['hp'], 1),
      attack = _d(j['attack'], 1),
      defense = _d(j['defense'], 1),
      resistance = _d(j['resistance'], 1),
      stunRounds = _i(j['stunRounds']),
      noReinforcements = j['noReinforcements'] == true;
  final String id, label, text;
  final Conditions conditions;

  /// A dialogue that must have been completed.
  final String? requiredMet;
  final double hp, attack, defense, resistance;
  final int stunRounds;
  final bool noReinforcements;
}

class BossAdvantages {
  BossAdvantages.fromJson(Json j)
    : bossLocationId = _i(j['bossLocationId']),
      hint = j['hint'] as String,
      advantages = _ml(j['advantages']).map(BossAdvantage.fromJson).toList();
  final int bossLocationId;
  final String hint;
  final List<BossAdvantage> advantages;
  String get rumorId => 'rumor_boss_$bossLocationId';
}

/// Content lookups needed while deserialising a save.
abstract interface class ContentLookup {
  CompanionDefinition? companion(String id);
  QuestVariant? questVariant(String id);
}

class GameState {
  GameState({
    required this.runId,
    required this.seed,
    required this.runLayout,
    required this.food,
    required this.gold,
    required this.health,
    required this.stats,
    required this.maxSlots,
    this.metaProgress,
    this.difficulty = 0,
  }) : rngState = seed & 0xFFFFFFFF;

  GameState.fromJson(Json j, ContentLookup content)
    : runId = j['runId'] as String,
      seed = _i(j['seed']),
      difficulty = _i(j['difficulty']),
      rngState = _i(j['rngState'], _i(j['seed'])) & 0xFFFFFFFF,
      dayNumber = _i(j['dayNumber'], 1),
      locationId = _i(j['locationId'], 1),
      branchId = j['branchId'] as String?,
      branchStep = _i(j['branchStep']),
      isComplete = j['isComplete'] == true,
      outcome = RunOutcome.from(j['outcome']),
      endNarrative = j['endNarrative'] as String?,
      playerName = (j['playerName'] as String?) ?? 'The Traveler',
      level = _i(j['level'], 1),
      xp = _i(j['xp']),
      health = _i(j['health'], 100),
      stats = PlayerStats.fromJson(_m(j['stats'])),
      statusEffects = _ml(j['statusEffects']).map(StatusEffect.fromJson).toList(),
      food = _d(j['food']),
      gold = _i(j['gold']),
      items = _ml(j['items']).map(InventoryItem.fromJson).toList(),
      maxSlots = _i(j['maxSlots'], 8),
      equipped = {
        for (final e in _m(j['equipped']).entries) ItemSlot.from(e.key): e.value as String,
      },
      morale = _d(j['morale'], 65),
      dreadActive = j['dreadActive'] == true,
      reputation = _d(j['reputation'], 50),
      weather = WeatherType.from(j['weather']),
      companions = [
        for (final c in _ml(j['companions']))
          if (content.companion(c['id'] as String) case final CompanionDefinition def)
            Companion.fromJson(c, def),
      ],
      firedEventIds = _sl(j['firedEventIds']).toSet(),
      visitedLocationIds = {
        for (final v in (j['visitedLocationIds'] as List? ?? const [1])) _i(v),
      },
      storyFlags = _sl(j['storyFlags']).toSet(),
      clearedLocations = {for (final v in (j['clearedLocations'] as List? ?? const [])) _i(v)},
      starvationTurns = _i(j['starvationTurns']),
      turnHistory = _ml(j['turnHistory']).map(TurnRecord.fromJson).toList(),
      runLayout = RunLayout.fromJson(_m(j['runLayout'])),
      metaProgress = j['metaProgress'] == null
          ? null
          : MetaProgress.fromJson(_m(j['metaProgress'])),
      consecutiveForcedMarches = _i(j['consecutiveForcedMarches']),
      consecutiveStormDays = _i(j['consecutiveStormDays']),
      consecutiveCombatDays = _i(j['consecutiveCombatDays']),
      consecutiveLowMorale = _i(j['consecutiveLowMorale']),
      fatigue = _i(j['fatigue']),
      quests = [
        for (final q in _ml(j['quests']))
          if (content.questVariant(q['variantId'] as String) case final QuestVariant v)
            ActiveQuest.fromJson(q, v),
      ],
      usedShortcutKeys = _sl(j['usedShortcutKeys']).toSet(),
      revealedRumorIds = _sl(j['revealedRumorIds']).toSet(),
      shopPurchases = _m(j['shopPurchases']).map((k, v) => MapEntry(k, _i(v)));

  final String runId;
  final int seed;

  /// New Game+ tier this run is played at.
  final int difficulty;
  int rngState;
  int dayNumber = 1;

  /// Main-road location. While on a branch it stays at the branch's fork;
  /// use `Rules.here` for the place and `Rules.position` for progress.
  int locationId = 1;

  /// The branch being travelled, or null on the main road.
  String? branchId;

  /// 1..branch length while on a branch, otherwise 0.
  int branchStep = 0;
  bool isComplete = false;
  RunOutcome? outcome;
  String? endNarrative;

  String playerName = 'The Traveler';
  int level = 1;
  int xp = 0;
  int health;
  PlayerStats stats;
  List<StatusEffect> statusEffects = [];

  double food;
  int gold;
  List<InventoryItem> items = [];
  int maxSlots;
  Map<ItemSlot, String> equipped = {};

  double morale = 65;
  bool dreadActive = false;
  double reputation = 50;
  WeatherType weather = WeatherType.neutral;

  List<Companion> companions = [];
  Set<String> firedEventIds = {};
  Set<int> visitedLocationIds = {1};
  Set<String> storyFlags = {};
  Set<int> clearedLocations = {};
  int starvationTurns = 0;
  TurnState? currentTurn;
  List<TurnRecord> turnHistory = [];
  final RunLayout runLayout;
  MetaProgress? metaProgress;
  int consecutiveForcedMarches = 0;
  int consecutiveStormDays = 0;
  int consecutiveCombatDays = 0;
  int consecutiveLowMorale = 0;
  List<ActiveQuest> quests = [];
  Set<String> usedShortcutKeys = {};
  Set<String> revealedRumorIds = {};

  /// "locationId:itemId" -> units bought, so shop stock is finite per run.
  Map<String, int> shopPurchases = {};

  /// Companion quest duel in progress (transient).
  ActiveQuest? pendingQuestCombat;

  // ── Derived ──
  MoraleTier get moraleTier => MoraleTier.of(morale);
  ReputationTier get reputationTier => ReputationTier.of(reputation);
  bool hasStatus(String id) => statusEffects.any((e) => e.id == id);
  bool hasCompanion(String id) => companions.any((c) => c.id == id);
  Companion? companionById(String id) => _firstOrNull(companions, (c) => c.id == id);

  void changeHealth(int delta) => health = (health + delta).clamp(0, stats.maxHealth);
  void changeFood(double delta) {
    final next = food + delta;
    food = next < 0.0001 ? 0 : next;
  }

  void changeGold(int delta) => gold = (gold + delta) < 0 ? 0 : gold + delta;
  void changeMorale(double delta) => morale = (morale + delta).clamp(0, 100).toDouble();
  void changeReputation(double delta) => reputation = (reputation + delta).clamp(0, 100).toDouble();

  /// Fatigue points, 0..GameBalance.maxFatigue. See [Rules.fatigueTier].
  int fatigue = 0;
  void changeFatigue(int delta) => fatigue = (fatigue + delta).clamp(0, GameBalance.maxFatigue);

  /// The `fatigued` status is fatigue, not a timed effect.
  void addStatus(String id, int duration) {
    if (id == 'fatigued') {
      changeFatigue(GameBalance.statusFatigue);
    } else if (!hasStatus(id)) {
      statusEffects.add(StatusEffect(id, duration));
    }
  }

  void removeStatus(String id) {
    if (id == 'fatigued') fatigue = 0;
    statusEffects.removeWhere((e) => e.id == id);
  }

  Json toJson() => {
    'runId': runId,
    'seed': seed,
    'difficulty': difficulty,
    'rngState': rngState,
    'dayNumber': dayNumber,
    'locationId': locationId,
    'branchId': branchId,
    'branchStep': branchStep,
    'isComplete': isComplete,
    'outcome': outcome?.name,
    'endNarrative': endNarrative,
    'playerName': playerName,
    'level': level,
    'xp': xp,
    'health': health,
    'stats': stats.toJson(),
    'statusEffects': statusEffects.map((e) => e.toJson()).toList(),
    'food': food,
    'gold': gold,
    'items': items.map((e) => e.toJson()).toList(),
    'maxSlots': maxSlots,
    'equipped': {for (final e in equipped.entries) e.key.name: e.value},
    'morale': morale,
    'dreadActive': dreadActive,
    'reputation': reputation,
    'weather': weather.name,
    'companions': companions.map((c) => c.toJson()).toList(),
    'firedEventIds': firedEventIds.toList(),
    'visitedLocationIds': visitedLocationIds.toList(),
    'storyFlags': storyFlags.toList(),
    'clearedLocations': clearedLocations.toList(),
    'starvationTurns': starvationTurns,
    'turnHistory': turnHistory.map((t) => t.toJson()).toList(),
    'runLayout': runLayout.toJson(),
    'metaProgress': metaProgress?.toJson(),
    'consecutiveForcedMarches': consecutiveForcedMarches,
    'consecutiveStormDays': consecutiveStormDays,
    'consecutiveCombatDays': consecutiveCombatDays,
    'consecutiveLowMorale': consecutiveLowMorale,
    'fatigue': fatigue,
    'quests': quests.map((q) => q.toJson()).toList(),
    'usedShortcutKeys': usedShortcutKeys.toList(),
    'revealedRumorIds': revealedRumorIds.toList(),
    'shopPurchases': shopPurchases,
  };
}

// ───────────────────────── Combat result ─────────────────────────

class CombatResult {
  CombatResult({
    required this.outcome,
    this.roundsFought = 0,
    this.xpGained = 0,
    this.goldGained = 0,
    this.foodGained = 0,
    this.healthDelta = 0,
    this.moraleDelta = 0,
    this.reputationDelta = 0,
    this.injuries = const [],
    this.itemsConsumed = const [],
    this.lootedItems = const [],
    this.daysSpent = 0,
  });
  final CombatOutcome outcome;
  final int roundsFought, xpGained, goldGained, healthDelta, daysSpent;
  final double foodGained, moraleDelta, reputationDelta;
  final List<String> injuries, itemsConsumed, lootedItems;
}

// ───────────────────────── Settings & history ─────────────────────────

enum TextSpeed {
  slow(45),
  normal(22),
  fast(8),
  instant(0);

  const TextSpeed(this.msPerChar);
  final int msPerChar;
  static TextSpeed from(Object? raw) => _enumFromId(values, (v) => v.name, raw, TextSpeed.normal);
}

class AppSettings {
  AppSettings({
    this.soundEnabled = true,
    this.musicVolume = 0.6,
    this.textSpeed = TextSpeed.normal,
    this.showDamageNumbers = true,
    this.confirmActions = true,
  });
  AppSettings.fromJson(Json j)
    : soundEnabled = j['soundEnabled'] != false,
      musicVolume = _d(j['musicVolume'], 0.6),
      textSpeed = TextSpeed.from(j['textSpeed']),
      showDamageNumbers = j['showDamageNumbers'] != false,
      confirmActions = j['confirmActions'] != false;
  bool soundEnabled, showDamageNumbers, confirmActions;
  double musicVolume;
  TextSpeed textSpeed;
  Json toJson() => {
    'soundEnabled': soundEnabled,
    'musicVolume': musicVolume,
    'textSpeed': textSpeed.name,
    'showDamageNumbers': showDamageNumbers,
    'confirmActions': confirmActions,
  };
}

class RunHistoryEntry {
  RunHistoryEntry({
    required this.runId,
    required this.endedAt,
    required this.outcome,
    required this.finalDay,
    required this.finalLocation,
    required this.finalLevel,
    required this.summary,
    this.difficulty = 0,
    this.metaProgress,
  });
  RunHistoryEntry.fromJson(Json j)
    : runId = (j['runId'] as String?) ?? '',
      endedAt = (j['endedAt'] as String?) ?? '',
      outcome = RunOutcome.from(j['outcome']) ?? RunOutcome.abandoned,
      finalDay = _i(j['finalDay']),
      finalLocation = _i(j['finalLocation']),
      finalLevel = _i(j['finalLevel'], 1),
      difficulty = _i(j['difficulty']),
      summary = (j['summary'] as String?) ?? '',
      metaProgress = j['metaProgress'] == null
          ? null
          : MetaProgress.fromJson(_m(j['metaProgress']));
  final String runId, endedAt, summary;
  final RunOutcome outcome;
  final int finalDay, finalLocation, finalLevel, difficulty;
  final MetaProgress? metaProgress;
  Json toJson() => {
    'runId': runId,
    'endedAt': endedAt,
    'outcome': outcome.name,
    'finalDay': finalDay,
    'finalLocation': finalLocation,
    'finalLevel': finalLevel,
    'difficulty': difficulty,
    'summary': summary,
    'metaProgress': metaProgress?.toJson(),
  };
}

// ───────────────────────── Text helpers ─────────────────────────

String fmtNum(num v) => v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

String titleCase(String id) => id
    .split(RegExp(r'[_\s]+'))
    .where((w) => w.isNotEmpty)
    .map((w) => w[0].toUpperCase() + w.substring(1))
    .join(' ');
