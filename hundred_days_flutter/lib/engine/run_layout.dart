import '../data/game_data.dart';
import 'bosses.dart';
import 'models.dart';
import 'rng.dart';

/// Deterministic per-run placement of NPCs, merchants, shortcuts, detours,
/// sagas and elites. The order of RNG draws is identical to the original
/// TypeScript implementation, so a given seed yields the same road.
abstract final class RunLayoutGenerator {
  static const _npcCandidates = <(int, int, String)>[
    (15, 30, 'coron_priest'),
    (40, 55, 'coron_priest'),
    (75, 90, 'coron_priest'),
    (35, 50, 'finn_pickpocket'),
    (55, 70, 'finn_pickpocket'),
    (80, 95, 'finn_pickpocket'),
    (45, 60, 'sylas_collector'),
    (65, 80, 'sylas_collector'),
    (95, 110, 'sylas_collector'),
    (70, 85, 'griselda_herbalist'),
    (85, 100, 'griselda_herbalist'),
    (100, 115, 'griselda_herbalist'),
    (2, 10, 'rex_the_dog'),
    (10, 20, 'rex_the_dog'),
    (20, 30, 'rex_the_dog'),
    (10, 25, 'wounded_stranger'),
    (30, 45, 'wounded_stranger'),
    (50, 65, 'wounded_stranger'),
  ];

  static const _merchantNames = [
    'Mira of the Red Cart',
    'Old Bran the Tinker',
    'Sable the Quiet Trader',
    'Brother Caldus',
    'Ysra of the Crossroads',
    'Toma the Packhand',
  ];

  static const _merchantArchetypes = <(String, List<(String, int)>)>[
    (
      'roadside-provisions',
      [
        ('dried_rations', 5),
        ('hunters_jerky', 3),
        ('healing_potion', 2),
        ('warm_cloak', 1),
        ('travelers_pack', 1),
      ],
    ),
    (
      'battlefield-surplus',
      [
        ('healing_potion', 2),
        ('battle_draught', 2),
        ('flash_powder', 2),
        ('smoke_bomb', 2),
        ('chainmail', 1),
      ],
    ),
    (
      'pilgrim-curios',
      [
        ('hearty_meal', 2),
        ('spirit_tonic', 2),
        ('holy_water', 1),
        ('stone_of_comfort', 1),
        ('lucky_coin', 1),
      ],
    ),
    (
      'shadow-peddler',
      [
        ('greater_healing_potion', 1),
        ('battle_draught', 2),
        ('silver_blade', 1),
        ('scout_kit', 1),
        ('merchants_ring', 1),
      ],
    ),
  ];

  static const _shortcuts = [
    PathShortcut(12, 16, 'The Hidden Forest Path', 4, '12_16'),
    PathShortcut(28, 34, "The Old Smuggler's Pass", 5, 'smugglers_pass'),
    PathShortcut(40, 46, 'The Rocky Ravine Bypass', 6, '40_46'),
    PathShortcut(48, 54, 'The Abandoned Mine Shaft', 5, '48_54'),
    PathShortcut(60, 64, 'The River Forging Shallows', 4, '60_64'),
    PathShortcut(68, 74, 'The Overgrown Deer Trail', 6, '68_74'),
    PathShortcut(80, 86, 'The Forgotten Mountain Pass', 7, '80_86'),
    PathShortcut(88, 92, 'The Whispering Woods Cut', 5, '88_92'),
    PathShortcut(96, 102, 'The Shadowy Caves Shortcut', 7, 'shadowy_caves'),
    PathShortcut(104, 110, 'The Castle Moat Tunnel', 8, 'castle_moat_tunnel'),
    PathShortcut(18, 24, 'The Sunken Meadow Shortcut', 4, '18_24'),
    PathShortcut(76, 82, 'The High Cliff Ledge', 6, '76_82'),
  ];

  static const _detours = [
    Detour(
      forkAt: 22,
      rejoinAt: 25,
      threadId: 'refugee_trail',
      label: 'Refugee Trail',
      rumor:
          'They say a side path near location 22 leads through a refugee camp — slower, but safer.',
      dialogueId: 'detour_refugee_trail',
      storyFlag: 'detour_refugee_trail',
      moraleDelta: 5,
      foodDelta: -1,
    ),
    Detour(
      forkAt: 45,
      rejoinAt: 48,
      threadId: 'marsh_abbey',
      label: 'Abbey Ruins',
      rumor: 'Pilgrims speak of abbey ruins off the road near location 45.',
      dialogueId: 'detour_marsh_abbey',
      storyFlag: 'detour_marsh_abbey',
      moraleDelta: 8,
    ),
    Detour(
      forkAt: 72,
      rejoinAt: 75,
      threadId: 'smuggler_debt',
      label: "Smuggler's Cut",
      rumor: "A smuggler's cut bypasses the ridge near location 72 — if you dare.",
      dialogueId: 'detour_smuggler_debt',
      storyFlag: 'detour_smuggler_debt',
      moraleDelta: -3,
      foodDelta: 1,
    ),
    Detour(
      forkAt: 88,
      rejoinAt: 91,
      threadId: 'haunted_ford',
      label: 'Haunted Ford',
      rumor: 'Locals avoid the ford near location 88. Some travelers swear by it.',
      dialogueId: 'detour_haunted_ford',
      storyFlag: 'detour_haunted_ford',
      moraleDelta: -5,
    ),
  ];

  static const sagas = [
    SagaThread('missing_courier', 'The Missing Courier', [
      SagaBeat(12, 28, 'saga_courier_1'),
      SagaBeat(35, 55, 'saga_courier_2', 'saga_courier_1_done'),
    ]),
    SagaThread('strange_lights', 'Strange Lights', [
      SagaBeat(50, 70, 'saga_lights_1'),
      SagaBeat(75, 95, 'saga_lights_2', 'saga_lights_1_done'),
    ]),
    SagaThread('broken_bell', 'The Broken Bell', [
      SagaBeat(20, 40, 'saga_bell_1'),
      SagaBeat(60, 80, 'saga_bell_2', 'saga_bell_1_done'),
    ]),
  ];

  static const _eliteTypes = [
    'Giant Spiders',
    'Wild Dogs',
    'Bandits',
    'Wolves',
    'Qanisi Warrior',
    'Goblins',
    'Orcs',
    'Ogres',
    'Wraiths',
    'Zombies',
    'Thralls',
  ];

  /// [shopLocations] defaults to the shops in the game; tests pass the original
  /// set to compare layouts with the TypeScript implementation.
  static RunLayout generate(int seed, {Set<int>? shopLocations}) {
    final rng = SeededRng(seed);
    final shopIds = shopLocations ?? GameData.instance.shops.map((s) => s.locationId).toSet();

    final npcs = [..._npcCandidates];
    rng.shuffle(npcs);
    final numNpc = 5 + (rng.next() * 3).floor();
    final chosen = <int>{};
    final raw = <(int, String)>[];
    for (final (minLoc, maxLoc, id) in npcs.take(numNpc)) {
      int roll() => minLoc + (rng.next() * (maxLoc - minLoc + 1)).floor();
      var loc = roll();
      for (var attempt = 0; attempt < 10; attempt++) {
        if (!chosen.contains(loc)) break;
        loc = roll();
      }
      chosen.add(loc);
      raw.add((loc, id));
    }
    final npcSlots = _assignArcStages(raw);

    final merchantLocs = [
      for (var loc = 10; loc <= 120; loc++)
        if (!shopIds.contains(loc)) loc,
    ];
    rng.shuffle(merchantLocs);
    final numMerchants = 3 + (rng.next() * 2).floor();
    final picked = merchantLocs.take(numMerchants).toList()..sort();
    final merchants = [
      for (var i = 0; i < picked.length; i++) _roamingMerchant(picked[i], seed, i),
    ];
    final roamingIds = merchants.map((m) => m.locationId).toSet();

    final shortcuts = [..._shortcuts];
    rng.shuffle(shortcuts);

    final detours = [..._detours];
    rng.shuffle(detours);
    final numDetours = 2 + (rng.next() * 2).floor();

    final sagaList = [...sagas];
    rng.shuffle(sagaList);

    final eliteLocs = [
      for (var loc = 15; loc <= 110; loc++)
        if (!shopIds.contains(loc) && !roamingIds.contains(loc) && !Bosses.isBossLocation(loc)) loc,
    ];
    rng.shuffle(eliteLocs);
    final numElites = 6 + (rng.next() * 3).floor();
    final elites = [
      for (final loc in eliteLocs.take(numElites))
        EliteSpawn(loc, _eliteTypes[(rng.next() * _eliteTypes.length).floor()]),
    ];

    return RunLayout(
      npcSlots: npcSlots,
      roamingMerchants: merchants,
      activeShortcuts: shortcuts.take(3).toList(),
      eliteSpawns: elites,
      activeDetours: detours.take(numDetours).toList(),
      sagaThreadIds: sagaList.take(2).map((s) => s.threadId).toList(),
    );
  }

  static List<NpcSlot> _assignArcStages(List<(int, String)> raw) {
    final byNpc = <String, List<int>>{};
    for (final (loc, id) in raw) {
      (byNpc[id] ??= []).add(loc);
    }
    final result = <NpcSlot>[];
    byNpc.forEach((id, locs) {
      locs.sort();
      for (var i = 0; i < locs.length; i++) {
        result.add(NpcSlot(locs[i], id, i + 1));
      }
    });
    result.sort((a, b) => a.locationId.compareTo(b.locationId));
    return result;
  }

  static RoamingMerchant _roamingMerchant(int locationId, int seed, int index) {
    final salted = seed ^ imul32(locationId + 1, 0x45d9f3b) ^ imul32(index + 1, 0x9e3779b1);
    final rng = SeededRng(salted);
    final (archetypeId, stock) =
        _merchantArchetypes[(rng.next() * _merchantArchetypes.length).floor()];
    return RoamingMerchant(
      locationId: locationId,
      archetypeId: archetypeId,
      merchantName: _merchantNames[(rng.next() * _merchantNames.length).floor()],
      stock: [for (final (id, qty) in stock) ShopStockEntry(id, qty)],
    );
  }
}
