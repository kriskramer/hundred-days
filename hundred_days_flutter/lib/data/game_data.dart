import 'dart:convert';

import '../engine/bosses.dart';
import '../engine/models.dart';

/// All static game content. Loaded once at startup from assets/data.
class GameData implements ContentLookup {
  GameData._(Map<String, dynamic> files) {
    Json map(String f) => (files[f] as Map).cast<String, dynamic>();
    List<Json> list(Object? v) =>
        (v as List).map((e) => (e as Map).cast<String, dynamic>()).toList();

    final loc = map('locations');
    regions = list(loc['regions']).map(Region.fromJson).toList();
    locations = list(loc['locations']).map(Location.fromJson).toList();
    items = list(files['items']).map(ItemDefinition.fromJson).toList();
    enemies = list(files['enemies']).map(EnemyDefinition.fromJson).toList();
    companions = list(files['companions']).map(CompanionDefinition.fromJson).toList();
    final ev = map('events');
    events = list(ev['events']).map(GameEvent.fromJson).toList();
    eventPoolsByType = (ev['eventPoolsByType'] as Map).map(
      (k, v) => MapEntry(k as String, (v as List).cast<String>().toSet()),
    );
    dialogues = list(files['dialogues']).map(Dialogue.fromJson).toList();
    travelDialogues = list(files['travelDialogues']).map(TravelDialogueEntry.fromJson).toList();
    npcArchetypes = list(files['npc_encounters']).map(NpcArchetype.fromJson).toList();
    shops = list(files['shops']).map(ShopDefinition.fromJson).toList();
    questVariants = list(files['companionQuests']).map(QuestVariant.fromJson).toList();
    shortcutScenarios = list(files['shortcutScenarios']).map(ShortcutScenario.fromJson).toList();
    bossAdvantages = list(files['bossAdvantages']).map(BossAdvantages.fromJson).toList();
    difficultyTiers = list(files['difficulty']).map(DifficultyTier.fromJson).toList();
    branches = list(map('branches')['branches']).map(Branch.fromJson).toList();
    branchLoot = BranchLoot.fromJson(map('branchLoot'));
    final cfg = map('config');
    xpThresholds = (cfg['xpThresholds'] as List).map((e) => (e as num).toInt()).toList();
    final start = (cfg['startingResources'] as Map).cast<String, dynamic>();
    startFood = (start['food'] as num).toDouble();
    startGold = (start['gold'] as num).toInt();
    startHealth = (start['health'] as num).toInt();
    startSlots = (start['maxInventorySlots'] as num).toInt();
    levelUpChoices = list(cfg['levelUpChoices']).map(LevelUpChoice.fromJson).toList();

    _locById = {for (final l in locations) l.id: l};
    _itemById = {for (final i in items) i.id: i};
    _enemyById = {for (final e in enemies) e.id: e};
    _enemyByName = {for (final e in enemies) e.name.toLowerCase(): e};
    _companionById = {for (final c in companions) c.id: c};
    _dialogueById = {for (final d in dialogues) d.id: d};
    _eventById = {for (final e in events) e.id: e};
    _shopByLoc = {for (final s in shops) s.locationId: s};
    _questById = {for (final q in questVariants) q.id: q};
    _scenarioById = {for (final s in shortcutScenarios) s.id: s};
    _branchById = {for (final b in branches) b.id: b};
  }

  static const fileNames = [
    'locations',
    'items',
    'enemies',
    'companions',
    'events',
    'dialogues',
    'travelDialogues',
    'npc_encounters',
    'shops',
    'companionQuests',
    'shortcutScenarios',
    'bossAdvantages',
    'difficulty',
    'branches',
    'branchLoot',
    'config',
  ];

  static GameData? _instance;
  static GameData get instance =>
      _instance ?? (throw StateError('GameData.load() must complete before use.'));

  /// [readFile] receives an asset path such as `assets/data/items.json`.
  static Future<GameData> load(Future<String> Function(String path) readFile) async {
    final files = <String, dynamic>{};
    for (final name in fileNames) {
      files[name] = jsonDecode(await readFile('assets/data/$name.json'));
    }
    return _instance = GameData._(files);
  }

  late final List<Region> regions;
  late final List<Location> locations;
  late final List<ItemDefinition> items;
  late final List<EnemyDefinition> enemies;
  late final List<CompanionDefinition> companions;
  late final List<GameEvent> events;
  late final Map<String, Set<String>> eventPoolsByType;
  late final List<Dialogue> dialogues;
  late final List<TravelDialogueEntry> travelDialogues;
  late final List<NpcArchetype> npcArchetypes;
  late final List<ShopDefinition> shops;
  late final List<QuestVariant> questVariants;
  late final List<ShortcutScenario> shortcutScenarios;
  late final List<BossAdvantages> bossAdvantages;
  late final List<DifficultyTier> difficultyTiers;
  late final List<Branch> branches;
  late final BranchLoot branchLoot;
  late final List<int> xpThresholds;
  late final double startFood;
  late final int startGold, startHealth, startSlots;
  late final List<LevelUpChoice> levelUpChoices;

  late final Map<int, Location> _locById;
  late final Map<String, ItemDefinition> _itemById;
  late final Map<String, EnemyDefinition> _enemyById, _enemyByName;
  late final Map<String, CompanionDefinition> _companionById;
  late final Map<String, Dialogue> _dialogueById;
  late final Map<String, GameEvent> _eventById;
  late final Map<int, ShopDefinition> _shopByLoc;
  late final Map<String, QuestVariant> _questById;
  late final Map<String, ShortcutScenario> _scenarioById;
  late final Map<String, Branch> _branchById;

  Location location(int id) =>
      _locById[id] ??
      Location.fromJson({
        'id': id,
        'name': 'Location $id',
        'type': 'wilderness',
        'mobs': const [],
        'actions': const {'huntYield': 1.0},
        'locationText': 'The road continues.',
        'randomTexts': const [],
      });

  Region region(int locationId) => regions.firstWhere(
    (r) => locationId >= r.start && locationId <= r.end,
    orElse: () => regions.last,
  );

  DifficultyTier difficulty(int tier) => difficultyTiers[tier.clamp(0, difficultyTiers.length - 1)];

  BossAdvantages? bossAdvantagesAt(int loc) =>
      bossAdvantages.where((b) => b.bossLocationId == loc).firstOrNull;

  ItemDefinition? item(String id) => _itemById[id];
  EnemyDefinition? enemy(String id) => _enemyById[id];
  Dialogue? dialogue(String id) => _dialogueById[id];
  GameEvent? event(String id) => _eventById[id];
  ShopDefinition? shopAt(int locationId) => _shopByLoc[locationId];
  ShortcutScenario? scenario(String id) => _scenarioById[id];
  Branch? branch(String id) => _branchById[id];
  @override
  CompanionDefinition? companion(String id) => _companionById[id];
  @override
  QuestVariant? questVariant(String id) => _questById[id];

  /// Mob tables use ids, elite spawns use display names; accept either.
  EnemyDefinition? enemyByIdOrName(String raw) {
    final lower = raw.toLowerCase();
    return _enemyById[lower] ?? _enemyByName[lower] ?? _enemyById[lower.replaceAll(' ', '_')];
  }

  List<QuestVariant> questVariantsFor(String companionId) =>
      questVariants.where((q) => q.companionId == companionId).toList();

  String itemName(String id) => _itemById[id]?.name ?? titleCase(id);

  /// Problems with the branch data, empty when it is sound.
  List<String> validateBranches() {
    final out = <String>[];
    final seen = <String>{};
    final owner = <int, String>{};
    for (final b in branches) {
      final at = 'branch ${b.id}';
      if (!seen.add(b.id)) out.add('$at: duplicate id');
      if (b.forkAt < 1 || b.rejoinAt > 125 || b.rejoinAt < b.forkAt) {
        out.add('$at: bad fork/rejoin ${b.forkAt}->${b.rejoinAt}');
      }
      if (b.isDelve && b.kind != BranchKind.cave) {
        out.add('$at: only a cave may rejoin at its fork');
      }
      if (b.locations.isEmpty) out.add('$at: no locations');
      for (var p = b.forkAt + 1; p < b.rejoinAt; p++) {
        if (Bosses.isBossLocation(p)) out.add('$at: skips the boss at $p');
      }
      if (b.rejoinAt != b.forkAt && Bosses.isBossLocation(b.rejoinAt)) {
        out.add('$at: rejoins at the boss at ${b.rejoinAt}');
      }
      for (final id in b.locations) {
        final l = _locById[id];
        if (l == null) {
          out.add('$at: location $id not found');
        } else if (l.branchId != b.id) {
          out.add('$at: location $id has branchId ${l.branchId}');
        }
        if (id >= 1 && id <= 125) out.add('$at: location $id is on the main road');
        final prev = owner[id];
        if (prev != null && prev != b.id) out.add('$at: location $id also belongs to $prev');
        owner[id] = b.id;
      }
      for (final scene in [b.entryScene, b.exitScene].nonNulls) {
        if (dialogue(scene) == null) out.add('$at: scene $scene not found');
      }
      if (b.guardianId case final String g) {
        if (enemyByIdOrName(g) == null) out.add('$at: guardian $g not found');
        if (!b.locations.contains(b.guardianAt)) {
          out.add('$at: guardian location ${b.guardianAt} is not on the branch');
        }
      }
    }
    final splits = branches.where((b) => b.kind == BranchKind.split).toList();
    for (var i = 0; i < splits.length; i++) {
      for (var j = i + 1; j < splits.length; j++) {
        if (splits[i].overlaps(splits[j])) {
          out.add('splits ${splits[i].id} and ${splits[j].id} overlap');
        }
      }
    }
    for (final (i, tier) in branchLoot.tiers.indexed) {
      if (tier.isEmpty) out.add('branchLoot: tier ${BranchLoot.tierNames[i]} is empty');
      for (final e in tier) {
        final def = _itemById[e.itemId];
        if (def == null) {
          out.add('branchLoot: item ${e.itemId} not found');
        } else if (def.rarity == Rarity.unique) {
          out.add('branchLoot: unique item ${e.itemId}');
        }
        if (e.weight <= 0) out.add('branchLoot: item ${e.itemId} has weight ${e.weight}');
      }
    }
    for (final l in locations) {
      final id = l.branchId;
      if (id != null && !(_branchById[id]?.locations.contains(l.id) ?? false)) {
        out.add('location ${l.id}: branchId $id does not list it');
      }
    }
    return out;
  }
}
