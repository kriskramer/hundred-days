import 'package:flutter/foundation.dart';

import '../data/game_data.dart';
import '../engine/combat_engine.dart';
import '../engine/dialogue_engine.dart';
import '../engine/inventory.dart';
import '../engine/models.dart';
import '../engine/narrative.dart';
import '../engine/quests.dart';
import '../engine/rules.dart';
import '../engine/save_engine.dart';
import '../engine/turn_engine.dart';

enum HubTab { road, gear, map }

/// What currently occupies the main area instead of the hub tabs.
sealed class Interaction {
  const Interaction();
}

class NoInteraction extends Interaction {
  const NoInteraction();
}

class CombatInteraction extends Interaction {
  const CombatInteraction(this.engine, this.encounterText, this.event);
  final CombatEngine engine;
  final String encounterText;
  final GameEvent? event;
}

class DialogueInteraction extends Interaction {
  const DialogueInteraction(
    this.session, {
    this.companionId,
    this.canSteal = false,
    this.canLeave = true,
    this.returnTo = const NoInteraction(),
  });
  final DialogueSession session;
  final String? companionId;
  final bool canSteal, canLeave;

  /// Screen to restore when the conversation ends.
  final Interaction returnTo;
}

class MerchantInteraction extends Interaction {
  const MerchantInteraction();
}

class InnInteraction extends Interaction {
  const InnInteraction();
}

/// A fight the player must acknowledge before it starts.
class PendingFight {
  const PendingFight(this.event);

  /// Null when the player chose to attack what lurks here.
  final GameEvent? event;
}

class NpcOption {
  const NpcOption(this.dialogueId, this.name, {required this.canSteal, this.event});
  final String dialogueId, name;
  final bool canSteal;
  final GameEvent? event;
}

/// Owns the active run and all navigation inside it. Single source of truth
/// for the UI, which rebuilds on [notifyListeners].
class GameController extends ChangeNotifier {
  GameController(this.saves) : settings = saves.settings;

  final SaveEngine saves;
  AppSettings settings;

  GameState? _game;
  TurnEngine? _engine;
  GameState get game => _game!;
  bool get hasGame => _game != null;
  TurnEngine get engine => _engine!;

  HubTab tab = HubTab.road;
  Interaction interaction = const NoInteraction();
  PendingFight? pendingFight;
  List<LevelUpChoice>? levelUp;

  /// Road encounters offered this stop; ignored ones vanish when a day passes.
  final List<GameEvent> roadEvents = [];

  bool _disposed = false;

  // ── Run lifecycle ──

  Future<void> startNewRun({int? seed, int difficulty = 0}) async {
    final previous = saves.loadRun().state;
    final meta = saves.meta;
    if (previous != null && previous.dayNumber > 1) await saves.abandonRun(previous);
    final tier = difficulty.clamp(0, meta.ngPlusLevel);
    _begin(Rules.newGame(metaProgress: meta, seed: seed, difficulty: tier));
    await saves.saveRun(game);
  }

  /// Returns false when there is nothing to continue.
  bool continueRun() {
    final loaded = saves.loadRun();
    if (loaded.state == null) return false;
    _begin(loaded.state!);
    return true;
  }

  void _begin(GameState g) {
    _game = g;
    _engine = TurnEngine(
      g,
      onCombat: (event) => pendingFight = PendingFight(event),
      onOptionalDialogue: roadEvents.add,
      onLevelUp: (choices) => levelUp = choices,
      onSave: () => saves.saveRun(g),
      onChange: () {},
    );
    tab = HubTab.road;
    interaction = const NoInteraction();
    pendingFight = null;
    levelUp = null;
    roadEvents.clear();
    notifyListeners();
  }

  Future<void> quitRun({bool deleteSave = false}) async {
    if (deleteSave) await saves.clearRun();
    _game = null;
    _engine = null;
    interaction = const NoInteraction();
    pendingFight = null;
    levelUp = null;
    roadEvents.clear();
    if (!_disposed) notifyListeners();
  }

  void updateSettings(void Function(AppSettings s) change) {
    change(settings);
    saves.saveSettings(settings);
    notifyListeners();
  }

  // ── Navigation ──

  bool get isBlocking =>
      pendingFight != null ||
      levelUp != null ||
      interaction is CombatInteraction ||
      (interaction is DialogueInteraction && !(interaction as DialogueInteraction).canLeave);

  bool get actionsLocked => isBlocking || engine.isBusy || game.isComplete;

  /// Returns false if an encounter must be finished first.
  bool openTab(HubTab next) {
    if (isBlocking) return false;
    if (interaction is! NoInteraction) interaction = const NoInteraction();
    tab = next;
    notifyListeners();
    return true;
  }

  void backToRoad() {
    if (isBlocking) return;
    interaction = const NoInteraction();
    tab = HubTab.road;
    notifyListeners();
  }

  // ── Turn actions ──

  void submit(TurnAction action) {
    if (actionsLocked) return;
    interaction = const NoInteraction();
    tab = HubTab.road;
    roadEvents.clear();
    engine.submit(action);
    _settle();
  }

  void chooseLevelUp(LevelUpChoice choice) {
    levelUp = null;
    engine.submitLevelUpChoice(choice);
    _settle();
  }

  /// After any engine step: clear stale UI and play queued scenes.
  void _settle() {
    if (game.isComplete) {
      interaction = const NoInteraction();
      pendingFight = null;
      levelUp = null;
      roadEvents.clear();
    } else if (interaction is NoInteraction &&
        pendingFight == null &&
        levelUp == null &&
        !engine.isBusy &&
        engine.pendingDialogues.isNotEmpty) {
      _openDialogue(engine.pendingDialogues.removeAt(0), canLeave: false);
    }
    notifyListeners();
  }

  // ── Combat ──

  void engageHere() {
    if (actionsLocked) return;
    if (!Rules.dangerNearby(game) && !Rules.bossNearby(game)) return;
    pendingFight = const PendingFight(null);
    notifyListeners();
  }

  void declineFight() {
    // Only fights the player picked can be called off.
    if (pendingFight?.event != null) return;
    pendingFight = null;
    notifyListeners();
  }

  void beginFight() {
    final fight = pendingFight;
    if (fight == null) return;
    pendingFight = null;
    final enemies = Encounters.build(game, fight.event, engine.random);
    final texts = enemies.firstOrNull?.def.encounterTexts ?? const <String>[];
    final text = texts.isEmpty
        ? 'Something threatens you on the road.'
        : texts[(engine.random() * texts.length).floor()];
    final combat = CombatEngine(
      game: game,
      enemies: enemies,
      random: engine.random,
      onChange: notifyListeners,
    );
    interaction = CombatInteraction(combat, text, fight.event);
    notifyListeners();
  }

  void finishCombat() {
    final i = interaction;
    if (i is! CombatInteraction || i.engine.result == null) return;
    interaction = const NoInteraction();
    tab = HubTab.road;
    engine.resolveCombat(i.engine.result!, roadEvent: i.event);
    _settle();
  }

  // ── Dialogue ──

  /// Everyone the player can talk to at this stop.
  List<NpcOption> get npcsHere {
    final out = <NpcOption>[];
    final seen = <String>{};
    void add(String id, {GameEvent? event, bool? steal}) {
      if (Dialogues.get(id) == null || !seen.add(id)) return;
      out.add(
        NpcOption(
          id,
          Dialogues.displayName(id),
          canSteal: steal ?? Dialogues.canSteal(id),
          event: event,
        ),
      );
    }

    for (final e in roadEvents) {
      add(e.id, event: e, steal: false);
    }
    final local = Dialogues.forLocation(game);
    if (local != null) add(local.id);
    for (final slot in game.runLayout.npcSlots) {
      if (slot.locationId != game.locationId) continue;
      if (Narrative.canShowNpcSlot(game, slot)) add(slot.dialogueId);
    }
    final quest = Quests.here(game);
    final questDialogue = quest?.step?.dialogueId;
    if (questDialogue != null) add(questDialogue, steal: false);
    return out;
  }

  void talkTo(NpcOption npc) {
    if (actionsLocked) return;
    _openDialogue(npc.dialogueId, canSteal: npc.canSteal);
    notifyListeners();
  }

  /// Returns false if the companion has nothing to say right now.
  bool talkToCompanion(String companionId) {
    if (actionsLocked) return false;
    final d = Dialogues.forCompanion(companionId, game);
    if (d == null) return false;
    _openDialogue(d.id, companionId: companionId);
    notifyListeners();
    return true;
  }

  Dialogue? get innDialogue {
    for (final e in roadEvents) {
      if (e.tags.contains('town')) return Dialogues.get(e.id);
    }
    return Dialogues.forInn(game);
  }

  Dialogue? get shopDialogue => Dialogues.forShop(game);

  void openSceneDialogue(Dialogue d) {
    if (actionsLocked) return;
    _openDialogue(d.id, returnTo: interaction);
    notifyListeners();
  }

  void _openDialogue(
    String id, {
    String? companionId,
    bool canSteal = false,
    bool canLeave = true,
    Interaction returnTo = const NoInteraction(),
  }) {
    final d = Dialogues.get(id);
    if (d == null) return;
    tab = HubTab.road;
    interaction = DialogueInteraction(
      DialogueSession(d, game, companionId: companionId),
      companionId: companionId,
      canSteal: canSteal,
      canLeave: canLeave,
      returnTo: returnTo,
    );
  }

  void chooseDialogue(DialogueChoice choice) {
    final i = interaction;
    if (i is! DialogueInteraction) return;
    i.session.choose(choice);
    notifyListeners();
  }

  void advanceDialogue() {
    final i = interaction;
    if (i is! DialogueInteraction) return;
    i.session.advance();
    notifyListeners();
  }

  void finishDialogue() {
    final i = interaction;
    if (i is! DialogueInteraction || !i.session.isComplete) return;
    interaction = i.returnTo;
    roadEvents.removeWhere((e) => e.id == i.session.dialogue.id);
    final fight = engine.applyDialogue(i.session.outcome, companionId: i.companionId);
    if (fight != null) pendingFight = PendingFight(fight);
    if (pendingFight != null) interaction = const NoInteraction();
    _settle();
  }

  /// Walk away without consequences.
  void leaveDialogue() {
    final i = interaction;
    if (i is! DialogueInteraction || !i.canLeave) return;
    interaction = i.returnTo;
    notifyListeners();
  }

  // ── Town ──

  void openMerchant() {
    final m = Shops.at(game);
    if (actionsLocked || m == null) return;
    engine.journalTrade('You enter ${m.name}.');
    interaction = const MerchantInteraction();
    notifyListeners();
  }

  void openInn() {
    if (actionsLocked) return;
    interaction = const InnInteraction();
    notifyListeners();
  }

  // ── Inventory & trade (free actions) ──

  /// Runs an inventory change; returns the failure reason or null.
  String? mutate(String? Function(GameState g) change) {
    final reason = change(game);
    if (reason == null) {
      saves.saveRun(game);
      notifyListeners();
    }
    return reason;
  }

  String? buy(String itemId, void Function(String line) onBought) => mutate(
    (g) => Shops.buy(
      g,
      itemId,
      onBought: (spent, equipped) {
        final name = GameData.instance.itemName(itemId);
        final line = 'You purchased $name for $spent gold${equipped ? ' and equipped it' : ''}.';
        engine.journalTrade(line);
        onBought(line);
      },
    ),
  );

  String? sell(String itemId, void Function(String line) onSold) => mutate((g) {
    final before = g.gold;
    final reason = Inventory.sell(g, itemId);
    if (reason != null) return reason;
    final line = 'You sold ${GameData.instance.itemName(itemId)} for ${g.gold - before} gold.';
    engine.journalTrade(line);
    onSold(line);
    return null;
  });

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
