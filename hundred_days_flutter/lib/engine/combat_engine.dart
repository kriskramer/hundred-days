import 'dart:math' as math;

import '../data/game_data.dart';
import 'balance.dart';
import 'bosses.dart';
import 'inventory.dart';
import 'models.dart';
import 'rules.dart';

enum CombatPhase { awaitingInput, resolving, finished }

enum LogKind { damage, heal, system, effect, normal }

enum ActorKind { player, companion, enemy, system }

class CombatLogEntry {
  CombatLogEntry(
    this.round,
    this.actor,
    this.actorKind,
    this.text,
    this.kind, {
    this.isCritical = false,
  });
  final int round;
  final String actor, text;
  final ActorKind actorKind;
  final LogKind kind;
  final bool isCritical;
  String get line => actor.isEmpty ? text : '$actor: $text';
}

class CombatEffect {
  CombatEffect(this.id, this.rounds, [this.magnitude = 0]);
  final String id;
  int rounds;
  final double magnitude;
}

class Combatant {
  Combatant({
    required this.name,
    required this.hp,
    required this.maxHp,
    required this.attack,
    required this.defense,
    required this.speed,
  });
  final String name;
  int hp;
  final int maxHp;
  final double attack, defense, speed;
  final List<CombatEffect> effects = [];

  bool get isDown => hp <= 0;
  double get hpRatio => maxHp == 0 ? 0 : hp / maxHp;
  CombatEffect? effect(String id) {
    for (final e in effects) {
      if (e.id == id) return e;
    }
    return null;
  }

  double magnitude(String id) =>
      effects.where((e) => e.id == id).fold(0, (s, e) => s + e.magnitude);
  void hurt(int amount) => hp = math.max(0, hp - amount);
  int heal(int amount) {
    final before = hp;
    hp = math.min(maxHp, hp + amount);
    return hp - before;
  }

  void tickEffects() {
    for (final e in effects) {
      e.rounds--;
    }
    effects.removeWhere((e) => e.rounds <= 0);
  }
}

class CompanionCombatant extends Combatant {
  CompanionCombatant(Companion c)
    : companionId = c.id,
      archetype = c.def.archetype,
      level = c.level,
      specialReady = c.level >= 5,
      guaranteedFleeAtLevel = c.def.guaranteedFleeAtLevel,
      super(
        name: c.name,
        hp: 40 + c.level * 8,
        maxHp: 40 + c.level * 8,
        attack:
            GameBalance.companionAttackBase +
            c.def.combatPower * GameBalance.companionPowerRatio +
            (c.level - 1) * GameBalance.companionAttackPerLevel +
            (c.loyalty > 80 ? 3 : 0),
        defense: 4 + (c.level - 1) * 2,
        speed: 5,
      );
  final String companionId;
  final CompanionArchetype archetype;
  final int level;
  bool specialReady;
  final int? guaranteedFleeAtLevel;
}

class EnemyCombatant extends Combatant {
  EnemyCombatant._(
    this.def, {
    required super.hp,
    required super.attack,
    required super.defense,
    double? resistance,
    this.canCallPack = true,
  }) : resistance = resistance ?? def.physicalResistance,
       super(name: def.name, maxHp: hp, speed: def.baseSpeed.toDouble());

  /// [position] is the road position (see `Rules.position`).
  factory EnemyCombatant.scaled(EnemyDefinition def, num position, [DifficultyTier? tier]) {
    final scale = 1 + math.max(0, (position - def.minLocationId) / 10) * (def.scaleFactor - 1);
    return EnemyCombatant._(
      def,
      hp: ((def.baseHP * scale).floor() * (tier?.enemyHp ?? 1)).floor(),
      attack: ((def.baseAttack * scale).floor() * (tier?.enemyAttack ?? 1)).floorToDouble(),
      defense: (def.baseDefense * scale).floorToDouble(),
    );
  }

  factory EnemyCombatant.boss(
    EnemyDefinition def,
    int playerLevel, {
    DifficultyTier? tier,
    List<BossAdvantage> advantages = const [],
  }) {
    final level = def.fixedStats ? 0 : playerLevel;
    double product(double Function(BossAdvantage a) f) => advantages.fold(1.0, (m, a) => m * f(a));
    final stun = math.min(
      GameBalance.maxBossStunRounds,
      advantages.fold(0, (s, a) => s + a.stunRounds),
    );
    final boss = EnemyCombatant._(
      def,
      hp:
          ((def.baseHP + level * GameBalance.bossHpPerLevel) *
                  (tier?.enemyHp ?? 1) *
                  product((a) => a.hp))
              .round(),
      attack:
          ((def.baseAttack + level * GameBalance.bossAttackPerLevel) *
                  (tier?.enemyAttack ?? 1) *
                  product((a) => a.attack))
              .roundToDouble(),
      defense:
          ((def.baseDefense + level * GameBalance.bossDefensePerLevel) * product((a) => a.defense))
              .roundToDouble(),
      resistance: def.physicalResistance * product((a) => a.resistance),
      canCallPack: !advantages.any((a) => a.noReinforcements),
    );
    if (stun > 0) boss.effects.add(CombatEffect('stunned', stun));
    return boss;
  }

  final EnemyDefinition def;
  final double resistance;
  final bool canCallPack;
  bool isFleeing = false;
  bool get isOut => isDown || isFleeing;
}

/// Who a healing item is used on.
sealed class HealTarget {
  const HealTarget();
}

class HealSelf extends HealTarget {
  const HealSelf();
}

class HealParty extends HealTarget {
  const HealParty();
}

class HealCompanion extends HealTarget {
  const HealCompanion(this.companionId);
  final String companionId;
}

/// Chooses who the player fights in a given context.
abstract final class Encounters {
  /// For a fight the player picks here (no event): each enemy type that may
  /// answer, with the chance (0..1) it is among the foes. Mirrors [build].
  /// Chances can add up to more than 1, since two kinds may come together.
  static List<({EnemyDefinition enemy, double chance})> odds(GameState g) {
    final data = GameData.instance;
    final loc = Rules.here(g);
    final chance = <String, double>{};

    final elite = Rules.eliteHere(g);
    final boss = Rules.bossNearby(g) ? data.enemy(Bosses.enemyByLocation[loc] ?? '') : null;
    final eliteDef = elite != null && !g.clearedLocations.contains(loc)
        ? data.enemyByIdOrName(elite.enemyType)
        : null;
    if ((boss ?? eliteDef) case final EnemyDefinition def) {
      return [(enemy: def, chance: 1.0)];
    }

    final mobs = data.location(loc).mobs.where((m) => !m.isCompanion).toList();
    final hostile = mobs.where((m) => m.aggroPct > 0).toList()
      ..sort((a, b) => b.aggroPct.compareTo(a.aggroPct));
    if (hostile.isNotEmpty) {
      // Each mob rolls in turn; the first two that answer come. If none do,
      // the most aggressive comes alone. Walk every outcome.
      void walk(int i, int taken, double p) {
        if (p == 0) return;
        if (taken == 2 || i == mobs.length) {
          if (taken == 0) chance.update(hostile.first.enemyId, (v) => v + p, ifAbsent: () => p);
          return;
        }
        final hit = (mobs[i].aggroPct / 100).clamp(0.0, 1.0);
        chance.update(mobs[i].enemyId, (v) => v + p * hit, ifAbsent: () => p * hit);
        walk(i + 1, taken + 1, p * hit);
        walk(i + 1, taken, p * (1 - hit));
      }

      walk(0, 0, 1);
    } else {
      final native =
          data.enemies
              .where(
                (e) =>
                    !e.isBoss &&
                    !e.tags.contains('quest_boss') &&
                    !e.tags.contains('no_roam') &&
                    e.minLocationId <= loc,
              )
              .toList()
            ..sort((a, b) => b.minLocationId.compareTo(a.minLocationId));
      final pool = native.take(3).toList();
      for (final e in pool) {
        chance.update(e.id, (v) => v + 1 / pool.length, ifAbsent: () => 1 / pool.length);
      }
    }
    return [
      for (final MapEntry(:key, :value) in chance.entries)
        if (data.enemyByIdOrName(key) case final EnemyDefinition def)
          (enemy: def, chance: math.min(1.0, value)),
    ]..sort((a, b) => b.chance.compareTo(a.chance));
  }

  static List<EnemyCombatant> build(GameState g, GameEvent? event, double Function() rng) {
    final data = GameData.instance;
    final loc = Rules.here(g);
    final pos = Rules.position(g);
    final tier = Rules.tier(g);
    List<EnemyCombatant> named(Iterable<String> ids) => [
      for (final id in ids.take(3))
        if (data.enemyByIdOrName(id) case final EnemyDefinition def)
          EnemyCombatant.scaled(def, pos, tier),
    ];

    if (event?.isBoss ?? Rules.bossNearby(g)) {
      final def = data.enemy(Bosses.enemyByLocation[loc] ?? '');
      if (def != null) {
        return [
          EnemyCombatant.boss(
            def,
            g.level,
            tier: tier,
            advantages: Rules.advantagesAgainst(g, loc),
          ),
        ];
      }
    }
    if (event != null && event.tags.contains('companion_quest_boss')) {
      final def = data.enemy(g.pendingQuestCombat?.step?.enemyId ?? '');
      if (def != null) return [EnemyCombatant.scaled(def, pos, tier)];
    }
    for (final tag in event?.tags ?? const <String>[]) {
      if (tag.startsWith('spawn:')) {
        final def = data.enemyByIdOrName(tag.substring(6));
        if (def != null) return [EnemyCombatant.scaled(def, pos, tier)];
      }
    }
    final elite = Rules.eliteHere(g);
    final eliteHere = elite != null && !g.clearedLocations.contains(loc);
    if (eliteHere && (event == null || event.tags.contains('location_ambush'))) {
      final def = data.enemyByIdOrName(elite.enemyType);
      if (def != null) return [EnemyCombatant.scaled(def, pos, tier)];
    }
    if (event != null && event.tags.contains('bandit')) return named(['bandits']);
    if (event != null && event.tags.contains('wolves')) return named(['wolves']);

    final mobs = data.location(loc).mobs.where((m) => !m.isCompanion).toList();
    final eligible = mobs.where((m) => rng() * 100 < m.aggroPct).take(2).toList();
    if (eligible.isNotEmpty) return named(eligible.map((m) => m.enemyId));

    final hostile = mobs.where((m) => m.aggroPct > 0).toList()
      ..sort((a, b) => b.aggroPct.compareTo(a.aggroPct));
    if (hostile.isNotEmpty) return named([hostile.first.enemyId]);

    // No mob table here: draw the toughest ordinary foe native to this depth.
    final native =
        data.enemies
            .where(
              (e) =>
                  !e.isBoss &&
                  !e.tags.contains('quest_boss') &&
                  !e.tags.contains('no_roam') &&
                  e.minLocationId <= loc,
            )
            .toList()
          ..sort((a, b) => b.minLocationId.compareTo(a.minLocationId));
    final pool = native.take(3).toList();
    return [EnemyCombatant.scaled(pool[(rng() * pool.length).floor()], loc, tier)];
  }
}

/// Round-based combat. All randomness comes from [random].
class CombatEngine {
  CombatEngine({required this.game, required this.enemies, required this.random, this.onChange}) {
    final bonuses = Inventory.bonuses(game);
    player = Combatant(
      name: 'You',
      hp: game.health,
      maxHp: game.stats.maxHealth,
      attack: game.stats.attack + bonuses.attackBonus - Rules.fatigueAttackPenalty(game),
      defense: game.stats.defense + bonuses.defenseBonus,
      speed: game.stats.speed + bonuses.speedBonus - Rules.fatigueSpeedPenalty(game),
    );
    _immuneToTerrify = bonuses.immuneToTerrify;
    _unholyAttack = bonuses.unholyAttackBonus;
    _armorBypass = bonuses.physicalResistanceBonus.clamp(0.0, 1.0).toDouble();
    _initialHp = player.hp;
    companions = game.companions.map(CompanionCombatant.new).toList();

    final fastest = enemies.fold(0.0, (m, e) => math.max(m, e.speed));
    final surpriseChance = math.max(
      0.0,
      (fastest - game.stats.speed) * GameBalance.surpriseRoundThreshold,
    );
    // A foe caught off guard cannot also surprise you.
    surpriseRound = random() < surpriseChance && !enemies.every((e) => e.effect('stunned') != null);
    if (enemies.any((e) => e.def.isBoss)) {
      for (final a in Rules.advantagesAgainst(game, Rules.here(game))) {
        _log('', ActorKind.system, a.text, LogKind.system);
      }
    }
    if (surpriseRound) {
      _log('', ActorKind.system, 'The enemy strikes before you are ready!', LogKind.system);
      _enemyTurn();
      _checkEnd();
    }
    if (enemies.isEmpty) _end(CombatOutcome.victory);
  }

  final GameState game;
  final List<EnemyCombatant> enemies;
  final double Function() random;
  final void Function()? onChange;

  late final Combatant player;
  late final List<CompanionCombatant> companions;
  late final bool _immuneToTerrify;
  late final double _unholyAttack;
  late final double _armorBypass;
  late final int _initialHp;
  late final bool surpriseRound;

  int round = 1;
  CombatPhase phase = CombatPhase.awaitingInput;
  bool isPlayerStunned = false;
  bool isDefending = false;
  final List<CombatLogEntry> log = [];
  final List<String> itemsConsumed = [];
  CombatResult? result;

  int _goldStolen = 0;
  double _foodDelta = 0, _moraleDelta = 0;
  final Map<String, int> _packCalls = {};

  bool get isFinished => phase == CombatPhase.finished;
  bool get isBossFight => enemies.any((e) => e.def.isBoss);
  Iterable<EnemyCombatant> get activeEnemies => enemies.where((e) => !e.isOut);

  // ── What the player may do ──

  bool get canFlee => !activeEnemies.any((e) => e.def.immuneToFlee || e.def.isBoss);
  bool get canNegotiate =>
      activeEnemies.isNotEmpty && activeEnemies.every((e) => !e.def.immuneToNegotiate);

  int _usedCount(String id) => itemsConsumed.where((i) => i == id).length;

  /// Remaining copies in the pack, minus those used in this fight.
  int itemsLeft(String id) => Inventory.count(game, id) - _usedCount(id);

  List<ItemDefinition> get usableItems => [
    for (final id in {for (final i in game.items) i.definitionId})
      if (GameData.instance.item(id) case final ItemDefinition def)
        if (def.usableInCombat && itemsLeft(id) > 0) def,
  ];

  String? itemBlockedReason(ItemDefinition def) {
    if (itemsLeft(def.id) <= 0) return 'None left';
    final limit = def.combatUsesPerBattle;
    if (limit != null && _usedCount(def.id) >= limit) return 'Limit reached ($limit per battle)';
    if (def.id == 'smoke_bomb' && !canFlee) return 'There is no escaping this foe';
    return null;
  }

  double get fleeChance {
    if (!canFlee) return 0;
    if (_escapeArtist != null) return 1;
    final fastest = activeEnemies.fold(0.0, (m, e) => math.max(m, e.speed));
    var chance =
        GameBalance.fleeBaseChance + (_playerSpeed - fastest) * GameBalance.fleeSpeedBonusPerPoint;
    if (companions.any((c) => c.archetype == CompanionArchetype.scout && !c.isDown)) {
      chance += GameBalance.fleeScoutBonus;
    }
    chance -= Rules.fleeMoralePenalty(game.moraleTier);
    return chance.clamp(0.1, 0.95).toDouble();
  }

  double get _playerSpeed => player.speed + player.magnitude('speed_buffed');
  double get _playerDefense => player.defense + player.magnitude('defense_buffed');

  CompanionCombatant? get _escapeArtist {
    for (final c in companions) {
      final at = c.guaranteedFleeAtLevel;
      if (at != null && c.level >= at && !c.isDown && c.specialReady) return c;
    }
    return null;
  }

  // ── Player actions ──

  void attack(EnemyCombatant target) => _playRound(() => _playerAttack(target));

  void defend() => _playRound(() {
    isDefending = true;
    _log('You', ActorKind.player, 'take a defensive stance.', LogKind.normal);
  });

  void useItem(ItemDefinition def, [HealTarget target = const HealSelf()]) {
    if (itemBlockedReason(def) != null) return;
    _playRound(() => _useItem(def, target));
  }

  void flee() {
    if (!canFlee) return;
    _playRound(() {
      final chance = fleeChance;
      final artist = _escapeArtist;
      if (artist != null) {
        artist.specialReady = false;
        _log(
          artist.name,
          ActorKind.companion,
          'vanishes into shadow, pulling you along.',
          LogKind.system,
        );
      }
      if (random() < chance) {
        _end(CombatOutcome.fled);
      } else {
        _log('You', ActorKind.player, "try to flee but can't get away!", LogKind.system);
      }
    }, companionsFight: false);
  }

  void negotiate() {
    if (!canNegotiate) return;
    _playRound(() {
      if (random() < GameBalance.negotiateChance) {
        _log('You', ActorKind.player, 'talk them down. They back off.', LogKind.system);
        _end(CombatOutcome.negotiated);
      } else {
        _log('You', ActorKind.player, 'fail to negotiate. They attack.', LogKind.system);
      }
    }, companionsFight: false);
  }

  void _playRound(void Function() act, {bool companionsFight = true}) {
    if (phase != CombatPhase.awaitingInput) return;
    phase = CombatPhase.resolving;
    if (isPlayerStunned) {
      isPlayerStunned = false;
      _log('You', ActorKind.player, 'are stunned and cannot act.', LogKind.effect);
    } else {
      act();
    }
    if (!isFinished && companionsFight) {
      _companionsAct();
      _checkEnd();
    }
    if (!isFinished) {
      _enemyTurn();
      _checkEnd();
    }
    if (!isFinished) {
      player.tickEffects();
      for (final e in enemies) {
        e.tickEffects();
      }
      isDefending = false;
      round++;
      phase = CombatPhase.awaitingInput;
    }
    onChange?.call();
  }

  void _playerAttack(EnemyCombatant wanted) {
    final target = wanted.isOut ? (activeEnemies.isEmpty ? null : activeEnemies.first) : wanted;
    if (target == null) return;
    final terrified = player.effect('terrified');
    final bard = companions.any((c) => c.archetype == CompanionArchetype.bard && !c.isDown);
    final atk =
        (player.attack +
            (bard ? GameBalance.bardAttackBonus : 0) +
            (_isUnholy(target) ? _unholyAttack : 0) +
            player.magnitude('attack_buffed')) *
        (terrified?.magnitude ?? 1.0);
    final (dmg, crit) = _damage(atk, target.defense, target.resistance * (1 - _armorBypass));
    target.hurt(dmg);
    _log(
      'You',
      ActorKind.player,
      'strike ${target.name} for $dmg damage${crit ? ' — critical hit!' : '.'}',
      LogKind.damage,
      crit: crit,
    );
    if (target.isDown) _logDown(target);
  }

  static bool _isUnholy(EnemyCombatant e) =>
      e.def.behavior == EnemyBehavior.undead || e.def.behavior == EnemyBehavior.spectral;

  void _logDown(Combatant c) =>
      _log('', ActorKind.system, '${c.name} has been defeated.', LogKind.system);

  void _useItem(ItemDefinition def, HealTarget target) {
    _log('You', ActorKind.player, 'use ${def.name}.', LogKind.effect);
    itemsConsumed.add(def.id);

    if (def.id == 'smoke_bomb') {
      _log('You', ActorKind.player, 'slip away through the smoke!', LogKind.system);
      _end(CombatOutcome.fled);
      return;
    }
    final fx = def.activeEffect;
    if (fx == null) return;

    if (fx.healthRestore > 0) _heal(fx.healthRestore, target);
    if (fx.foodRestore > 0) {
      _foodDelta += fx.foodRestore;
      _log('You', ActorKind.player, 'gain ${fmtNum(fx.foodRestore)} food.', LogKind.heal);
    }
    if (fx.moraleRestore > 0) {
      _moraleDelta += fx.moraleRestore;
      _log('You', ActorKind.player, 'recover ${fmtNum(fx.moraleRestore)} morale.', LogKind.heal);
    }
    if (fx.clearsStatusEffect != null && target is! HealCompanion) {
      player.effects.removeWhere((e) => e.id == fx.clearsStatusEffect);
      game.removeStatus(fx.clearsStatusEffect!);
    }
    if (fx.grantsStatusEffect != null) {
      game.addStatus(fx.grantsStatusEffect!, fx.statusDurationTurns);
    }
    // +1 because effects also tick at the end of the round they begin in.
    void buff(String id, String label, double amount) {
      if (amount <= 0) return;
      player.effects.add(CombatEffect(id, fx.buffDurationRounds + 1, amount));
      _log('You', ActorKind.player, 'gain +${fmtNum(amount)} $label.', LogKind.effect);
    }

    buff('attack_buffed', 'attack', fx.tempAttackBonus);
    buff('defense_buffed', 'defense', fx.tempDefenseBonus);
    buff('speed_buffed', 'speed', fx.tempSpeedBonus);

    if (fx.combatDamage > 0) {
      final holyOnly = def.id == 'holy_water';
      final targets = activeEnemies
          .where(
            (e) =>
                !holyOnly ||
                e.def.behavior == EnemyBehavior.undead ||
                e.def.behavior == EnemyBehavior.spectral,
          )
          .toList();
      if (targets.isEmpty) {
        _log('', ActorKind.system, 'It has no effect on the living.', LogKind.system);
      }
      for (final t in targets) {
        t.hurt(fx.combatDamage);
        _log(
          def.name,
          ActorKind.player,
          'deals ${fx.combatDamage} damage to ${t.name}.',
          LogKind.damage,
        );
        if (t.isDown) _logDown(t);
      }
    }
    if (fx.combatEffect == SpecialEffect.stun) {
      for (final t in activeEnemies) {
        if (t.def.behavior == EnemyBehavior.undead) {
          _log(t.name, ActorKind.enemy, 'has no eyes to dazzle.', LogKind.normal);
          continue;
        }
        t.effects.add(CombatEffect('stunned', 1));
        _log('You', ActorKind.player, 'stun ${t.name} for 1 round.', LogKind.effect);
      }
    }
  }

  void _heal(int amount, HealTarget target) {
    void one(Combatant c, ActorKind kind) {
      if (c.isDown) return;
      final healed = c.heal(amount);
      if (healed > 0) {
        _log(
          c.name,
          kind,
          c == player ? 'recover $healed HP.' : 'recovers $healed HP.',
          LogKind.heal,
        );
      }
    }

    switch (target) {
      case HealSelf():
        one(player, ActorKind.player);
      case HealCompanion(:final companionId):
        for (final c in companions) {
          if (c.companionId == companionId) one(c, ActorKind.companion);
        }
      case HealParty():
        one(player, ActorKind.player);
        for (final c in companions) {
          one(c, ActorKind.companion);
        }
    }
  }

  // ── Companions ──

  void _companionsAct() {
    for (final c in companions) {
      if (c.isDown) continue;
      final alive = activeEnemies.toList();
      if (alive.isEmpty) return;

      final tier = game.moraleTier;
      if (tier == MoraleTier.desperate || tier == MoraleTier.broken) {
        if (random() < (tier == MoraleTier.broken ? 0.35 : 0.15)) {
          _log(
            c.name,
            ActorKind.companion,
            'is too desperate to fight and hesitates.',
            LogKind.system,
          );
          continue;
        }
      }
      switch (c.archetype) {
        case CompanionArchetype.warrior || CompanionArchetype.mercenary:
          _companionAttack(c, alive.first);
          if (c.specialReady && player.hpRatio < 0.4) {
            c.specialReady = false;
            player.effects.add(CombatEffect('shield_wall', 1));
            _log(
              c.name,
              ActorKind.companion,
              'activates Shield Wall! You are protected this round.',
              LogKind.system,
            );
          }
        case CompanionArchetype.rogue:
          _companionAttack(c, alive.reduce((a, b) => a.hp < b.hp ? a : b), 1.3);
        case CompanionArchetype.healer:
          if (player.hpRatio < 0.5) {
            final healed = player.heal(8 + c.level * 3);
            _log(c.name, ActorKind.companion, 'heals you for $healed HP.', LogKind.heal);
          } else {
            _companionAttack(c, alive.first, 0.7);
          }
        case CompanionArchetype.bard:
          break; // Passive: +attack for the player while standing.
        case CompanionArchetype.scout || CompanionArchetype.sage || CompanionArchetype.animal:
          _companionAttack(c, alive.first);
      }
    }
  }

  void _companionAttack(CompanionCombatant c, EnemyCombatant target, [double mult = 1]) {
    final (dmg, _) = _damage(c.attack * mult, target.defense, target.resistance);
    target.hurt(dmg);
    _log(c.name, ActorKind.companion, 'attacks ${target.name} for $dmg damage.', LogKind.damage);
    if (target.isDown) _logDown(target);
  }

  // ── Enemies ──

  void _enemyTurn() {
    // Snapshot: reinforcements act from the next round.
    for (final e in [...enemies]) {
      if (e.isOut) continue;
      if (player.isDown) return;
      if (e.effect('stunned') != null) {
        _log(e.name, ActorKind.enemy, 'is stunned and cannot act.', LogKind.effect);
        continue;
      }
      if (e.def.behavior == EnemyBehavior.opportunist && e.hpRatio < 0.3) {
        e.isFleeing = true;
        _log(e.name, ActorKind.enemy, 'turns and flees!', LogKind.system);
        continue;
      }
      EnemyAbility? ability;
      for (final a in e.def.abilities) {
        if (random() < a.probability) {
          ability = a;
          break;
        }
      }
      if (ability == null) {
        _enemyStrike(e, 1, null);
      } else {
        _enemyAbility(e, ability);
      }
    }
  }

  /// null means the player.
  CompanionCombatant? _pickTarget(EnemyCombatant e) {
    final alive = companions.where((c) => !c.isDown).toList();
    if (e.def.behavior == EnemyBehavior.opportunist) {
      CompanionCombatant? weakest;
      var best = player.hpRatio;
      for (final c in alive) {
        if (c.hpRatio < best) {
          best = c.hpRatio;
          weakest = c;
        }
      }
      return weakest;
    }
    if (alive.isEmpty) return null;
    final roll = random();
    const chance = GameBalance.enemyCompanionTargetChance;
    if (roll >= chance) return null;
    return alive[math.min(alive.length - 1, (roll / chance * alive.length).floor())];
  }

  /// Returns damage dealt, or -1 if blocked.
  int _enemyStrike(EnemyCombatant e, double mult, String? abilityName) {
    final target = _pickTarget(e);
    if (target == null) {
      if (player.effect('shield_wall') != null) {
        _log(
          e.name,
          ActorKind.enemy,
          '${abilityName == null ? 'attacks' : 'uses $abilityName'} — blocked by Shield Wall!',
          LogKind.normal,
        );
        return -1;
      }
      final guard = isDefending ? 1 - GameBalance.defendDamageReduction : 1.0;
      final (dmg, _) = _damage(e.attack * mult * guard, _playerDefense, 0);
      player.hurt(dmg);
      _log(
        e.name,
        ActorKind.enemy,
        abilityName == null
            ? 'attacks you for $dmg damage.'
            : 'uses $abilityName on you for $dmg damage.',
        LogKind.damage,
      );
      return dmg;
    }
    final (dmg, _) = _damage(e.attack * mult, target.defense, 0);
    target.hurt(dmg);
    _log(
      e.name,
      ActorKind.enemy,
      abilityName == null
          ? 'attacks ${target.name} for $dmg damage.'
          : 'uses $abilityName on ${target.name} for $dmg damage.',
      LogKind.damage,
    );
    if (target.isDown) {
      _log('', ActorKind.system, '${target.name} is knocked out!', LogKind.system);
    }
    return dmg;
  }

  void _enemyAbility(EnemyCombatant e, EnemyAbility a) {
    var dealt = 0;
    if (a.damageMultiplier > 0) {
      dealt = _enemyStrike(e, a.damageMultiplier, a.name);
      if (dealt < 0) return;
    } else {
      _log(e.name, ActorKind.enemy, 'uses ${a.name}!', LogKind.effect);
    }
    final mag = a.effectMagnitude;
    void note(String text) => _log(e.name, ActorKind.enemy, text, LogKind.effect);
    switch (a.specialEffect) {
      case SpecialEffect.stealGold:
        final stolen = math.min(mag, math.max(0, game.gold - _goldStolen));
        if (stolen > 0) {
          _goldStolen += stolen;
          note('steals $stolen gold!');
        }
      case SpecialEffect.stealFood:
        final stolen = math.min(mag.toDouble(), math.max(0.0, game.food + _foodDelta));
        if (stolen > 0) {
          _foodDelta -= stolen;
          note('grabs ${fmtNum(stolen)} food from your pack!');
        }
      case SpecialEffect.stun:
        isPlayerStunned = true;
        note('stuns you!');
      case SpecialEffect.moraleDamage:
        _moraleDelta -= mag;
        note('saps your will. (−$mag morale)');
      case SpecialEffect.drainHealth:
        final healed = e.heal((dealt * 0.5).floor());
        if (healed > 0) note('drains $healed HP.');
      case SpecialEffect.terrify:
        if (_immuneToTerrify) {
          note('tries to terrify you — your resolve holds firm.');
        } else {
          player.effects.removeWhere((x) => x.id == 'terrified');
          player.effects.add(CombatEffect('terrified', 3, 0.7));
          note('terrifies you! Attacks weakened for 2 rounds.');
        }
      case SpecialEffect.packCall:
        final spawn = GameData.instance.enemy(e.def.packCallSpawnId ?? '');
        final called = _packCalls[e.def.id] ?? 0;
        if (spawn != null && e.canCallPack && called < e.def.packCallSpawnMax) {
          _packCalls[e.def.id] = called + 1;
          enemies.add(EnemyCombatant.scaled(spawn, Rules.position(game), Rules.tier(game)));
          note('calls for backup! ${spawn.name} joins the fight!');
        } else {
          note('calls for backup, but none comes.');
        }
      case null:
        break;
    }
  }

  // ── Resolution ──

  (int, bool) _damage(double attack, double defense, double physRes) {
    const range = GameBalance.damageVarianceMax - GameBalance.damageVarianceMin;
    final variance = GameBalance.damageVarianceMin + random() * range;
    final crit = random() < GameBalance.critChance;
    final raw = (attack - defense * 0.5) * variance * (crit ? GameBalance.critMultiplier : 1.0);
    final resisted = (math.max(1, raw.floor()) * (1 - physRes)).floor();
    return (math.max(1, resisted), crit);
  }

  void _checkEnd() {
    if (isFinished) return;
    if (player.isDown) {
      _end(CombatOutcome.defeat);
    } else if (enemies.every((e) => e.isOut)) {
      _end(CombatOutcome.victory);
    }
  }

  void _end(CombatOutcome outcome) {
    final defeated = enemies.where((e) => e.isDown).toList();
    final fled = enemies.where((e) => e.isFleeing).length;
    final gold = defeated.fold(0, (s, e) => s + e.def.goldReward);
    final lost = math.max(0, _initialHp - player.hp);
    final baseMorale = switch (outcome) {
      CombatOutcome.victory => 8.0,
      CombatOutcome.fled => -3.0,
      CombatOutcome.negotiated => 3.0,
      CombatOutcome.defeat => -12.0,
    };
    result = CombatResult(
      outcome: outcome,
      roundsFought: round,
      xpGained: defeated.fold(0, (s, e) => s + e.def.xpReward) + fled * 5,
      goldGained: (gold * Rules.goldFindMultiplier(game)).floor() - _goldStolen,
      foodGained: defeated.fold(0.0, (s, e) => s + e.def.foodReward) + _foodDelta,
      healthDelta: player.hp - _initialHp,
      moraleDelta: baseMorale + _moraleDelta,
      reputationDelta: outcome == CombatOutcome.victory && fled > 0 ? 5 : 0,
      injuries: lost > 40 ? const ['wounded'] : const [],
      itemsConsumed: List.unmodifiable(itemsConsumed),
      lootedItems: outcome == CombatOutcome.victory
          ? [for (final e in defeated) ...e.def.bossLoot]
          : const [],
    );
    phase = CombatPhase.finished;
  }

  void _log(String actor, ActorKind kind, String text, LogKind logKind, {bool crit = false}) =>
      log.add(CombatLogEntry(round, actor, kind, text, logKind, isCritical: crit));
}
