import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/combat_engine.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/rng.dart';
import 'package:hundred_days/engine/rules.dart';
import 'package:hundred_days/engine/run_layout.dart';

import '../helpers/test_game.dart';

/// Golden parity against the legacy TypeScript engine. The fixture was
/// produced by running the real TS code (Random.ts, RunLayout.ts,
/// EncounterBalance.ts, CombatEngine.ts, TravelCalculator.ts).
void main() {
  late Map<String, dynamic> fx;

  setUpAll(() async {
    await loadData();
    fx = jsonDecode(File('test/fixtures/parity.json').readAsStringSync()) as Map<String, dynamic>;
  });

  test('mulberry32 values and states match TS for 5 seeds x 50 draws', () {
    final rng = fx['rng'] as Map<String, dynamic>;
    expect(rng.keys, containsAll(['0', '1', '12345', '999998', '4294967295']));
    for (final e in rng.entries) {
      final seed = int.parse(e.key);
      final values = (e.value['values'] as List).cast<num>();
      final states = (e.value['states'] as List).cast<int>();
      var state = normalizeRngState(seed);
      for (var i = 0; i < 50; i++) {
        final r = nextMulberry32(state);
        state = r.state;
        expect(r.value, closeTo(values[i].toDouble(), 1e-12), reason: 'seed $seed draw $i');
        expect(r.state, states[i], reason: 'seed $seed state $i');
      }
      // The stateful wrapper must follow the same stream.
      final w = SeededRng(seed);
      for (var i = 0; i < 50; i++) {
        expect(w.next(), closeTo(values[i].toDouble(), 1e-12), reason: 'wrapper seed $seed #$i');
      }
    }
  });

  test('generateRunLayout matches TS for every fixture seed', () {
    final layouts = fx['layouts'] as Map<String, dynamic>;
    expect(layouts.length, greaterThanOrEqualTo(20));
    for (final e in layouts.entries) {
      final seed = int.parse(e.key);
      final exp = e.value as Map<String, dynamic>;
      // The TS fixtures predate the 4 new shops (56, 64, 70, 92); roaming merchants
      // avoid shop tiles, so parity needs the original shop set.
      final got = RunLayoutGenerator.generate(seed, shopLocations: {1, 4, 6, 9, 19, 27, 35, 100});

      List<Map<String, dynamic>> m(Object? v) => (v as List).cast<Map<String, dynamic>>();

      expect(
        got.npcSlots.map((s) => [s.locationId, s.npcEventId, s.arcStage]).toList(),
        m(exp['npcSlots']).map((s) => [s['locationId'], s['npcEventId'], s['arcStage']]).toList(),
        reason: 'npcSlots seed $seed',
      );
      expect(
        got.roamingMerchants.map((x) => [x.locationId, x.merchantName, x.archetypeId]).toList(),
        m(
          exp['roamingMerchants'],
        ).map((x) => [x['locationId'], x['merchantName'], x['archetypeId']]).toList(),
        reason: 'roamingMerchants seed $seed',
      );
      expect(
        got.activeShortcuts.map((s) => [s.from, s.to]).toList(),
        m(exp['activeShortcuts']).map((s) => [s['from'], s['to']]).toList(),
        reason: 'shortcuts seed $seed',
      );
      expect(
        got.eliteSpawns.map((s) => [s.locationId, s.enemyType]).toList(),
        m(exp['eliteSpawns']).map((s) => [s['locationId'], s['enemyType']]).toList(),
        reason: 'elites seed $seed',
      );
      expect(
        got.activeDetours.map((d) => d.threadId).toList(),
        (exp['activeDetours'] as List).cast<String>(),
        reason: 'detours seed $seed',
      );
      expect(
        got.sagaThreadIds,
        (exp['sagaThreads'] as List).cast<String>(),
        reason: 'sagas seed $seed',
      );
    }
  });

  test('encounter multipliers match TS for all 125 locations', () {
    final mult = fx['multipliers'] as Map<String, dynamic>;
    expect(mult.length, 125);
    for (var loc = 1; loc <= 125; loc++) {
      final exp = mult['$loc'] as Map<String, dynamic>;
      final got = Rules.encounterMultipliers(loc);
      expect(got.npc, closeTo((exp['npc'] as num).toDouble(), 1e-12), reason: 'npc @$loc');
      expect(got.combat, closeTo((exp['combat'] as num).toDouble(), 1e-12), reason: 'combat @$loc');
    }
  });

  test('scaled enemy stats match TS buildEnemyCombatant', () {
    final list = (fx['enemies'] as List).cast<Map<String, dynamic>>();
    // The fixture predates the newer foes (quest, theft and the Flutter-only
    // roamers), which have no TS counterpart; every other enemy has 5 samples.
    const newFoes = {
      'alpha_dog',
      'wegums_courier',
      'hired_blade',
      'highwaymen',
      'town_guard',
      'angry_mark',
      'wild_boars',
      'cutpurses',
      'cave_bears',
      'harpies',
      'trolls',
      'ghouls',
      'cultists',
      'skeleton_warriors',
      'shadow_hounds',
      'ash_horrors',
    };
    final questOnly = GameData.instance.enemies.where((e) => newFoes.contains(e.id)).length;
    expect(questOnly, newFoes.length);
    expect(list.length, (GameData.instance.enemies.length - questOnly) * 5);
    var compared = 0;
    for (final e in list) {
      final def = GameData.instance.enemy(e['id'] as String)!;
      // The 4 bosses were deliberately rebased (enemies.json) after the TS
      // fixture was generated and are built by EnemyCombatant.boss, not
      // scaled(); their stats are covered in combat_engine_test. Every
      // non-boss enemy must still match TS exactly.
      if (def.isBoss) continue;
      compared++;
      final loc = e['loc'] as int;
      final got = EnemyCombatant.scaled(def, loc);
      final tag = '${def.id}@$loc';
      expect(got.maxHp, e['hp'], reason: 'hp $tag');
      expect(got.hp, e['hp'], reason: 'current hp $tag');
      expect(got.attack, (e['attack'] as num).toDouble(), reason: 'attack $tag');
      expect(got.defense, (e['defense'] as num).toDouble(), reason: 'defense $tag');
      expect(got.speed, (e['speed'] as num).toDouble(), reason: 'speed $tag');
    }
    final nonBosses = GameData.instance.enemies
        .where((e) => !e.isBoss && !newFoes.contains(e.id))
        .length;
    expect(compared, nonBosses * 5, reason: 'every non-boss enemy keeps all 5 fixture samples');
  });

  test('travel food cost matches TS for sampled party/morale/weather/gear states', () {
    final cases = (fx['travel'] as List).cast<Map<String, dynamic>>();
    expect(cases.length, greaterThan(50));
    for (final c in cases) {
      final g = newGame(1);
      g.morale = (c['morale'] as num).toDouble();
      g.weather = WeatherType.from(c['weather']);
      g.food = (c['food'] as num).toDouble();
      for (final id in (c['equipped'] as List).cast<String>()) {
        g.items.add(InventoryItem(id, isEquipped: true));
      }
      (c['equippedSlots'] as Map<String, dynamic>).forEach((slot, id) {
        g.equipped[ItemSlot.from(slot)] = id as String;
      });
      for (final id in (c['companions'] as List).cast<String>()) {
        addCompanion(g, id);
      }
      final got = Rules.moveFoodCost(
        g,
        forcedMarch: c['forced'] as bool,
        shortcut: c['shortcut'] as bool,
      );
      expect(got, closeTo((c['total'] as num).toDouble(), 1e-12), reason: jsonEncode(c));
    }
  });
}
