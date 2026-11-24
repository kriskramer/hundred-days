// Balance tool: win rates against each boss for characters of varying
// preparation. Run with `dart run tool/boss_sim.dart [difficultyTier]`.
import 'dart:io';
import 'dart:math' as math;

import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/combat_engine.dart';
import 'package:hundred_days/engine/inventory.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/rules.dart';

class Kit {
  const Kit(
    this.name, {
    this.gear = const [],
    this.items = const {},
    this.party = const {},
    this.flags = const [],
    this.met = const [],
    this.rep = 50,
  });
  final String name;
  final List<String> gear, flags, met;
  final Map<String, int> items;

  /// Companion id -> boss location from which they can be in the party.
  final Map<String, int> party;
  final double rep;
}

const _hero = {'rex_the_dog': 32, 'emmy': 32, 'dain': 32, 'velma': 65, 'ick_the_rat': 125};
const _rogue = {'rex_the_dog': 32, 'mira_thorn': 65, 'scarface': 65, 'lefty_the_crook': 65};
const _villain = {..._rogue, 'ick_the_rat': 125, 'glubglub_the_goblin': 125};
const _plain = {'rex_the_dog': 32, 'emmy': 32, 'joe': 65, 'ivan': 93, 'ick_the_rat': 125};
const _pots = {'healing_potion': 3, 'greater_healing_potion': 1, 'battle_draught': 1};
const _tricks = {..._pots, 'holy_water': 3, 'flash_powder': 2};
const _late = ['silver_blade', 'chainmail'];

const kits = [
  Kit('bare hands'),
  Kit('careless, alone', gear: ['travelers_blade', 'leather_armor'], items: {'healing_potion': 2}),
  Kit('geared, alone', gear: _late, items: _pots),
  Kit('geared + tricks', gear: _late, items: _tricks),
  Kit(
    'careless + Rex,Dain',
    gear: ['travelers_blade', 'leather_armor'],
    items: {'healing_potion': 2},
    party: {'rex_the_dog': 32, 'dain': 32},
  ),
  Kit('neutral party', gear: _late, items: _pots, party: _plain),
  Kit('neutral prepared', gear: _late, items: _tricks, party: _plain, met: ['branniks_tent']),
  Kit('hero party', gear: _late, items: _pots, party: _hero, rep: 70),
  Kit(
    'hero prepared',
    gear: _late,
    items: _tricks,
    party: _hero,
    rep: 82,
    flags: ['coron_arc_complete', 'saga_lights_complete', 'griselda_well_warning'],
    met: ['branniks_tent'],
  ),
  Kit('rogue party', gear: _late, items: _pots, party: _rogue, rep: 30),
  Kit(
    'villain prepared',
    gear: _late,
    items: _tricks,
    party: _villain,
    rep: 12,
    flags: ['sylas_partner'],
    met: ['branniks_tent'],
  ),
];

GameState build(int level, Kit kit, int boss, int tier) {
  final g = Rules.newGame(seed: 1, difficulty: tier)
    ..locationId = boss
    ..reputation = kit.rep
    ..storyFlags.addAll(kit.flags)
    ..firedEventIds.addAll(kit.met);
  const order = ['attack', 'defense', 'maxHealth'];
  for (var l = 2; l <= level; l++) {
    g.level = l;
    g.stats.maxHealth += 8;
    g.stats.attack += 1;
    final s = order[l % 3];
    g.stats.add(s, s == 'maxHealth' ? 15 : 3);
  }
  g.health = g.stats.maxHealth;
  for (final id in kit.gear) {
    Inventory.add(g, id);
    Inventory.equip(g, id);
  }
  kit.items.forEach((id, n) {
    for (var i = 0; i < n; i++) {
      Inventory.add(g, id);
    }
  });
  kit.party.forEach((id, from) {
    if (from > boss) return;
    g.companions.add(
      Companion.recruit(GameData.instance.companion(id)!)
        ..level = boss >= 93 ? 3 : 2
        ..loyalty = 70,
    );
  });
  return g;
}

bool fight(GameState g, math.Random r) {
  final e = CombatEngine(
    game: g,
    enemies: Encounters.build(g, null, r.nextDouble),
    random: r.nextDouble,
  );
  ItemDefinition? usable(String id) {
    final d = GameData.instance.item(id)!;
    return e.itemBlockedReason(d) == null ? d : null;
  }

  for (var n = 0; n < 200 && !e.isFinished; n++) {
    final foe = e.activeEnemies.first;
    final stunned = foe.effect('stunned') != null;
    final hurt = e.player.hp < e.player.maxHp * 0.45;
    final choice = hurt
        ? usable('greater_healing_potion') ?? usable('healing_potion')
        : (n == 0 ? usable('battle_draught') : null);
    if (choice != null) {
      e.useItem(choice);
    } else if (usable('holy_water') case final ItemDefinition d
        when foe.def.behavior == EnemyBehavior.spectral) {
      e.useItem(d);
    } else if (usable('flash_powder') case final ItemDefinition d when !stunned && hurt) {
      e.useItem(d);
    } else {
      e.attack(foe);
    }
  }
  return e.result?.outcome == CombatOutcome.victory;
}

Future<void> main(List<String> args) async {
  await GameData.load((p) => File(p).readAsString());
  final tier = args.isEmpty ? 0 : int.parse(args.first);
  const levels = {
    32: [2, 3, 4],
    65: [4, 5, 6],
    93: [6, 7, 8],
    125: [7, 8, 9],
  };
  for (final boss in levels.keys) {
    stdout.writeln('\nBoss at $boss — win % at levels ${levels[boss]!.join(' / ')}');
    for (final kit in kits) {
      final rates = [
        for (final lvl in levels[boss]!)
          () {
            final r = math.Random(7);
            var wins = 0;
            for (var i = 0; i < 400; i++) {
              if (fight(build(lvl, kit, boss, tier), r)) wins++;
            }
            return (wins / 4).round();
          }(),
      ];
      stdout.writeln('  ${kit.name.padRight(22)} ${rates.map((x) => '$x%'.padLeft(5)).join()}');
    }
  }
}
