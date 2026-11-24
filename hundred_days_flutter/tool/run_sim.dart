// Balance tool: plays whole runs with a competent simulated player and reports
// what they carry on reaching each boss and how those fights go.
// Run with `dart run tool/run_sim.dart [runs] [difficultyTier] [maxParty]`.
import 'dart:io';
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

class Player {
  Player(int seed, this.route, int tier, this.maxParty)
    : g = Rules.newGame(seed: seed, difficulty: tier),
      r = math.Random(seed) {
    e = TurnEngine(g, onCombat: (ev) => pending = ev, onOptionalDialogue: road.add);
  }
  final GameState g;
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
        int score(LevelUpChoice c) => switch (c.stat) {
          'attack' => 5,
          'defense' => 4,
          'maxHealth' => 3,
          'perception' => 2,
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
      } else if (ratio < 0.3 && c.canFlee) {
        c.flee();
      } else {
        c.attack(foe);
      }
    }
    e.resolveCombat(c.result!, roadEvent: roadEvent);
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
        v += g.companions.length < maxParty ? 50 : -50;
      }
      v += o.reputationDelta * (route == Route.hero ? 1.0 : (outlaw ? -1.0 : 0.1));
      v += o.gold * 0.05 + o.food * (g.food < 6 ? 0.8 : 0.2) + o.health * 0.02 - o.daysSpent * 1.5;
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
    final step = Quests.here(g)?.step;
    if (!e.isBusy && step?.dialogueId != null && talked.add(step!.dialogueId!)) {
      talk(step.dialogueId!);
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
    if (g.food < 5) {
      buy('dried_rations', 2);
      buy('hunters_jerky', 1);
    }
    gear('silver_blade', const []);
    gear('chainmail', const []);
    gear('travelers_blade', const ['silver_blade', 'hunters_bow']);
    gear('leather_armor', const ['chainmail']);
    buy('healing_potion', 3, reserve: 10);
    if (g.locationId >= 27) {
      buy('holy_water', 2, reserve: 10);
      buy('flash_powder', 2, reserve: 10);
      buy('greater_healing_potion', 1, reserve: 10);
      buy('battle_draught', 1, reserve: 10);
    }
    if (g.food < 9) buy('dried_rations', 3, reserve: 10);
  }

  void eat() {
    for (final id in ['dried_rations', 'hunters_jerky', 'hearty_meal']) {
      while (g.food < 2.5 && Inventory.count(g, id) > 0) {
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

    TurnAction act;
    final quest = Quests.here(g);
    final type = quest?.step?.type;
    if (type == QuestStepType.search && slack > 0) {
      act = TurnAction.forage(quest: quest);
    } else if (type == QuestStepType.miniboss && hp > 0.8) {
      act = TurnAction.forage(quest: quest);
    } else if (loc.isTown && g.gold >= 10 && (hp < 0.6 || g.morale < 35)) {
      act = const TurnAction.rest(atInn: true);
    } else if (g.food < 2.5 && !loc.isTown && (loc.huntYield ?? 0) >= 0.5) {
      act = const TurnAction.forage();
    } else if (bossAhead && hp < 0.95 && g.food > 2.5 && slack > -4) {
      act = loc.isTown ? const TurnAction.rally() : TurnAction.camp;
    } else if (hp < 0.35 && g.food > 2 && !loc.isTown) {
      act = TurnAction.camp;
    } else if (g.morale < 28 && g.food > 2.5) {
      act = const TurnAction.rally();
    } else if (outlaw && loc.canSteal && g.reputation > 14 && slack > -6 && r.nextDouble() < 0.6) {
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
            c.recruitBlocked(g.reputation) == null &&
            at - g.locationId < 3;
      });
      final shopNext = GameData.instance.shopAt(g.locationId + 1) != null;
      final cost = Rules.moveFoodCost(g, forcedMarch: true);
      final march =
          !someone &&
          !shopNext &&
          slack < 6 &&
          g.food > cost + 1 &&
          g.morale > 38 &&
          g.consecutiveForcedMarches < 3 &&
          Rules.effectiveWeather(g) != WeatherType.severe;
      final short = Rules.shortcutsHere(g).firstOrNull;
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

Future<void> main(List<String> args) async {
  await GameData.load((p) => File(p).readAsString());
  final runs = args.isEmpty ? 300 : int.parse(args.first);
  final tier = args.length < 2 ? 0 : int.parse(args[1]);
  final maxParty = args.length < 3 ? 5 : int.parse(args[2]);
  for (final route in Route.values) {
    final players = [
      for (var s = 1; s <= runs; s++) Player(s * 7919, route, tier, maxParty)..play(),
    ];
    double avg(Iterable<num> v) => v.isEmpty ? 0 : v.reduce((a, b) => a + b) / v.length;
    int count(RunOutcome o) => players.where((p) => p.g.outcome == o).length;
    stdout.writeln(
      '\n${route.name}: $runs runs — victory ${count(RunOutcome.victory)}, '
      'defeat ${count(RunOutcome.defeat)}, timeout ${count(RunOutcome.timeout)}, '
      'unfinished ${players.where((p) => !p.g.isComplete).length}; '
      'avg end day ${avg(players.map((p) => p.g.dayNumber)).round()} '
      'loc ${avg(players.map((p) => p.g.locationId)).round()}, '
      'rep ${avg(players.map((p) => p.g.reputation)).round()}',
    );
    for (final b in Bosses.eventByLocation.keys) {
      final a = players.map((p) => p.arrivals[b]).nonNulls.toList();
      if (a.isEmpty) continue;
      final party = <String, int>{};
      for (final x in a) {
        for (final id in x.party) {
          party[id] = (party[id] ?? 0) + 1;
        }
      }
      final top = party.entries.toList()..sort((x, y) => y.value.compareTo(x.value));
      stdout.writeln(
        '  boss $b: reached ${a.length}, won ${a.where((x) => x.won).length} '
        '(${(avg(a.map((x) => x.won ? 100 : 0))).round()}%) | '
        'day ${avg(a.map((x) => x.day)).round()} lvl ${avg(a.map((x) => x.level)).toStringAsFixed(1)} '
        'hp ${avg(a.map((x) => x.hp)).round()} gold ${avg(a.map((x) => x.gold)).round()} '
        'food ${avg(a.map((x) => x.food)).toStringAsFixed(1)} rep ${avg(a.map((x) => x.rep)).round()} '
        'edges ${avg(a.map((x) => x.edges)).toStringAsFixed(1)} | '
        '${top.take(6).map((x) => '${x.key} ${(x.value / a.length * 100).round()}%').join(', ')}',
      );
    }
    final elsewhere = players.where(
      (p) => p.g.outcome == RunOutcome.defeat && !Bosses.isBossLocation(p.g.locationId),
    );
    final starving = elsewhere.where((p) => p.g.starvationTurns > 0).length;
    stdout.writeln(
      '  died on the road: ${elsewhere.length} (starving: $starving) | '
      'hungry days ${avg(players.map((p) => p.hungryDays)).toStringAsFixed(1)} '
      'fights ${avg(players.map((p) => p.fights)).toStringAsFixed(1)} | '
      '${PlayerAction.values.map((a) => '${a.name} ${avg(players.map((p) => p.actions[a] ?? 0)).toStringAsFixed(1)}').where((t) => !t.endsWith(' 0.0')).join(', ')}',
    );
  }
}
