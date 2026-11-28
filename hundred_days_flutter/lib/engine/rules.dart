import 'dart:math' as math;

import '../data/game_data.dart';
import 'balance.dart';
import 'bosses.dart';
import 'conditions.dart';
import 'inventory.dart';
import 'models.dart';
import 'rng.dart';
import 'run_layout.dart';

/// Pure rules and derived values shared by the engines and the UI.
abstract final class Rules {
  static GameState newGame({
    String playerName = 'The Traveler',
    MetaProgress? metaProgress,
    int? seed,
    int difficulty = 0,
  }) {
    final data = GameData.instance;
    final tier = data.difficulty(difficulty);
    final now = DateTime.now().millisecondsSinceEpoch;
    final s = seed ?? now % 999999;
    final wins = math.min(metaProgress?.victoriesCount ?? 0, GameBalance.legacyMaxWins);
    final maxHealth = data.startHealth + wins * GameBalance.legacyMaxHealthPerWin;
    return GameState(
      runId: 'run_${now.toRadixString(36)}',
      seed: s,
      runLayout: RunLayoutGenerator.generate(s),
      food: math.max(0, data.startFood + tier.startFood),
      gold: math.max(0, data.startGold + tier.startGold),
      health: maxHealth,
      stats: PlayerStats(
        maxHealth: maxHealth,
        attack: PlayerStats().attack + wins * GameBalance.legacyAttackPerWin,
      ),
      maxSlots: data.startSlots,
      metaProgress: metaProgress,
      difficulty: tier.tier,
    )..playerName = playerName;
  }

  static DifficultyTier tier(GameState g) => GameData.instance.difficulty(g.difficulty);

  /// What past victories add to a new run's start, as text for the title screen.
  static String? legacyText(MetaProgress meta) {
    final wins = math.min(meta.victoriesCount, GameBalance.legacyMaxWins);
    if (wins == 0) return null;
    return 'Veteran of ${meta.victoriesCount} ${meta.victoriesCount == 1 ? 'victory' : 'victories'}: '
        '+${wins * GameBalance.legacyMaxHealthPerWin} max HP, '
        '+${wins * GameBalance.legacyAttackPerWin} attack at the start of every journey'
        '${meta.victoriesCount > GameBalance.legacyMaxWins ? ' (the most it grows)' : ''}.';
  }

  // ── Fatigue ──

  /// 0 rested, 1 fatigued, 2 exhausted.
  static int fatigueTier(GameState g) => g.fatigue >= GameBalance.exhaustedAt
      ? 2
      : g.fatigue >= GameBalance.fatiguedAt
      ? 1
      : 0;

  static String fatigueLabel(GameState g) =>
      const ['Rested', 'Fatigued', 'Exhausted'][fatigueTier(g)];
  static bool isExhausted(GameState g) => fatigueTier(g) == 2;
  static int fatigueAttackPenalty(GameState g) => fatigueTier(g) * GameBalance.fatigueAttackPerTier;
  static int fatigueSpeedPenalty(GameState g) => fatigueTier(g) * GameBalance.fatigueSpeedPerTier;
  static bool canHunt(GameState g) => !isExhausted(g);

  // ── Theft ──

  static bool onHighwaymenRoad(GameState g) => g.locationId <= GameBalance.highwaymenRoadEnd;

  /// Chance the Highwaymen ride down a disreputable player on a travel day.
  static double highwaymenPatrolChance(GameState g) {
    if (!onHighwaymenRoad(g) || g.reputation >= GameBalance.highwaymenPatrolBelowRep) return 0;
    final depth = 1 - g.reputation / GameBalance.highwaymenPatrolBelowRep;
    return GameBalance.highwaymenPatrolMin +
        depth * (GameBalance.highwaymenPatrolMax - GameBalance.highwaymenPatrolMin);
  }

  /// Advantages the player has earned over the boss at [bossLocation].
  static List<BossAdvantage> advantagesAgainst(GameState g, int bossLocation) => [
    for (final a
        in GameData.instance.bossAdvantagesAt(bossLocation)?.advantages ?? const <BossAdvantage>[])
      if (evalConditions(a.conditions, g) &&
          (a.requiredMet == null || g.firedEventIds.contains(a.requiredMet)))
        a,
  ];

  // ── Morale-driven modifiers ──

  static double luckBase(MoraleTier tier) => switch (tier) {
    MoraleTier.inspired => 0.30,
    MoraleTier.steady => 0.25,
    MoraleTier.weary => 0.20,
    MoraleTier.desperate => 0.10,
    MoraleTier.broken => 0.00,
  };

  static double foodCostMultiplier(MoraleTier tier) => switch (tier) {
    MoraleTier.inspired => 0.85,
    MoraleTier.steady || MoraleTier.weary => 1.00,
    MoraleTier.desperate => 1.15,
    MoraleTier.broken => 1.25,
  };

  static double fleeMoralePenalty(MoraleTier tier) => switch (tier) {
    MoraleTier.weary => 0.10,
    MoraleTier.desperate => 0.20,
    MoraleTier.broken => 0.35,
    _ => 0,
  };

  static double luckThreshold(GameState g) =>
      luckBase(g.moraleTier) +
      g.stats.luck / 100 +
      Inventory.bonuses(g).luckModifier +
      g.companions.fold(
        0.0,
        (s, c) => s + c.def.passive.luckModifier + c.def.passive.movementBonus,
      );

  static double goldFindMultiplier(GameState g) =>
      1 +
      Inventory.bonuses(g).goldFindBonus +
      g.companions.fold(0.0, (s, c) => s + c.def.passive.goldFindBonus);

  static bool revealsHidden(GameState g) =>
      Inventory.bonuses(g).revealHiddenLocations ||
      g.companions.any((c) => c.def.passive.revealHiddenLocations);

  static int effectivePerception(GameState g) =>
      g.stats.perception + (revealsHidden(g) ? GameBalance.revealPerceptionBonus : 0);

  /// A shortcut is usable when spotted, or when an innkeeper pointed it out.
  static bool knowsShortcut(GameState g, PathShortcut s) =>
      effectivePerception(g) >= s.perceptionThreshold || g.revealedRumorIds.contains(s.rumorId);

  static List<PathShortcut> shortcutsHere(GameState g) => g.runLayout.activeShortcuts
      .where((s) => s.from == g.locationId && knowsShortcut(g, s))
      .toList();

  // ── Travel ──

  static WeatherType effectiveWeather(GameState g) =>
      g.weather == WeatherType.severe && Inventory.bonuses(g).weatherProtection
      ? WeatherType.poor
      : g.weather;

  static double companionFoodPerTurn(GameState g) =>
      g.companions.fold(0.0, (s, c) => s + c.def.foodCostPerTurn);

  static double _partyFoodModifier(GameState g) {
    final companionMod = g.companions.fold(1.0, (m, c) => m * c.def.passive.foodCostModifier);
    return companionMod *
        foodCostMultiplier(g.moraleTier) *
        (1 - Inventory.bonuses(g).foodCostReduction);
  }

  static bool canForceMarch(GameState g) =>
      g.food >= GameBalance.forcedMarchFoodMultiplier && !isExhausted(g);

  static double moveFoodCost(GameState g, {bool forcedMarch = false, bool shortcut = false}) {
    final double base;
    if (shortcut) {
      base = GameBalance.shortcutFoodCost;
    } else if (effectiveWeather(g) == WeatherType.severe) {
      base = GameBalance.baseFoodCostPerMove;
    } else if (forcedMarch && canForceMarch(g)) {
      base = GameBalance.forcedMarchFoodMultiplier + Inventory.bonuses(g).forcedMarchCostReduction;
    } else {
      base = GameBalance.baseFoodCostPerMove;
    }
    return (base + companionFoodPerTurn(g)) * _partyFoodModifier(g) * tier(g).foodCost;
  }

  static bool isDreadActive(GameState g) {
    if (g.dayNumber < GameBalance.dreadTriggerDay) return false;
    final daysLeft = GameBalance.totalDays - g.dayNumber;
    final locationsLeft = GameBalance.finalLocation - g.locationId;
    return daysLeft > 0 && locationsLeft / daysLeft > GameBalance.dreadPaceRatio;
  }

  // ── Encounter pacing ──

  static ({double npc, double combat}) encounterMultipliers(int loc) {
    final progress = ((loc - 1) / (GameBalance.roadTotalLocations - 1)).clamp(0.0, 1.0);
    var npc =
        GameBalance.encounterNpcChanceEarly +
        progress * (GameBalance.encounterNpcChanceLate - GameBalance.encounterNpcChanceEarly);
    var combat =
        GameBalance.encounterCombatChanceEarly +
        progress * (GameBalance.encounterCombatChanceLate - GameBalance.encounterCombatChanceEarly);
    if (loc >= GameBalance.lateRoadLocationStart) {
      const span = GameBalance.roadTotalLocations - GameBalance.lateRoadLocationStart;
      final late_ = ((loc - GameBalance.lateRoadLocationStart) / span).clamp(0.0, 1.0);
      npc *= 1 + late_ * (GameBalance.lateRoadNpcExtraMult - 1);
      combat *= 1 + late_ * (GameBalance.lateRoadCombatExtraMult - 1);
    }
    return (npc: npc, combat: combat);
  }

  // ── Location text ──

  static String? locationRandomText(GameState g) {
    final texts = GameData.instance.location(g.locationId).randomTexts;
    if (texts.isEmpty) return null;
    final r = nextMulberry32(g.seed ^ g.locationId ^ g.dayNumber);
    return texts[(r.value * texts.length).floor()];
  }

  static String? forageWord(double? y) {
    if (y == null) return null;
    if (y == 0) return 'BARREN';
    if (y < 0.5) return 'SCARCE';
    if (y < 1.0) return 'MEAGRE';
    if (y < 1.5) return 'ADEQUATE';
    if (y < 2.0) return 'PLENTIFUL';
    return 'BOUNTIFUL';
  }

  // ── Danger ──

  static bool bossNearby(GameState g) => Bosses.isBlocked(g.locationId, g.clearedLocations);

  static bool dangerNearby(GameState g) =>
      !g.clearedLocations.contains(g.locationId) &&
      (GameData.instance.location(g.locationId).hostileMobs.isNotEmpty ||
          g.runLayout.eliteAt(g.locationId) != null);

  // ── Progression ──

  static int? xpForNextLevel(int level) {
    final t = GameData.instance.xpThresholds;
    return level >= GameBalance.maxPlayerLevel || level >= t.length ? null : t[level];
  }

  static void tickCompanionXp(GameState g, int amount) {
    for (final c in g.companions) {
      grantCompanionXp(c, amount);
    }
  }

  static void grantCompanionXp(Companion c, int amount) {
    const thresholds = [0, 20, 50, 95, 160];
    c.xp += amount;
    if (c.level < 5 && c.xp >= thresholds[c.level]) c.level++;
  }

  /// Points out every hidden path still ahead. Returns how many were new.
  static int revealPaths(GameState g) => g.runLayout.activeShortcuts
      .where((s) => s.from >= g.locationId && !knowsShortcut(g, s))
      .where((s) => g.revealedRumorIds.add(s.rumorId))
      .length;

  static List<LevelUpChoice> randomLevelUpChoices(double Function() rng, [int count = 3]) {
    final list = [...GameData.instance.levelUpChoices];
    for (var i = list.length - 1; i > 0; i--) {
      final j = (rng() * (i + 1)).floor();
      final t = list[i];
      list[i] = list[j];
      list[j] = t;
    }
    return list.take(math.min(count, list.length)).toList();
  }
}
