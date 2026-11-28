# Gaps and suggested fixes

The legacy Expo app (`src/`, `app/`) is unchanged. Clear defects are fixed in `hundred_days_flutter/`. Design, content and balance items are proposals that need the owner's decision. The owner's answers of 2026-11-24 are recorded in Table B (resolved items) and Table C (confirmed assumptions).

## Baseline: legacy app (2026-11-23)

- Jest: 460 of 463 pass. Three fail by the 5 s timeout: `CombatScreenAutoResolve`, `CombatScreenVictory`, `RoadScreen` move-with-no-food.
- `tsc` reports errors, including two in production code:
  - `CompanionQuestSystem.ts:184`: narrative not on `companion_departure`.
  - `TurnEngine.ts:1225`: `'skipped'` not in the result union.

These are legacy issues. They are not fixed in the legacy app.

## Table A: Fixed in Flutter

| ID | Gap | Where (legacy) | Status/Fix |
| --- | --- | --- | --- |
| G-01 | Beating Roachak outside a turn never ends the run; an extra action is needed and can become a timeout | TurnEngine.resolveLocationCombat | Fixed in Flutter: immediate victory. |
| G-02 | After smoke bomb the round continues and enemies can still act or override the result | CombatEngine.resolveRound / isOver | Fixed in Flutter. |
| G-03 | Fleeing any boss ends the run; Flee always enabled and `immuneToFlee` never read; fleeing an ordinary fight on an already-cleared boss tile also ended the run (`getCombatDefeatNarrative` checks location only) | — | Fixed in Flutter: flee disabled vs bosses; only real boss fights end the run. |
| G-04 | Finn pickpocket choice lacks id/text/tone and crashes the dialogue screen | DialogueScreen:370 | Fixed in Flutter: choice repaired in Flutter's `dialogues.json` ("Let him go."). |
| G-05 | All 12 shortcuts unreachable: thresholds 4–8, perception starts at 3, nothing raises it | — | Fixed in Flutter: added "Insight" +2 perception level-up; inn rumors unlock the named shortcut; reveal items/companions give +3 effective perception. |
| G-06 | Recruiting via location dialogue duplicates the companion quest | useGameNavigation, applyLocationDialogueOutcome | Fixed in Flutter: single quest. |
| G-07 | Quest windows already closed at recruit (Lefty recruited at 64; quests end 58/60) caused instant failure/departure | — | Fixed in Flutter: such variants are not assigned. |
| G-08 | Quest steps playable only at the exact tile | — | Fixed in Flutter: playable anywhere in `locationId..maxLocationId`. |
| G-09 | Quest completion flags set on every step; morale tier not recalculated | — | Fixed in Flutter: set at completion. |
| G-10 | Quest success/fail/victory/defeat dialogues never opened; losing a companion duel ended the run | — | Fixed in Flutter: scenes queued after the turn; duel loss leaves player at 1 HP and fails the quest only. |
| G-11 | Companion and shop talk outcomes discarded; `loyalty_boost`/`loss`, dismiss and `eventTriggers` ignored on every path; `conversationsHad` written to all companions | — | Fixed in Flutter: all applied; speaker only. |
| G-12 | Dialogue flags mutated live state before the conversation finished; leaving kept flags but lost rewards | — | Fixed in Flutter: everything commits on completion. |
| G-13 | Unaffordable choices allowed (35+ choices with no `minGold`/`minFood` guard); cost clamped to 0 | — | Fixed in Flutter: disabled with a reason. |
| G-14 | `outcomeText` of non-final choices never visible | — | Fixed in Flutter. Note: no data uses it today. |
| G-15 | Saga beats and probability-1 events bypass the run layout; skipped sagas lost | — | Fixed in Flutter: sagas only fire for the run's threads and stay available until engaged; `wounded_stranger` no longer met twice. |
| G-16 | Passives shown but not applied: companion `luckModifier`, `goldFindBonus`, `healthRegenPerTurn`, `movementBonus`, `eventMitigation`, `revealHiddenLocations`; item `goldFindBonus`, `revealHiddenLocations`, `physicalResistanceBonus`; temp speed/defense buffs; companion `onCombatVictory` / `onStarvation` loyalty | — | Fixed in Flutter: applied. |
| G-17 | Combat items not limited by quantity owned; food items did nothing in combat | — | Fixed in Flutter: limited; food granted. |
| G-18 | Tapping a second enemy could hit the wrong target (index mismatch); companions attacked dead enemies | — | Fixed in Flutter. |
| G-19 | Buff/terrify durations one round short; stun bypassed by flee and negotiate | — | Fixed in Flutter. |
| G-20 | NPC arc stage 3 has no dialogue for 5 of 6 arcs (permanent dead button) | — | Fixed in Flutter: hidden. |
| G-21 | Detour dialogues never opened; `foodDelta`/`healthDelta` misplaced | — | Fixed in Flutter: played on taking the detour; deltas read. |
| G-22 | Shop/trade journal entries lost (`syncExternalState` omits `turnHistory`); shop `maxQuantity` ignored | syncExternalState | Fixed in Flutter: single state; finite stock per run. |
| G-23 | Starvation counter reset by a hungry march with food left | — | Fixed in Flutter. |
| G-24 | Storm status expiring left weather stuck on Severe | — | Fixed in Flutter: weather clears. |
| G-25 | Day 101 shown before timeout | — | Fixed in Flutter: ends after day 100, except facing Roachak at 125. |
| G-26 | XP earned this turn didn't level until next turn; one level per turn; location fights never levelled immediately | — | Fixed in Flutter. |
| G-27 | Hazard ambush with no mobs created an empty fight | — | Fixed in Flutter: picks a native enemy. |
| G-28 | Elite locations gave no warning and couldn't be engaged | — | Fixed in Flutter: badge and engage. |
| G-29 | Traveler's Pack slots never reverted; boss loot lost silently when pack full | — | Fixed in Flutter: slots revert; loss reported. |
| G-30 | End of run used an Alert (no-op on web) and the epilogue was invisible; Leaderboard/Profile dead buttons; `DreadBanner` unused; settings `textSpeed`/`confirmActions`/`showDamageNumbers` not honoured everywhere | — | Fixed in Flutter: end screen with epilogue; dead buttons removed; dread banner wired; settings honoured everywhere. |
| G-31 | Lucky highlight on Move although luck only affects forced marches | — | Fixed in Flutter: moved to Force March. |
| G-32 | Biased `sort(() => rng() - 0.5)` shuffle | — | Fixed in Flutter: Fisher–Yates. |
| G-33 | New game discarded the old run silently | — | Fixed in Flutter: old run archived as abandoned. |
| G-34 | 9 of 12 companions had no recruit path (P-01); `recruitRequirements` never enforced (P-21) | — | Fixed in Flutter: all 12 recruitable at `recruitLocationId`; requirements enforced (rebuff dialogue when out of range); inn rumors via `recruitRumor`; map "Rumor" tag. Joe and Jenn at Kita on odd and even days (`dayParity`). Not all 12 can join one run, by design. |
| G-35 | Bosses nearly unbeatable: simulated win rate at most 18% against the Lich and 0% against Roachak in every setup | — | Fixed in Flutter: smaller boss growth per level (`balance.dart`: `bossHpPerLevel` 6, `bossAttackPerLevel` 0.75, `bossDefensePerLevel` 0.5) with higher base stats; boss advantages from companions, reputation and flags (`assets/data/bossAdvantages.json`), shown on the fight alert and hinted by inn rumors. Measured with `dart run tool/boss_sim.dart [tier]`. |
| G-36 | Silver-Edged Blade and Flash Powder did not do what their item text says | — | Fixed in Flutter: both apply their text (`items.json`). Holy Water is sold at The Kita Emporium (location 35). |
| G-37 | A road fight on a boss tile (started outside a turn) was not handled as the boss fight | — | Fixed in Flutter: `resolveCombat` falls back to `Rules.bossNearby`, so a win clears the tile and a loss ends the run. |
| G-38 | Companion `combatPower` unused in combat | — | Fixed in Flutter: companion attack = `companionAttackBase` 2 + `combatPower` x 0.25 + 2 per level (+3 above loyalty 80) (`balance.dart`, `combat_engine.dart`). |
| G-39 | The White Horseman kept roaming locations 94–125 as an ordinary, unfleeable mob after being beaten | — | Fixed in Flutter: a beaten Horseman no longer roams. |
| G-40 | A companion's loyalty condition checked any companion, not the named one | — | Fixed in Flutter: checks the named companion (`conditions.dart`). |
| G-41 | Lefty's departure text named Mira | — | Fixed in Flutter: text names Lefty. |
| G-42 | Only one companion quest per location could be played | — | Fixed in Flutter: several quests can be active at one location (`Quests.allHere`). |
| G-43 | Lefty's recovered map did not reveal the hidden paths it promised | — | Fixed in Flutter: `reveal_paths` on the map-found scene (`companionQuests.json`). |
| G-44 | Total boss stun from stacked advantages was unbounded | — | Fixed in Flutter: capped at `maxBossStunRounds` = 4 (`balance.dart`, `combat_engine.dart`). |
| G-45 | `fatigued` status had no effect: `bad_dream` set it and Spirit Tonic cleared it, but the engine never read it | — | Fixed in Flutter: replaced by the fatigue system (GAME_DESIGN section 9). `fatigued` adds 3 fatigue; Spirit Tonic sets fatigue to 0. |

## Table B: Proposals (owner decision)

Priority is shown in the Status/Fix column. "Not set" means the priority was not assigned.

| ID | Gap | Where (legacy) | Status/Fix |
| --- | --- | --- | --- |
| P-01 | 9 of 12 companions have no recruit path (emmy, joe, jenn, scarface, velma, ivan, ick_the_rat, glubglub_the_goblin, mira_thorn). 8 companions also have no quests. | — | **Resolved** (G-34): all 12 companions have a recruit path. |
| P-02 | Lefty is recruited at 64, after his quest windows have closed | — | **Resolved**: Lefty's quest windows moved to 67–78 (`companionQuests.json`); recruit stays at 64. |
| P-03 | Status effects `wounded`, `fatigued`, `well_fed` do nothing | — | Proposal, priority Med. |
| P-04 | Companion injuries never persist | — | Proposal, priority Med. |
| P-05 | `endurance` stat does nothing; `restQuality`, `travelDifficulty`, `canSteal` unused | — | Proposal, priority Med. |
| P-06 | Dungeon event pool combat can't fire (events require wilderness); settlement has no pool; `toll_road`/rumors mismatch | — | Proposal, priority Med. |
| P-07 | 12 locations have `hasBossFight` but no boss (15, 28, 38, 42, 46, 73, 74, 75, 112, 117, 122, 124) | — | Proposal, priority Med. |
| P-08 | `bandit_shakedown` (combat_precursor) has no trigger | — | Proposal, priority Med. |
| P-09 | 8 of 12 shortcut scenarios missing; 3 unused | — | Proposal, priority Med. |
| P-10 | 27 story flags set but never read (tips, `knows_*`) | — | Proposal, priority Med. |
| P-11 | `letter_of_passage` and `stone_figure` have no source; `relic_blade` and `companionship_token` only drop from the final boss; regular enemies never drop items (`dropSources`/`foundInRegions` unused) | — | Proposal, priority Med. |
| P-12 | `questPremises.json` unused | — | Proposal, priority Med. |
| P-13 | `moraleDamageOnSight`, enemy `defeatText`/`victoryText`, Defensive behaviour unimplemented; Pack behaviour only via ability | — | Proposal, priority Low. |
| P-14 | Elites are not stronger than normal foes | — | Proposal, priority Low. |
| P-15 | Multiple combats can occur in one turn | — | Proposal, priority Low. |
| P-16 | Starvation checks food before the day's costs (one-turn lag) | — | Proposal, priority Low. |
| P-17 | NPC arc stage 3 content | — | Proposal, priority Low. |
| P-18 | `ngPlusLevel` / meta progression unused | — | **Resolved**: five New Game+ tiers (`difficulty.json`); `ngPlusLevel` stored under `meta_progress`. See GAME_DESIGN section 1. |
| P-19 | Audio assets missing; Flutter port has no audio engine yet | — | Proposal. Priority not set. |
| P-20 | Leaderboard/Firebase plan unimplemented | — | Proposal. Priority not set. |
| P-21 | `recruitRequirements` / `canRecruit` never enforced | — | **Resolved** (G-34): enforced by `recruitBlocked` (`models.dart`). |
| P-22 | App identifiers are placeholders (`com.yourcompany.*`); no app icon or splash art | — | **Partly resolved**: app id is `com.kramermedia.hundreddays` (Android and iOS). Icon and splash art still missing. |
| P-23 | Guard balance: fixes G-16 and G-22 change difficulty | — | Proposal, priority Low. **Tuned** with `tool/boss_sim.dart` (G-35). |
| P-24 | 9 of 12 companions have no personal quest: rex_the_dog, joe, jenn, scarface, velma, ivan, ick_the_rat, glubglub_the_goblin, mira_thorn. Only dain, emmy and lefty_the_crook have quests (2 each, `companionQuests.json`). | — | **Resolved**: all 12 companions have two personal quests each (24 variants, `companionQuests.json`; see GAME_DESIGN section 13). |
| P-25 | **Road economy:** parties of three or more starve before the Lich. Earlier evidence (`dart run tool/run_sim.dart`, 0 wins) came partly from a flawed simulated player: it never picked road fights, rarely marched, and starved with rations in its pack. New evidence from `tool/learn_sim.dart`, a player that tunes its plan over many attempts, with the late shops and the Horseman fix (G-39): the best tuned plans win about 1–14% on the hero route and 3–24% on the neutral route, depending on the training seed, and 0–0.2% on the outlaw route. Without the late shops nobody won. | companions.json, shops.json | **Resolved** by the late shops (GAME_DESIGN section 15). Food pace unchanged by owner decision: target is that a competent player needs a few dozen tries. |
| P-26 | **Outlaw route:** the roughly 5 whole days spent stealing to lower reputation leave the outlaw route out of days at the end (0–0.2% wins). Proposal: a theft also carries you one location down the road. | — | **Deferred 2026-11-27** until hero and neutral are balanced. Owner direction for later: easier chances at gold and items for outlaws; outlaw companions stronger but more fickle (staying depends more on loyalty and reputation). **Decided** (2026-11-27): the thief is not moved down the road. Theft fights and the Highwaymen were added instead (GAME_DESIGN sections 16 and 18). The outlaw route remains the hardest route; numbers pending. **Measured 2026-11-27 (learn_sim, 20 generations, 40 seeds a plan):** outlaw best plan 0% wins on two learning seeds; it beats the Lich ~82–93% and the Horseman ~89–92% but runs out of days in about half its runs (5–6 days stealing). Still the hardest route; owner to decide whether that is intended. |
| P-27 | **New Game+:** tier 1 best tuned plan wins about 1%; tiers 2 and 4 found no wins. Tier 2 fails at the Horseman or runs out of days. Nothing carries over between tiers. | difficulty.json | **Deferred 2026-11-27** until hero and neutral are balanced. The win bonus (+5 max HP, +1 attack per win, up to 5) stays as built. **Decided** (2026-11-27): each win adds +5 max HP and +1 attack to every later start, up to 5 wins (GAME_DESIGN section 1, New Game+ reward). **Measured 2026-11-27 (hero, with the win bonus for N wins at tier N):** tier 1 0.2%, tier 2 0%, tier 4 0% (fails at the Lich 40% of runs). Tier 0 for comparison: hero 1–8.6%, neutral 1.4%, depending on learning seed. The bonus has not made tiers 1+ reachable. |
| P-28 | **Hunt action:** Hunt (2–5 food, versus Forage's 1–3) is implemented in both apps, but no button reaches it. | — | **Resolved** (2026-11-27): Hunt button added beside Forage in non-town locations. It costs +3 fatigue and a 30% injury chance, and is disabled when exhausted (GAME_DESIGN sections 3 and 9). |
| P-29 | **Branch routes and caves:** after the White Horseman, the road splits at 94 into the High Road (main road 95 to 111, Nabis halfway) and the Underway (18 tunnel locations, no rest, shop or weather, more fights, more XP and items, Glubglub recruits there only); both rejoin at 112. Shorter optional side routes and multi-day caves appear elsewhere on the same system. Branches are harder and slower; the only payoff is XP and items. | — | Proposal (2026-11-27), owner request; lengths, Nabis, tunnel-only recruit and no branch edge decided 2026-11-27. Plan and open decisions: [PLAN_BRANCH_ROUTES.md](PLAN_BRANCH_ROUTES.md). |

## Table C: Assumptions made in the port

These are choices made while porting. The owner confirmed all of them on 2026-11-24.

| ID | Gap | Where (legacy) | Status/Fix |
| --- | --- | --- | --- |
| AS-01 | Insight level-up and +3 effective perception from reveal items/companions | — | Confirmed by owner, 2026-11-24. |
| AS-02 | Duel loss leaves the player at 1 HP | — | Confirmed by owner, 2026-11-24. |
| AS-03 | `eventMitigation` fully prevents an event | — | Confirmed by owner, 2026-11-24. |
| AS-04 | `movementBonus` adds to lucky-march chance | — | Confirmed by owner, 2026-11-24. |
| AS-05 | Hidden-stash odds ×2.5 with reveal | — | Confirmed by owner, 2026-11-24. |
| AS-06 | Leave is free | — | Confirmed by owner, 2026-11-24. |
| AS-07 | Negotiate requires all active enemies to be negotiable | — | Confirmed by owner, 2026-11-24. |
| AS-08 | Flutter saves start at schema 1 and do not import Expo saves | — | Confirmed by owner, 2026-11-24. |
