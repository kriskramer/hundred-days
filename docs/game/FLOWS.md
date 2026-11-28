# 100 Days to Save the World: Flows Reference

How the Flutter engine moves through a run. Numbers are quoted from `hundred_days_flutter/lib/engine/*.dart` (`balance.dart`, `turn_engine.dart`, `combat_engine.dart`, `events.dart`, `dialogue_engine.dart`, `quests.dart`, `narrative.dart`, `save_engine.dart`) and `lib/state/game_controller.dart`. Plain-language rules are in [GAME_DESIGN.md](GAME_DESIGN.md). Content lists are in [catalog/README.md](catalog/README.md).

"Pending" deltas are applied at cleanup, not immediately.

## 1. App flow

`NoRun` is the title screen (`lib/ui/screens/title_screen.dart`). `GameShell` (`lib/ui/screens/game_shell.dart`) is shown for a run.

- Title: CONTINUE (shown only if a save exists) shows the saved day, location and level and calls `continueRun()`. If the save cannot be read, a toast says so. BEGIN THE JOURNEY (or NEW GAME when a save exists) opens the prologue. PAST JOURNEYS opens the history sheet.
- Prologue: a tier picker lists the unlocked New Game+ tiers (default: highest unlocked). Below it, the veteran line (`Rules.legacyText`) appears once a victory is recorded. BEGIN calls `startNewRun(difficulty)` and opens the shell. Back returns to the title. The prologue text is in `title_screen.dart`.
- Settings sheet: Quit calls `quitRun()` (keeps the save). Restart calls `clearRun()`, then quits.

```mermaid
stateDiagram-v2
    [*] --> NoRun
    NoRun --> Prologue: BEGIN THE JOURNEY or NEW GAME
    Prologue --> NoRun: Back
    Prologue --> Road: BEGIN (startNewRun(difficulty))
    NoRun --> Road: CONTINUE (continueRun())
    Road --> Interaction: talkTo, openInn, openMerchant, beginFight, openSceneDialogue
    Interaction --> Road: backToRoad, leaveDialogue, finishDialogue, finishCombat
    Road --> Blocking: pendingFight, levelUp, or non-leavable dialogue
    Blocking --> Road: chooseLevelUp, finishDialogue, finishCombat
    Road --> Ended: game.isComplete
    Ended --> NoRun: quitRun(deleteSave)
```

- Hub tabs (`HubTab`): `road`, `gear`, `map`. `openTab` and `backToRoad` are refused while blocking.
- Blocking: a pending fight, a level-up choice, a combat screen, or a dialogue that cannot be left.
- After each engine step, `_settle()` clears UI on run end, or opens the next queued scene (`pendingDialogues`) when the road is quiet.
- Save points: new run, end of each turn (cleanup), fight outside a turn, each dialogue commit, level-up choice outside a turn, inventory and shop changes, run end (archive).

## 2. Turn lifecycle

Entry: `TurnEngine.submit(TurnAction)`. Ignored if the game is complete or busy (a turn or a level-up is pending).

```mermaid
flowchart TD
    A["submit(action)"] --> C["_clearStaleFlags, currentTurn = new"]
    C --> E{"_validate"}
    E -- "health 0" --> EF["defeat"]
    E -- "day over 100" --> ET["timeout"]
    E -- "broken morale, 5% roll" --> EB["refusal, _cleanup (day passes)"]
    E -- ok --> F["_resolveAction"]
    F --> G["_queueEvents"]
    G --> H["_maybeLocationAmbush (forage or camp)"]
    H --> HW["_maybeHighwaymenPatrol (move only)"]
    HW --> I["_processQueue"]
    I -- "fight event" --> M["awaitingPlayer: fight, then resolveCombat"]
    M --> I
    I -- "queue empty" --> O["_updateStats, _checkStarvation"]
    O --> P{"_offerLevelUp(projected XP)"}
    P -- yes --> R["choice, then _offerLevelUp again or _finishTurn"]
    P -- no --> T["_finishTurn"]
    R --> T
    T --> U{"projected health 0"}
    U -- yes --> EF
    U -- no --> V["_cleanup: commit pending, day += 1 + extra days"]
    V --> Y{"day over 100"}
    Y -- yes --> ET
    Y -- no --> SV["onSave"]
```

- `_resolveAction` decays `consecutiveForcedMarches` and `consecutiveStormDays` for every non-move action: by 2 for forage and steal, by 3 for rest, camp and rally. Move handles its own counters.
- `_recoverFatigue` runs before the action. A real hunt skips it, because the hunt adds fatigue in `_huntToll`. Otherwise inn rest clears fatigue, camp and rest recover 3, and any other action recovers 1 (GAME_DESIGN section 9).
- `_updateStats` (once per turn): quest neglect, companion loyalty, morale (companion and item `moralePerTurn`, unless a forced march, then fatigue `-2` per tier), dread, health tick (`tier dailyRegen` plus companion regen: 2 on tiers 0 and 1, 1 on tier 2, 0 on tiers 3 and 4), storm ration loss (10%), ideal-weather bonus, desertion.
- `_checkStarvation` reads food before this turn's pending deltas commit. It is skipped when a `starving_move` delta is pending.
- `_commitPending`: applies every pending delta, decrements status durations, ends storms, updates `consecutiveCombatDays` (-2 when no combat this turn, floor 0), `consecutiveLowMorale` (+1 when morale below 30, else 0), and the flags `low_morale_streak`, `high_reputation`, `low_reputation`.
- `_clearStaleFlags`: `battle_won_recently` clears when no victory is in the last 3 records; `storm_recently` clears when no record in the last 5 has a storm event.

## 3. Player actions

Costs are at base. Party food multipliers are in Move.

### 3.1 Move (`TurnAction.move`)

Blocked: at an uncleared boss, the log reads "The road ahead is sealed by a powerful foe." and nothing moves (the day still passes).

Resolution order: detour (fork match), then shortcut (from and to match), then the normal path.

| Case | Trigger | Steps | Food | Other |
| --- | --- | --- | --- | --- |
| Detour | `detourThreadId` matches an active detour at `forkAt` | to `rejoinAt` | base cost | Scene queued if the dialogue exists, else morale and food from the detour |
| Shortcut | `shortcutTo` matches an active shortcut at `from` | to `shortcut.to` | `shortcutFoodCost = 2.0` | Scenario applied once per run; no weather penalty |
| Normal | default | 1 | base cost | Weather penalty applies (detour too) |
| Forced march | `forcedMarch`, food at least `forcedMarchFoodMultiplier = 1.5`, not exhausted (`canForceMarch`) | 2 | `1.5` plus item `forcedMarchCostReduction` | Refused when exhausted ("You are too exhausted to force march. Moving at normal pace."; 1 location). Refused in severe weather ("The storm forces you to a crawl."). |
| Lucky | forced, not severe or poor, and `roll <= luckThreshold` | 3 | as forced | Roll drawn on forced and normal moves (not shortcut or detour) |

- Base food: `baseFoodCostPerMove = 1.0`. Severe weather uses base cost.
- Food formula: `(base + companion foodCostPerTurn sum) x companion foodCostModifier product x foodCostMultiplier(morale) x (1 - item foodCostReduction)`.
- Steps are capped by `maxLocationsPerTurn = 3`. Destination: `min(from + steps, 125)`, stopped at the first uncleared boss strictly after `from`.
- Forced-march morale: `-(4 + consecutiveForcedMarches)` after the counter rises. Normal moves reduce the counter by 2.
- Weather morale (normal path only, not shortcut): poor `-(2 + stormDays)`, severe `-(3 + 2 x stormDays)`. The storm counter rises by 1 on poor or severe, else falls by 2.
- If food is below the cost, `starving_move` applies and the move still happens.
- Travel dialogue is sampled at the destination (two rolls, `gate` then `pick`).

Travel chatter chance (`travelDialogueChance`): base 0.08; +0.01 with companions; +0.04 if morale is at most 35 or at least 80; +0.03 if reputation is at most 25 or at least 75; +0.07 if a companion is at or below `complainsBelow + 5`; +0.03 at towns and settlements. Capped at 0.25, times the NPC encounter multiplier.

Shortcut candidates in `_move` are filtered by `Rules.knowsShortcut`.

### 3.2 Forage or hunt (`TurnAction.forage`, `hunt` flag)

| | Forage | Hunt |
| --- | --- | --- |
| Base yield | `1 + floor(random x 3)` | `2 + floor(random x 4)` |
| Location | `round(base x huntYield)`, `huntYield` default 1.0 | same |
| Morale tier | inspired +1; desperate or broken -1 (min 0) | same |
| Bonuses | + companion and item `foragingBonus` | same |
| Net food | `gained - (0.5 + companion food per turn)` | same |
| XP | +3 | +3 |
| Fatigue | none | `+3` (`huntFatigue`) in `_huntToll`. A hunt day does not recover fatigue. |
| Injury | none | 30% (`huntInjuryChance`): `3 + floor(random x (danger + 3))` HP, from `_huntToll`. |
| Exhausted (fatigue 6 or more) | as forage | A hunt request forages instead: "You are too exhausted to hunt, so you forage close to camp instead." The day recovers fatigue like forage. |

The Hunt button is offered only at non-town locations (`road_screen.dart`) and is disabled when exhausted.

Yield text: `>= 1.5` "The land is generous here."; `>= 1.0` none; `>= 0.5` "The pickings are slim."; else "There is almost nothing to find here."

Hazard ambush after forage or hunt (section 4.3).

### 3.3 Quest search (`forage` with a search step)

Trigger: active quest whose current step is `search` and covers the location. Food -0.5. No yield.

- Success chance: `min(0.95, 0.55 + 0.05 x companion foragingBonus)`. Success advances the quest and queues the success dialogue.
- Miss, high stakes: quest fails; failure narrative; fail dialogue queued.
- Miss, otherwise: companion loses `stepFailLoyalty` (default 5); the step can be retried.

### 3.4 Quest duel (`forage` with a miniboss step)

Trigger: active quest whose current step is `miniboss` and covers the location. Food -0.5, no yield. The duel is queued first in the turn, tagged `companion_quest_boss`. Victory or negotiated advances; defeat fails the quest. A quest defeat does not end the run, and health is set to 1 if it would reach 0.

### 3.5 Rally (`TurnAction.rally`, optional target)

| Item | Value |
| --- | --- |
| Morale | `rallyBaseMoraleGain + leadership x 2` = `10 + 2 x leadership` (14 at start) |
| Food | `-(1.0 + companion food per turn)` |
| XP | +5 |
| Loyalty | each companion `gainRally`; target x1.5 |

### 3.6 Camp (`TurnAction.camp`)

Health +10, morale +3, food `-(1.0 + companion food per turn)`. Location ambush can fire (4.2).

### 3.7 Rest (`TurnAction.rest`)

| Option | Health | Morale | Gold | Food | Other |
| --- | --- | --- | --- | --- | --- |
| Inn (gold at least 10) | +25 | +15 | -10 (`innGoldCost`) | -0.5 | One town rumor, once per run |
| Outside | +10 | +5 | 0 | -1.0 | Hazard ambush (4.3) |
| Inn without gold | Camp instead | | | | "Not enough gold for the inn. Camping instead." |

Inn rest and outside rest do not add companion food. Rumors come from unrevealed shortcuts and detours beyond the current location, and from recruit and boss hints up to `rumorRange` (40) locations ahead (`pickTownRumor` in `narrative.dart`).

### 3.8 Trade (no day)

Opened from the merchant screen. `journalTrade` adds a line to today's trade record.

- Buy: needs stock, gold ("Need N gold"), and a free slot. Price `floor(shopPrice x 0.8)` with `merchants_ring`, else full. Auto-equipped if its slot is empty.
- Sell: `floor(shopPrice x 0.5)`. Quest items cannot be sold.
- Roaming merchants apply only where no permanent shop exists.

### 3.9 Steal (`TurnAction.steal`)

- Success chance: `clamp(0.40 + 0.03 x stealing, 0.10, 0.95)`.
- Fail: reputation -10, morale -5. No XP or gold.
- Success: 60% gold `5 + floor(random x 11)`; 40% a random `stealable` item, or the same gold if the pack is full. Reputation -5, XP +4, `stealing` +1.
- Theft fight (`_maybeTheftFight`, after the result): 60% (`stealFightChanceCaught`) if caught, 15% (`stealFightChanceClean`) if it succeeded. The player does not move. The foe is the Highwaymen half the time on locations 1 to 27, else the Town Guard in a town or settlement, else Your Mark. The fight is inserted at the front of the queue (tags `combat`, `theft_fight`, `spawn:<enemy>`). See GAME_DESIGN section 16.

### 3.10 Talk (no day)

NPC, quest, companion, inn and shop dialogues (section 7). A conversation consumes a day only if it sets `daysSpent`. A `combat` trigger returns a fight to the controller.

### 3.11 Fight (outside a turn)

Opened by `engageHere` (requires danger or a boss at the location) or a road fight. `resolveCombat` applies results immediately, consumes no day, adds a `fight` history record, runs `_offerLevelUp(0)`, and saves. A victory clears the location when the fight was a boss, any fight outside a turn, or a `location_ambush` fight. On a boss tile, a road fight counts as the boss fight (`wasBoss` falls back to `Rules.bossNearby`): a win clears the tile and a loss ends the run.

## 4. Event sampling and queue order

### 4.1 Queue building (`_queueEvents`)

- Uncleared boss here: if the player stayed, queue the boss event. If they arrived, queue nothing. Then stop.
- Uncleared elite here: if the player stayed, queue the elite combat (tags `combat`, `danger`, `location_ambush`). If they arrived, queue nothing. Then stop.
- Otherwise: `sampleForTurn` (up to 2 events), then a saga roll. A saga beat is offered if `random <= 0.35`. Queue is `[saga?, ...sampled]`.

Ahead of the sampled events: the quest duel (queued during the action) and any hazard ambush (inserted at index 0 during the action). Location ambush is inserted at index 0 after sampling, and only when no combat is queued.

### 4.2 `sampleForTurn`

- Candidates in event-file order. Skipped: boss and saga events; ids in a companion's `eventMitigation`; non-repeatable events already fired; events whose `<id>_stage_1_done` flag is set; failed conditions; `locationTypes` events not in the location's pool; optional dialogue events with no dialogue.
- Probability `p = conditions.probability`, times the combat multiplier (combat events) or NPC multiplier (NPC events). `find_hidden_stash` is multiplied by `2.5` when something reveals hidden places.
- Each candidate draws one `rng()` and fires if `rng() < min(1, p)`. The scan stops once 2 fire.
- If fewer than 2 fired, `sampleNpc` runs once. Archetypes in range are shuffled. Each passes if `rng() <= baseProbability x npc multiplier` and has a usable dialogue. The first that fits is returned.
- Cap: at most 2 events including any NPC.

Encounter multipliers (`Rules.encounterMultipliers`), `progress = clamp((loc - 1) / 124, 0, 1)`:

- npc `= 1.18 + progress x (0.80 - 1.18)`; combat `= 0.88 + progress x (1.10 - 0.88)`.
- From location 96, `late = clamp((loc - 96) / 29, 0, 1)`: npc `*= 1 + late x (0.86 - 1)`; combat `*= 1 + late x (1.16 - 1)`.

### 4.3 Ambushes

- Location ambush (forage or camp): not if the location is cleared or combat is queued. Each hostile mob, in order, rolls `random x 100 < aggroPct x 0.85 x combat multiplier`. First hit queues "Ambushed" at index 0.
- Hazard ambush (forage or hunt, or rest outside an inn): chance is 0 in towns and where danger is 1 or below. Otherwise `danger x 0.045 x combat multiplier`. A random value is drawn every time. A hit queues "Disturbed Sleep" (rest) or "Predator in the Brush" (forage or hunt) at index 0.
- Highwaymen patrol (`_maybeHighwaymenPatrol`, move only, after the location ambush): a move that ends on locations 1 to 27 with reputation below 40 can queue a patrol (8% at 39, 25% at 0). No roll if a fight is already queued or a boss is here. The fight is inserted at index 0 (tags `combat`, `highwaymen_patrol`, `spawn:highwaymen`). See GAME_DESIGN section 18.

## 5. Processing the queue (`_processQueue`)

For each event: remove it, record it in `triggeredEventIds`, add it to `firedEventIds` (except saga beats).

- Passive: apply `passiveDelta` (food, gold scaled by `goldFindMultiplier` when positive, health, morale, status changes, weather override). `in_storm` sets `storm_recently` and triggers the `survived_storm` witness.
- Optional dialogue: shown on the road without blocking.
- Interactive combat: phase `awaitingPlayer`. The queue waits for `resolveCombat`.

The queue, when empty, runs stats, starvation and the level-up check (section 2).

## 6. Combat

### 6.1 Round sequence

```mermaid
sequenceDiagram
    participant P as Player action
    participant C as CombatEngine
    participant Co as Companions
    participant E as Enemies
    P->>C: attack, defend, useItem, flee or negotiate
    alt player stunned
        C->>C: "are stunned and cannot act"
    else
        C->>C: perform action
    end
    opt companions fight and not finished
        C->>Co: act (desperate or broken may hesitate)
        C->>C: checkEnd
    end
    opt not finished
        C->>E: enemy turn
        C->>C: checkEnd
    end
    opt not finished
        C->>C: tick effects, clear defending, round + 1
    end
```

Companions fight on attack, defend and item use. Flee and negotiate skip them.

### 6.2 Start of fight

- Enemies (`Encounters.build`), first match: boss at a boss location; companion quest enemy; `spawn:` tags; elite (when not cleared); `bandit` or `wolves` tags; up to 2 mobs whose aggro roll succeeds; the first hostile mob; else one of the 3 toughest native enemies for this depth.
- Scale: `s = 1 + max(0, (loc - minLocationId) / 10) x (scaleFactor - 1)`. HP, attack and defense are floored from `base x s`.
- Boss: level is the player's level, or 0 for `fixedStats` (only `orc_warchief`). HP `(baseHP + level x 6) x tier enemyHp x advantage hp`, attack `(baseAttack + level x 0.75) x tier enemyAttack x advantage attack`, defense `(baseDefense + level x 0.5) x advantage defense`, each rounded. Advantages: section 6.9.
- Surprise: `chance = max(0, (fastest enemy speed - player speed) x 0.04)`. On a hit the enemies strike once before the player acts.

The native-enemy fallback pool excludes foes tagged `quest_boss`, so quest-only enemies (`alpha_dog`, `wegums_courier`, `hired_blade`) never appear as random encounters. It also excludes `no_roam` foes (`highwaymen`, `town_guard`, `angry_mark`), which come only through `spawn:` tags from theft and patrol fights.

- Player stats in a fight: attack is `attack + gear bonus - fatigue attack penalty`, and speed is `speed + gear bonus - fatigue speed penalty`. Both are fixed when the fight starts (`CombatEngine` constructor). Fatigue tiers are in GAME_DESIGN section 9.

### 6.3 Player actions

| Action | Effect | Ends fight |
| --- | --- | --- |
| Attack | `atk = (attack + bard 1 + attack_buffed) x (terrified multiplier or 1)`, against the chosen enemy or the first living one | no |
| Defend | Player-aimed enemy attacks this round take `x 0.60` | no |
| Use item | One copy; effects in 6.5 | smoke bomb: yes, as fled |
| Flee | Chance in 6.4 | on success, as fled |
| Negotiate | `random < 0.30` (`negotiateChance`) | yes, as negotiated |

- `canFlee` is false if any active enemy is `immuneToFlee` or a boss.
- `canNegotiate` needs an active enemy and none `immuneToNegotiate`.
- Smoke bomb is refused when `canFlee` is false. `combatUsesPerBattle` caps an item per fight.

### 6.4 Flee formula

```
if escape artist (mira_thorn at level 5, standing, special ready): chance = 1.0
else chance = 0.40 + (speed + speed_buffed - fastest enemy speed) x 0.05
              + 0.15 if a scout companion stands
              - morale flee penalty (weary 0.10, desperate 0.20, broken 0.35)
              clamped to [0.10, 0.95]
roll: random < chance -> fled, else "can't get away!"
```

The escape artist's one-time ability is spent even when the roll then fails.

### 6.5 Damage and items

```
variance = 0.80 + random x 0.40
crit     = random < 0.10
raw      = (attack - defense x 0.5) x variance x (crit ? 1.75 : 1)
dealt    = max(1, floor(max(1, floor(raw)) x (1 - physicalResistance)))
```

- Player vs enemy: resistance reduced by armor bypass (`physicalResistanceBonus`, clamped 0 to 1).
- Companion vs enemy: no bypass. Enemy vs companion or player: no resistance; defend applies to the player only.
- Two randoms are drawn per damage roll (variance, then crit), even if unused.
- Items: healing targets self, party or one companion. Food and morale restores go to the fight's result deltas. Clears and grants status effects (self only, not companion-targeted heals). Buffs last `buffDurationRounds + 1` rounds (default `buffDurationRounds` 3). `combatDamage` hits all active enemies (holy water: undead and spectral only). Stun gives each active enemy `stunned` for 1 round.

### 6.6 Companions in combat

- Desperate: 15% hesitation per companion per round. Broken: 35%.
- Warrior, mercenary: attack the first living enemy. Once per fight, at level 5 or higher, when the player is below 40% HP: Shield Wall (1 round; blocks enemy strikes at the player).
- Rogue: attack the lowest-HP living enemy at x1.3.
- Healer: heal the player `8 + level x 3` below 50% HP; otherwise attack at x0.7.
- Bard: no attack; the player gets +1 attack.
- Scout, sage, animal: attack at x1.

Companion stats: HP `40 + level x 8`, attack `2 + combatPower x 0.25 + (level - 1) x 2` (+3 if loyalty above 80), defense `4 + (level - 1) x 2`, speed 5.

### 6.7 Enemy turn

For each enemy in a snapshot of the list (reinforcements join next round):

1. Skip if out. Stop if the player is down.
2. `stunned`: log and skip.
3. Opportunist below 30% HP: flee and skip.
4. Abilities: each rolls `random < probability` in list order; the first hit is used. None: basic strike x1.
5. Target: opportunist picks the weakest living companion below the player's HP ratio, else the player. Other enemies: `random < 0.30` picks a living companion by index; otherwise the player.
6. Strike: `enemy attack x multiplier x guard`, where guard is 0.60 when defending and the target is the player. Shield Wall blocks strikes at the player.
7. Specials (`effectMagnitude`, default 8): steal gold (capped at gold held); steal food; stun (player's next action skipped); morale damage; drain (heals `floor(damage x 0.5)`); terrify (`terrified`: attack x0.7 for 3 rounds, unless immune); pack call (summons one enemy, up to `packCallSpawnMaxPerCombat`).

Round end: effects tick on both sides (`stunned`, buffs, `terrified`, `shield_wall`); `isDefending` clears; round increments.

### 6.8 End of fight

- `_checkEnd`: player down is defeat; all enemies out (down or fled) is victory.
- Morale base: victory +8, fled -3, negotiated +3, defeat -12.
- XP: sum of `xpReward` + 5 per enemy that fled. Gold: `floor(sum goldReward x goldFindMultiplier) - stolen`. Food: `foodReward` plus item and ability food.
- Reputation +5 on victory with a fled enemy. `wounded` if more than 40 HP was lost. Loot on victory: `bossLoot`.

### 6.9 Boss fight preparation

Advantages are decided when the boss fight is built (`Encounters.build`, which calls `Rules.advantagesAgainst`). Nothing is chosen during the fight. Data: `assets/data/bossAdvantages.json`; rules: GAME_DESIGN "Boss advantages". Stun rounds from all advantages are summed and capped at `maxBossStunRounds` (4).

```mermaid
flowchart TD
    R["Road: inn rumor gives the boss hint (up to 40 locations ahead)"] --> P["Recruit companions, move reputation, set flags, fire events"]
    P --> A["Arrive at the boss tile (the day ends)"]
    A --> B["Rules.advantagesAgainst: conditions and requiredMet"]
    B --> F["Fight alert lists the advantages"]
    F --> X["EnemyCombatant.boss: multipliers, stun rounds, noReinforcements"]
    X --> C["Companions fight; flee is refused; a negotiated result is a defeat"]
```

## 7. Dialogue

Nothing applies until the caller commits. `DialogueSession`:

- Choices are visible when `conditions` is null or passes `evalConditions`, counting flags set earlier in the same conversation.
- Affordability: a choice with negative gold is blocked when `gold + pending gold + choice gold < 0` ("Needs N gold"). Food is the same ("Needs N food"). Blocked choices show disabled. `choose` does not check (TODO).
- `choose` adds the choice's outcome to the running total and moves to `nextNodeId`, or ends if null.
- `canContinue` is true when no choice is enabled. The UI then calls `advance()`, which moves to `autoAdvanceToId` on auto-advance nodes and ends the conversation on any other node.

Commit (`applyDialogue`, from `finishDialogue` when complete):

1. Mark `dialogueId` and `dialogueId_loc<loc>` fired; add flags; record the conversation for the companion.
2. Companion effects in order: `recruit` (add companion, `Quests.onRecruited`, recruit narrative); `loyaltyBoost` or `loyaltyLoss`; `dismiss` (remove, drop quest, departure narrative).
3. A `dialogue` or `visit` quest step using this dialogue advances, unless the dialogue has a `quest_fail` trigger (the quest fails) or a `quest_hold` trigger (the step stays where it is).
4. Triggers: `item_gain` (or "You cannot carry"); `status_effect` (3 turns; `fatigued` adds 3 fatigue instead); `reveal_paths` (marks every hidden shortcut ahead on the map, `Rules.revealPaths`); `combat` returns a fight with tag `spawn:<enemy>`.
5. Apply food, gold, health, morale, reputation, XP. `dayNumber += daysSpent`. Journal as a `talk` record.
6. Health 0: defeat. Day over 100: timeout. No fight: offer level-up. Save. Return the fight.

## 8. Companion talk and quests

### 8.1 Companion talk (`Dialogues.forCompanion`)

Candidates: player-initiated, tagged with the companion, not tagged `companion_quest`, not already had (unless repeatable), conditions pass with the companion id.

1. Serial: the non-repeatable candidate with the lowest `chapterOrder`.
2. Else the first non-repeatable candidate.
3. Else the first candidate (repeatable chatter).
4. None: talk is refused.

### 8.2 Quest lifecycle

```mermaid
stateDiagram-v2
    [*] --> Active: recruit (onRecruited picks a variant)
    [*] --> NotOffered: no variant still in its first window
    Active --> Active: step done, stepIndex + 1
    Active --> Completed: last step done
    Active --> Failed: high-stakes miss, duel defeat, or deadline passed
    Failed --> Departed: failType companion_departure
    Failed --> Failed: other failType (loyalty loss, quest over)
    Active --> Dropped: companion leaves (onDeparted)
    Completed --> [*]
    Failed --> [*]
    Dropped --> [*]
```

- Offer: `onRecruited` keeps variants whose first step's `maxLocationId ?? locationId` is at or after the current location. It picks one with `rngState ^ imul32(companionId.length, 0x9e3779b1)`.
- Dialogue and visit steps advance when their dialogue commits (section 7, step 3). Search and miniboss steps are played by forage (3.3, 3.4). Quest dialogue appears in the NPC list at its location.
- Several quests can be active at one location (`Quests.allHere`). The companion sheet shows the current step's label.
- Deadlines: moving past `maxLocationId` fails; arriving two locations before it prints the restless warning. Neglect: -1 loyalty per turn while past the step's start.
- Completion: `completeLoyalty` (default 5), `completeMorale` (if any), `completeCompanionXp` (if any, via `Rules.grantCompanionXp`), completion flags. Failure: `companion_departure` removes the companion; other types cost `failAmount` loyalty.

### 8.3 Recruitment

Recruit dialogues are `location_enter` dialogues (section 7). Their conditions decide which one is offered (`conditions.dart`, `dialogue_engine.dart`).

```mermaid
flowchart TD
    T["Inn rumor: recruitRumor, up to 40 locations ahead"] --> L["Arrive at recruitLocationId"]
    L --> D{"Day parity and reputation window"}
    D -- "parity wrong" --> N["No recruit or rebuff dialogue that day"]
    D -- "reputation out of range" --> RB["Rebuff dialogue (id_rebuff)"]
    D -- "in range" --> RD["Recruit dialogue"]
    RD --> RC["applyDialogue: recruit effect; Quests.onRecruited picks a variant (8.2)"]
    RC --> PL["Each turn: loyalty from preferred reputation range (GAME_DESIGN 12)"]
    PL -. "reputation leaves range" .-> J["Journal warning"]
```

## 9. Level-up

Checked in `_processQueue` before finishing a turn, after a fight outside a turn, and after a dialogue with no fight.

- Threshold: `xp + pending XP >= thresholds[level]`. Thresholds `[0, 30, 75, 140, 230, 350, 500, 680, 900, 1200]`; cap level 10.
- On level-up: level +1, `maxHealth += 8` (no heal), `attack += 1`, companions gain 5 XP (companion thresholds `[0, 20, 50, 95, 160]`, cap level 5).
- Phase `awaitingLevelUp`; 3 random choices from the list (Flutter `config.json`: 8 entries; see GAME_DESIGN section 8).
- Choosing applies the stat bonus (Vitality also heals 15). In a turn, the level check runs again with projected XP. If no further level, `_finishTurn` runs. Outside a turn, `_offerLevelUp(0)` and save.

## 10. Win and loss

Checked after a fight (`resolveCombat`), before an action (`_validate`), at turn finish (`_finishTurn`), after a dialogue commit, and after the day counter moves (`_cleanup`).

1. Boss fight not won (defeat, flee or negotiated): defeat with the boss's defeat text.
2. Projected health 0, or defeat outside a companion duel: defeat ("Your wounds were too great. The world falls to darkness.").
3. Roachak (location 125) won: victory. Increments `MetaProgress.victoriesCount` and unlocks the next New Game+ tier (10.1).
4. Day over 100 (not standing at 125 with the boss): timeout.

### 10.1 New Game+ flow

```mermaid
flowchart TD
    V["Roachak defeated"] --> M["victoriesCount + 1; ngPlusLevel = max(current, min(4, difficulty + 1))"]
    M --> E["End screen: New Game+ unlocked (not on the last tier)"]
    E --> P["Next prologue: tier picker lists tiers 0 to ngPlusLevel, default highest"]
    P --> N["startNewRun(difficulty) clamps to 0..ngPlusLevel"]
    N --> R["Rules.newGame: start food and gold changed by tier; Rules.tier(g) applies for the whole run"]
```

## 11. Save and load

- `saveRun` on an unfinished run writes `{schemaVersion: 1, savedAt, gameState}` to `active_run`, after moving the previous `active_run` to `active_run_backup`. Writes are queued.
- On a finished run, the run is archived to `run_history` (max 20, newest first, deduplicated by run id), then active and backup are removed.
- `loadRun`: use `active_run`; if unreadable, use the backup (`restoredFromBackup`). A save is rejected if its version is above 1, its day is below 1, or its location is outside 1 to 125.
- `abandonRun` archives an unfinished run as `abandoned` when a new run starts past day 1. `clearRun` deletes active and backup.
- `meta_progress` holds the best `victoriesCount` and `ngPlusLevel` across runs. It is written when a run is archived (`_recordMeta`) and read by `SaveEngine.meta`.
- Not serialised: `currentTurn`, `pendingQuestCombat`, open interactions, and pending dialogues. A save during a turn loses them.
- `GameState.fatigue` (0 to 9) is serialised with the rest of the run.

## 12. TODO

- TODO: `TurnPhase.awaitingAction` is never assigned, and the `TurnState` default is `validating`. Confirm intent.
- TODO: `Quests.byDialogue` matches both `dialogue` and `visit` steps. Confirm a visit step should advance on commit.
- TODO: `_checkStarvation` reads food before this turn's pending deltas. Confirm the one-turn lag is intended.
