// The simulated player shared by run_sim.dart and learn_sim.dart.
import 'dart:math' as math;

import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/bosses.dart';
import 'package:hundred_days/engine/combat_engine.dart';
import 'package:hundred_days/engine/dialogue_engine.dart';
import 'package:hundred_days/engine/inventory.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/narrative.dart';
import 'package:hundred_days/engine/quests.dart';
import 'package:hundred_days/engine/rules.dart';
import 'package:hundred_days/engine/turn_engine.dart';

enum Route { hero, neutral, outlaw }

class Arrival {
  Arrival(GameState g)
    : day = g.dayNumber,
      level = g.level,
      hp = g.health,
      gold = g.gold,
      food = g.food,
      rep = g.reputation,
      party = g.companions.map((c) => c.id).toList(),
      edges = Rules.advantagesAgainst(g, g.locationId).length;
  final int day, level, hp, gold, edges;
  final double food, rep;
  final List<String> party;
  bool won = false;
}

/// The decisions a player tunes between attempts.
class Plan {
  Plan(this.route);
  Route route;
  int maxParty = 5;
  Set<String> wish = {for (final c in GameData.instance.companions) c.id};

  /// Force march while at most marchSlack days ahead of schedule. Forage when
  /// food drops under forageAt until it reaches forageTo. Pick fights while
  /// health is above grindHp, as far as location grindTo. repTarget is where a
  /// neutral player steers their name.
  final settings = <String, double>{
    'marchSlack': 6,
    'marchFood': 1,
    'marchMorale': 38,
    'marchStreak': 3,
    'forageAt': 2.5,
    'forageTo': 2.5,
    'forageYield': 0.5,
    'hunt': 0,
    'huntFatigue': 0,
    'campHp': 0.35,
    'bossHp': 0.95,
    'restHp': 0.6,
    'rallyAt': 28,
    'fleeAt': 0.3,
    'grindHp': 2,
    'grindTo': 125,
    'foodStock': 9,
    'reserve': 10,
    'wantBlade': 1,
    'wantMail': 1,
    'eatMargin': 1,
    'potions': 3,
    'holy': 2,
    'flash': 2,
    'greater': 1,
    'wAttack': 5,
    'wDefense': 4,
    'wHealth': 3,
    'wPerception': 2,
    'wantAmulet': 0,
    'quests': 1,
    'shortcuts': 1,
    'daysWeight': 1.5,
    'repTarget': 50,
    'stealTo': 14,
    'stealOften': 0.6,
  };

  /// A setting may differ by stretch of road: up to the Warchief (1), the Lich
  /// (2), the Horseman (3) and Roachak (4), as 'marchFood@3'.
  double at(String name, int loc) =>
      settings['$name@${loc < 32
          ? 1
          : loc < 65
          ? 2
          : loc < 93
          ? 3
          : 4}'] ??
      settings[name]!;
}

class Player {
  /// [wins] earlier victories carry their New Game+ stat bump; a player at
  /// tier N has won at least N times.
  Player(int seed, this.plan, int tier, {int? wins})
    : route = plan.route,
      maxParty = plan.maxParty,
      g = Rules.newGame(
        seed: seed,
        difficulty: tier,
        metaProgress: MetaProgress(victoriesCount: wins ?? tier),
      ),
      r = math.Random(seed) {
    e = TurnEngine(g, onCombat: (ev) => pending = ev, onOptionalDialogue: road.add);
  }
  final GameState g;
  final Plan plan;
  final Route route;
  final int maxParty;
  final math.Random r;
  late final TurnEngine e;
  GameEvent? pending;
  final road = <GameEvent>[];
  final arrivals = <int, Arrival>{};
  final talked = <String>{};
  int fights = 0, hungryDays = 0;
  final actions = <PlayerAction, int>{};

  bool get outlaw => route == Route.outlaw;
  ItemDefinition? def(String id) => GameData.instance.item(id);

  void play() {
    var guard = 0;
    while (!g.isComplete && guard++ < 1500) {
      if (e.levelUpChoices case final List<LevelUpChoice> list) {
        double score(LevelUpChoice c) => switch (c.stat) {
          'attack' => plan.at('wAttack', g.locationId),
          'defense' => plan.at('wDefense', g.locationId),
          'maxHealth' => plan.at('wHealth', g.locationId),
          'perception' => plan.at('wPerception', g.locationId),
          _ => 1,
        };
        e.submitLevelUpChoice(list.reduce((a, b) => score(a) >= score(b) ? a : b));
      } else if (pending != null) {
        final ev = pending;
        pending = null;
        resolve(ev, null);
      } else {
        day();
      }
    }
  }

  // ── Combat ──

  void resolve(GameEvent? turnEvent, GameEvent? roadEvent) {
    fights++;
    final event = turnEvent ?? roadEvent;
    final c = CombatEngine(
      game: g,
      enemies: Encounters.build(g, event, e.random),
      random: e.random,
    );
    for (var n = 0; n < 300 && !c.isFinished; n++) {
      ItemDefinition? can(String id) {
        final d = def(id)!;
        return c.itemsLeft(id) > 0 && c.itemBlockedReason(d) == null ? d : null;
      }

      final foe = c.activeEnemies.reduce((a, b) => a.hp <= b.hp ? a : b);
      final ratio = c.player.hpRatio;
      final stunned = foe.effect('stunned') != null;
      final unholy =
          foe.def.behavior == EnemyBehavior.spectral || foe.def.behavior == EnemyBehavior.undead;
      final spare = c.isBossFight || Inventory.count(g, 'healing_potion') > 2;
      if (c.isBossFight && n == 0 && can('battle_draught') != null) {
        c.useItem(can('battle_draught')!);
      } else if (c.isBossFight && unholy && can('holy_water') != null) {
        c.useItem(can('holy_water')!);
      } else if (c.isBossFight && ratio < 0.4 && !stunned && can('flash_powder') != null) {
        c.useItem(can('flash_powder')!);
      } else if (ratio < (c.isBossFight ? 0.45 : 0.3) &&
          spare &&
          (can('greater_healing_potion') ?? can('healing_potion')) != null) {
        c.useItem((can('greater_healing_potion') ?? can('healing_potion'))!);
      } else if (ratio < plan.at('fleeAt', g.locationId) && c.canFlee) {
        c.flee();
      } else {
        c.attack(foe);
      }
    }
    e.resolveCombat(c.result!, roadEvent: roadEvent);
    wear();
  }

  /// Puts on whatever is better than what is worn.
  void wear() {
    if (g.isComplete) return;
    const worth = {
      'travelers_blade': 1,
      'hunters_bow': 2,
      'silver_blade': 3,
      'relic_blade': 4,
      'leather_armor': 1,
      'shadow_shroud': 2,
      'chainmail': 3,
      'amulet_of_resolve': 2,
    };
    for (final i in [...g.items]) {
      final d = def(i.definitionId)!;
      if (!d.isEquippable || Inventory.isEquipped(g, d.id)) continue;
      final now = g.equipped[d.slot];
      if (now == null || (worth[d.id] ?? 0) > (worth[now] ?? 0)) Inventory.equip(g, d.id);
    }
  }

  // ── Talking ──

  void talk(String id, {String? companionId}) {
    final d = Dialogues.get(id);
    if (d == null || g.isComplete) return;
    final s = DialogueSession(d, g, companionId: companionId);
    double score(DialogueChoice c) {
      final o = c.outcome;
      var v = r.nextDouble() * 0.5 + o.xpGained * 0.1 + o.moraleDelta * 0.1;
      if (o.companionEffect?.type == CompanionEffectType.recruit) {
        v += g.companions.length < maxParty && plan.wish.contains(o.companionEffect!.companionId)
            ? 50
            : -50;
      }
      v +=
          o.reputationDelta *
          switch (route) {
            Route.hero => 1.0,
            Route.outlaw => g.reputation > plan.at('stealTo', g.locationId) ? -1.0 : 0.2,
            Route.neutral => ((plan.at('repTarget', g.locationId) - g.reputation) / 10).clamp(
              -1.0,
              1.0,
            ),
          };
      v +=
          o.gold * 0.05 +
          o.food * (g.food < 6 ? 0.8 : 0.2) +
          o.health * 0.02 -
          o.daysSpent * plan.at('daysWeight', g.locationId);
      if (o.flagsSet.isNotEmpty && !outlaw) v += 1;
      if (o.nextNodeId != null) v += 0.3;
      return v;
    }

    for (var n = 0; n < 60 && !s.isComplete; n++) {
      final open = s.choices.where((c) => c.enabled).map((c) => c.choice).toList();
      if (open.isEmpty) {
        s.advance();
      } else {
        s.choose(open.reduce((a, b) => score(a) >= score(b) ? a : b));
      }
    }
    final fight = e.applyDialogue(s.outcome, companionId: companionId);
    if (fight != null && !g.isComplete) resolve(null, fight);
  }

  void talkHere() {
    for (final ev in [...road]) {
      if (e.isBusy) return;
      road.remove(ev);
      talk(ev.id);
    }
    for (final id in [...e.pendingDialogues]) {
      if (e.isBusy) return;
      e.pendingDialogues.remove(id);
      talk(id);
    }
    for (var n = 0; n < 3 && !e.isBusy; n++) {
      final d = Dialogues.forLocation(g);
      if (d == null || !talked.add('${d.id}${g.locationId}')) break;
      talk(d.id);
    }
    for (final slot in g.runLayout.npcSlots) {
      if (!e.isBusy && slot.locationId == g.locationId && Narrative.canShowNpcSlot(g, slot)) {
        talk(slot.dialogueId);
      }
    }
    for (final q in Quests.allHere(g)) {
      final id = q.step?.dialogueId;
      if (plan.at('quests', g.locationId) > 0.5 && !e.isBusy && id != null && talked.add(id)) {
        talk(id);
      }
    }
    for (final c in [...g.companions]) {
      if (e.isBusy) return;
      final d = Dialogues.forCompanion(c.id, g);
      if (d != null && !d.repeatable) talk(d.id, companionId: c.id);
    }
  }

  // ── Supplies ──

  void buy(String id, int want, {int reserve = 0}) {
    while (Inventory.count(g, id) < want) {
      final offer = Shops.offers(g).where((o) => o.def.id == id).firstOrNull;
      if (offer == null || offer.remaining == 0 || g.gold - offer.price < reserve) return;
      if (Shops.buy(g, id) != null) return;
    }
  }

  void gear(String id, List<String> instead) {
    final have = [id, ...instead].any((x) => Inventory.count(g, x) > 0);
    if (!have) {
      buy(id, 1);
      if (Inventory.count(g, id) > 0) {
        for (final old in [...g.items]) {
          final d = def(old.definitionId)!;
          if (d.slot == def(id)!.slot && d.id != id && d.isEquippable) Inventory.sell(g, d.id);
        }
        Inventory.equip(g, id);
      }
    }
  }

  void shop() {
    if (Shops.at(g) == null) return;
    wear();
    for (final i in [...g.items]) {
      final d = def(i.definitionId)!;
      if (d.isEquippable && !Inventory.isEquipped(g, d.id) && d.isSellable) {
        Inventory.sell(g, d.id);
      }
    }
    if (g.food < 5) {
      buy('dried_rations', 2);
      buy('hunters_jerky', 1);
    }
    if (plan.at('wantBlade', g.locationId) > 0.5) gear('silver_blade', const []);
    if (plan.at('wantMail', g.locationId) > 0.5) gear('chainmail', const []);
    gear('travelers_blade', const ['silver_blade', 'hunters_bow']);
    gear('leather_armor', const ['chainmail']);
    stockFood();
    buy(
      'healing_potion',
      plan.at('potions', g.locationId).round(),
      reserve: plan.at('reserve', g.locationId).round(),
    );
    if (g.locationId >= 27) {
      buy(
        'holy_water',
        plan.at('holy', g.locationId).round(),
        reserve: plan.at('reserve', g.locationId).round(),
      );
      buy(
        'flash_powder',
        plan.at('flash', g.locationId).round(),
        reserve: plan.at('reserve', g.locationId).round(),
      );
      buy(
        'greater_healing_potion',
        plan.at('greater', g.locationId).round(),
        reserve: plan.at('reserve', g.locationId).round(),
      );
      if (plan.at('wantAmulet', g.locationId) > 0.5) {
        buy('amulet_of_resolve', 1, reserve: plan.at('reserve', g.locationId).round());
        wear();
      }
      buy('battle_draught', 1, reserve: plan.at('reserve', g.locationId).round());
    }
  }

  void stockFood() {
    for (final id in ['dried_rations', 'hunters_jerky', 'hearty_meal']) {
      while (stock() < plan.at('foodStock', g.locationId)) {
        final had = Inventory.count(g, id);
        buy(id, had + 1);
        if (Inventory.count(g, id) == had) break;
      }
    }
  }

  /// Rough food in hand and pack.
  double stock() => [
    for (final id in ['dried_rations', 'hunters_jerky', 'hearty_meal'])
      Inventory.count(g, id) * 3.0,
  ].fold(g.food, (a, b) => a + b);

  var gathering = false;

  void eat() {
    for (final id in ['dried_rations', 'hunters_jerky', 'hearty_meal']) {
      while (g.food <
              Rules.moveFoodCost(g, forcedMarch: true) + plan.at('eatMargin', g.locationId) &&
          Inventory.count(g, id) > 0) {
        Inventory.useOnRoad(g, id);
      }
    }
    if (g.health < g.stats.maxHealth * 0.3 && Inventory.count(g, 'healing_potion') > 2) {
      Inventory.useOnRoad(g, 'healing_potion');
    }
    if (g.morale < 25) Inventory.useOnRoad(g, 'spirit_tonic');
  }

  // ── The day ──

  void day() {
    talkHere();
    if (e.isBusy || g.isComplete || pending != null) return;
    shop();
    eat();

    final loc = GameData.instance.location(g.locationId);
    if (!Rules.bossNearby(g) &&
        g.health > g.stats.maxHealth * plan.at('grindHp', g.locationId) &&
        g.locationId <= plan.at('grindTo', g.locationId) &&
        Rules.dangerNearby(g)) {
      resolve(null, null);
      return;
    }
    final hp = g.health / g.stats.maxHealth;
    final slack = (100 - g.dayNumber) - (125 - g.locationId) / 1.75;
    final bossHere = Rules.bossNearby(g);
    if (bossHere) {
      // Standing at a boss: rest is not offered, so fight.
      arrivals.putIfAbsent(g.locationId, () => Arrival(g));
      final loc = g.locationId;
      resolve(null, null);
      if (g.clearedLocations.contains(loc)) arrivals[loc]!.won = true;
      return;
    }
    final bossAhead = Bosses.eventByLocation.keys.any(
      (b) => b > g.locationId && b - g.locationId <= 2 && !g.clearedLocations.contains(b),
    );

    if (g.food < plan.at('forageAt', g.locationId)) gathering = true;
    if (g.food >= math.max(plan.at('forageAt', g.locationId), plan.at('forageTo', g.locationId))) {
      gathering = false;
    }

    TurnAction act;
    final quest = Quests.allHere(g)
        .where(
          (q) => q.step!.type == QuestStepType.search || q.step!.type == QuestStepType.miniboss,
        )
        .firstOrNull;
    final type = quest?.step?.type;
    if (plan.at('quests', g.locationId) > 0.5 && type == QuestStepType.search) {
      act = TurnAction.forage(quest: quest);
    } else if (plan.at('quests', g.locationId) > 0.5 &&
        type == QuestStepType.miniboss &&
        hp > 0.8) {
      act = TurnAction.forage(quest: quest);
    } else if (loc.isTown &&
        g.gold >= 10 &&
        (hp < plan.at('restHp', g.locationId) || g.morale < plan.at('rallyAt', g.locationId) + 7)) {
      act = const TurnAction.rest(atInn: true);
    } else if (gathering &&
        !loc.isTown &&
        (loc.huntYield ?? 0) >= plan.at('forageYield', g.locationId)) {
      // Hunt while no more tired than the plan tolerates.
      final hunt =
          plan.at('hunt', g.locationId) > 0.5 &&
          Rules.canHunt(g) &&
          g.fatigue <= plan.at('huntFatigue', g.locationId);
      act = TurnAction.forage(hunt: hunt);
    } else if (bossAhead && hp < plan.at('bossHp', g.locationId) && g.food > 2.5 && slack > -4) {
      act = loc.isTown ? const TurnAction.rally() : TurnAction.camp;
    } else if (hp < plan.at('campHp', g.locationId) && g.food > 2 && !loc.isTown) {
      act = TurnAction.camp;
    } else if (g.morale < plan.at('rallyAt', g.locationId) && g.food > 2.5) {
      act = const TurnAction.rally();
    } else if (outlaw &&
        loc.canSteal &&
        g.reputation > plan.at('stealTo', g.locationId) &&
        slack > -6 &&
        r.nextDouble() < plan.at('stealOften', g.locationId)) {
      act = TurnAction.steal;
    } else {
      // Do not stride past someone worth meeting.
      final someone = GameData.instance.companions.any((c) {
        final at = c.recruitLocationId;
        return at != null &&
            at > g.locationId &&
            at - g.locationId <= 3 &&
            !g.hasCompanion(c.id) &&
            g.companions.length < maxParty &&
            plan.wish.contains(c.id) &&
            c.recruitBlocked(g.reputation) == null &&
            at - g.locationId < 3;
      });
      final shopNext = GameData.instance.shopAt(g.locationId + 1) != null;
      final cost = Rules.moveFoodCost(g, forcedMarch: true);
      final march =
          !someone &&
          !shopNext &&
          slack < plan.at('marchSlack', g.locationId) &&
          g.food > cost + plan.at('marchFood', g.locationId) &&
          g.morale > plan.at('marchMorale', g.locationId) &&
          g.consecutiveForcedMarches < plan.at('marchStreak', g.locationId) &&
          Rules.effectiveWeather(g) != WeatherType.severe;
      final short = plan.at('shortcuts', g.locationId) < 0.5
          ? null
          : Rules.shortcutsHere(g).firstOrNull;
      act = short != null
          ? TurnAction.move(shortcutTo: short.to)
          : TurnAction.move(forcedMarch: march);
    }
    road.clear();
    actions[act.action] = (actions[act.action] ?? 0) + 1;
    final before = g.starvationTurns;
    e.submit(act);
    if (g.starvationTurns > before) hungryDays++;
  }
}
