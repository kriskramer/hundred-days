import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/balance.dart';
import 'package:hundred_days/engine/bosses.dart';
import 'package:hundred_days/engine/combat_engine.dart';
import 'package:hundred_days/engine/dialogue_engine.dart';
import 'package:hundred_days/engine/inventory.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/narrative.dart';
import 'package:hundred_days/engine/quests.dart';
import 'package:hundred_days/engine/rng.dart';
import 'package:hundred_days/engine/rules.dart';
import 'package:hundred_days/engine/turn_engine.dart';

import '../helpers/test_game.dart';

const runCount = 200;

class RunReport {
  RunReport(this.seed, this.strong);
  final bool strong;
  final int seed;
  final violations = <String>[];
  RunOutcome? outcome;
  int day = 0, location = 0, level = 0, turns = 0, fights = 0, dialogues = 0, shopBuys = 0;
  int companionsMax = 0, questsDone = 0, bossesCleared = 0;
  final recruited = <String>{};
  String? roundTripError;
}

/// A reasonably sensible automated player that drives the real engines.
class Bot {
  /// [strong] gives a head start (stats, gold, supplies) so that the bot can
  /// reach the late bosses and the victory path, which a plain run rarely does.
  Bot(this.seed, {this.strong = false})
    : g = newGame(seed),
      rng = SeededRng(seed ^ 0x5bd1e995),
      report = RunReport(seed, strong) {
    if (strong) {
      g.stats
        ..maxHealth = 400
        ..attack = 60
        ..defense = 30
        ..speed = 9;
      g.health = 400;
      g.gold = 400;
      g.food = 30;
    }
    h = EngineHarness(g, useGameRng: true);
  }

  final bool strong;

  final int seed;
  final GameState g;
  final SeededRng rng;
  final RunReport report;
  late final EngineHarness h;
  TurnEngine get engine => h.engine;

  final _talkedAt = <int>{};
  final _questAttempts = <String, int>{};
  int _prevLoc = 1, _prevDay = 1;

  void violation(String what) {
    if (report.violations.length < 12) {
      report.violations.add('seed $seed day ${g.dayNumber} loc ${g.locationId}: $what');
    }
  }

  // ── invariants ──
  void check(String ctx) {
    final p = '[$ctx] ';
    if (g.health < 0 || g.health > g.stats.maxHealth) {
      violation('$p health ${g.health} outside 0..${g.stats.maxHealth}');
    }
    if (g.morale < 0 || g.morale > 100) violation('${p}morale ${g.morale}');
    if (g.reputation < 0 || g.reputation > 100) violation('${p}reputation ${g.reputation}');
    if (g.food < 0) violation('${p}food ${g.food}');
    if (g.gold < 0) violation('${p}gold ${g.gold}');
    if (g.xp < 0) violation('${p}xp ${g.xp}');
    if (g.level < 1 || g.level > GameBalance.maxPlayerLevel) violation('${p}level ${g.level}');
    for (final c in g.companions) {
      if (c.loyalty < 0 || c.loyalty > 100) violation('$p${c.id} loyalty ${c.loyalty}');
    }
    final dup = g.companions.map((c) => c.id).toSet().length != g.companions.length;
    if (dup) violation('${p}duplicate companions');
    final questsPerCompanion = <String, int>{};
    for (final q in g.quests) {
      questsPerCompanion[q.companionId] = (questsPerCompanion[q.companionId] ?? 0) + 1;
    }
    if (questsPerCompanion.values.any((n) => n > 1)) {
      violation('${p}more than one quest for a companion');
    }
    if (g.locationId < _prevLoc) {
      violation('${p}location went backwards $_prevLoc -> ${g.locationId}');
    }
    if (g.locationId < 1 || g.locationId > GameBalance.finalLocation) {
      violation('${p}location ${g.locationId} out of range');
    }
    for (final b in Bosses.eventByLocation.keys) {
      if (g.locationId > b && !g.clearedLocations.contains(b)) {
        violation('${p}passed uncleared boss $b (now at ${g.locationId})');
      }
    }
    if (g.dayNumber < _prevDay) violation('${p}day went backwards');
    if (!g.visitedLocationIds.contains(g.locationId)) violation('${p}location not in visited set');
    if (g.items.length > g.maxSlots) violation('$p${g.items.length} items in ${g.maxSlots} slots');
    for (final i in g.items) {
      final def = GameData.instance.item(i.definitionId);
      if (def == null) {
        violation('${p}unknown item ${i.definitionId}');
      } else if (i.quantity < 1 || i.quantity > def.maxStack) {
        violation('$p${i.definitionId} quantity ${i.quantity}');
      }
    }
    for (final id in g.equipped.values) {
      if (!g.items.any((i) => i.definitionId == id && i.isEquipped)) {
        violation('${p}equipped $id not in pack');
      }
    }
    if (g.starvationTurns < 0) violation('${p}starvation turns negative');
    _prevLoc = g.locationId;
    _prevDay = g.dayNumber;
  }

  // ── main loop ──
  RunReport play() {
    var it = 0;
    while (!g.isComplete) {
      if (it++ > 3000) {
        violation('stuck: more than 3000 bot iterations without finishing');
        break;
      }
      if (engine.levelUpChoices != null) {
        final choices = engine.levelUpChoices!;
        if (choices.isEmpty) violation('empty level-up choices');
        // Fighters want attack, then defense, then health; others at random.
        const pref = ['attack', 'defense', 'maxHealth'];
        LevelUpChoice pick = choices[(rng.next() * choices.length).floor()];
        for (final stat in pref.reversed) {
          for (final c in choices) {
            if (c.stat == stat && rng.next() < 0.85) pick = c;
          }
        }
        engine.submitLevelUpChoice(pick);
        check('levelup');
        continue;
      }
      if (h.awaitingCombat) {
        fight(g.currentTurn!.activeEvent);
        check('fight');
        continue;
      }
      if (g.currentTurn != null) {
        violation('engine stuck mid-turn in phase ${g.currentTurn!.phase}');
        break;
      }
      if (engine.isBusy) {
        violation('engine reports busy while idle');
        break;
      }
      idleActivities();
      if (g.isComplete) break;
      if (engine.levelUpChoices != null || h.awaitingCombat) continue;

      final action = chooseAction();
      engine.submit(action);
      report.turns++;
      check('turn');
      if (!g.isComplete && !h.awaitingCombat && engine.levelUpChoices == null) {
        if (g.currentTurn != null) {
          violation('turn left unresolved in phase ${g.currentTurn!.phase}');
          break;
        }
        playQueuedDialogues();
        check('dialogues');
      }
    }

    report
      ..outcome = g.outcome
      ..day = g.dayNumber
      ..location = g.locationId
      ..level = g.level
      ..companionsMax = report.companionsMax
      ..questsDone = g.quests.where((q) => q.status == QuestStatus.completed).length
      ..bossesCleared = g.clearedLocations.where(Bosses.isBossLocation).length;

    // End-state sanity.
    if (g.isComplete) {
      if (g.outcome == null) violation('complete without outcome');
      if ((g.endNarrative ?? '').isEmpty) violation('complete without narrative');
      if (g.outcome == RunOutcome.victory &&
          !(g.locationId == 125 && g.clearedLocations.contains(125))) {
        violation('victory without clearing 125');
      }
      if (g.outcome == RunOutcome.timeout && g.dayNumber <= GameBalance.totalDays) {
        violation('timeout on day ${g.dayNumber}');
      }
    } else {
      violation('run did not terminate');
    }
    return report;
  }

  // ── combat ──
  ItemDefinition? _healItem(CombatEngine c) {
    for (final def in c.usableItems) {
      if ((def.activeEffect?.healthRestore ?? 0) > 0 && c.itemBlockedReason(def) == null) {
        return def;
      }
    }
    return null;
  }

  void fight(GameEvent? event) {
    report.fights++;
    final enemies = Encounters.build(g, event, rng.next);
    if (enemies.isEmpty) violation('Encounters.build returned no enemies for ${event?.id}');
    final c = CombatEngine(game: g, enemies: enemies, random: rng.next);
    var guard = 0;
    while (!c.isFinished && guard++ < 600) {
      final ratio = c.player.hpRatio;
      if (ratio < 0.45) {
        final heal = _healItem(c);
        if (heal != null) {
          c.useItem(heal);
          continue;
        }
      }
      if (ratio < 0.25 && c.canFlee) {
        final smoke = c.usableItems.where(
          (i) => i.id == 'smoke_bomb' && c.itemBlockedReason(i) == null,
        );
        if (smoke.isNotEmpty) {
          c.useItem(smoke.first);
        } else {
          c.flee();
        }
        continue;
      }
      if (guard == 1 && c.isBossFight) {
        final buff = c.usableItems.where(
          (i) => i.id == 'battle_draught' && c.itemBlockedReason(i) == null,
        );
        if (buff.isNotEmpty) {
          c.useItem(buff.first);
          continue;
        }
      }
      final active = c.activeEnemies.toList();
      if (active.isEmpty) break;
      c.attack(active.first);
    }
    if (!c.isFinished) {
      violation('combat did not finish in 600 actions');
      return;
    }
    final r = c.result!;
    if (r.roundsFought < 1) violation('combat result with <1 round');
    engine.resolveCombat(r);
  }

  // ── dialogue ──
  DialogueOutcome converse(Dialogue d, {String? companionId}) {
    final s = DialogueSession(d, g, companionId: companionId);
    var guard = 0;
    while (!s.isComplete && guard++ < 300) {
      final enabled = s.choices.where((c) => c.enabled).toList();
      if (enabled.isEmpty) {
        if (!s.canContinue) violation('dialogue ${d.id} soft-locked at ${s.node?.id}');
        s.advance();
        continue;
      }
      // Prefer recruiting when offered, otherwise random.
      final recruit = enabled.where(
        (c) => c.choice.outcome.companionEffect?.type == CompanionEffectType.recruit,
      );
      final pick = recruit.isNotEmpty
          ? recruit.first
          : enabled[(rng.next() * enabled.length).floor()];
      s.choose(pick.choice);
    }
    if (!s.isComplete) violation('dialogue ${d.id} did not finish');
    report.dialogues++;
    return s.outcome;
  }

  void applyAndFight(DialogueOutcome o, {String? companionId}) {
    final fightEvent = engine.applyDialogue(o, companionId: companionId);
    report.companionsMax = g.companions.length > report.companionsMax
        ? g.companions.length
        : report.companionsMax;
    report.recruited.addAll(g.companions.map((c) => c.id));
    check('dialogue');
    if (fightEvent != null && !g.isComplete) {
      fight(fightEvent);
      check('dialogue fight');
    }
  }

  void playQueuedDialogues() {
    // Optional road dialogues collected during the turn.
    final events = [...h.optionalDialogues];
    h.optionalDialogues.clear();
    for (final e in events) {
      if (g.isComplete || engine.levelUpChoices != null) return;
      final d = GameData.instance.dialogue(e.id);
      if (d == null) {
        violation('optional dialogue event ${e.id} has no dialogue');
        continue;
      }
      if (rng.next() < 0.25) continue; // the player may ignore road chatter
      applyAndFight(converse(d));
    }
    // Scenes queued by the engine (detours, quest results).
    final queued = [...engine.pendingDialogues];
    engine.pendingDialogues.clear();
    for (final id in queued) {
      if (g.isComplete || engine.levelUpChoices != null) return;
      final d = GameData.instance.dialogue(id);
      if (d == null) {
        violation('queued scene $id missing');
        continue;
      }
      applyAndFight(converse(d));
    }
  }

  // ── activities between days ──
  void idleActivities() {
    final loc = g.locationId;

    // Gear and consumables.
    autoEquip();
    if (g.food < 3 && Inventory.count(g, 'dried_rations') > 0) {
      Inventory.useOnRoad(g, 'dried_rations');
    }
    if (g.food < 3 && Inventory.count(g, 'hunters_jerky') > 0) {
      Inventory.useOnRoad(g, 'hunters_jerky');
    }
    if (g.health < g.stats.maxHealth * 0.4 && Inventory.count(g, 'healing_potion') > 0) {
      Inventory.useOnRoad(g, 'healing_potion');
    }

    // Shop.
    if (Shops.at(g) != null) shop();

    // Things that happen on arrival (once per tile).
    if (_talkedAt.add(loc)) {
      final dlg = Dialogues.forLocation(g);
      if (dlg != null) {
        applyAndFight(converse(dlg));
        if (g.isComplete || engine.levelUpChoices != null || h.awaitingCombat) return;
      }
      for (final slot in g.runLayout.npcSlots.where((s) => s.locationId == loc)) {
        if (Narrative.canShowNpcSlot(g, slot)) {
          applyAndFight(converse(GameData.instance.dialogue(slot.dialogueId)!));
          if (g.isComplete || engine.levelUpChoices != null) return;
        }
      }
      // Companion chatter.
      for (final c in [...g.companions]) {
        if (rng.next() < 0.5) {
          final dlg = Dialogues.forCompanion(c.id, g);
          if (dlg != null) {
            applyAndFight(converse(dlg, companionId: c.id), companionId: c.id);
            if (g.isComplete || engine.levelUpChoices != null) return;
          }
        }
      }
    }

    // Quest scenes that are dialogues/visits are played from the road.
    final q = Quests.here(g);
    if (q != null) {
      final step = q.step!;
      final key = '${q.variant.id}#${q.stepIndex}';
      if ((step.type == QuestStepType.dialogue || step.type == QuestStepType.visit) &&
          step.dialogueId != null &&
          (_questAttempts[key] ?? 0) < 1) {
        _questAttempts[key] = 1;
        final d = GameData.instance.dialogue(step.dialogueId!);
        if (d != null) {
          applyAndFight(converse(d, companionId: q.companionId), companionId: q.companionId);
        }
      }
    }
  }

  void autoEquip() {
    for (final item in [...g.items]) {
      final def = GameData.instance.item(item.definitionId);
      if (def == null || !def.isEquippable || item.isEquipped) continue;
      final current = g.equipped[def.slot];
      double score(ItemDefinition? d) {
        final p = d?.passiveEffect;
        if (p == null) return 0;
        return p.attackBonus +
            p.defenseBonus +
            p.speedBonus +
            p.luckModifier * 20 +
            p.moralePerTurn * 3;
      }

      if (current == null || score(def) > score(GameData.instance.item(current))) {
        Inventory.equip(g, def.id);
      }
    }
  }

  void shop() {
    final offers = Shops.offers(g);
    for (final o in offers) {
      if (o.remaining <= 0) continue;
      final id = o.def.id;
      // A sensible player keeps Ivan's fee in the purse on the way to Shishy's Tavern.
      final saveForIvan = !g.hasCompanion('ivan') && g.locationId < 92 && g.locationId > 40;
      final reserve = 12 + (saveForIvan ? 40 : 0);
      if (g.gold < o.price + reserve) continue;
      var want = false;
      if (id == 'healing_potion' && Inventory.count(g, id) < 3) want = true;
      if (id == 'greater_healing_potion' && Inventory.count(g, id) < 1 && g.gold > 90) want = true;
      if (id == 'battle_draught' && Inventory.count(g, id) < 1 && g.gold > 70) want = true;
      if ((id == 'dried_rations' || id == 'hunters_jerky') &&
          g.food + Inventory.count(g, id) * 3 < 8) {
        want = true;
      }
      if (o.def.isEquippable && g.equipped[o.def.slot] == null) want = true;
      if (id == 'smoke_bomb' && Inventory.count(g, id) < 1 && g.gold > 60) want = true;
      if (want && Shops.buy(g, id) == null) report.shopBuys++;
    }
    // Sell surplus equipment we cannot use.
    for (final item in [...g.items]) {
      final def = GameData.instance.item(item.definitionId);
      if (def != null && def.isEquippable && !item.isEquipped && def.isSellable && g.gold < 40) {
        Inventory.sell(g, def.id);
      }
    }
  }

  /// The nearest tile within one forced march ahead where a not-yet-recruited
  /// companion can be met, if the bot has not already stood there.
  int? _recruitTileAhead() {
    int? best;
    for (final c in GameData.instance.companions) {
      final at = c.recruitLocationId;
      if (at == null || g.hasCompanion(c.id) || _talkedAt.contains(at)) continue;
      if (at <= g.locationId || at - g.locationId > GameBalance.maxLocationsPerTurn) continue;
      if (best == null || at < best) best = at;
    }
    return best;
  }

  // ── decision ──
  TurnAction chooseAction() {
    final maxHp = g.stats.maxHealth;
    final hpRatio = g.health / maxHp;
    final town = GameData.instance.location(g.locationId).isTown;

    // Companion quest steps that need a day.
    final q = Quests.here(g);
    if (q != null && g.food >= 1) {
      final step = q.step!;
      final key = '${q.variant.id}#${q.stepIndex}';
      if ((step.type == QuestStepType.search || step.type == QuestStepType.miniboss) &&
          (_questAttempts[key] ?? 0) < 3 &&
          (step.type == QuestStepType.search || hpRatio > 0.7)) {
        _questAttempts[key] = (_questAttempts[key] ?? 0) + 1;
        return TurnAction.forage(quest: q);
      }
    }

    if (Rules.bossNearby(g)) {
      if (g.food < 2) return TurnAction.forage(hunt: true);
      if (hpRatio < 0.9) return TurnAction.rest(atInn: town && g.gold >= GameBalance.innGoldCost);
      return TurnAction.camp; // the boss event fires; fight it
    }
    if (hpRatio < 0.5 && g.food >= 2) {
      return TurnAction.rest(atInn: town && g.gold >= GameBalance.innGoldCost);
    }
    if (g.food < 3.5) return TurnAction.forage(hunt: true);
    if (g.companions.isNotEmpty && g.morale < 45 && g.food > 6) return TurnAction.rally();

    // Sensible adventurers level up before a boss: forage near it to draw fights.
    final nextBoss = Bosses.eventByLocation.keys
        .where((b) => b >= g.locationId && !g.clearedLocations.contains(b))
        .fold<int?>(null, (m, b) => m == null || b < m ? b : m);
    if (!strong && nextBoss != null && nextBoss - g.locationId <= 3 && nextBoss != g.locationId) {
      final bossIndex = Bosses.eventByLocation.keys.toList().indexOf(nextBoss);
      final wantedLevel = 5 + bossIndex * 2;
      if (g.level < wantedLevel && g.dayNumber < 80 && hpRatio > 0.6 && g.food >= 3) {
        return TurnAction.forage(hunt: true);
      }
    }

    // Walk, don't march or jump, across a place where someone is waiting to
    // join: a forced march or shortcut would skip right over the tile.
    final waiting = _recruitTileAhead();

    // Prefer shortcuts when known and affordable.
    final shortcuts = Rules.shortcutsHere(
      g,
    ).where((s) => waiting == null || waiting > s.to || waiting < s.from).toList();
    if (shortcuts.isNotEmpty && g.food >= 5 && hpRatio > 0.6) {
      return TurnAction.move(shortcutTo: shortcuts.first.to);
    }
    if (waiting != null) return const TurnAction.move();
    final detour = g.runLayout.detourAt(g.locationId);
    if (detour != null && rng.next() < 0.4 && g.food >= 5) {
      return TurnAction.move(detourThreadId: detour.threadId);
    }
    final paceLate = g.dayNumber > 25 && g.locationId < g.dayNumber * 1.1;
    final force = strong
        ? g.food > 4
        : g.food > 9 && hpRatio > 0.7 && g.morale > 50 && (paceLate || rng.next() < 0.3);
    return TurnAction.move(forcedMarch: force);
  }
}

void main() {
  setUpAll(() async => await loadData());

  test('bot plays $runCount full seeded runs through TurnEngine with all invariants holding', () {
    final reports = <RunReport>[];
    for (var i = 0; i < runCount; i++) {
      final seed = 1000 + i * 7919;
      reports.add(Bot(seed).play()); // unboosted
    }
    // A separate head-start batch keeps the late bosses and victory path exercised.
    final headStart = [
      for (var i = 0; i < runCount; i += 5) Bot(1000 + i * 7919, strong: true).play(),
    ];

    // ── informational output ──
    String histOf(Iterable<RunReport> rs) {
      final hist = <String, int>{};
      for (final r in rs) {
        final k = r.outcome?.name ?? 'unfinished';
        hist[k] = (hist[k] ?? 0) + 1;
      }
      return hist.entries.map((e) => '${e.key}=${e.value}').join(', ');
    }

    double avg(num Function(RunReport) f) =>
        reports.fold<double>(0, (s, r) => s + f(r)) / reports.length;
    final furthest = reports.map((r) => r.location).reduce((a, b) => a > b ? a : b);
    // ignore: avoid_print
    print('''
=== playthrough summary ($runCount runs) ===
outcomes (unboosted bot, $runCount): ${histOf(reports)}
outcomes (head-start bot, ${headStart.length}): ${histOf(headStart)}
avg final day: ${avg((r) => r.day).toStringAsFixed(1)}
avg final location: ${avg((r) => r.location).toStringAsFixed(1)}  (furthest: $furthest)
avg final level: ${avg((r) => r.level).toStringAsFixed(2)}
avg turns: ${avg((r) => r.turns).toStringAsFixed(1)}  fights: ${avg((r) => r.fights).toStringAsFixed(1)}  dialogues: ${avg((r) => r.dialogues).toStringAsFixed(1)}  shop buys: ${avg((r) => r.shopBuys).toStringAsFixed(1)}
bosses cleared (avg): ${avg((r) => r.bossesCleared).toStringAsFixed(2)}   max companions seen (avg): ${avg((r) => r.companionsMax).toStringAsFixed(2)}
death/finish location histogram: ${_locHistogram(reports)}
companions recruited by id (runs of $runCount): ${recruitedTally(reports)}
''');

    final bad = [
      for (final r in [...reports, ...headStart]) ...r.violations,
    ];
    expect(
      bad,
      isEmpty,
      reason: '${bad.length} invariant violations, e.g.:\n${bad.take(15).join('\n')}',
    );
    expect(
      [...reports, ...headStart].every((r) => r.outcome != null),
      isTrue,
      reason: 'every run must terminate',
    );
    // Sanity on the bot itself so the test is not vacuous.
    expect(avg((r) => r.turns), greaterThan(15));
    expect(avg((r) => r.location), greaterThan(10));
  }, timeout: const Timeout(Duration(minutes: 8)));

  test('finished and in-flight bot games survive a JSON round trip', () {
    for (final seed in [3, 17, 99, 1234, 55555]) {
      final bot = Bot(seed);
      final r = bot.play();
      expect(r.violations, isEmpty, reason: 'seed $seed');
      final j = jsonEncode(bot.g.toJson());
      final back = GameState.fromJson(jsonDecode(j) as Map<String, dynamic>, GameData.instance);
      expect(jsonEncode(back.toJson()), j, reason: 'seed $seed');
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('the same seed gives the same bot run (full-engine determinism)', () {
    String sig(int seed) {
      final b = Bot(seed);
      final r = b.play();
      return '${r.outcome}|${r.day}|${r.location}|${r.level}|${r.turns}|${r.fights}|${b.g.gold}|${b.g.food}|${b.g.rngState}';
    }

    for (final seed in [8, 80, 800]) {
      expect(sig(seed), sig(seed), reason: 'seed $seed');
    }
  });
}

String recruitedTally(List<RunReport> reports) {
  final n = <String, int>{};
  for (final r in reports) {
    for (final id in r.recruited) {
      n[id] = (n[id] ?? 0) + 1;
    }
  }
  final keys = n.keys.toList()..sort((a, b) => n[b]!.compareTo(n[a]!));
  return keys.map((k) => "$k=${n[k]}").join(", ");
}

String _locHistogram(List<RunReport> reports) {
  final buckets = <int, int>{};
  for (final r in reports) {
    final b = (r.location ~/ 25) * 25;
    buckets[b] = (buckets[b] ?? 0) + 1;
  }
  final keys = buckets.keys.toList()..sort();
  return keys.map((k) => '${k == 125 ? '125' : '$k-${k + 24}'}: ${buckets[k]}').join(', ');
}
