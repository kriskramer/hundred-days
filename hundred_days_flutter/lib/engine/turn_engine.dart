import 'dart:math' as math;

import '../data/game_data.dart';
import 'balance.dart';
import 'bosses.dart';
import 'dialogue_engine.dart';
import 'events.dart';
import 'inventory.dart';
import 'models.dart';
import 'narrative.dart';
import 'quests.dart';
import 'rng.dart';
import 'rules.dart';

/// What the player chose to do with their day.
class TurnAction {
  const TurnAction.move({
    this.forcedMarch = false,
    this.shortcutTo,
    this.detourThreadId,
    this.branchId,
  }) : action = PlayerAction.move,
       hunt = false,
       atInn = false,
       targetCompanionId = null,
       quest = null;
  const TurnAction.forage({this.hunt = false, this.quest})
    : action = PlayerAction.hunt,
      forcedMarch = false,
      shortcutTo = null,
      detourThreadId = null,
      branchId = null,
      atInn = false,
      targetCompanionId = null;
  const TurnAction.rest({this.atInn = false})
    : action = PlayerAction.rest,
      forcedMarch = false,
      shortcutTo = null,
      detourThreadId = null,
      branchId = null,
      hunt = false,
      targetCompanionId = null,
      quest = null;
  const TurnAction.rally({this.targetCompanionId})
    : action = PlayerAction.rally,
      forcedMarch = false,
      shortcutTo = null,
      detourThreadId = null,
      branchId = null,
      hunt = false,
      atInn = false,
      quest = null;
  const TurnAction._simple(this.action)
    : forcedMarch = false,
      shortcutTo = null,
      detourThreadId = null,
      branchId = null,
      hunt = false,
      atInn = false,
      targetCompanionId = null,
      quest = null;
  static const camp = TurnAction._simple(PlayerAction.camp);
  static const steal = TurnAction._simple(PlayerAction.steal);

  final PlayerAction action;
  final bool forcedMarch, hunt, atInn;
  final int? shortcutTo;
  final String? detourThreadId, targetCompanionId;

  /// Enter this branch or cave from its fork (see `Rules.branchesHere`).
  final String? branchId;

  /// Personal quest step being attempted (search or duel).
  final ActiveQuest? quest;
}

/// Orchestrates a day: validate → action → events → stats → level-up →
/// win/loss → cleanup. Pauses for combat and level-up choices.
class TurnEngine {
  TurnEngine(
    this.g, {
    this.onChange,
    this.onCombat,
    this.onOptionalDialogue,
    this.onLevelUp,
    this.onSave,
    double Function()? randomOverride,
  }) : _randomOverride = randomOverride;

  final GameState g;
  final void Function()? onChange;
  final void Function(GameEvent event)? onCombat;
  final void Function(GameEvent event)? onOptionalDialogue;
  final void Function(List<LevelUpChoice> choices)? onLevelUp;
  final void Function()? onSave;
  final double Function()? _randomOverride;

  /// Scenes to play once the road is quiet again (quest results, detours).
  final List<String> pendingDialogues = [];

  List<LevelUpChoice>? levelUpChoices;
  bool _combatThisTurn = false;

  TurnState? get _turn => g.currentTurn;
  bool get isBusy => g.currentTurn != null || levelUpChoices != null;

  double random() {
    final override = _randomOverride;
    if (override != null) return override();
    final r = nextMulberry32(g.rngState);
    g.rngState = r.state;
    return r.value;
  }

  void _changed() => onChange?.call();

  // ───────────────────── Public API ─────────────────────

  /// Starts a day. Ignored while a previous one is unresolved.
  void submit(TurnAction action) {
    if (g.isComplete || isBusy) return;
    _clearStaleFlags();
    final turn = TurnState(action.action, Rules.here(g));
    g.currentTurn = turn;
    if (!_validate()) {
      _changed();
      return;
    }
    turn.phase = TurnPhase.resolvingAction;
    _resolveAction(action);
    turn.phase = TurnPhase.samplingEvents;
    _queueEvents();
    _maybeLocationAmbush(action.action);
    _maybeHighwaymenPatrol(action.action);
    _processQueue();
    _changed();
  }

  /// Applies a finished fight, whether it interrupted a turn or was started
  /// from the road. [roadEvent] is set when words provoked a road fight, which
  /// is neither the boss here nor the danger that lurks here.
  void resolveCombat(CombatResult r, {GameEvent? roadEvent}) {
    if (g.isComplete) return;
    final turn = _turn;
    final inTurn = turn?.phase == TurnPhase.awaitingPlayer;
    final event = inTurn ? turn!.activeEvent : roadEvent;
    final wasBoss = event?.isBoss ?? Rules.bossNearby(g);
    final loc = Rules.here(g);
    final victory = r.outcome == CombatOutcome.victory;
    final quest = event != null && event.tags.contains('companion_quest_boss')
        ? g.pendingQuestCombat
        : null;
    g.pendingQuestCombat = null;

    final rewards = Rules.rewards(g);
    final guardianBeaten =
        victory &&
        quest == null &&
        (event == null || event.tags.contains('location_ambush')) &&
        Rules.guardianHere(g);
    if (victory && quest == null) {
      if (wasBoss || event == null || event.tags.contains('location_ambush')) {
        g.clearedLocations.add(loc);
      }
      if (wasBoss) g.firedEventIds.add(Bosses.eventByLocation[loc]!);
    }

    // A harder route pays in XP and items (PLAN_BRANCH_ROUTES section 5).
    final xp = rewards == null ? r.xpGained : (r.xpGained * rewards.xpMult).round();
    final looted = [...r.lootedItems];
    var prizeGold = 0;
    if (victory && rewards != null) {
      final tier = Rules.lootTier(g);
      final loot = GameData.instance.branchLoot;
      for (var i = 0; i < (guardianBeaten ? 2 : 1); i++) {
        if (random() < rewards.dropChance) looted.addAll([?loot.pick(tier, random())]);
      }
      if (guardianBeaten) {
        looted.addAll([?loot.pick(tier + 1, random())]);
        prizeGold = Rules.prizeGold(g);
      }
    }

    _combatThisTurn = true;
    g.consecutiveCombatDays++;
    final fatigue = g.consecutiveCombatDays > 1 ? -3.0 * (g.consecutiveCombatDays - 1) : 0.0;

    for (final id in r.itemsConsumed) {
      Inventory.remove(g, id);
    }
    final lost = <String>[];
    for (final id in looted) {
      if (Inventory.add(g, id) != null) lost.add(id);
    }

    // A lost companion duel costs the quest, not the run.
    var healthDelta = r.healthDelta;
    if (quest != null && g.health + healthDelta <= 0) healthDelta = 1 - g.health;

    var narrative = _combatNarrative(r, xp: xp, gold: r.goldGained + prizeGold, loot: looted);
    if (guardianBeaten) {
      narrative += ' The guardian falls, and what it guarded is yours.';
    }
    if (lost.isNotEmpty) {
      narrative +=
          ' Your pack was full — left behind: '
          '${lost.map(GameData.instance.itemName).join(', ')}.';
    }
    final delta = StatDelta(
      'combat',
      xp: xp,
      gold: r.goldGained + prizeGold,
      food: r.foodGained,
      health: healthDelta,
      morale: r.moraleDelta + fatigue,
      reputation: r.reputationDelta,
      statusEffectsAdded: r.injuries,
      narrative: narrative,
      daysSpent: r.daysSpent,
      companionLoyalty: victory
          ? {
              for (final c in g.companions)
                if (c.def.gainCombatVictory != 0) c.id: c.def.gainCombatVictory,
            }
          : const {},
    );

    if (victory) {
      g.storyFlags.add('battle_won_recently');
      _witness('combat_victory');
    } else if (r.outcome == CombatOutcome.defeat) {
      _witness('combat_defeat');
    }
    if (wasBoss) _witness('boss_fight_${Bosses.enemyByLocation[loc]}');

    final outcome = EventOutcome(event?.id ?? 'location_combat', r.outcome.name, narrative);
    if (inTurn) {
      turn!
        ..activeEvent = null
        ..eventOutcome = outcome;
      _addDelta(delta);
    } else {
      _applyDelta(delta);
      g.turnHistory.add(
        TurnRecord(
          dayNumber: g.dayNumber,
          locationBefore: loc,
          locationAfter: loc,
          action: PlayerAction.fight,
          eventOutcome: outcome,
          narrative: narrative,
          netFood: r.foodGained,
          netGold: r.goldGained + prizeGold,
          netHealth: healthDelta,
          netMorale: r.moraleDelta + fatigue,
        ),
      );
    }

    if (quest != null) _resolveQuestDuel(quest, r.outcome);

    // Defeat checks. Boss fights must be won.
    if (wasBoss && !victory) {
      _endRun(RunOutcome.defeat, Bosses.defeatText[loc] ?? 'The road ends here.');
      return;
    }
    final projected = inTurn ? _projectedHealth() : g.health;
    if (projected <= 0 || (r.outcome == CombatOutcome.defeat && quest == null)) {
      _endRun(RunOutcome.defeat, 'Your wounds were too great. The world falls to darkness.');
      return;
    }
    if (wasBoss && loc == GameBalance.finalLocation) {
      _endRun(RunOutcome.victory, 'Roachak falls. The shadow lifts. The world breathes again.');
      return;
    }

    if (inTurn) {
      _processQueue();
    } else {
      _combatThisTurn = false;
      _offerLevelUp(0);
      onSave?.call();
    }
    _changed();
  }

  void _resolveQuestDuel(ActiveQuest quest, CombatOutcome outcome) {
    final step = quest.step;
    if (outcome == CombatOutcome.victory || outcome == CombatOutcome.negotiated) {
      Quests.advance(g, quest);
      _queueDialogue(step?.successDialogueId);
    } else if (outcome == CombatOutcome.defeat) {
      final text = Quests.fail(g, quest);
      if (text.isNotEmpty) _log(text);
      _queueDialogue(step?.failDialogueId);
    }
  }

  /// Commits a finished conversation. Conversations never consume a day unless
  /// they say so. Returns a fight to start, if a choice provoked one.
  GameEvent? applyDialogue(DialogueOutcome o, {String? companionId}) {
    if (g.isComplete) return null;
    final name = Dialogues.displayName(o.dialogueId);
    g.firedEventIds
      ..add(o.dialogueId)
      ..add('${o.dialogueId}_loc${Rules.here(g)}');
    g.storyFlags.addAll(o.flagsSet);
    g.companionById(companionId ?? '')?.conversationsHad.add(o.dialogueId);

    final lines = <String>[if (companionId == null) 'You spoke with $name.'];
    for (final e in o.companionEffects) {
      switch (e.type) {
        case CompanionEffectType.recruit:
          final def = GameData.instance.companion(e.companionId);
          if (def == null || g.hasCompanion(def.id)) break;
          g.companions.add(Companion.recruit(def));
          Quests.onRecruited(g, def.id);
          if (def.recruitNarrative.isNotEmpty) lines.add(def.recruitNarrative);
          final hint = Quests.activeFor(g, def.id)?.variant.recruitHint;
          if (hint != null) lines.add(hint);
        case CompanionEffectType.loyaltyBoost:
          g.companionById(e.companionId)?.changeLoyalty(e.magnitude);
        case CompanionEffectType.loyaltyLoss:
          g.companionById(e.companionId)?.changeLoyalty(-e.magnitude);
        case CompanionEffectType.dismiss:
          final c = g.companionById(e.companionId);
          if (c == null) break;
          g.companions.remove(c);
          Quests.onDeparted(g, c.id);
          lines.add(c.def.departureNarrative);
      }
    }

    final quest = Quests.byDialogue(g, o.dialogueId);
    if (quest != null) {
      if (o.eventTriggers.any((t) => t.type == 'quest_fail')) {
        final text = Quests.fail(g, quest);
        if (text.isNotEmpty) lines.add(text);
      } else if (!o.eventTriggers.any((t) => t.type == 'quest_hold')) {
        Quests.advance(g, quest);
      }
    }

    GameEvent? fight;
    for (final t in o.eventTriggers) {
      switch (t.type) {
        case 'item_gain':
          final reason = Inventory.add(g, t.payload);
          final item = GameData.instance.itemName(t.payload);
          lines.add(reason == null ? 'You receive $item.' : 'You cannot carry $item.');
        case 'status_effect':
          g.addStatus(t.payload, 3);
        case 'reveal_paths':
          final found = Rules.revealPaths(g);
          lines.add(
            found == 0
                ? 'There are no more hidden paths ahead that you do not know.'
                : 'Hidden paths ahead are marked on your map: $found.',
          );
        case 'combat':
          fight = GameEvent(
            id: 'dialogue_combat_${o.dialogueId}',
            type: EventType.combat,
            name: name,
            description: 'Words have failed. Steel answers.',
            handlerId: 'combat_handler',
            tags: ['combat', 'spawn:${t.payload}'],
          );
      }
    }

    _applyDelta(
      StatDelta(
        'dialogue',
        food: o.food,
        gold: o.gold,
        health: o.health,
        morale: o.morale,
        reputation: o.reputation,
        xp: o.xp,
      ),
    );
    g.dayNumber += o.daysSpent;
    if (lines.isNotEmpty) {
      g.turnHistory.add(
        TurnRecord(
          dayNumber: g.dayNumber,
          locationBefore: Rules.here(g),
          locationAfter: Rules.here(g),
          action: PlayerAction.talk,
          eventOutcome: EventOutcome(o.dialogueId, 'dialogue_complete'),
          narrative: lines.join(' '),
          netFood: o.food,
          netGold: o.gold,
          netHealth: o.health,
          netMorale: o.morale,
        ),
      );
    }

    if (g.health <= 0) {
      _endRun(RunOutcome.defeat, 'Your wounds were too great. The world falls to darkness.');
      return null;
    }
    if (_outOfTime) {
      _endTimeout();
      return null;
    }
    if (fight == null) _offerLevelUp(0);
    onSave?.call();
    _changed();
    return fight;
  }

  void submitLevelUpChoice(LevelUpChoice choice) {
    if (levelUpChoices == null) return;
    levelUpChoices = null;
    g.stats.add(choice.stat, choice.bonus);
    if (choice.stat == 'maxHealth') g.changeHealth(choice.bonus);
    final turn = _turn;
    if (turn != null) {
      _log('Level ${g.level}! You chose: ${choice.label}.');
      if (!_offerLevelUp(turn.projectedXp)) _finishTurn();
    } else {
      _offerLevelUp(0);
      onSave?.call();
    }
    _changed();
  }

  /// Journal a shop visit or trade without spending a day.
  void journalTrade(String line) {
    final last = g.turnHistory.isEmpty ? null : g.turnHistory.last;
    if (last != null &&
        last.action == PlayerAction.trade &&
        last.dayNumber == g.dayNumber &&
        last.locationAfter == Rules.here(g)) {
      last.narrative = '${last.narrative}\n$line';
    } else {
      g.turnHistory.add(
        TurnRecord(
          dayNumber: g.dayNumber,
          locationBefore: Rules.here(g),
          locationAfter: Rules.here(g),
          action: PlayerAction.trade,
          narrative: line,
        ),
      );
    }
  }

  // ───────────────────── Validation ─────────────────────

  bool get _outOfTime =>
      g.dayNumber > GameBalance.totalDays &&
      // Standing before Roachak, the final fight may still be fought.
      !(g.locationId >= GameBalance.finalLocation && Rules.bossNearby(g));

  void _endTimeout() => _endRun(
    RunOutcome.timeout,
    'The hundred days have passed. The darkness cannot be stopped now.',
  );

  bool _validate() {
    if (g.health <= 0) {
      _endRun(RunOutcome.defeat, 'Your wounds were too great. The world falls to darkness.');
      return false;
    }
    if (_outOfTime) {
      _endTimeout();
      return false;
    }
    if (g.moraleTier == MoraleTier.broken && random() < 0.05) {
      _addDelta(
        StatDelta(
          'broken_morale_refusal',
          narrative:
              'The party refuses to budge. Everyone sits in silence, unable to face another step.',
        ),
      );
      _cleanup();
      return false;
    }
    return true;
  }

  void _clearStaleFlags() {
    final h = g.turnHistory;
    if (!h.reversed.take(3).any((t) => t.eventOutcome?.result == 'victory')) {
      g.storyFlags.remove('battle_won_recently');
    }
    if (!h.reversed.take(5).any((t) => t.eventsTriggered.any((id) => id.contains('storm')))) {
      g.storyFlags.remove('storm_recently');
    }
  }

  // ───────────────────── Actions ─────────────────────

  void _resolveAction(TurnAction a) {
    if (a.action != PlayerAction.move) {
      final restful =
          a.action == PlayerAction.rest ||
          a.action == PlayerAction.camp ||
          a.action == PlayerAction.rally;
      final decay = restful ? 3 : 2;
      g.consecutiveForcedMarches = math.max(0, g.consecutiveForcedMarches - decay);
      g.consecutiveStormDays = math.max(0, g.consecutiveStormDays - decay);
    }
    _recoverFatigue(a);
    switch (a.action) {
      case PlayerAction.move:
        _move(a);
      case PlayerAction.hunt:
        _hunt(a);
      case PlayerAction.rest:
        _rest(a.atInn);
      case PlayerAction.rally:
        _rally(a.targetCompanionId);
      case PlayerAction.camp:
        _camp();
      case PlayerAction.steal:
        _steal();
      case PlayerAction.trade || PlayerAction.talk || PlayerAction.fight:
        break; // Resolved outside the turn.
    }
  }

  /// A day's work or rest before the action itself. Hunting adds its fatigue
  /// in [_hunt].
  void _recoverFatigue(TurnAction a) {
    // Too tired to hunt means foraging, which recovers like any other day.
    final hunting = a.action == PlayerAction.hunt && a.hunt && a.quest == null && Rules.canHunt(g);
    if (hunting) return;
    final atInn = a.action == PlayerAction.rest && a.atInn && g.gold >= GameBalance.innGoldCost;
    final before = Rules.fatigueTier(g);
    if (atInn) {
      g.fatigue = 0;
    } else {
      g.changeFatigue(
        -(a.action == PlayerAction.rest || a.action == PlayerAction.camp
            ? GameBalance.restFatigueRecovery
            : GameBalance.dailyFatigueRecovery),
      );
    }
    if (before > 0 && Rules.fatigueTier(g) == 0) _log('The weariness has left your legs.');
  }

  void _move(TurnAction a) {
    final from = g.locationId;
    final fromPos = Rules.position(g);
    if (Bosses.isBlocked(Rules.here(g), g.clearedLocations)) {
      _log('The road ahead is sealed by a powerful foe.');
      return;
    }

    final branch = Rules.branch(g);
    final entering = a.branchId == null
        ? null
        : Rules.branchesHere(g).where((b) => b.id == a.branchId).firstOrNull;
    final march = Rules.marchRule(g);
    final weather = Rules.effectiveWeather(g);
    // Shortcuts and detours belong to the main road.
    final mainRoad = branch == null && entering == null;
    final shortcut = !mainRoad || a.shortcutTo == null
        ? null
        : g.runLayout.activeShortcuts
              .where((s) => s.from == from && s.to == a.shortcutTo && Rules.knowsShortcut(g, s))
              .firstOrNull;
    final detour = !mainRoad || a.detourThreadId == null
        ? null
        : g.runLayout.activeDetours
              .where((d) => d.threadId == a.detourThreadId && d.forkAt == from)
              .firstOrNull;

    var narrative = '';
    var steps = 1;
    var lucky = false;
    var forced = false;

    if (entering != null) {
      narrative = 'You leave the main road for ${entering.name}. ';
      _queueDialogue(entering.entryScene);
    } else if (detour != null) {
      narrative = 'You leave the main road for ${detour.label}. ';
      g.storyFlags.add(detour.storyFlag);
      final scene = GameData.instance.dialogue(detour.dialogueId);
      if (scene != null) {
        // The scene's choices carry the detour's costs and rewards.
        _queueDialogue(detour.dialogueId);
      } else {
        _addDelta(StatDelta('detour', morale: detour.moraleDelta, food: detour.foodDelta));
      }
    } else if (shortcut == null) {
      if (a.forcedMarch) {
        if (march == MarchRule.none) {
          _log('There is no hurrying below ground. You go one chamber at a time.');
        } else if (Rules.isExhausted(g)) {
          _log('You are too exhausted to force march. Moving at normal pace.');
        } else if (!Rules.canForceMarch(g)) {
          _log('Not enough food to force march. Moving at normal pace.');
        } else if (weather == WeatherType.severe) {
          _log('The storm forces you to a crawl.');
        } else {
          forced = true;
          steps = 2;
        }
      }
      if (g.weather == WeatherType.severe && weather == WeatherType.poor) {
        _log('Your cloak blunts the worst of the storm. The march continues.');
      }
      final roll = random();
      // A hard route never gives up an extra location.
      if (steps == 2 &&
          march == MarchRule.normal &&
          weather != WeatherType.severe &&
          weather != WeatherType.poor &&
          roll <= Rules.luckThreshold(g)) {
        steps = 3;
        lucky = true;
      }
      steps = math.min(steps, GameBalance.maxLocationsPerTurn);
    }

    final food = Rules.moveFoodCost(g, forcedMarch: forced, shortcut: shortcut != null);
    if (g.food < food) {
      _starve('starving_move', moving: true);
    }

    if (entering != null) {
      // Entering takes the day and reaches the first location of the branch.
    } else if (branch != null) {
      final next = g.branchStep + steps;
      narrative = next > branch.length
          ? 'You come out of ${branch.name} at '
                '${GameData.instance.location(branch.rejoinAt).name}.'
          : forced
          ? 'You drive the party hard through ${branch.name}.'
          : 'You press on through ${branch.name}.';
    } else {
      final wanted =
          detour?.rejoinAt ?? shortcut?.to ?? math.min(from + steps, GameBalance.finalLocation);
      final to = Bosses.checkpoint(from, wanted, g.clearedLocations) ?? wanted;
      if (shortcut != null) {
        final stopped = to < shortcut.to ? ' (stopped at location $to by a powerful foe)' : '';
        narrative = 'You took a shortcut: "${shortcut.label}" to location $to$stopped.';
        if (g.usedShortcutKeys.add(shortcut.key)) {
          final s = GameData.instance.scenario(shortcut.scenarioId ?? shortcut.key);
          if (s != null) {
            _addDelta(
              StatDelta(
                'shortcut_scenario',
                morale: s.morale,
                food: s.food,
                gold: s.gold,
                health: s.health,
                narrative: s.narrative,
              ),
            );
          }
        }
      } else if (detour != null) {
        narrative += to < detour.rejoinAt
            ? 'A powerful foe bars the way at location $to.'
            : 'You rejoin the main road at location $to.';
      } else {
        narrative = _moveNarrative(steps, weather, lucky, a.forcedMarch);
      }
      g.locationId = to;
    }

    var marchPenalty = 0.0;
    if (forced) {
      g.consecutiveForcedMarches++;
      marchPenalty = -(4.0 + g.consecutiveForcedMarches);
      if (march == MarchRule.hard) {
        marchPenalty *= GameBalance.branchForcedMarchMoraleMult;
        g.changeFatigue(GameBalance.branchForcedMarchFatigue);
      }
    } else {
      g.consecutiveForcedMarches = math.max(0, g.consecutiveForcedMarches - 2);
    }
    var weatherPenalty = 0.0;
    if (shortcut == null && (weather == WeatherType.poor || weather == WeatherType.severe)) {
      final days = g.consecutiveStormDays;
      weatherPenalty = weather == WeatherType.poor ? -(2.0 + days) : -(3.0 + 2 * days);
      g.consecutiveStormDays = days + 1;
    } else {
      g.consecutiveStormDays = math.max(0, g.consecutiveStormDays - 2);
    }
    _addDelta(
      StatDelta('move', food: -food, morale: marchPenalty + weatherPenalty, narrative: narrative),
    );

    if (entering != null) {
      g
        ..branchId = entering.id
        ..branchStep = 1;
    } else if (branch != null) {
      final next = g.branchStep + steps;
      if (next > branch.length) {
        _queueDialogue(branch.exitScene);
        g
          ..branchId = null
          ..branchStep = 0
          ..locationId = branch.rejoinAt;
      } else {
        g.branchStep = next;
      }
    }

    final to = Rules.here(g);
    final gate = random();
    final pick = random();
    _turn!
      ..travelDialogue = Narrative.sampleTravelDialogue(g, to, gate, pick)
      ..executedForcedMarch = forced;
    g.visitedLocationIds.add(to);
    Quests.checkDeadlines(g, fromPos, Rules.position(g)).forEach(_log);
  }

  String _moveNarrative(int steps, WeatherType weather, bool lucky, bool wantedMarch) {
    final text = switch (weather) {
      WeatherType.severe => 'The storm makes every step a struggle.',
      WeatherType.poor => 'The grey skies press down on the road.',
      WeatherType.neutral => 'The road stretches ahead.',
      WeatherType.good => "Good weather lifts the party's spirits.",
      WeatherType.ideal => 'A rare perfect day for travelling.',
    };
    if (lucky) return '$text A stroke of fortune — you cover more ground than expected.';
    if (steps == 2) return '$text The hard push gets you to your second waypoint.';
    if (weather == WeatherType.severe && wantedMarch) {
      return '$text The storm cancelled your forced march.';
    }
    return text;
  }

  void _hunt(TurnAction a) {
    final quest = a.quest;
    final step = quest?.step;
    if (quest != null && step != null && Quests.playableHere(g, quest)) {
      if (step.type == QuestStepType.miniboss) {
        g.pendingQuestCombat = quest;
        final name = g.companionById(quest.companionId)?.name ?? 'Your companion';
        _addDelta(
          StatDelta('quest_fight', food: -0.5, narrative: '$name moves to intercept the target.'),
        );
        _turn!.eventsQueue.add(
          GameEvent(
            id: step.eventId ?? 'quest_fight',
            type: EventType.combat,
            name: quest.variant.title,
            description: "A personal fight — your companion's story hangs in the balance.",
            handlerId: 'combat_handler',
            tags: const ['combat', 'companion_quest_boss'],
          ),
        );
        return;
      }
      if (step.type == QuestStepType.search) {
        final result = Quests.search(g, quest, random());
        _addDelta(StatDelta('quest_search', food: -0.5, narrative: result.narrative));
        if (result.success) {
          _queueDialogue(step.successDialogueId);
        } else if (result.resolved) {
          _queueDialogue(step.failDialogueId);
        }
        return;
      }
    }

    var hunting = a.hunt;
    if (hunting && !Rules.canHunt(g)) {
      _log('You are too exhausted to hunt, so you forage close to camp instead.');
      hunting = false;
    }
    final yieldMod = GameData.instance.location(Rules.here(g)).huntYield ?? 1.0;
    final base = hunting ? 2 + (random() * 4).floor() : 1 + (random() * 3).floor();
    var gained = math.max(0, (base * yieldMod).round()).toDouble();
    switch (g.moraleTier) {
      case MoraleTier.inspired:
        gained += 1;
      case MoraleTier.desperate || MoraleTier.broken:
        gained = math.max(0, gained - 1);
      default:
        break;
    }
    gained +=
        g.companions.fold(0.0, (s, c) => s + c.def.passive.foragingBonus) +
        Inventory.bonuses(g).foragingBonus;
    final net = gained - (0.5 + Rules.companionFoodPerTurn(g));
    final desc = yieldMod >= 1.5
        ? 'The land is generous here. '
        : yieldMod >= 1.0
        ? ''
        : yieldMod >= 0.5
        ? 'The pickings are slim. '
        : 'There is almost nothing to find here. ';
    _addDelta(
      StatDelta(
        'hunt',
        food: net,
        xp: 3,
        narrative:
            'You spend the day ${hunting ? 'hunting' : 'foraging'}. $desc'
            'Net food: ${net >= 0 ? '+' : ''}${net.toStringAsFixed(1)}.',
      ),
    );
    _maybeCache();
    if (hunting) _huntToll();
    _maybeHazardAmbush(PlayerAction.hunt);
  }

  /// Off the main road, a day's searching can turn up a cache.
  void _maybeCache() {
    if (!Rules.onBranch(g) || random() >= Rules.cacheChance(g)) return;
    final gold = Rules.cacheGold(g);
    final item = GameData.instance.branchLoot.pick(Rules.lootTier(g), random());
    var text = 'You find a cache left by someone who never came back for it: $gold gold';
    if (item != null) {
      final name = GameData.instance.itemName(item);
      text += Inventory.add(g, item) == null
          ? ' and $name.'
          : '. There is $name too, but your pack is full.';
    } else {
      text += '.';
    }
    _addDelta(StatDelta('branch_cache', gold: gold, narrative: text));
  }

  /// The price of a long day's chase: fatigue always, sometimes an injury.
  void _huntToll() {
    final before = Rules.fatigueTier(g);
    g.changeFatigue(GameBalance.huntFatigue);
    final after = Rules.fatigueTier(g);
    if (after > before) {
      _log(
        after == 2
            ? 'You are exhausted. Rest before you hunt or force march again.'
            : 'The chase leaves you fatigued.',
      );
    }
    if (random() >= GameBalance.huntInjuryChance) return;
    final danger = Rules.region(g).dangerLevel;
    final damage = 3 + (random() * (danger + 3)).floor();
    const mishaps = [
      'You turn an ankle on loose stones mid-chase',
      'A cornered animal gores you before it falls',
      'You slide down a bank into the brambles',
      'A branch whips back and opens your brow',
    ];
    final text = mishaps[(random() * mishaps.length).floor()];
    _addDelta(StatDelta('hunt_injury', health: -damage, narrative: '$text (−$damage HP).'));
  }

  void _steal() {
    final skill = g.stats.stealing;
    final success = random() < (0.40 + skill * 0.03).clamp(0.10, 0.95);
    if (!success) {
      _addDelta(
        StatDelta(
          'steal_failure',
          reputation: -10,
          morale: -5,
          narrative: 'Caught! You tried to steal but were spotted. Your reputation suffers.',
        ),
      );
      _maybeTheftFight(caught: true);
      return;
    }
    int coins() => 5 + (random() * 11).floor();
    var gold = 0;
    String reward;
    if (random() < 0.60) {
      gold = coins();
      reward = 'took $gold gold.';
    } else {
      final pool = GameData.instance.items.where((d) => d.stealable).toList();
      final item = pool[(random() * pool.length).floor()];
      if (Inventory.add(g, item.id) == null) {
        reward = 'came away with ${item.name}.';
      } else {
        gold = coins();
        reward = 'found your pack too full for goods, so you took $gold gold instead.';
      }
    }
    g.stats.stealing++;
    _addDelta(
      StatDelta(
        'steal_success',
        gold: gold,
        reputation: -5,
        xp: 4,
        narrative:
            'You silently picked a pocket and $reward '
            'Your stealing skill rose to ${g.stats.stealing}.',
      ),
    );
    _maybeTheftFight(caught: false);
  }

  /// Someone comes after a thief: the Highwaymen on the East Senin Road,
  /// guards where people live, otherwise the mark and their friends.
  void _maybeTheftFight({required bool caught}) {
    final chance = caught ? GameBalance.stealFightChanceCaught : GameBalance.stealFightChanceClean;
    if (random() >= chance) return;
    final loc = GameData.instance.location(Rules.here(g));
    final settled = loc.isTown || loc.type == 'settlement';
    final String enemy, name, text;
    if (Rules.onHighwaymenRoad(g) && random() < GameBalance.highwaymenTheftShare) {
      (enemy, name, text) = (
        'highwaymen',
        'Highwaymen',
        'Hooves on the road. A Highwaymen patrol heard the shouting and rides you down.',
      );
    } else if (settled) {
      (enemy, name, text) = (
        'town_guard',
        'Town Guard',
        'The town guard blocks your way, hands on their swords.',
      );
    } else {
      (enemy, name, text) = (
        'angry_mark',
        'Your Mark',
        caught
            ? 'Your mark is not the running kind. They come at you, and their friends come too.'
            : 'Your mark notices the lightness of their purse and comes back for you.',
      );
    }
    _log(text);
    _turn!.eventsQueue.insert(
      0,
      GameEvent(
        id: 'theft_fight_${enemy}_day${g.dayNumber}',
        type: EventType.combat,
        name: name,
        description: text,
        repeatable: true,
        tags: ['combat', 'theft_fight', 'spawn:$enemy'],
      ),
    );
  }

  /// The Highwaymen guard the East Senin Road from people with a bad name.
  void _maybeHighwaymenPatrol(PlayerAction action) {
    if (action != PlayerAction.move || g.isComplete) return;
    if (_turn!.eventsQueue.any((e) => e.isCombat) || Rules.bossNearby(g)) return;
    final chance = Rules.highwaymenPatrolChance(g);
    if (chance <= 0 || random() >= chance) return;
    const text = 'A Highwaymen patrol knows your face. They mean to stop you here.';
    _log(text);
    _turn!.eventsQueue.insert(
      0,
      GameEvent(
        id: 'highwaymen_patrol_day${g.dayNumber}',
        type: EventType.combat,
        name: 'Highwaymen',
        description: text,
        repeatable: true,
        tags: const ['combat', 'highwaymen_patrol', 'spawn:highwaymen'],
      ),
    );
  }

  void _rest(bool atInn) {
    if (atInn && g.gold < GameBalance.innGoldCost) {
      _log('Not enough gold for the inn. Camping instead.');
      _camp();
      return;
    }
    _addDelta(
      StatDelta(
        'rest',
        health: atInn ? 25 : 10,
        morale: atInn ? 15 : 5,
        gold: atInn ? -GameBalance.innGoldCost : 0,
        food: atInn ? -0.5 : -1.0,
        narrative: atInn
            ? 'A warm bed and a hot meal. You feel almost human again.'
            : 'Camp is cold but rest is rest. You wake somewhat refreshed.',
      ),
    );
    if (atInn) {
      final rumor = Narrative.pickTownRumor(g, random());
      if (rumor != null && g.revealedRumorIds.add(rumor.id)) _log(rumor.text);
    } else {
      _maybeHazardAmbush(PlayerAction.rest);
    }
  }

  void _rally(String? targetId) {
    _addDelta(
      StatDelta(
        'rally',
        morale:
            (GameBalance.rallyBaseMoraleGain +
                    g.stats.leadership * GameBalance.rallyLeadershipMultiplier)
                .toDouble(),
        food: -(1.0 + Rules.companionFoodPerTurn(g)),
        xp: 5,
        companionLoyalty: {
          for (final c in g.companions) c.id: c.def.gainRally * (c.id == targetId ? 1.5 : 1.0),
        },
        narrative:
            'You gather everyone and speak plainly about what lies ahead. '
            'Something in your words lands. Shoulders straighten.',
      ),
    );
  }

  void _camp() => _addDelta(
    StatDelta(
      'camp',
      health: 10,
      morale: 3,
      food: -(1.0 + Rules.companionFoodPerTurn(g)),
      narrative: 'You make camp early and rest the full day. The party recovers.',
    ),
  );

  // ───────────────────── Events ─────────────────────

  void _queueEvents() {
    final turn = _turn!;
    final loc = Rules.here(g);
    final arrived = turn.locationBefore != loc;

    // Arriving at a boss or elite ends the day so the player can choose when
    // to face it.
    if (Rules.bossNearby(g)) {
      if (!arrived) {
        final event = GameData.instance.event(Bosses.eventByLocation[loc]!);
        if (event != null) turn.eventsQueue.add(event);
      }
      return;
    }
    final elite = Rules.eliteHere(g);
    if (elite != null && !g.clearedLocations.contains(loc)) {
      if (!arrived) {
        turn.eventsQueue.add(
          GameEvent(
            id: 'elite_spawn_$loc',
            type: EventType.combat,
            name: 'Elite: ${elite.enemyType}',
            description: 'A formidable foe — ${elite.enemyType} — blocks the path.',
            handlerId: 'combat_handler',
            tags: const ['combat', 'danger', 'location_ambush'],
          ),
        );
      }
      return;
    }

    final sampled = Events.sampleForTurn(g, random);
    final sagaId = Narrative.sampleSagaEventId(g, random());
    final saga = sagaId == null ? null : GameData.instance.event(sagaId);
    turn.eventsQueue.addAll([?saga, ...sampled]);
  }

  void _maybeLocationAmbush(PlayerAction action) {
    if (action != PlayerAction.hunt && action != PlayerAction.camp) return;
    final here = Rules.here(g);
    if (g.clearedLocations.contains(here)) return;
    // Already fighting the elite, boss or quest foe here.
    if (_turn!.eventsQueue.any((e) => e.isCombat)) return;
    final mult = Rules.combatChanceMult(g);
    final spawned = GameData.instance
        .location(here)
        .hostileMobs
        .any(
          (m) =>
              random() * 100 <
              m.aggroPct * GameBalance.locationAggroBaseMult * mult * Rules.tier(g).aggro,
        );
    if (!spawned) return;
    _log('You are ambushed while ${action == PlayerAction.hunt ? 'foraging' : 'making camp'}.');
    _turn!.eventsQueue.insert(
      0,
      GameEvent(
        id: 'location_ambush_loc${here}_day${g.dayNumber}',
        type: EventType.combat,
        name: 'Ambushed',
        description: 'The danger at this location takes its chance.',
        repeatable: true,
        tags: const ['combat', 'location_ambush'],
      ),
    );
  }

  void _maybeHazardAmbush(PlayerAction action) {
    final loc = GameData.instance.location(Rules.here(g));
    final danger = Rules.region(g).dangerLevel;
    final safe = loc.isTown || danger <= 1;
    final mult = Rules.combatChanceMult(g);
    final chance = safe
        ? 0.0
        : danger * GameBalance.hazardAmbushChancePerDanger * mult * Rules.tier(g).aggro;
    if (random() >= chance) return;
    final resting = action == PlayerAction.rest;
    _log(
      resting
          ? 'Your sleep is interrupted by a sudden threat!'
          : 'While foraging, you are startled by a predator!',
    );
    _turn!.eventsQueue.insert(
      0,
      GameEvent(
        id: 'ambush_${action.name}_day${g.dayNumber}',
        type: EventType.combat,
        name: resting ? 'Disturbed Sleep' : 'Predator in the Brush',
        description: resting
            ? 'Your camp is breached while you sleep.'
            : 'Something was hunting you while you were hunting.',
        repeatable: true,
        tags: const ['combat', 'hazard_ambush'],
      ),
    );
  }

  void _processQueue() {
    final turn = _turn;
    if (turn == null) return;
    turn.phase = TurnPhase.resolvingEvents;
    while (turn.eventsQueue.isNotEmpty) {
      final event = turn.eventsQueue.removeAt(0);
      if (!turn.triggeredEventIds.contains(event.id)) turn.triggeredEventIds.add(event.id);
      // Saga beats stay available until the player actually engages.
      if (!event.tags.contains('saga')) g.firedEventIds.add(event.id);

      if (!event.isInteractive) {
        final o = event.passiveOutcome;
        if (o == null) continue;
        _addDelta(Events.passiveDelta(g, event, o));
        if (o.statusEffectsAdded.contains('in_storm')) {
          g.storyFlags.add('storm_recently');
          _witness('survived_storm');
        }
        if (event.type == EventType.moraleShift) _witness(event.id);
        continue;
      }
      if (event.isOptionalDialogue) {
        onOptionalDialogue?.call(event);
        continue;
      }
      turn
        ..activeEvent = event
        ..phase = TurnPhase.awaitingPlayer;
      onCombat?.call(event);
      return; // Resumes in resolveCombat().
    }
    _updateStats();
    _checkStarvation();
    turn.phase = TurnPhase.checkingLevelUp;
    if (!_offerLevelUp(turn.projectedXp)) _finishTurn();
  }

  // ───────────────────── Stats ─────────────────────

  void _updateStats() {
    final turn = _turn!;
    turn.phase = TurnPhase.updatingStats;
    Quests.applyNeglect(g);

    final bonuses = Inventory.bonuses(g);
    final loyaltyMult = 1 + bonuses.companionLoyaltyBonus;
    final loyalty = <String, double>{};
    for (final c in g.companions) {
      var d = 0.0;
      switch (g.moraleTier) {
        case MoraleTier.inspired || MoraleTier.steady:
          d += c.def.gainMoraleHigh;
        case MoraleTier.desperate || MoraleTier.broken:
          d -= c.def.lossMoraleLow;
        case MoraleTier.weary:
          break;
      }
      d += c.def.reputationInRange(g.reputation)
          ? c.def.gainReputationMatch
          : -c.def.lossReputationMismatch;
      loyalty[c.id] = d > 0 ? d * loyaltyMult : d;
    }

    // A forced march leaves no room for recovery of spirits.
    final noRecovery = turn.executedForcedMarch;
    var morale = noRecovery
        ? 0.0
        : g.companions.fold(0.0, (s, c) => s + c.def.passive.moralePerTurn) + bonuses.moralePerTurn;
    final dread = Rules.isDreadActive(g);
    if (dread) {
      morale -= GameBalance.dreadMoralePenaltyPerTurn;
      if (!g.dreadActive) _log('A creeping dread settles in. Time is running short.');
    }
    g.dreadActive = dread;
    morale -= Rules.fatigueTier(g) * GameBalance.fatigueMoralePerTier;
    final regen = g.companions.fold(0, (s, c) => s + c.def.passive.healthRegenPerTurn);
    _addDelta(
      StatDelta(
        'stat_tick',
        health: Rules.tier(g).dailyRegen + regen,
        morale: morale,
        companionLoyalty: loyalty,
      ),
    );

    if (g.weather == WeatherType.severe && random() < 0.10) {
      _addDelta(StatDelta('weather', food: -1, narrative: 'Rations ruined by the storm.'));
    }
    if (!noRecovery && g.weather == WeatherType.ideal && turn.action == PlayerAction.move) {
      _addDelta(StatDelta('weather', morale: 2, narrative: 'Morale lifts under clear skies.'));
    }
    _checkDesertion();
  }

  void _checkDesertion() {
    if (g.companions.isEmpty) return;
    final leaving = g.companions.where((c) => c.loyalty <= c.def.desertsBelow).toList();
    final loyal = g.companions.where((c) => c.loyalty > c.def.desertsBelow).toList();
    for (final c in leaving) {
      _desert(c, c.def.departureNarrative);
    }
    if (g.moraleTier == MoraleTier.broken && loyal.isNotEmpty && random() < 0.15) {
      final c = loyal[(random() * loyal.length).floor()];
      _desert(
        c,
        'Broken spirits claim the party. ${c.name} deserts, having lost all confidence in your survival.',
      );
    }
  }

  void _desert(Companion c, String narrative) {
    g.companions.remove(c);
    Quests.onDeparted(g, c.id);
    _addDelta(
      StatDelta(
        'desertion:${c.id}',
        morale: -15,
        food: -(c.def.foodCostPerTurn * 2),
        narrative: narrative,
      ),
    );
  }

  void _checkStarvation() {
    if (_turn!.pending.any((d) => d.source == 'starving_move')) return;
    if (g.food > 0) {
      g.starvationTurns = 0;
      return;
    }
    _starve('starvation', moving: false);
  }

  void _starve(String source, {required bool moving}) {
    final turns = ++g.starvationTurns;
    var health = math.min(
      GameBalance.starvationHealthBase + (turns - 1) * GameBalance.starvationHealthPerTurn,
      GameBalance.starvationHealthMax,
    );
    if (g.moraleTier == MoraleTier.broken) health = (health * 1.5).floor();
    final morale = math.min(
      GameBalance.starvationMoraleBase + (turns - 1) * GameBalance.starvationMoralePerTurn,
      GameBalance.starvationMoraleMax,
    );
    final cost = '(−$health HP, −$morale morale)';
    _addDelta(
      StatDelta(
        source,
        health: -health,
        morale: -morale.toDouble(),
        companionLoyalty: {for (final c in g.companions) c.id: -c.def.lossStarvation},
        narrative: moving
            ? (turns == 1
                  ? 'You march on short rations $cost.'
                  : 'Day $turns of marching hungry. The road extracts a harsher toll $cost.')
            : (turns == 1
                  ? 'There is nothing left to eat. The party suffers $cost.'
                  : 'Day $turns without food. The party is wasting away $cost.'),
      ),
    );
  }

  // ───────────────────── Level-up ─────────────────────

  /// [pendingXp] is XP earned this turn but not yet banked.
  bool _offerLevelUp(int pendingXp) {
    final threshold = Rules.xpForNextLevel(g.level);
    if (threshold == null || g.xp + pendingXp < threshold) return false;
    g.level++;
    g.stats
      ..maxHealth += 8
      ..attack += 1;
    Rules.tickCompanionXp(g, 5);
    final choices = Rules.randomLevelUpChoices(random);
    levelUpChoices = choices;
    _turn
      ?..levelUpOccurred = true
      ..phase = TurnPhase.awaitingLevelUp;
    onLevelUp?.call(choices);
    return true;
  }

  // ───────────────────── End of turn ─────────────────────

  int _projectedHealth() {
    var hp = g.health;
    for (final d in _turn?.pending ?? const <StatDelta>[]) {
      hp = (hp + d.health).clamp(0, g.stats.maxHealth);
    }
    return hp;
  }

  void _finishTurn() {
    _turn!.phase = TurnPhase.checkingWinLoss;
    if (_projectedHealth() <= 0) {
      _endRun(RunOutcome.defeat, 'Your wounds were too great. The world falls to darkness.');
      return;
    }
    _cleanup();
  }

  void _cleanup() {
    final turn = _turn!;
    turn.phase = TurnPhase.cleanup;
    final extraDays = turn.pending.fold(0, (s, d) => s + d.daysSpent);
    _commitPending();
    g.turnHistory.add(_record(turn));
    g.dayNumber += 1 + extraDays;
    g.currentTurn = null;
    if (_outOfTime) {
      _endTimeout();
      return;
    }
    onSave?.call();
  }

  void _commitPending() {
    final turn = _turn!;
    final repBefore = g.reputation;
    turn.pending.forEach(_applyDelta);
    for (final c in g.companions) {
      if (!c.def.reputationInRange(g.reputation) && c.def.reputationInRange(repBefore)) {
        turn.log.add('${c.name} is uneasy with the name you are making for yourself.');
      }
    }

    for (final e in g.statusEffects) {
      e.durationTurns--;
    }
    final stormEnding = g.statusEffects.any((e) => e.id == 'in_storm' && e.durationTurns <= 0);
    g.statusEffects.removeWhere((e) => e.durationTurns <= 0);
    if (stormEnding && g.weather == WeatherType.severe) {
      g.weather = WeatherType.neutral;
      turn.log.add('The storm blows itself out at last.');
    }

    if (!_combatThisTurn) g.consecutiveCombatDays = math.max(0, g.consecutiveCombatDays - 2);
    _combatThisTurn = false;
    g.consecutiveLowMorale = g.morale < 30 ? g.consecutiveLowMorale + 1 : 0;

    void flag(String id, bool on) => on ? g.storyFlags.add(id) : g.storyFlags.remove(id);
    final tier = g.reputationTier;
    flag('low_morale_streak', g.consecutiveLowMorale >= 3);
    flag(
      'high_reputation',
      tier == ReputationTier.honorable || tier == ReputationTier.legendaryHero,
    );
    flag('low_reputation', tier == ReputationTier.disreputable || tier == ReputationTier.infamous);
  }

  void _applyDelta(StatDelta d) {
    g
      ..changeFood(d.food)
      ..changeGold(d.gold)
      ..changeHealth(d.health)
      ..changeMorale(d.morale)
      ..changeReputation(d.reputation)
      ..xp += d.xp;
    if (d.weatherOverride != null) g.weather = d.weatherOverride!;
    for (final id in d.statusEffectsAdded) {
      g.addStatus(id, 3);
    }
    d.statusEffectsRemoved.forEach(g.removeStatus);
    d.companionLoyalty.forEach((id, v) => g.companionById(id)?.changeLoyalty(v));
  }

  TurnRecord _record(TurnState turn) => TurnRecord(
    dayNumber: g.dayNumber,
    locationBefore: turn.locationBefore,
    locationAfter: Rules.here(g),
    action: turn.action,
    eventsTriggered: turn.triggeredEventIds,
    eventOutcome: turn.eventOutcome,
    travelDialogue: turn.travelDialogue,
    levelUpOccurred: turn.levelUpOccurred,
    narrative: turn.log.join(' '),
    netFood: turn.pending.fold(0, (s, d) => s + d.food),
    netGold: turn.pending.fold(0, (s, d) => s + d.gold),
    netHealth: turn.pending.fold(0, (s, d) => s + d.health),
    netMorale: turn.pending.fold(0, (s, d) => s + d.morale),
  );

  void _endRun(RunOutcome outcome, String narrative) {
    final turn = _turn;
    if (turn != null) {
      _log(narrative);
      _commitPending();
      g.turnHistory.add(_record(turn));
    }
    if (outcome == RunOutcome.victory) {
      final meta = g.metaProgress ??= MetaProgress();
      meta.victoriesCount++;
      final top = GameData.instance.difficultyTiers.length - 1;
      meta.ngPlusLevel = math.max(meta.ngPlusLevel, math.min(top, g.difficulty + 1));
    }
    g
      ..isComplete = true
      ..outcome = outcome
      ..endNarrative = narrative
      ..pendingQuestCombat = null
      ..currentTurn = null;
    levelUpChoices = null;
    pendingDialogues.clear();
    onSave?.call();
    _changed();
  }

  // ───────────────────── Helpers ─────────────────────

  void _queueDialogue(String? id) {
    if (id != null && GameData.instance.dialogue(id) != null) pendingDialogues.add(id);
  }

  void _witness(String eventId) {
    for (final c in g.companions) {
      c.witnessedEvents.add(eventId);
    }
  }

  void _addDelta(StatDelta d) {
    _turn?.pending.add(d);
    if (d.narrative != null && d.narrative!.isNotEmpty) _log(d.narrative!);
  }

  void _log(String text) => _turn?.log.add(text);

  String _combatNarrative(
    CombatResult r, {
    required int xp,
    required int gold,
    required List<String> loot,
  }) {
    switch (r.outcome) {
      case CombatOutcome.victory:
        final items = loot.map(GameData.instance.itemName).join(', ');
        return 'Victory! You gained $xp XP'
            '${gold > 0 ? ' and $gold gold' : ''}.'
            '${items.isEmpty ? '' : ' Found: $items.'}';
      case CombatOutcome.defeat:
        return 'You were defeated. The party regroups, battered.';
      case CombatOutcome.fled:
        return 'You escaped. Morale takes a small hit from the retreat.';
      case CombatOutcome.negotiated:
        return 'A peaceful resolution. Both sides walk away.';
    }
  }
}
