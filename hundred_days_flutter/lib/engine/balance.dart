/// Formula-coupled balance constants. Editing one of these is a logic change.
abstract final class GameBalance {
  static const double baseFoodCostPerMove = 1.0;
  static const double forcedMarchFoodMultiplier = 1.5;
  static const double shortcutFoodCost = 2.0;
  static const int maxLocationsPerTurn = 3;

  // Branch routes (PLAN_BRANCH_ROUTES section 2): a forced march on a `hard` route.
  static const double branchForcedMarchFood = 2.5;
  static const int branchForcedMarchFatigue = 2;
  static const double branchForcedMarchMoraleMult = 1.5;

  // Branch rewards (section 5). Cache gold is base + position / divisor; a
  // guardian's prize is a loot roll one tier up plus prize gold.
  static const int branchCacheGoldBase = 5;
  static const int branchCacheGoldPositionDivisor = 5;
  static const int branchPrizeGoldBase = 15;
  static const int branchPrizeGoldPositionDivisor = 4;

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

  /// Advantages stack, but nobody stands stunned for longer than this.
  static const int maxBossStunRounds = 4;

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

  // ── Fatigue (0..maxFatigue). Fatigued from [fatiguedAt], exhausted from
  // [exhaustedAt]. Each tier costs attack, speed and daily morale.
  static const int maxFatigue = 9;
  static const int fatiguedAt = 3;
  static const int exhaustedAt = 6;
  static const int huntFatigue = 3;

  /// Fatigue a bad night (the `fatigued` status) adds.
  static const int statusFatigue = 3;
  static const int restFatigueRecovery = 3;
  static const int dailyFatigueRecovery = 1;
  static const int fatigueAttackPerTier = 2;
  static const int fatigueSpeedPerTier = 2;
  static const double fatigueMoralePerTier = 2;

  /// A hunt goes wrong this often, for 3 + 0..(danger + 2) damage.
  static const double huntInjuryChance = 0.30;

  // ── Theft. Someone may come after you, caught or not.
  static const double stealFightChanceCaught = 0.60;
  static const double stealFightChanceClean = 0.15;

  /// Highwaymen patrol the East Senin Road up to this location, guarding
  /// travelers. They answer thefts there and ride down disreputable players.
  static const int highwaymenRoadEnd = 27;
  static const double highwaymenTheftShare = 0.5;

  /// Patrol chance on a travel day at reputation 39, rising to the max at 0.
  static const double highwaymenPatrolMin = 0.08;
  static const double highwaymenPatrolMax = 0.25;
  static const double highwaymenPatrolBelowRep = 40;

  // ── New Game+ reward: each win adds this to every later start, up to
  // [legacyMaxWins] wins.
  static const int legacyMaxWins = 5;
  static const int legacyMaxHealthPerWin = 5;
  static const int legacyAttackPerWin = 1;
}
