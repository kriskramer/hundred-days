# 100 Days to Save the World: Game Design Reference

This document states the rules as the Flutter engine implements them. Source of truth is `hundred_days_flutter/lib/engine/*.dart` and the Flutter asset data in `hundred_days_flutter/assets/data/*.json`. Content lists are not repeated here; see the generated catalogs in [catalog/README.md](catalog/README.md). Turn-by-turn procedure is in [FLOWS.md](FLOWS.md).

Constants are quoted from `balance.dart` (`GameBalance`) unless noted. Where a rule has no mechanical effect in code, this document says so.

## 1. Premise, win and loss

- The player has **100 days** (`GameBalance.totalDays = 100`) to travel from location 1 to location **125** (`roadTotalLocations = 125`, `finalLocation = 125`).
- Four boss checkpoints block the road until defeated: locations **32**, **65**, **93** and **125** (`bosses.dart`). Movement onto or past an uncleared boss stops at the boss location, and moving away from it is refused until it is cleared.
- The final boss is **Roachak** (`dread_sovereign` at location 125).

| Outcome | Condition | Source |
| --- | --- | --- |
| Victory | Roachak (location 125 boss) is defeated by a victory in combat. | `turn_engine.dart` `resolveCombat` |
| Defeat | Health is 0 at a checked point: start of a turn, combat resolution, dialogue commit, or end of turn. | `_validate`, `_finishTurn`, `applyDialogue` |
| Defeat | A boss fight is not won (`wasBoss && !victory`). This includes a **negotiated** outcome against a boss. | `resolveCombat` |
| Defeat | A non-quest combat ends in defeat. Companion quest duels do not end the run on defeat. | `resolveCombat` |
| Timeout | Day counter exceeds 100 (`dayNumber > totalDays`), except while standing at location 125 with Roachak nearby. | `_outOfTime` |

Victory increments `MetaProgress.victoriesCount` and unlocks the next New Game+ tier (`_endRun`).

### Boss strength

The four bosses are the enemies with `isBoss` in `assets/data/enemies.json`. `EnemyCombatant.boss` builds them:

- HP = `(baseHP + level x bossHpPerLevel) x tier enemyHp x advantage hp`, rounded. `bossHpPerLevel` is 6.
- Attack = `(baseAttack + level x bossAttackPerLevel) x tier enemyAttack x advantage attack`, rounded. `bossAttackPerLevel` is 0.75.
- Defense = `(baseDefense + level x bossDefensePerLevel) x advantage defense`, rounded. `bossDefensePerLevel` is 0.5.
- Physical resistance = enemy resistance x advantage resistance.
- `level` is the player's level, except `fixedStats` bosses, which use level 0. Only `orc_warchief` has `fixedStats` set.

The constants are in `balance.dart`. `dart run tool/boss_sim.dart [tier]` (inside `hundred_days_flutter/`) measures win rates against each boss for several kits. Before the rebalance, the simulated win rate was at most 18% against the Lich and 0% against Roachak in every setup.

### Boss advantages

An advantage is a row in `assets/data/bossAdvantages.json` (39 rows over the four bosses). It applies when its conditions pass (`Rules.advantagesAgainst`). Conditions are `requiredCompanionId` (companion in the party), `requiredFlag`, `requiredMet` (event already fired), `minReputation` and `maxReputation`. Several advantages can apply together: multipliers are multiplied, stun rounds are added, and `noReinforcements` turns off pack calls. Total stun from all advantages is capped at `maxBossStunRounds` (4). The fight alert lists the advantages. Each boss's `hint` is given as an inn rumor. Thirteen of the rows need a flag set by a companion quest (section 13).

| Boss (location) | Advantage (id) | Needs | Effect |
| --- | --- | --- | --- |
| Orc Warchief (32) | Dain knows the bridge signals (`warchief_dain`) | companion `dain` | stun 1 round |
| | The camp Rex found (`warchief_camp`) | flag `rex_bandit_tip` | no reinforcements |
| | Your name arrives first (`warchief_feared`) | reputation 30 or lower | no reinforcements |
| | Bowmen from Sdrakam (`warchief_loved`) | reputation 68 or higher | HP x0.82 |
| | The dogs of Marblerock (`warchief_pack`) | flag `rex_pack_bridge` | no reinforcements, attack x0.9 |
| Lich of Vorishy (65) | Velma reads the binding (`lich_velma`) | companion `velma` | physical resistance x0.4, defense x0.9 |
| | Lefty has the finger bone (`lich_lefty`) | companion `lefty_the_crook` | HP x0.82, attack x0.93 |
| | Scarface took their money (`lich_scarface`) | companion `scarface` | stun 1 round |
| | Coron's charm (`lich_coron`) | flag `coron_arc_complete` | attack x0.82 |
| | The garrison bell (`lich_bell`) | flag `saga_bell_1_done` | stun 1 round |
| | Emmy's smoke (`lich_emmy`) | companion `emmy` | attack x0.88 |
| White Horseman (93) | Ivan plants the pike (`horseman_ivan`) | companion `ivan` | attack x0.86, stun 1 round |
| | Mira gets behind it (`horseman_mira`) | companion `mira_thorn` | defense x0.92, stun 1 round |
| | Jenn sings against the cold (`horseman_jenn`) | companion `jenn` | attack x0.9, defense x0.92 |
| | Joe picked the ground (`horseman_joe`) | companion `joe` | defense x0.85 |
| | The road-god's name (`horseman_name`) | flag `saga_lights_complete` | physical resistance x0.3 |
| | You boiled your water (`horseman_wells`) | flag `griselda_well_warning` | attack x0.9 |
| | The dead speak for you (`horseman_dead`) | reputation 75 or higher | HP x0.85 |
| | He believes you are dead (`horseman_believes_dead`) | flag `scar_believed_dead` | attack x0.94, stun 1 round |
| | He takes you for his own (`horseman_kin`) | reputation 20 or lower | attack x0.9, stun 1 round |
| | His men have gone home (`horseman_song`) | flag `jenn_song_sung` | HP x0.86 |
| | You are not on the list (`horseman_list`) | flag `mira_list_burned` | stun 1 round |
| Roachak (125) | Ick knows the walls (`roachak_ick`) | companion `ick_the_rat` | stun 2 rounds |
| | Glubglub moved a stone (`roachak_glubglub`) | companion `glubglub_the_goblin` | HP x0.8 |
| | His teacher has come (`roachak_velma`) | companion `velma` | physical resistance x0.2, attack x0.88 |
| | He is not afraid (`roachak_brannik`) | event `branniks_tent` fired | defense x0.8 |
| | They came after all (`roachak_hero`) | reputation 80 or higher | HP x0.92, attack x0.86 |
| | He offers you a place (`roachak_villain`) | reputation 20 or lower | stun 2 rounds, defense x0.9 |
| | Sylas's relic (`roachak_sylas`) | flag `sylas_partner` | attack x0.9 |
| | Dain finishes the walk (`roachak_dain`) | companion `dain` and flag `dain_quest_complete` | HP x0.9 |
| | Nobody told him about you (`roachak_nobody`) | reputation 35 to 65 | attack x0.86, defense x0.88, stun 1 round |
| | The sentence he never learned (`roachak_page`) | flag `velma_page_learned` | physical resistance x0.5, HP x0.93 |
| | No mortar (`roachak_vesna`) | flag `mira_vesna_castle` | defense x0.9 |
| | A dead traveler (`roachak_dead`) | flag `scar_believed_dead` | attack x0.93 |
| | Reliable (`roachak_ivan`) | flag `ivan_stays` and companion `ivan` | attack x0.9 |
| | The doors were left unlatched (`roachak_parliament`) | flag `ick_parliament_friend` | stun 1 round, defense x0.94 |
| | The way Adela came out (`roachak_adela`) | flag `ick_cell_way` | stun 1 round |
| | The wrong stone (`roachak_stone`) | flag `glub_stone_carried` | HP x0.88 |
| | Nobody on the wall (`roachak_drum`) | flag `glub_altar_guard` | no reinforcements, attack x0.95 |

### New Game+ tiers

Five tiers are in `assets/data/difficulty.json`. Tier 0 is the first journey. Victory (Roachak defeated) sets `ngPlusLevel` to the larger of its current value and `min(4, difficulty + 1)`. The prologue lists the unlocked tiers and defaults to the highest. The chosen tier applies to the whole run. The unlock is stored under `meta_progress` (section 20).

| Tier | Name | Enemy HP | Enemy attack | Shop prices | Aggro | Food cost | Start food | Start gold | Health per turn |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | The East Road | x1 | x1 | x1 | x1 | x1 | 8 | 25 | 2 |
| 1 | The Hard Road | x1.1 | x1.05 | x1.15 | x1 | x1 | 8 | 20 | 2 |
| 2 | The Broken Road | x1.2 | x1.1 | x1.25 | x1.2 | x1 | 6 | 15 | 1 |
| 3 | The Black Road | x1.3 | x1.16 | x1.4 | x1.35 | x1.1 | 5 | 10 | 0 |
| 4 | Roachak's Road | x1.42 | x1.22 | x1.5 | x1.5 | x1.2 | 4 | 5 | 0 |

- Start food and gold are the config values (8 and 25) plus the tier change, floored at 0.
- Enemy HP and attack apply to scaled enemies and to bosses.
- Aggro multiplies location and hazard ambush chances. Food cost multiplies the food cost of a move.
- Shop prices apply to purchases only. The sale price is unchanged.
- Health per turn is the base health tick before companion regeneration.

### New Game+ reward

Winning gives a stat bump and nothing else. The tier unlock above is separate. Each victory adds to the start of every later journey, counting up to 5 victories (`GameBalance.legacyMaxWins`):

- Max health: `+5` per victory (`legacyMaxHealthPerWin`). The start is 100 HP plus up to 25, and the run starts at full health.
- Attack: `+1` per victory (`legacyAttackPerWin`). The start is 8 plus up to 5.
- The prologue shows the bonus below the tier picker once at least one victory is recorded (`Rules.legacyText`, `title_screen.dart`). After 5 victories the text adds "(the most it grows)".

## 2. Days, turns and movement

- Each action normally consumes one day (`_cleanup`: `dayNumber += 1 + extraDays`). Dialogue and detour scenes can add days (`daysSpent`).
- Conversations, trades and the inventory do not consume a day unless a conversation says so.
- A single move advances at most **`maxLocationsPerTurn = 3`** locations.
- A road fight started from the road (outside a turn) does not consume a day (see FLOWS section 3.11).

## 3. Resources

Starting values come from `assets/data/config.json` (`startingResources`) unless marked otherwise. New Game+ tiers change start food and gold (section 1, New Game+ tiers).

| Resource | Start | Range / clamp | Notes |
| --- | --- | --- | --- |
| Food | **8** (config) | `changeFood`: values below 0.0001 become 0. Never negative. | Consumed by movement, forage, camp, rally, rest and some events. Fractional amounts are allowed. |
| Gold | **25** (config) | `changeGold`: floor 0. | Used for inn, shops, dialogue costs. |
| Health | **100** (config, also max HP) | `changeHealth`: clamped to `[0, maxHealth]`. | Reaching 0 ends the run. |
| Morale | **65** (`GameState` default, not in config) | `changeMorale`: clamped to `[0, 100]`. | Drives the morale tier (section 4). |
| Reputation | **50** (`GameState` default, not in config) | `changeReputation`: clamped to `[0, 100]`. | Drives the reputation tier (section 5). |

Food costs are scaled by a party multiplier (FLOWS section 3.1, "Move"). Companions cost food each day (`foodCostPerTurn`).

### Hunting

Hunt is the Hunt button beside Forage, offered in non-town locations. It yields 2 to 5 base food (Forage gives 1 to 3), multiplied by the location yield, with the same morale and companion bonuses and +3 XP. It costs:

- Fatigue `+3` (`huntFatigue`). A hunt day does not recover fatigue (section 9).
- A 30% chance (`huntInjuryChance`) of an injury of `3 + floor(random x (danger + 3))` HP, that is 3 plus 0 to (region danger + 2).

Hunt days use the same ambush checks as forage (section 18). When fatigue is 6 or more (Exhausted), the Hunt button is disabled ("Too exhausted"), and a hunt request forages instead.

## 4. Morale tiers

`MoraleTier.of(morale)`: `>= 85` inspired, `>= 65` steady, `>= 40` weary, `>= 20` desperate, otherwise broken. Start at 65 is **steady**.

| Effect | Inspired (>= 85) | Steady (>= 65) | Weary (>= 40) | Desperate (>= 20) | Broken (< 20) | Source |
| --- | --- | --- | --- | --- | --- | --- |
| Luck base (`luckBase`) | 0.30 | 0.25 | 0.20 | 0.10 | 0.00 | `rules.dart` |
| Food cost multiplier | 0.85 | 1.00 | 1.00 | 1.15 | 1.25 | `foodCostMultiplier` |
| Flee penalty | 0 | 0 | 0.10 | 0.20 | 0.35 | `fleeMoralePenalty` |
| Forage yield | +1 | 0 | 0 | -1 (min 0) | -1 (min 0) | `_hunt` |
| Companion loyalty per turn | `gainMoraleHigh` | `gainMoraleHigh` | none | `-lossMoraleLow` | `-lossMoraleLow` | `_updateStats` |
| Companion hesitates in combat | no | no | no | 15% per companion per round | 35% per companion per round | `_companionsAct` |
| Refuses to move (per action) | no | no | no | no | **5%** (day still passes) | `_validate` |
| Loyal companion deserts per turn | no | no | no | no | **15%** (one random loyal companion, morale -15) | `_checkDesertion` |
| Starvation health loss | normal | normal | normal | normal | **x1.5** (floored) | `_starve` |

Other morale rules:

- Morale is raised per turn by companion `moralePerTurn` and item `moralePerTurn`, **unless** the turn was a forced march (`executedForcedMarch` gives 0 base recovery). Dread still applies after a forced march.
- `consecutiveLowMorale` increases each turn that ends with morale below 30 (`_commitPending`). Three in a row sets the story flag `low_morale_streak`.
- Luck for forced-march bonus steps is `luckThreshold = luckBase + luck/100 + item luckModifier + companion (luckModifier + movementBonus)` (`rules.dart`).
- Fatigue costs morale each day: `2` per tier (`fatigueMoralePerTier`), so `-2` while fatigued and `-4` while exhausted (section 9).

## 5. Reputation tiers

`ReputationTier.of(reputation)`: `>= 85` legendaryHero, `>= 65` honorable, `>= 40` neutral, `>= 20` disreputable, otherwise infamous. Start at 50 is **neutral**.

| Tier | Story flag set at end of turn | Tier-specific effect in code |
| --- | --- | --- |
| legendaryHero | `high_reputation` | Flag only. |
| honorable | `high_reputation` | Flag only. |
| neutral | none | None. |
| disreputable | `low_reputation` | Flag only. |
| infamous | `low_reputation` | Flag only. |

The tier itself has no other effect. Reputation is also read as a number by companion preferences, event and dialogue conditions (`minReputation`/`maxReputation`), and travel chatter. The effects below use the number, not the tier.

Other reputation effects in code:

- Companion loyalty each turn: in the preferred range, `+gainReputationMatch`; outside it, `-lossReputationMismatch`. Companions with no preferred range are always "in range" and gain `gainReputationMatch`.
- Travel chatter chance gets `+0.03` when reputation is `<= 25` or `>= 75` (`narrative.dart`).
- Stealing: failure `-10`, success `-5` (section 16).
- Victory with at least one enemy fled gives `+5` (`combat_engine.dart` `_end`).
- Highwaymen patrol: a player with reputation below 40 can be ridden down on the East Senin Road (section 18).

## 6. Weather

Weather is `WeatherType`: severe ("Severe Storm"), poor ("Poor Weather"), neutral ("Overcast"), good ("Good Weather"), ideal ("Ideal Conditions"). The run starts at **neutral**.

Weather changes only through events (`passiveOutcome.weatherOverride`) and through a storm expiring. There is no per-turn weather roll in the Flutter engine.

| Weather | Forced march | Movement morale penalty | Food | Other |
| --- | --- | --- | --- | --- |
| severe | Refused: "The storm forces you to a crawl." (1 location) | `-(3 + 2 x stormDays)` | Move base cost 1.0 (forced multiplier not applied) | 10% per turn: "Rations ruined by the storm." food -1. Lucky extra step never. |
| poor | Allowed | `-(2 + stormDays)` | Normal | No lucky extra step. |
| neutral | Allowed | none | Normal | none |
| good | Allowed | none | Normal | none |
| ideal | Allowed | none | Normal | Non-forced move: morale +2 ("Morale lifts under clear skies."). |

`stormDays` is `consecutiveStormDays` before it increments. The counter increases on each poor or severe move, and falls by 2 on other days (3 on rest, camp and rally).

- Item `weatherProtection` (passive) makes severe count as **poor** for movement (`effectiveWeather`).
- Status `in_storm` is set by the `weather_storm_rolls_in` event. When it expires while the weather is severe, weather becomes neutral: "The storm blows itself out at last." (see section 9).
- Event `weather_clears` needs `in_storm` and sets weather to good. Event `weather_ideal` sets ideal.

## 7. Player stats

Starting values are `PlayerStats` defaults in `models.dart`. They are not in `config.json`.

| Stat | Start | What it does in code | Source |
| --- | --- | --- | --- |
| maxHealth | 100 | Health cap. +8 per level-up (automatic), +15 via Vitality. | `_offerLevelUp`, `submitLevelUpChoice` |
| attack | 8 | Base player attack. +1 per level-up (automatic). +3 Strength, bard +1 (`bardAttackBonus`). Feeds damage (FLOWS section 6.5). Fatigue lowers it in combat (section 9). | `CombatEngine` |
| defense | 4 | Reduces damage the player takes: `attack - defense x 0.5`. Companions use their own defense value. | `_damage` |
| speed | 5 | Flee chance: `+0.05` per point of difference from the fastest enemy's speed (can be negative). Surprise-round chance: `0.04` per point the fastest enemy is faster. Fatigue lowers it in combat (section 9). | `fleeChance`, constructor |
| endurance | 3 | **No mechanical effect.** Stored and serialised; no level-up choice offers it. | none |
| perception | 3 | Shortcut visibility: a shortcut is known when `perception >= perceptionThreshold` or an innkeeper rumor was heard. Revealing items add +3 for this check. | `Rules.knowsShortcut` |
| leadership | 2 | Rally morale: `10 + 2 x leadership` (`rallyBaseMoraleGain`, `rallyLeadershipMultiplier`). | `_rally` |
| luck | 0 | Luck threshold: `luck / 100` added to morale luck base. Used for forced-march lucky extra step. | `luckThreshold` |
| stealing | 5 | Steal success chance `clamp(0.40 + 0.03 x stealing, 0.10, 0.95)`. +1 on each successful steal. | `_steal` |

Notes:

- `perception` does not affect hidden-cache events directly; `find_hidden_stash` is multiplied by `revealCacheMultiplier = 2.5` only when something reveals hidden places (`Rules.revealsHidden`).
- Level-up choices are defined in `config.json`/`assets/data/config.json` (section 8).

## 8. Levels, XP and level-up

- `xpThresholds` (assets config): `[0, 30, 75, 140, 230, 350, 500, 680, 900, 1200]`. `xpForNextLevel(level)` returns `thresholds[level]`, and `null` at level `maxPlayerLevel = 10`.
- Level-up happens when `xp + pending XP >= threshold`. Only one level is applied per check; the next check runs after the choice is made.
- On level-up, automatically: `maxHealth += 8` and `attack += 1`. The +8 max HP does not heal by itself.
- Companions gain 5 XP on each player level-up (`tickCompanionXp`). Companion thresholds are `[0, 20, 50, 95, 160]`, capped at companion level 5.
- The player chooses 1 of 3 random choices from the level-up list (`randomLevelUpChoices`).

Level-up choices in the Flutter asset file (`assets/data/config.json`):

| Choice | Stat | Bonus |
| --- | --- | --- |
| Strength | attack | 3 |
| Endurance | defense | 3 |
| Agility | speed | 3 |
| Leadership | leadership | 2 |
| Vitality | maxHealth (also heals the same amount) | 15 |
| Fortune | luck | 5 |
| Resilience | defense | 2 |
| Insight | perception | 2 |

The TypeScript `src/data/config.json` lists only the first seven (no Insight). See TODO in section 22.

Fighting the danger at a location by choice costs no day, only health. It is the main way to gain XP.

XP sources: enemy `xpReward` per defeated enemy, `+5` per enemy that fled (`_end`), hunt `+3`, rally `+5`, successful steal `+4`, dialogue `xpGained`.

## 9. Status effects

Status effects are `StatusEffect` (id, durationTurns). Events and injuries add a status for 3 turns (`addStatus(id, 3)`). The id `fatigued` is the exception: it adds fatigue instead (see Fatigue below). Items use their own `statusDurationTurns` (default 3). Each turn's cleanup decrements every duration and removes those at 0.

| Id | Set by | Mechanical effect in engine | Cleared by |
| --- | --- | --- | --- |
| `in_storm` | Event `weather_storm_rolls_in` (also sets weather to severe) | When it expires and weather is severe, weather becomes neutral. Events use it as a condition (`weather_clears` requires it; `weather_storm_rolls_in` forbids it). Sets flag `storm_recently` on the turn. | Event `weather_clears`; expiry |
| `fatigued` | Event `bad_dream` (morale -8) | **Adds 3 fatigue** (`statusFatigue`). Not a timed status. | Item `spirit_tonic` (road or combat) sets fatigue to 0 |
| `wounded` | Combat in which the player loses more than 40 HP (`lost > 40`) | **No engine effect.** Only visible to conditions. | Item `greater_healing_potion` (road or combat) |
| `well_fed` | Item `hearty_meal` (grants, 3 turns) | **No engine effect.** Only visible to conditions. | none |

Other "status-like" effects exist only inside combat (`CombatEffect`): `stunned`, `terrified`, `shield_wall`, `attack_buffed`, `defense_buffed`, `speed_buffed`. They are described in [FLOWS.md](FLOWS.md).

### Fatigue

Fatigue is a count from 0 to 9 (`GameState.fatigue`, `maxFatigue`), saved with the run. Its tiers are set in `Rules.fatigueTier`:

| Tier | Fatigue | Combat | Morale per day |
| --- | --- | --- | --- |
| Rested | 0 to 2 | none | none |
| Fatigued | 3 to 5 | attack -2, speed -2 | -2 |
| Exhausted | 6 to 9 | attack -4, speed -4 | -4 |

- The combat penalties are set when a fight starts, and apply to the player only (`CombatEngine` constructor). Companions are not affected.
- Exhausted: no hunting (a hunt request forages instead) and no forced march. The move covers 1 location: "You are too exhausted to force march. Moving at normal pace."
- Fatigue is gained from a hunt (`+3`, `huntFatigue`) and from a `fatigued` status (`+3`, `statusFatigue`).
- Recovery, applied before the day's action (`_recoverFatigue`):
  - Inn rest (gold at least 10): fatigue goes to 0.
  - Camp, or rest without an inn: -3 (`restFatigueRecovery`).
  - Any other action: -1 (`dailyFatigueRecovery`), including forage, move, rally and steal.
  - A real hunt: no recovery. A hunt request while exhausted is a forage day, so it recovers -1.
- When fatigue drops to Rested, the log reads "The weariness has left your legs."
- Road screen: a banner under the health and morale meters while fatigued or exhausted. The status sheet's Conditions card shows "fatigue N/9".

## 10. Starvation

Starvation applies when food is at 0 (`_checkStarvation`, using food before the turn's pending deltas are committed) or when a move costs more food than the party has (`starving_move`).

Each starved turn increments `starvationTurns`:

| Quantity | Formula | Cap |
| --- | --- | --- |
| Health lost | `10 + (turns - 1) x 5`, x1.5 (floored) when broken morale | `starvationHealthMax = 40` (before the x1.5) |
| Morale lost | `8 + (turns - 1) x 2` | `starvationMoraleMax = 20` |
| Companion loyalty | `-lossStarvation` per companion | none |

`starvationTurns` resets to 0 at the stats step of a turn when food is above 0 (and no `starving_move` penalty was applied that turn).

## 11. Dread

From day **70** (`dreadTriggerDay`), dread is active when the party is behind pace:

`(125 - locationId) / (100 - day) > 1.5` (`dreadPaceRatio`), with days left above 0.

While active: morale **-3** per turn (`dreadMoralePenaltyPerTurn`). The log line "A creeping dread settles in. Time is running short." appears when it starts. Event `dread_milestone` (day 70 or later, probability 0.25) also costs morale -5. Dread is applied even after a forced march.

## 12. Companions

Companion definitions are in `assets/data/companions.json` (12 companions; see [catalog/companions.md](catalog/companions.md)). Recruits happen through dialogue effects (`recruit`). The party can hold any number of companions; the engine does not cap it.

### Recruitment

All 12 companions can be recruited. Each has a `location_enter` recruit dialogue at its `recruitLocationId`, with a `recruit` effect. Its conditions include the location (`locationId`; Rex uses `locationIds` 2 to 4), `dayParity` (Joe and Jenn only) and the reputation window from `recruitRequirements`.

- Outside the reputation window, a rebuff dialogue plays instead (`<id>_rebuff`; Joe and Jenn have `_rebuff_low` and `_rebuff_high`). Companions with no requirement have no rebuff.
- Joe and Jenn share The Kita Emporium (location 35). Joe's recruit dialogue needs an odd day and Jenn's an even day.
- A companion with `recruitRumor` can be hinted by an inn rumor, up to `rumorRange` (40) locations before the recruit location. The map tags that location "Rumor".
- Reputation windows conflict, so not all 12 can join one run. This is by design.

| Companion | Archetype | Recruit at | Recruit needs (reputation) | Preferred reputation | Quests | Rumor |
| --- | --- | --- | --- | --- | --- | --- |
| Rex the Dog | animal | 2 Okuna Outskirts | none | none | 2 | no |
| Emmy | healer | 9 Lahonis | 20 or higher | 20 or higher | 2 | yes |
| Dain | warrior | 19 Zilam | 40 or higher | 40 or higher | 2 | yes |
| Joe | scout | 35 Kita, odd days | 25 to 75 | 25 to 75 | 2 | yes |
| Jenn | bard | 35 Kita, even days | 25 to 75 | 25 to 75 | 2 | no |
| Scarface | rogue | 56 Ualla | 35 or lower | 40 or lower | 2 | yes |
| Lefty the Crook | rogue | 64 Yichesny | 40 or lower | 40 or lower | 2 | yes |
| Velma | sage | 64 Yichesny | 55 or higher | 55 or higher | 2 | yes |
| Ivan | mercenary | 92 Shishy's Tavern | none | none | 2 | yes |
| Ick the Rat | animal | 95 Glittering Gate | none | none | 2 | yes |
| Glubglub the Goblin | rogue | 103 Base of Colrandrir | 15 or lower | 40 or lower | 2 | yes |
| Mira Thorn | scout | 42 Wegum's Hideout | 50 or lower | 50 or lower | 2 | yes |

"Quests" counts personal quest variants in `companionQuests.json`. Every companion has two (24 in total).

### Loyalty

- Loyalty runs `0` to `100` (`changeLoyalty` clamps). Each companion starts at its JSON `loyalty.value`.
- Per turn (`_updateStats`):
  - inspired or steady: `+gainMoraleHigh`; desperate or broken: `-lossMoraleLow`; weary: nothing.
  - Reputation: `+gainReputationMatch` if in the preferred range, else `-lossReputationMismatch`.
  - Positive per-turn gains are multiplied by `1 + item companionLoyaltyBonus`. Losses are not.
- Events and actions: combat victory `+gainCombatVictory` (all companions); rally `+gainRally` (x1.5 for the rallied companion); starvation `-lossStarvation`; quest neglect `-1` per turn (section 13); quest outcomes; dialogue `loyaltyBoost`/`loyaltyLoss`.
- Travel chatter becomes more likely when a companion is at or below `complainsBelow + 5`.

### Desertion

- A companion with `loyalty <= desertsBelow` leaves during the turn's stat update: morale -15, food -(foodCostPerTurn x 2), and the departure narrative.
- Broken morale: 15% per turn that one random loyal companion deserts with morale -15 and food -(2 x cost).
- Dialogue `dismiss` removes a companion immediately (`applyDialogue`).

### Passives

Each companion has a `passiveBonus` block (from JSON) read by the engine:

| Passive | Where it is used |
| --- | --- |
| `luckModifier`, `movementBonus` | Luck threshold (forced-march lucky step) |
| `foodCostModifier` | Multiplies party food cost (default 1) |
| `foragingBonus` | Adds food when foraging; adds `0.05 x foragingBonus` to quest search success |
| `goldFindBonus` | Multiplies gold from combat and positive gold events |
| `moralePerTurn` | Added to morale each turn (not on forced-march turns) |
| `healthRegenPerTurn` | Added to health each turn (on top of base +2) |
| `eventMitigation` | Event ids in this list are never sampled while the companion is in the party |
| `revealHiddenLocations` | Reveals hidden places: +3 effective perception and x2.5 on `find_hidden_stash` |

`onBrokenPromise` appears in the JSON `loyaltyLosses` block of several companions but has **no reader** in the Dart engine. Treat it as unused.

### Archetype combat roles

Companions fight in combat with a stat block derived from their level (`CompanionCombatant`): HP `40 + level x 8`, attack `2 + combatPower x 0.25 + (level - 1) x 2` (+3 if loyalty > 80), defense `4 + (level - 1) x 2`, speed 5. `combatPower` is set per companion in `companions.json`.

| Archetype | Combat role |
| --- | --- |
| warrior, mercenary | Attacks the first living enemy. Once per fight, at level 5 or higher, when the player is below 40% HP: Shield Wall (enemy attacks aimed at the player are blocked for that round). |
| rogue | Attacks the lowest-HP living enemy at x1.3. |
| healer | If the player is below 50% HP, heals `8 + level x 3`. Otherwise attacks at x0.7. |
| bard | No attack. Gives the player +1 attack while alive. |
| scout | Attacks. While alive and not down, flee chance +0.15. |
| sage, animal | Attacks. |
| mira_thorn (`guaranteedFleeAtLevel` 5) | At level 5 or higher, one free escape: flee chance becomes 1 once (`specialReady`). |

## 13. Companion quests

24 quest variants are in `assets/data/companionQuests.json`, two per companion (see [catalog/companions.md](catalog/companions.md)). On recruitment one variant is rolled from those whose first step's window still includes the current location. Variant choice is seeded (see section 19).

Step types:

| Type | Start | Resolution |
| --- | --- | --- |
| `dialogue` | Dialogue listed in `dialogueId` shown at the step's location window | Advances when the dialogue is committed, unless it fires `quest_fail` or `quest_hold` (below) |
| `visit` | Same as dialogue | Advances when the dialogue is committed |
| `search` | Forage action at a covered location (food -0.5) | Success chance `min(0.95, 0.55 + 0.05 x companion foragingBonus)`. Success advances. Failure: high-stakes quests fail; others lose `stepFailLoyalty` loyalty and can retry. |
| `miniboss` | Forage action at a covered location (food -0.5) | Combat against the step's enemy (tag `companion_quest_boss`). Victory or negotiated advances; defeat fails the quest, and the run continues. |

Stakes and results (from the data):

- Completion: `completeLoyalty` (default 5) to the companion, optional `completeMorale`, optional `companionXp` (granted through the companion XP rules, section 8), and the completion flags.
- Failure: `companion_departure` removes the companion; any other failure type is a loyalty loss of `failAmount`. Four variants use departure: `dain_hunt_deserter`, `lefty_old_partner`, `mira_list` and `ivan_offer`.
- Deadlines: moving past the step's `maxLocationId` fails the quest. Arriving two locations before it prints "grows restless — the trail is going cold."
- Neglect: while the party is past the step's start location, the companion loses 1 loyalty per turn.
- A companion who leaves the party drops their active quest.
- Several quests can be active at one location (`Quests.allHere`). The companion sheet shows the current step's label.
- Dialogue triggers on quest scenes: `quest_fail` fails the quest; `quest_hold` keeps the step where it is (come back later); `reveal_paths` marks every hidden shortcut ahead on the map.
- Quest-only enemies `alpha_dog`, `wegums_courier` and `hired_blade` are tagged `quest_boss`. Foes with that tag never appear as random encounters.
- Search misses: low and medium stakes lose `stepFailLoyalty` and can retry; high stakes fail the quest. A duel defeat fails the quest. Duels never end the run.

Variants (costs and gives are the choices in each quest's dialogues; "Complete" is the completion reward; "Fail" is the failure loss):

| Quest id | Companion | Windows (locations) | Costs | Gives |
| --- | --- | --- | --- | --- |
| `dain_hunt_deserter` | Dain | Talk 35–45; duel with `deserter_soldier` 40–45 | Duel defeat: Dain leaves. | Complete: Dain +15 loyalty, morale +5. |
| `dain_heirloom` | Dain | Search 38–48 | Miss: Dain -5 (retry). Fail: Dain -20. | Complete: Dain +10 loyalty. |
| `emmy_rare_herb` | Emmy | Search 42–52 | Miss: Emmy -3 (retry). Fail: Emmy -8. | Complete: Emmy +8 loyalty, morale +3. |
| `emmy_sick_child` | Emmy | Talk 44–54; search 46–54 | Miss: Emmy -5 (retry). Fail: Emmy -15. | Complete: Emmy +10 loyalty, morale +4. |
| `lefty_old_partner` | Lefty | Talk 67–76; visit 71–78 | Missing the deadline: Lefty leaves. | Complete: Lefty +12 loyalty. |
| `lefty_stolen_map` | Lefty | Search 68–78 | Miss: Lefty -4 (retry). Fail: Lefty -12. | Complete: Lefty +10 loyalty. The recovered map reveals the hidden paths it promised. |
| `rex_old_scent` | Rex | Talk 12–24 ("Let Rex lead"); search 13–27 | Dig the grave: 1 day. Take the purse: reputation -3, Rex -6. "Whistle him on" fails (Rex -8). Miss: Rex -3 (retry). | Let him lead: +4 XP. Dig the grave: morale +6, reputation +2, Rex +8, warm cloak. Cover and go: morale +2, warm cloak. Take the purse: +22 gold. Complete: Rex +10, morale +3. |
| `rex_pack` | Rex | Talk 20–28; duel with `alpha_dog` 21–31 | Throw down food: -3 food, quest fails. Duel defeat: Rex -10. | Draw and stand beside him: +5 XP. Win: +10 XP, flag `rex_pack_bridge`. Hunt with the pack: 1 day, +8 food. Complete: Rex +8, companion XP +20. |
| `joe_bad_map` | Joe | Talk 44–52; search 45–55 | Walk them out: 1 day, -2 food. Sell a better map: reputation -5, Joe -10. Miss: Joe -5 (retry). Fail: Joe -14. | Hear him out: +5 XP. Walk them out: reputation +5, morale +6, flag `joe_map_rescue`. Trade for the hidden ways: reputation +1, reveals paths. Sell: +24 gold. Complete: Joe +10, companion XP +15. |
| `joe_peak` | Joe | Visit 58–63 | Climb or send him alone: 1 day. Refuse: quest fails (Joe -6). | Climb with him: morale +6, reveals paths. Send him alone and forage: +3 food. With Jenn in the party: morale +10, reveals paths. Complete: Joe +8, morale +4. |
| `jenn_song` | Jenn | Visit 66–74; visit 74–84 | Sit up and learn: 1 day, morale -6. Learn while sleeping: 1 day, morale -2, Jenn -3. Search the road: reputation -4, morale -6, Jenn -14. Refuse: quest fails (Jenn -12). | Sit up and learn: +8 XP. Learn while sleeping: health +8. Stand beside her: morale +8, reputation +2, flag `jenn_song_sung`. Complete: Jenn +12, companion XP +15. |
| `jenn_rival` | Jenn | Visit 46–55 | Pay him 15 gold. Break the lute: reputation -5, morale +3 (gold +18). Refuse: quest fails (Jenn -8). | Wagon option: +8 gold, reputation +4, morale +5. Break the lute: +18 gold, Jenn +2. Pay: reputation +1, reveals paths. Complete: Jenn +8, morale +4. |
| `mira_list` | Mira | Talk 43–53; duel with `wegums_courier` 45–58 | Bait: 10 gold. Let him ride: quest fails and Mira leaves. Duel defeat: Mira leaves. | Meet together: Mira +4. Bait: +6 XP, flag `mira_courier_bait`. Burn it: reputation +3, morale +4, Mira +6, flag `mira_list_burned`. Keep it: +45 gold, but reputation -6 and Mira -8. Copy the routes, then burn: 1 day, reveals paths. Complete: Mira +14, companion XP +25. |
| `mira_vesna` | Mira | Talk 72–82; search 78–88 | Open the other cells: 1 day, food -4, health -15 (reputation +7). Give food: food -3. Refuse: quest fails (Mira -22). Miss ends the quest (Mira -22). | Ask about the name: Mira +5. Give food and the road west: reputation +3, morale +6, smoke bomb. Ask what she saw of the castle: +15 XP, morale +2, flag `mira_vesna_castle`. Complete: Mira +16, companion XP +35. |
| `scar_surgeon` | Scarface | Visit 57–64 | Pay the surgeon: 15 gold, 1 day (health +20, reputation +2, Scarface +8). Refuse: quest fails (Scarface -12). | Clear the medicine chest: reputation -5, greater healing potion. Take the strongbox: +26 gold, reputation -3. Complete: Scarface +12. |
| `scar_bounty` | Scarface | Talk 66–74; duel with `hired_blade` 67–78 | Purse in the road: 30 gold, quest fails. Let Scarface finish it: reputation -6. Duel defeat: Scarface -16. | Let him think it is: +6 XP, flag `scar_bait`. Take the purse and kit: +34 gold, smoke bomb. Send him back: +12 XP, flag `scar_believed_dead`. Complete: Scarface +12, companion XP +25. |
| `velma_page` | Velma | Search 74–83 | Miss: Velma -5 (retry). Fail: Velma -12. Sell it: reputation -5, Velma -14. | Learn it through the night: 1 day, morale -4, +12 XP, flag `velma_page_learned`. Burn it: morale +7, reputation +3, Velma +4. Sell it: +40 gold. Complete: Velma +10, companion XP +20. |
| `velma_student` | Velma | Visit 80–86; visit 85–92 | Take what you can carry: reputation -4, Velma -8, then a fight with thralls on the second visit. Trust path: 1 day. | Come away now: reputation +2, flag `velma_tobin_trusted`. Stay as a spy: +8 XP, flag `velma_tobin_spy` (then +9 food). Take half the bread (trust path): +5 food, reputation +5, morale +8, Velma +10. Complete: Velma +12. |
| `ivan_slate` | Ivan | Search 94–99; visit 100–104 | Miss: Ivan -3 (retry). Hand over what was in the belt: 28 gold (reputation +3, morale +3). | Keep the ring and belt: reputation +1, flag `ivan_effects_kept`. Take the coin: +28 gold, reputation -2, flag `ivan_effects_taken`. Second visit: +15 gold, reputation +4, morale +5 (kept), or morale -3 (taken). Complete: Ivan +14, companion XP +20. |
| `ivan_offer` | Ivan | Visit 99–108 | Pay 30 gold. Take the collared man's offer: reputation -5. Refuse: quest fails and Ivan leaves. | Ivan at loyalty 80 or higher: morale +5, flag `ivan_stays`. Take the collared man's 40 gold: flag `ivan_stays`. Complete: Ivan +12, companion XP +20. |
| `ick_parliament` | Ick | Visit 99–104 | Bread: 4 food. Shiny things: 20 gold. Back up the stairs: quest fails (Ick -6). | Bread: +8 XP, flag `ick_parliament_friend`. Bow: morale +3, reveals paths. Shiny things: stone figure. Complete: Ick +10, companion XP +20. |
| `ick_cell` | Ick | Search 105–114 | Dig deeper: 1 day. Miss: Ick -5 (retry). Fail: Ick -8. | Take the flask: morale +6, holy water. Dig deeper: +12 gold, greater healing potion. Mark the way: +15 XP, flag `ick_cell_way`. Complete: Ick +10, companion XP +20. |
| `glub_lesson` | Glubglub | Talk 104–110; visit 109–117 | Robbery lesson: reputation -4. Missed deadline: Glubglub -8. | Robbery: +6 food, +15 gold. Fear: +12 XP. Kindness: reputation +4, morale +4. Second visit: robbery gives +20 gold and a greater healing potion; fear gives +15 XP and flag `glub_altar_guard`; kindness gives +5 food and a battle draught. Complete: Glubglub +12, companion XP +25. |
| `glub_stone` | Glubglub | Search 106–117 | Carry it yourself: health -12, morale -4. Make Glubglub carry it: Glubglub -12. Sell it: Glubglub -8. Miss ends the quest (Glubglub -14). | Carry it yourself or make him carry it: flag `glub_stone_carried`. Sell it: +35 gold. Complete: Glubglub +12, companion XP +20. |

Gold, food, health and morale figures are the choice's own delta. Rewards marked "flag" feed the boss advantages in section 6.

## 14. Items and equipment

Item definitions are in `assets/data/items.json` (28 items; see [catalog/items.md](catalog/items.md)).

- Equipment slots (`ItemSlot`): hand, body, back, neck, finger. Consumables use slot `none`.
- One item per slot. Equipping replaces the item in that slot.
- Passive effects apply while equipped: attack, defense, speed, physical resistance bypass, food cost reduction, forced-march cost reduction, foraging, gold find, luck, morale per turn, companion loyalty gain, weather protection, terror immunity, hidden-place reveal.
- Active effects are used on the road (`usableOnRoad`) or in combat (`usableInCombat`): food, health, morale restore; clears or grants a status; combat buffs, damage, stun, or smoke-bomb escape. Combat limits are set by `combatUsesPerBattle`.
- Inventory capacity: **8** slots (`baseInventorySlots`), **10** while any `travelers_pack` is held (`packInventorySlots`). Stacks are limited by `maxStack`.
- Selling pays `floor(shopPrice x 0.5)` (`sellRatio`). Quest items cannot be sold.
- `merchants_ring` equipped: shop prices x0.80 (`merchantRingDiscount`).

## 15. Shops and merchants

- Permanent shops are in `assets/data/shops.json` (catalog: [catalog/shops.md](catalog/shops.md)). Purchases per shop item are capped per run by `maxQuantity`.
- The Flutter build has **12** permanent shops. The late ones are at 56 Ualla, 64 Yichesny, 70 Gud's Stable and 92 Shishy's Tavern. Nabis (100) sells rations and jerky. The catalog is generated from `src/data` and still lists the 8 legacy shops.
- Roaming merchants exist only in the current run (section 17). A location with a permanent shop never gets a roaming merchant.
- Buying needs enough gold and a free slot. The item is auto-equipped if its slot is empty.
- Inn: rest costs **10 gold** (`innGoldCost`). Without gold, the party camps instead.

## 16. Steal

`steal` is a day action (`_steal`):

- Success chance: `clamp(0.40 + 0.03 x stealing, 0.10, 0.95)`. Default 0.55.
- Failure: reputation -10, morale -5. No XP, no gold.
- Success: 60% gold, `5 + floor(random x 11)` (5 to 15). Otherwise a random `stealable` item, or gold if the pack is full. Reputation -5, XP +4, stealing skill +1.
- Theft fight (`_maybeTheftFight`): after a steal, someone may come after you. Caught: 60% (`stealFightChanceCaught`). Success: 15% (`stealFightChanceClean`). The player never moves. Who comes:
  - On the East Senin Road (locations 1 to 27): half the time (`highwaymenTheftShare`), the Highwaymen.
  - Otherwise, in a town or settlement: the Town Guard.
  - Otherwise: Your Mark (the victim and their friends).
  The fight is queued first in the turn, tagged `combat`, `theft_fight` and `spawn:<enemy>`. A lost theft fight is a defeat, as for any non-quest fight (section 1).
- Dialogue `canSteal` (per dialogue, default true) controls whether NPCs can be robbed through talk. This is set in the UI, not the engine.

## 17. Run layout

Generated per run from the seed (`run_layout.dart`, `RunLayoutGenerator.generate`). Same seed, same road.

| Element | Per run | Candidates | Notes |
| --- | --- | --- | --- |
| NPC slots | 5 to 7 | 18 windows over 6 NPC types | Each NPC type's slots are numbered by location (arc stage). |
| Roaming merchants | 3 to 4 | Locations 10 to 120, excluding permanent shop locations | Four stock archetypes, six names. |
| Shortcuts | 3 active | 12 candidates | Each needs a perception threshold, or an innkeeper rumor. |
| Detours | 2 to 3 active | 4 forks: 22 to 25, 45 to 48, 72 to 75, 88 to 91 | Each detour is a scene or a fixed morale/food change. |
| Saga threads | 2 of 3 | Missing Courier, Strange Lights, Broken Bell | Two beats each; beat events are offered at roll 0.35 or less. |
| Elites | 6 to 8 | Locations 15 to 110, excluding shops, roaming merchants and bosses | Type drawn from 11 enemy types. |

Shortcut and detour lists are in [catalog/world.md](catalog/world.md). Quick facts:

- A shortcut costs 2.0 base food, takes the party straight to its end location, and has no weather penalty. Its scenario applies once per run.
- A detour forks at one location and rejoins at another, costing base food and the detour's own effects.
- An elite blocks its location until defeated. Arriving there ends the day.

## 18. Encounters and road danger

- Each location has a mob table (`locations.json`). Encounter chances scale with progress through the road (FLOWS section 4.2): `encounterNpcChance` goes from `1.18` at the start to `0.80`, and `encounterCombatChance` from `0.88` to `1.10`, with extra late-road multipliers from location 96.
- Location ambushes can interrupt forage and camp. Hazard ambushes can interrupt forage and rest (not at an inn). Constants: `locationAggroBaseMult = 0.85`, `hazardAmbushChancePerDanger = 0.045`.

- Hunt days use the same ambush checks as forage (section 3, Hunting).
- Highwaymen patrol (`_maybeHighwaymenPatrol`, on a move only): a move that ends on the East Senin Road (locations 1 to 27, `highwaymenRoadEnd`) can be met by a patrol if reputation is below 40. Chance: 8% at reputation 39, rising linearly to 25% at 0 (`highwaymenPatrolChance`). No roll is made at 40 or above, or off the road. No roll is made if a fight is already queued or a boss is here. The fight is queued first, tagged `combat`, `highwaymen_patrol` and `spawn:highwaymen`.

### Theft and patrol foes

The Highwaymen patrol the East Senin Road to guard travelers, and they are the antagonist for disreputable players. All three foes below are tagged `no_roam`, which keeps them out of ordinary location fights and the random fallback pool. Stats are from `assets/data/enemies.json`, and all three have scale 1.15.

| Enemy (id) | HP | Attack | Defense | Speed | Behaviour | Abilities |
| --- | --- | --- | --- | --- | --- | --- |
| Highwaymen (`highwaymen`) | 34 | 10 | 6 | 7 | aggressive | Lance Charge (25%, x1.6 damage); Confiscate (20%, x0.4 damage, steals 10 gold) |
| Town Guard (`town_guard`) | 28 | 9 | 6 | 5 | defensive | Spear Thrust (30%, x1.4 damage) |
| Your Mark (`angry_mark`) | 20 | 7 | 3 | 5 | opportunist | Cudgel (30%, x1.3 damage) |

## 19. Seeds and determinism

- A new run takes `seed` or `now % 999999` (`Rules.newGame`). `rngState` starts at `seed & 0xFFFFFFFF`.
- The game RNG is Mulberry32 (`rng.dart`), bit-compatible with the original TypeScript version. Events, combat and travel all draw from `rngState` in a fixed order, so the same seed and the same choices give the same run.
- The run layout uses its own `SeededRng(seed)`, separate from `rngState`.
- Roaming merchant stock and names use salted per-location seeds.
- Location flavor text is stateless: `nextMulberry32(seed ^ locationId ^ day)`.
- Companion quest variant choice uses `rngState ^ imul32(companionId.length, 0x9e3779b1)`. It hashes the id **length**, not the id.

## 20. Saves

Storage is `SharedPreferences` (`save_engine.dart`):

| Key | Content |
| --- | --- |
| `active_run` | Current run: `{schemaVersion, savedAt, gameState}` |
| `active_run_backup` | Previous `active_run` (written before each save) |
| `run_history` | Up to **20** archived runs (`maxHistory`), newest first |
| `meta_progress` | `MetaProgress`: `victoriesCount` and `ngPlusLevel`. Kept apart from run history, which is trimmed. Read by `SaveEngine.meta`, which falls back to the best value in run history if unreadable. |
| `app_settings` | Settings |

- Schema version: `schemaVersion = 1`. A save with a higher version is rejected. `_migrate` performs no conversion for older versions.
- Load falls back to the backup if the active save is unreadable. A save with day below 1, location outside 1 to 125, or an unreadable body is rejected.
- Saves happen at the end of a turn, after a fight outside a turn, after a dialogue, after level-up choices outside a turn, on run end, and after inventory and shop changes.
- A run that ends is archived to history and its active and backup saves are removed.
- Transient state is **not** saved: `currentTurn`, `pendingQuestCombat`, pending dialogues, and the controller's open interactions.

## 21. Flow reference

See [FLOWS.md](FLOWS.md) for the app state machine, turn lifecycle, every player action with its numbers, event sampling, combat rounds, dialogue, companion talk, quests, level-up, win and loss checks, and save and load.

## 22. TODO and open questions

- TODO: Level-up choice list differs between `assets/data/config.json` (8 choices, includes Insight) and `src/data/config.json` (7 choices). This document follows the Flutter file.
- TODO: Seven asset files differ from `src/data/` (listed in [README.md](README.md)). The catalogs are generated from the TypeScript data, so their counts may not match the Flutter build.
- TODO: `orc_warchief` is the only boss with `fixedStats` (level 0). The Lich, the Horseman and Roachak scale with player level. Confirm this is intended.
- TODO: `DialogueSession.choose` does not check affordability. Blocking is UI-side (`VisibleChoice.enabled`).
- TODO: `DialogueSession.advance` on a node without `autoAdvance` ends the conversation. Confirm this is intended.
- TODO: `Quests.onRecruited` hashes `companionId.length` (see section 19). Confirm this is intentional.
