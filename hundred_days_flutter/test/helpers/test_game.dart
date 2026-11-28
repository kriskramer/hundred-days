import 'dart:convert';
import 'dart:io';

import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/combat_engine.dart';
import 'package:hundred_days/engine/inventory.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/rules.dart';
import 'package:hundred_days/engine/turn_engine.dart';

/// Loads all content from `assets/data` (tests run from the package root).
Future<GameData> loadData() => GameData.load((p) => File(p).readAsString());

/// A fresh, seeded run with the real run layout for that seed.
GameState newGame([int seed = 12345]) => Rules.newGame(seed: seed);

/// Scripted RNG: returns [values] in order, then [fallback] forever.
///
/// The default fallback (0.99) is "quiet": no random event fires, no
/// probability roll under ~0.9 succeeds, no crit, no surprise round.
class ScriptedRng {
  ScriptedRng(List<double> values, {this.fallback = 0.99}) : _values = [...values];
  final List<double> _values;
  final double fallback;
  int used = 0;

  double call() {
    used++;
    return _values.isEmpty ? fallback : _values.removeAt(0);
  }

  double Function() get fn => call;
}

double Function() scripted(List<double> values, {double fallback = 0.99}) =>
    ScriptedRng(values, fallback: fallback).fn;

void placeAt(GameState g, int loc) {
  g.locationId = loc;
  g.visitedLocationIds.add(loc);
}

/// Remove random layout features that could interfere with a hand-built scenario.
void clearLayout(GameState g, {bool elites = true, bool shortcuts = true, bool merchants = false}) {
  if (elites) g.runLayout.eliteSpawns.clear();
  if (shortcuts) g.runLayout.activeShortcuts.clear();
  if (merchants) g.runLayout.roamingMerchants.clear();
}

void giveItem(GameState g, String id, [int n = 1]) {
  for (var i = 0; i < n; i++) {
    final r = Inventory.add(g, id);
    if (r != null) throw StateError('giveItem($id): $r');
  }
}

Companion addCompanion(GameState g, String id, {double? loyalty}) {
  final c = Companion.recruit(GameData.instance.companion(id)!);
  if (loyalty != null) c.loyalty = loyalty;
  g.companions.add(c);
  return c;
}

EnemyCombatant enemyOf(String id, [int loc = 1]) =>
    EnemyCombatant.scaled(GameData.instance.enemy(id)!, loc);

EnemyCombatant bossOf(String id, [int playerLevel = 1]) =>
    EnemyCombatant.boss(GameData.instance.enemy(id)!, playerLevel);

CombatEngine combatOf(GameState g, List<EnemyCombatant> enemies, [double Function()? rng]) =>
    CombatEngine(game: g, enemies: enemies, random: rng ?? scripted([]));

/// A [TurnEngine] wired to record callbacks. Quiet RNG by default.
class EngineHarness {
  EngineHarness(this.g, {double Function()? rng, bool useGameRng = false}) {
    engine = TurnEngine(
      g,
      randomOverride: useGameRng ? null : (rng ?? scripted([])),
      onChange: () => changes++,
      onSave: () => saves++,
      onCombat: combatEvents.add,
      onOptionalDialogue: optionalDialogues.add,
      onLevelUp: (c) => levelUps.add(c),
    );
  }

  final GameState g;
  late final TurnEngine engine;
  final List<GameEvent> combatEvents = [];
  final List<GameEvent> optionalDialogues = [];
  final List<List<LevelUpChoice>> levelUps = [];
  int saves = 0, changes = 0;

  bool get awaitingCombat => g.currentTurn?.phase == TurnPhase.awaitingPlayer;
}

CombatResult victory({int xp = 0, int gold = 0, int health = 0, List<String> items = const []}) =>
    CombatResult(
      outcome: CombatOutcome.victory,
      xpGained: xp,
      goldGained: gold,
      healthDelta: health,
      moraleDelta: 8,
      lootedItems: items,
    );

CombatResult defeat({int health = -10}) =>
    CombatResult(outcome: CombatOutcome.defeat, healthDelta: health, moraleDelta: -12);

CombatResult fled() => CombatResult(outcome: CombatOutcome.fled, moraleDelta: -3);

/// Builds a synthetic dialogue from compact JSON for engine-level tests.
Dialogue dialogueFrom(String id, Map<String, Map<String, dynamic>> nodes, String root) {
  return Dialogue.fromJson({
    'id': id,
    'title': 'Test $id',
    'triggerType': 'player_initiated',
    'rootNodeId': root,
    'nodes': {
      for (final e in nodes.entries)
        e.key: {'id': e.key, 'speakerName': 'Tester', 'text': 't', ...e.value},
    },
  });
}

Map<String, dynamic> choice(
  String id,
  Map<String, dynamic> outcome, {
  Map<String, dynamic>? conditions,
}) => {
  'id': id,
  'text': 'Choice $id',
  'tone': 'pragmatic',
  'outcome': outcome,
  if (conditions != null) 'conditions': conditions,
};

/// Loads the real content plus the test-only branches and their locations in
/// `test/fixtures/branches.json`. Use it in a test file of its own: the data
/// is a per-isolate singleton.
Future<GameData> loadDataWithBranches() async {
  final fixture = jsonDecode(await File('test/fixtures/branches.json').readAsString()) as Map;
  return GameData.load((p) async {
    final raw = await File(p).readAsString();
    if (p.endsWith('/branches.json')) return jsonEncode({'branches': fixture['branches']});
    if (p.endsWith('/locations.json')) {
      final data = jsonDecode(raw) as Map;
      return jsonEncode({
        ...data,
        'locations': [...data['locations'] as List, ...fixture['locations'] as List],
      });
    }
    return raw;
  });
}
