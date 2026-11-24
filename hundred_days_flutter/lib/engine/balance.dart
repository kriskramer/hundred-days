/// Formula-coupled balance constants. Editing one of these is a logic change.
abstract final class GameBalance {
  static const double baseFoodCostPerMove = 1.0;
  static const double forcedMarchFoodMultiplier = 1.5;
  static const double shortcutFoodCost = 2.0;
  static const int maxLocationsPerTurn = 3;

  static const double critChance = 0.10;
  static const double critMultiplier = 1.75;
  static const double damageVarianceMin = 0.80;
  static const double damageVarianceMax = 1.20;
  static const double defendDamageReduction = 0.40;
  static const double fleeBaseChance = 0.40;
  static const double fleeSpeedBonusPerPoint = 0.05;
  static const double fleeScoutBonus = 0.15;
  static const double surpriseRoundThreshold = 0.04;
  static const int bardAttackBonus = 1;
  static const double enemyCompanionTargetChance = 0.30;
  static const double negotiateChance = 0.30;

  static const double dreadMoralePenaltyPerTurn = 3;
  static const int dreadTriggerDay = 70;
  static const double dreadPaceRatio = 1.5;
  static const int rallyBaseMoraleGain = 10;
  static const int rallyLeadershipMultiplier = 2;

  static const int starvationHealthBase = 10;
  static const int starvationHealthPerTurn = 5;
  static const int starvationHealthMax = 40;
  static const int starvationMoraleBase = 8;
  static const int starvationMoralePerTurn = 2;
  static const int starvationMoraleMax = 20;

  static const int totalDays = 100;
  static const int roadTotalLocations = 125;
  static const int finalLocation = 125;
  static const int lateRoadLocationStart = 96;
  static const double encounterNpcChanceEarly = 1.18;
  static const double encounterNpcChanceLate = 0.80;
  static const double encounterCombatChanceEarly = 0.88;
  static const double encounterCombatChanceLate = 1.10;
  static const double lateRoadNpcExtraMult = 0.86;
  static const double lateRoadCombatExtraMult = 1.16;
  static const double locationAggroBaseMult = 0.85;
  static const double hazardAmbushChancePerDanger = 0.045;

  /// Boss growth per player level. Kept below what a level gives the player,
  /// so levelling always helps.
  static const double bossHpPerLevel = 6;
  static const double bossAttackPerLevel = 0.75;
  static const double bossDefensePerLevel = 0.5;

  /// Companion attack = base + combatPower × ratio + level growth.
  static const double companionAttackBase = 2;
  static const double companionPowerRatio = 0.25;
  static const int companionAttackPerLevel = 2;

  /// How far ahead innkeepers gossip about people and bosses.
  static const int rumorRange = 40;

  static const int baseInventorySlots = 8;
  static const int packInventorySlots = 10;
  static const int maxPlayerLevel = 10;
  static const double merchantRingDiscount = 0.80;
  static const double sellRatio = 0.5;
  static const int innGoldCost = 10;

  /// Perception granted while an equipped item or companion reveals hidden
  /// places (see docs/game/GAPS.md, G-05 / G-16).
  static const int revealPerceptionBonus = 3;

  /// Hidden-cache event multiplier while something reveals hidden places.
  static const double revealCacheMultiplier = 2.5;
}
