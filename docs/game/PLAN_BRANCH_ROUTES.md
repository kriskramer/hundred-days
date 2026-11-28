# Plan: branch routes and caves

Status: proposal, revised 2026-11-27 with the owner's answers (section 10). Tracked as P-29 in [GAPS.md](GAPS.md). Flutter only (`hundred_days_flutter/`). The legacy Expo app is not changed.

All numbers below are starting values. They are tuned with the sims (section 8). All names are placeholders until the owner names them.

## 1. Goal

Some stretches of road offer a second way through. The second way is always **harder and slower**, and the **only** payoff is better spoils: more XP and a better chance of items. A branch gives no boss advantages, no shorter path and no story edge.

There are three kinds of branch, all built on one system (section 2):

| Kind | Where | Length | Choice |
| --- | --- | --- | --- |
| **Late split** | After the White Horseman: the High Road (the main road) or the Underway (a tunnel) | High Road 17 (95 to 111), Underway 18 | Required at 94. Both routes rejoin at 112. |
| **Side route** | A harder road beside the main road, at a few places per run | 5 to 6 locations, 1 more than the road it replaces | Optional, at its fork |
| **Cave** | A cave to explore at a few locations per run | 2 to 4 chambers, so it takes a few days | Optional, at its mouth. A *through-cave* comes out a little further down the road. A *delve* comes back out where it went in. |

## 2. Branch system

### Data

- New file `assets/data/branches.json`, with a thin loader in `game_data.dart`. Each entry has:
  - `id`, `kind` (`split`, `side`, `cave`), `name`, `forkAt`, `rejoinAt` (for a delve, equal to `forkAt`), and `locations` (the ordered IDs of the branch's own locations).
  - `march` (`hard` or `none`), `rumor`, and a scene id for entry and for exit.
  - `rewards` (section 5), and optional `elite` and `prize` for the last location.
- Branch locations are ordinary entries in `assets/data/locations.json`, with a new `branchId` field. ID ranges: **201 to 218** for the Underway, **301+** for side routes and **401+** for caves. Locations 1 to 125 are not changed.
- A **split** also has a `mainRoad` part that sets `march: hard` on main-road positions 95 to 111. The High Road is the main road, so it needs no new locations.

### State and position

- New saved fields: `GameState.branchId` (`null` on the main road) and `branchStep` (1 to n). While on a branch, `locationId` stays at `forkAt`.
- New helpers in `rules.dart`:
  - `Rules.here(g)` is the location the party stands on: the branch location while on a branch, otherwise `locationId`. Everything tied to a place uses it: mob table, town, shop, inn, recruit, location text, forage yield and event pool.
  - `Rules.position(g)` is a road position as a `double`. On a branch it is `forkAt + (rejoinAt - forkAt) x step / (n + 1)`. A delve stays at `forkAt`. Everything that measures progress uses it: encounter scaling, the late-road multiplier, quest step windows, rumor range and the map marker.
  - `Rules.locationsToEnd(g)` counts the moves left. On a branch it is `(n - step + 1) + (125 - rejoinAt)`. Dread pace and the sims use it.
- Run-layout features are tied to main-road positions: NPC slots, roaming merchants, elites, shortcuts, detours and saga beats. They do **not** apply while on a branch. Branch locations carry their own content.
- **Audit:** about 100 uses of `.locationId` in `lib/` (24 in `turn_engine.dart`, 10 in `rules.dart`, and 9 in `map_screen.dart`), plus 57 in `tool/sim_player.dart`. Each is changed to `here`, `position`, or left as a main-road position. This is the largest single task in Phase 1.

### Movement

- **Enter:** at `forkAt`, `TurnAction.move(branchId: ...)` goes to step 1 and plays the entry scene. The scene states the length in days and that there is no turning back (D2).
- **On the branch:** a normal move is +1 step. A forced march follows the branch's `march` rule (below). A move past step n exits to `rejoinAt` and stops there.
- **Late split:** at 94, the Road screen offers "Take the High Road" (an ordinary move) and "Enter the Underway". The engine refuses a move from 94 with neither set ("The road splits here. Choose a way."), and the day does not pass. The choice is saved in the flag `route_high_road` or `route_underway`.
- **Validation** (data integrity test):
  - No boss position lies strictly between `forkAt` and `rejoinAt`, and `rejoinAt` is not a boss.
  - Branches chosen for the same run never overlap.
  - Every location ID resolves.

### March rules

| Rule | Main road | `hard` (late split, both routes, side routes) | `none` (caves) |
| --- | --- | --- | --- |
| Forced march food | 1.5 | **2.5** (`branchForcedMarchFood`) | no forced march: one chamber a day |
| Forced march fatigue | none | **+2** (`branchForcedMarchFatigue`) | |
| Forced march morale | `-(4 + consecutive)` | x **1.5** | |
| Lucky 3-location march | luck roll | off | off |
| Shortcuts | as layout | off on main-road positions 95 to 111 (`shadowy_caves` and `castle_moat_tunnel` are never active) | |

`Rules.canForceMarch` and `moveFoodCost` read the march rule, so the button shows the real cost.

### Save

- `schemaVersion` goes from 1 to 2. `_migrate`: a v1 save gets `branchId = null`. A v1 save at position 95 or later gets the flag `route_high_road`, because those runs are already on the High Road.
- Tests cover the migration, and a round trip while mid-branch.

## 3. Late split: High Road or Underway

| | High Road | Underway |
| --- | --- | --- |
| Locations | existing 95 to 111 (17) | new 201 to 218 (18) |
| Halfway stop | **Nabis (100)**, unchanged: town, inn and the Nabis Vaults | none |
| Monsters | existing late mobs, plus `frost_harpy` and `ridge_troll` at 101 to 106 | `cave_crawler`, `deep_ghoul`, `tunnel_swarm` (PackCall), and `blind_wyrm` as elite |
| Fight chance | late-road scaling | x **1.35**; location aggro x **1.25** |
| Rest and camp | normal | poor: 1 fatigue recovered (normally 3), half healing, hazard danger at least 4 |
| Forage and hunt | normal | yield x **0.35** |
| Weather | normal | none: treated as clear, and the storm counter is frozen |
| Recruit | Ick the Rat, moved from 95 to **94** so both routes can get him | **Glubglub the Goblin, tunnel only:** moved from 103 to 211 *Goblin Warrens* |
| Rewards | none extra | XP x 1.4, drops, caches and a prize (section 5) |

- **Ick to 94:** without the move, he would be on the High Road only. The fork is the place everyone passes.
- **Glubglub tunnel only:** this is the owner's decision. His Roachak advantage (HP x0.8) becomes a reward of the harder route. His quest windows (104 to 117) are by position, and Goblin Warrens is at position 104.4, so they still open. His quest text is checked for High Road place names.
- **Underway placeholder names (201 to 218):** Underway Mouth, Dripping Stair, Lamplighters' Gallery, Root Hall, Drowned Gallery, Bonepicker Run, Echo Vault, The Narrows, Cold Forge, Glimmer Pools, Goblin Warrens, The Long Dark, Wyrm Hollow, Collapsed Chapel, Black Seep, Last Lantern, Upward Stair, Daylight Crack.
- **Tunnel events:** tunnel locations need a dungeon event pool that can fire (P-06: dungeon combat events can't fire today). Add 4 to 6 events, such as a collapse, a dead adventurer's pack, or bad air.
- **Hints:** inn rumors at Shishy's (92) and Nabis describe both routes. One says the Underway has no town, so Nabis is lost to it.

## 4. Side routes and caves

The run layout picks **2 side routes** from 4 candidates, and **3 caves** from 7, with the layout's own `SeededRng`. A fork or mouth shows when the party arrives. Inn rumors can mention ones up to 40 locations ahead.

### Side routes: 1 more location than the road, `march: hard`

| id | Fork, rejoin | Locations | Note |
| --- | --- | --- | --- |
| `ridge_path` | 36, 41 | 5 (301 to 305) | Eastern Wilds. Skips the 40 to 46 shortcut fork. |
| `marsh_causeway` | 50, 55 | 5 (306 to 310) | The Midlands |
| `black_wood` | 78, 84 | 6 (311 to 316) | The Dark Reaches. Skips the 80 to 86 shortcut fork. |
| `ash_trail` | 114, 120 | 6 (317 to 322) | The Blasted Lands. After the late split, so it is a last chance at spoils. |

### Caves: `march: none`, own mobs, no weather, poor rest

| id | Mouth | Type | Chambers | Comes out at | Note |
| --- | --- | --- | --- | --- | --- |
| `qanisi_sinkhole` | 20 | delve | 2 | 20 | early and gentle |
| `wilds_grotto` | 44 | through | 3 | 46 | |
| `midland_mine` | 62 | delve | 3 | 62 | before the Lich |
| `reaches_hollow` | 71 | through | 3 | 73 | |
| `ashga_crypt` | 76 | delve | 4 | 76 | an existing crypt location, with undead inside |
| `edge_barrow` | 86 | delve | 3 | 86 | before the Horseman |
| `blasted_rift` | 117 | through | 3 | 119 | never with `ash_trail` (they overlap) |

- **Cost in days:** a through-cave of 3 chambers takes 4 moves to gain 2 locations, so about 2 days lost. A delve of k chambers takes k + 1 days for no progress. With 100 days for 125 locations, a player can afford one or two. That is the intended trade (memory: "a few dozen tries to first win").
- **The last chamber** has a guardian (the branch's `elite`), and a **prize** after it is beaten (section 5).

## 5. Rewards

| Kind | XP from fights | Item drop after a won fight | Cache on forage or search | Fight chance |
| --- | --- | --- | --- | --- |
| Underway | x 1.4 | 30% | 12% | x 1.35 |
| Side route | x 1.25 | 20% | 8% | x 1.2 |
| Cave | x 1.3 | 25% | 15% | x 1.4 |

- **XP:** the branch multiplier is applied to `xpGained` (`combat_engine.dart:822`). It is passed in from the turn, so the combat engine doesn't need to know about branches.
- **Drops (new mechanism).** Regular enemies never drop items today (P-11).
  - On a branch, a won fight rolls the drop chance once, or twice for an elite. A hit draws one item from `assets/data/branchLoot.json`.
  - The loot table is weighted item IDs in three tiers, chosen by `Rules.position`: early below 40, middle 40 to 92, late 93 and after.
  - It reuses the boss-loot code, which reports a full pack.
- **Caches:** gold `5 + position / 5`, plus one loot roll. The chance is x2.5 with a reveal item or companion, as for the hidden stash (AS-05).
- **Prize:** after the guardian at the end of a cave, there is a guaranteed loot roll at one tier higher, plus gold. The Underway has a guardian and prize at Wyrm Hollow (213).
- All rolls come from `rngState`, in a fixed order (GAME_DESIGN section 19).

## 6. Companions and quests

- Ick's recruit moves to 94, and Glubglub's to the Underway (section 3).
- Quest step windows use `Rules.position`, so steps open on any branch that passes their range. A step is not playable inside a **delve**, because a delve's position stays at the mouth and the cave is not "the road".
- New condition `onBranch` (a branch id, or `any`) in `conditions.dart`. It is for dialogue and event text only. It is never used in `bossAdvantages.json`.

## 7. UI

- **Road screen:**
  - At a fork or mouth, it shows an extra button beside Move: "Enter the Underway", "Take the Ridge Path" or "Explore the Grotto (3 days)". At 94 there are two route buttons, and Move is hidden.
  - On a branch, it shows a chip with the branch name and the step ("Underway 7 / 18"), and the march cost.
  - In the tunnel and in caves, the weather chip reads "No weather below ground".
- **Map screen:**
  - A branch is drawn as a row beside its main-road stretch, joined at the fork and the rejoin. A delve is a short spur.
  - Branches not taken are dimmed once they are passed.
  - Unseen branches beyond a rumor are hidden.
- **Journal:** entry and exit text for each branch, such as "You come out into the grey light at The Dark Cave."

## 8. Sims

- `tool/sim_player.dart`:
  - It decides at each fork and cave mouth, using new plan parameters that the learner tunes: `tunnelBias`, `sideRouteBias`, `caveBias`, and `caveMaxDaysBehind` (no cave if behind pace by more than this).
- `tool/learn_sim.dart`:
  - New env `HD_ROUTE=high|underway` forces the late split, and `HD_NOBRANCH=1` refuses all optional branches, for comparison (like `HD_NOHUNT`).
- **Targets:**
  - With the best plans, the Underway and High Road win rates are within about 3 points of each other.
  - Underway runs reach Roachak with a higher level and more items, but fewer of them reach 112.
  - Optional branches neither always pay nor never pay. The learner should take some and skip others, depending on pace.
  - Hero and neutral win rates (about 1 to 9% today) should not drop.
- Per CLAUDE.md, the sims are run by the `tester` agent, at most 3 at once.

## 9. Phases

Each phase ends with `flutter analyze` and the tests for that phase. Full suites and sims are delegated to the `tester` agent.

| Phase | Work | Tests |
| --- | --- | --- |
| 1. Branch system | `branches.json` and its loader; `branchId` on `Location`; `branchId` and `branchStep` state; `Rules.here`, `position` and `locationsToEnd`; the `.locationId` audit; enter, move and exit; march rules; layout features off on a branch; save v2 and migration | data validation (bosses, overlaps, IDs); position and moves left; exit at `rejoinAt`; march costs; v1 to v2 migration; mid-branch round trip |
| 2. Rewards | XP multiplier; drops and `branchLoot.json`; caches; guardian and prize | rolls go through `rngState`; tier by position; full-pack report |
| 3. Late split | fork at 94 and its guard; High Road `march: hard` on 95 to 111; shortcuts off; Underway 201 to 218; tunnel enemies and events; poor rest, low yield, no weather; Ick to 94; Glubglub to 211; quest text check; rumors | refused move at 94; no merchant or NPC in the tunnel; weather ignored; Glubglub only in the tunnel; quest windows open on both routes |
| 4. UI | fork buttons, branch chip, map rows and spurs, journal text | widget tests: buttons at 94 and at a cave mouth; map draws the branch |
| 5. Side routes and caves | 4 side routes and 7 caves (locations 301+ and 401+, mobs, scenes, rumors); layout picks 2 and 3 with no overlap | layout is the same for the same seed, with no overlap; delve returns to the mouth |
| 6. Balance | sim decisions, `HD_ROUTE` and `HD_NOBRANCH`; learn_sim on hero and neutral for each setting; tune sections 2, 3 and 5 | results recorded in GAPS P-29 |
| 7. Docs | GAME_DESIGN sections 2, 3, 17, 18, 19, 20, and a new section "Branches and caves"; FLOWS 3.1 and 3.6; catalog/world; GAPS P-29 to Resolved | (doc-writer agent) |

Phases 1 to 4 deliver the late split on its own. Phase 5 adds the optional branches on the same system.

## 10. Decisions

### Resolved (owner, 2026-11-27)

| Question | Answer |
| --- | --- |
| Route lengths | They can differ. High Road 17, Underway 18. |
| High Road halfway stop | Nabis (100), unchanged. It is a decent-sized town. |
| Tunnel-only recruit | Yes: Glubglub. |
| Edge from a route | None, apart from better gear and more XP on the harder route. No boss advantage from a branch. |
| Branches elsewhere | Yes. Shorter side routes and caves, on the same system. Some caves take a few days. |

### Open

| ID | Question | Recommendation |
| --- | --- | --- |
| D1 | Names for the routes, branch locations and new enemies. | Placeholders as listed, until the owner names them. |
| D2 | Can the party turn back inside a cave or branch? | No, for the first pass. The entry scene states the days. Revisit after the sims. |
| D3 | How many optional branches per run? | 2 side routes and 3 caves. Tune with the sims. |
| D4 | Should the existing detours (4) and shortcuts (12) move onto the branch system later? | Not in this pass. Their IDs are frozen, and they work. |
