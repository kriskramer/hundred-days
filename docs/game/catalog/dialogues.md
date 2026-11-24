# Dialogues

181 dialogues, 579 nodes, 510 choices. Trigger types: location_enter 4, event_fired 85, combat_precursor 1, player_initiated 91.

Outcome summary columns: resource deltas are shown as min..max across all choices of the dialogue. Full node/choice graphs are in `dialogue_graphs.md`.

## Index

| id | title | trigger | location | other conditions | repeat | chapter | tags | nodes | choices | recruits | loyalty +/- | flags set | combats | items | resource deltas |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `rex_the_dog` | Rex Wants to Come | location_enter | #2 Okuna Outskirts, #3 Osiran Fields, #4 Village of Amrik | notAlreadyMet=true; forbiddenCompanionId=rex_the_dog | false | — | companion, early_game, animal | 5 | 4 | rex_the_dog | — | rex_recruited, rex_the_dog_stage_1_done, rex_fed_stayed, rex_dismissed_early, rex_abused_early | — | — | food -2..-1; moraleDelta +5; reputationDelta -8 |
| `wounded_stranger` | Someone Needs Help | event_fired | range 5-30 | — | false | — | moral_choice, reputation, early_mid_game | 4 | 6 | — | — | helped_wounded_stranger, wounded_stranger_stage_1_done, wounded_stranger_robbed, wounded_stranger_ignored, knows_archers_bend_bandits | — | — | food -2..+3; daysSpent +1; moraleDelta -8..+5; reputationDelta -10..+8; xpGained +8; gold +12 |
| `bandit_shakedown` | Bandits on the Road | combat_precursor | range 6-80 | — | true | — | combat_precursor, bandit, reputation | 5 | 5 | — | — | — | bandits | — | gold -10; moraleDelta -5; reputationDelta -3; food -3; xpGained 0..+5 |
| `dain_recruitment` | The Qanisi Warrior | location_enter | #19 Zilam | notAlreadyMet=true; minReputation=0 | false | — | companion, good_alignment, mid_game | 5 | 8 | dain | — | knows_badlands_bridges_out | — | — | moraleDelta +5..+8; xpGained +10..+12 |
| `lefty_recruitment` | Lefty Has a Proposition | location_enter | #64 Yichesny | maxReputation=45; notAlreadyMet=true | false | — | companion, evil_alignment, mid_game | 4 | 7 | lefty_the_crook | — | — | — | — | moraleDelta -3; xpGained +8 |
| `branniks_tent` | Brannik Speaks | location_enter | #118 Brannik's Tent | notAlreadyMet=true | false | — | story, endgame, no_choices | 3 | 0 | — | — | — | — | — | — |
| `coron_priest` | Coron, the Wandering Priest | event_fired | — | notAlreadyMet=true | false | — | story, priest | 4 | 4 | — | — | coron_priest_stage_1_done | — | — | gold -10; health +30; moraleDelta +5..+15 |
| `sylas_collector` | Sylas, the Shady Collector | event_fired | — | notAlreadyMet=true | false | — | story, collector | 3 | 3 | — | — | sylas_collector_stage_1_done | — | — | gold -15..+12; moraleDelta +5; reputationDelta -2 |
| `griselda_herbalist` | Griselda, the Herbalist | event_fired | — | notAlreadyMet=true | false | — | story, herbalist | 3 | 3 | — | — | griselda_herbalist_stage_1_done | — | — | food -1; moraleDelta +10; reputationDelta +8; gold -10 |
| `finn_pickpocket` | Finn, the Quick-Fingered Kid | event_fired | — | notAlreadyMet=true | false | — | story, pickpocket | 3 | 3 | — | — | finn_pickpocket_stage_1_done | — | — | gold +10; reputationDelta -2 |
| `mc_wounded_refugee` | A Family on the Road | event_fired | range 15-105 | — | false | — | moral_choice, reputation, story | 4 | 6 | — | — | — | — | — | food -4..+4; daysSpent +1; moraleDelta -10..+6; reputationDelta -12..+10; xpGained +10; gold +6 |
| `mc_burning_barn` | Smoke on the Horizon | event_fired | range 25-115 | — | false | — | moral_choice, reputation, story, danger | 4 | 6 | — | — | — | — | — | health -8..-4; daysSpent +1; moraleDelta -6..+8; reputationDelta -8..+12; xpGained +6..+12 |
| `npc_road_encounter_human` | A Fellow Traveler | event_fired | types: wilderness | — | true | — | npc_encounter, flavor | 3 | 3 | — | — | — | — | — | food -1; gold +3; moraleDelta +4 |
| `npc_road_encounter_outcast` | The Outcast | event_fired | types: wilderness | — | true | — | npc_encounter, flavor | 4 | 6 | — | — | — | — | — | food -2; moraleDelta -5..+3; reputationDelta -8..+5; xpGained +5; gold +4 |
| `rumor_mill_town` | Tavern Talk | event_fired | types: town | — | true | — | dialogue, town, rumor | 2 | 2 | — | — | heard_about_boss_ahead | — | — | moraleDelta +2 |
| `merchant_road_01` | A Sharp-Eyed Trader | event_fired | — | — | true | — | npc_encounter, flavor, merchant | 2 | 3 | — | — | — | — | — | gold -6..-3; food +3..+4; reputationDelta -1..+2 |
| `merchant_road_02` | News from the Capital | event_fired | — | — | true | — | npc_encounter, flavor, merchant | 3 | 3 | — | — | — | — | — | moraleDelta +1; food -3; gold +5 |
| `merchant_road_03` | Cart Trouble | event_fired | — | — | true | — | npc_encounter, flavor, merchant | 3 | 3 | — | — | — | — | — | gold +4; moraleDelta +1..+2; reputationDelta -1..+3 |
| `soldier_road_01` | By the Roadside Fire | event_fired | — | — | true | — | npc_encounter, flavor, soldier | 3 | 3 | — | — | — | — | — | food -2; moraleDelta +3; reputationDelta +3 |
| `soldier_road_02` | Patrol Warning | event_fired | — | — | true | — | npc_encounter, flavor, soldier | 3 | 3 | — | — | — | — | — | moraleDelta +1; reputationDelta -2 |
| `soldier_road_03` | An Old Wound | event_fired | — | — | true | — | npc_encounter, flavor, soldier | 3 | 3 | — | — | — | — | — | food -1; moraleDelta +3; reputationDelta -1..+5; xpGained +5 |
| `refugee_road_01` | Asking Directions | event_fired | — | — | true | — | npc_encounter, flavor, refugee | 3 | 3 | — | — | — | — | — | moraleDelta +2; reputationDelta +2 |
| `refugee_road_02` | Around the Fire | event_fired | — | — | true | — | npc_encounter, flavor, refugee | 3 | 3 | — | — | — | — | — | food -1; moraleDelta +1..+5; reputationDelta +3 |
| `refugee_road_03` | Have You Seen...? | event_fired | — | — | true | — | npc_encounter, flavor, refugee | 3 | 3 | — | — | — | — | — | moraleDelta +1; reputationDelta -1..+2 |
| `hermit_road_01` | Words of the Hermit | event_fired | — | — | true | — | npc_encounter, flavor, hermit | 3 | 3 | — | — | — | — | — | moraleDelta +3..+4; food -1; reputationDelta +2 |
| `hermit_road_02` | An Omen | event_fired | — | — | true | — | npc_encounter, flavor, hermit | 3 | 3 | — | — | — | — | — | moraleDelta +1..+2 |
| `hermit_road_03` | A Trade of Sorts | event_fired | — | — | true | — | npc_encounter, flavor, hermit | 3 | 3 | — | — | — | — | — | food -2; moraleDelta -1..+5; reputationDelta -1 |
| `bard_road_01` | A Song for the Road | event_fired | — | — | true | — | npc_encounter, flavor, bard | 3 | 3 | — | — | — | — | — | gold -1; moraleDelta +2..+5; reputationDelta -1 |
| `bard_road_02` | Material for a Ballad | event_fired | — | — | true | — | npc_encounter, flavor, bard | 3 | 3 | — | — | — | — | — | moraleDelta +2; reputationDelta +1..+3 |
| `bard_road_03` | Gossip and Tune | event_fired | — | — | true | — | npc_encounter, flavor, bard | 3 | 3 | — | — | — | — | — | gold -2; moraleDelta +2 |
| `stranger_road_01` | Watching Eyes | event_fired | — | — | true | — | npc_encounter, flavor, stranger | 3 | 3 | — | — | — | — | — | gold +5; reputationDelta -5 |
| `stranger_road_02` | A Quiet Offer | event_fired | — | — | true | — | npc_encounter, flavor, stranger | 3 | 3 | — | — | — | — | — | gold -4; reputationDelta -4 |
| `stranger_road_03` | Footsteps Behind You | event_fired | — | — | true | — | npc_encounter, flavor, stranger | 3 | 3 | — | — | — | — | — | moraleDelta -2 |
| `pilgrim_road_01` | A Fellow Pilgrim | event_fired | — | — | true | — | npc_encounter, flavor, pilgrim | 3 | 3 | — | — | — | — | — | moraleDelta +3; reputationDelta +2 |
| `pilgrim_road_02` | A Quiet Prayer | event_fired | — | — | true | — | npc_encounter, flavor, pilgrim | 4 | 3 | — | — | — | — | — | moraleDelta +1..+4; reputationDelta -1 |
| `pilgrim_road_03` | Judged | event_fired | — | — | true | — | npc_encounter, flavor, pilgrim | 3 | 3 | — | — | — | — | — | moraleDelta -2..+5 |
| `scout_road_01` | Wounded and Alone | event_fired | — | — | true | — | npc_encounter, flavor, scout | 3 | 3 | — | — | — | — | — | food -1; moraleDelta +3; reputationDelta -1..+5; xpGained +5 |
| `scout_road_02` | Marked Routes | event_fired | — | — | true | — | npc_encounter, flavor, scout | 3 | 3 | — | — | — | — | — | food -2; moraleDelta +2 |
| `scout_road_03` | Enemy Sighting | event_fired | — | — | true | — | npc_encounter, flavor, scout | 4 | 3 | — | — | — | — | — | moraleDelta -1..+1 |
| `noble_road_01` | An Air of Superiority | event_fired | — | — | true | — | npc_encounter, flavor, noble | 3 | 3 | — | — | — | — | — | reputationDelta -2..+1; moraleDelta +2 |
| `noble_road_02` | A Small Errand | event_fired | — | — | true | — | npc_encounter, flavor, noble | 3 | 3 | — | — | — | — | — | gold +8; reputationDelta +3; moraleDelta +1 |
| `noble_road_03` | Unwanted Attention | event_fired | — | — | true | — | npc_encounter, flavor, noble | 3 | 3 | — | — | — | — | — | moraleDelta +3; reputationDelta -3..-1 |
| `deserter_road_01` | A Frightened Soldier | event_fired | — | — | true | — | npc_encounter, flavor, deserter | 4 | 3 | — | — | — | — | — | moraleDelta +2; reputationDelta -3..+2 |
| `deserter_road_02` | Desperate Bargain | event_fired | — | — | true | — | npc_encounter, flavor, deserter | 3 | 3 | — | — | — | — | — | food -2; moraleDelta +2; reputationDelta -3..+3 |
| `deserter_road_03` | Cornered | event_fired | — | — | true | — | npc_encounter, flavor, deserter | 4 | 3 | — | — | — | — | — | food -2; reputationDelta +1; xpGained +3 |
| `guard_road_01` | Routine Check | event_fired | — | — | true | — | npc_encounter, flavor, guard | 4 | 3 | — | — | — | — | — | moraleDelta +1; reputationDelta -1 |
| `guard_road_02` | A Word of Warning | event_fired | — | — | true | — | npc_encounter, flavor, guard | 3 | 3 | — | — | — | — | — | moraleDelta +1 |
| `guard_road_03` | A "Toll" | event_fired | — | — | true | — | npc_encounter, flavor, guard | 3 | 3 | — | — | — | — | — | gold -3; reputationDelta -1..+2 |
| `healer_road_01` | A Healer's Offer | event_fired | — | — | true | — | npc_encounter, flavor, healer | 3 | 3 | — | — | — | — | — | health +3..+5; moraleDelta +2; gold -2 |
| `healer_road_02` | Herb Gathering | event_fired | — | — | true | — | npc_encounter, flavor, healer | 4 | 3 | — | — | — | — | — | moraleDelta +1..+3; reputationDelta +2; xpGained +4 |
| `healer_road_03` | Hard Times | event_fired | — | — | true | — | npc_encounter, flavor, healer | 4 | 3 | — | — | — | — | — | gold -3; moraleDelta +1..+2; reputationDelta +4 |
| `caravan_road_01` | A Caravan Passes | event_fired | — | — | true | — | npc_encounter, flavor, caravan | 3 | 3 | — | — | — | — | — | gold -5; food +6 |
| `caravan_road_02` | Bandit Warning | event_fired | — | — | true | — | npc_encounter, flavor, caravan | 4 | 3 | — | — | — | — | — | moraleDelta +1..+2; reputationDelta +3; xpGained +4 |
| `caravan_road_03` | Travel Together | event_fired | — | — | true | — | npc_encounter, flavor, caravan | 3 | 3 | — | — | — | — | — | moraleDelta +2..+4; reputationDelta +1 |
| `child_road_01` | Lost | event_fired | — | — | true | — | npc_encounter, flavor, child | 3 | 3 | — | — | — | — | — | moraleDelta -3..+5; reputationDelta -5..+8; xpGained +6..+8 |
| `child_road_02` | A Shortcut? | event_fired | — | — | true | — | npc_encounter, flavor, child | 3 | 3 | — | — | — | — | — | gold -1; moraleDelta +1..+3 |
| `child_road_03` | A Game | event_fired | — | — | true | — | npc_encounter, flavor, child | 3 | 3 | — | — | — | — | — | moraleDelta +3..+4; reputationDelta +1 |
| `cd_rex_checkin` | A Found Treasure | player_initiated | — | — | true | — | companion, rex_the_dog, check_in | 3 | 3 | — | — | — | — | — | moraleDelta +2..+3 |
| `cd_rex_battle` | Still Wound Up | player_initiated | — | requiredFlag=battle_won_recently | false | — | companion, rex_the_dog, post_battle | 4 | 3 | — | +rex_the_dog +1 | — | — | — | moraleDelta +2 |
| `cd_rex_storm` | Soaked Through | player_initiated | — | requiredFlag=storm_recently | false | — | companion, rex_the_dog, storm | 3 | 3 | — | +rex_the_dog +2, -rex_the_dog -1 | — | — | — | moraleDelta +1..+2 |
| `cd_rex_doubt` | Reading the Room | player_initiated | — | maxMorale=35 | false | — | companion, rex_the_dog, doubt | 3 | 3 | — | +rex_the_dog +1, -rex_the_dog -1 | — | — | — | moraleDelta -1..+3 |
| `cd_rex_region` | Familiar Ground | player_initiated | range 1-10 | — | false | — | companion, rex_the_dog, region | 3 | 3 | — | +rex_the_dog +1 | — | — | — | moraleDelta +2 |
| `cd_emmy_checkin` | Taking Stock | player_initiated | — | — | true | — | companion, emmy, check_in | 4 | 3 | — | — | — | — | — | moraleDelta +1..+2 |
| `cd_emmy_battle` | After the Fight | player_initiated | — | requiredFlag=battle_won_recently; requiredCompanionId=emmy; requiredConversationId=cd_emmy_region | false | 2 | companion, emmy, post_battle | 4 | 3 | — | — | — | — | — | moraleDelta +1 |
| `cd_emmy_storm` | Keeping Things Dry | player_initiated | — | requiredFlag=storm_recently | false | — | companion, emmy, storm | 3 | 3 | — | +emmy +1 | — | — | — | moraleDelta +1 |
| `cd_emmy_doubt` | A Quiet Worry | player_initiated | — | maxMorale=35; requiredCompanionId=emmy; requiredConversationId=cd_emmy_battle; minCompanionLoyalty=20 | false | 3 | companion, emmy, doubt | 4 | 3 | — | +emmy +1 | — | — | — | moraleDelta +1..+3 |
| `cd_emmy_region` | Near Lahonis | player_initiated | range 5-15 | requiredCompanionId=emmy | false | 1 | companion, emmy, region | 4 | 3 | — | +emmy +1 | — | — | — | moraleDelta +2 |
| `cd_dain_checkin` | Maintaining the Edge | player_initiated | — | — | true | — | companion, dain, check_in | 4 | 3 | — | — | — | — | — | moraleDelta +1 |
| `cd_dain_battle` | After the Steel | player_initiated | — | requiredFlag=battle_won_recently; requiredCompanionId=dain; requiredConversationId=cd_dain_region | false | 2 | companion, dain, post_battle | 4 | 3 | — | +dain +1 | — | — | — | moraleDelta +1 |
| `cd_dain_storm` | Weathering It | player_initiated | — | requiredFlag=storm_recently | false | — | companion, dain, storm | 4 | 3 | — | +dain +1 | — | — | — | — |
| `cd_dain_doubt` | The Weight of It | player_initiated | — | maxMorale=35; requiredCompanionId=dain; requiredConversationId=cd_dain_battle; minCompanionLoyalty=20 | false | 3 | companion, dain, doubt | 4 | 3 | — | +dain +1 | — | — | — | moraleDelta +1..+3 |
| `cd_dain_region` | The Eastern Road | player_initiated | range 15-25 | requiredCompanionId=dain | false | 1 | companion, dain, region | 4 | 3 | — | +dain +1 | — | — | — | — |
| `cd_joe_checkin` | Scouting Ahead | player_initiated | — | — | true | — | companion, joe, check_in | 4 | 3 | — | — | — | — | — | moraleDelta +1..+2 |
| `cd_joe_battle` | Reading the Fight | player_initiated | — | requiredFlag=battle_won_recently; requiredCompanionId=joe; requiredConversationId=cd_joe_region | false | 2 | companion, joe, post_battle | 4 | 3 | — | +joe +1 | — | — | — | moraleDelta +1 |
| `cd_joe_storm` | Reading the Sky | player_initiated | — | requiredFlag=storm_recently | false | — | companion, joe, storm | 4 | 3 | — | — | — | — | — | moraleDelta +1 |
| `cd_joe_doubt` | Forced Cheer | player_initiated | — | maxMorale=35; requiredCompanionId=joe; requiredConversationId=cd_joe_battle; minCompanionLoyalty=20 | false | 3 | companion, joe, doubt | 4 | 3 | — | +joe +1 | — | — | — | moraleDelta +1..+3 |
| `cd_joe_region` | Almost Home | player_initiated | range 30-40 | requiredCompanionId=joe | false | 1 | companion, joe, region | 4 | 3 | — | +joe +1 | — | — | — | moraleDelta +1 |
| `cd_jenn_checkin` | A Verse in Progress | player_initiated | — | — | true | — | companion, jenn, check_in | 4 | 3 | — | — | — | — | — | moraleDelta +1..+2 |
| `cd_jenn_battle` | Already a Story | player_initiated | — | requiredFlag=battle_won_recently | false | — | companion, jenn, post_battle | 4 | 3 | — | +jenn +1 | — | — | — | moraleDelta +1..+2 |
| `cd_jenn_storm` | Singing Through It | player_initiated | — | requiredFlag=storm_recently | false | — | companion, jenn, storm | 4 | 3 | — | +jenn +1 | — | — | — | moraleDelta +1..+2 |
| `cd_jenn_doubt` | Running Out of Verses | player_initiated | — | maxMorale=35 | false | — | companion, jenn, doubt | 4 | 3 | — | +jenn +1 | — | — | — | moraleDelta +2..+3 |
| `cd_jenn_region` | Songs From Kita | player_initiated | range 30-40 | — | false | — | companion, jenn, region | 4 | 3 | — | +jenn +1 | — | — | — | moraleDelta +2 |
| `cd_scarface_checkin` | Eyes on the Road | player_initiated | — | — | true | — | companion, scarface, check_in | 4 | 3 | — | +scarface +1 | — | — | — | moraleDelta +1 |
| `cd_scarface_battle` | No Complaints | player_initiated | — | requiredFlag=battle_won_recently | false | — | companion, scarface, post_battle | 4 | 3 | — | +scarface +1 | — | — | — | moraleDelta +1 |
| `cd_scarface_storm` | Seen Worse | player_initiated | — | requiredFlag=storm_recently | false | — | companion, scarface, storm | 4 | 3 | — | — | — | — | — | moraleDelta +1 |
| `cd_scarface_doubt` | Not Going Soft | player_initiated | — | maxMorale=35 | false | — | companion, scarface, doubt | 4 | 3 | — | +scarface +1 | — | — | — | moraleDelta +1..+2 |
| `cd_scarface_region` | Old Business in Ualla | player_initiated | range 50-60 | — | false | — | companion, scarface, region | 4 | 3 | — | +scarface +1 | — | — | — | moraleDelta +1 |
| `cd_lefty_checkin` | Light Fingers | player_initiated | — | — | true | — | companion, lefty_the_crook, check_in | 4 | 3 | — | — | — | — | — | moraleDelta +1 |
| `cd_lefty_battle` | Spoils | player_initiated | — | requiredFlag=battle_won_recently | false | — | companion, lefty_the_crook, post_battle | 4 | 3 | — | +lefty_the_crook +1 | — | — | — | moraleDelta +1 |
| `cd_lefty_storm` | Wet Pockets | player_initiated | — | requiredFlag=storm_recently | false | — | companion, lefty_the_crook, storm | 4 | 3 | — | — | — | — | — | moraleDelta +1 |
| `cd_lefty_doubt` | Why He Bothers | player_initiated | — | maxMorale=35 | false | — | companion, lefty_the_crook, doubt | 4 | 3 | — | +lefty_the_crook +1 | — | — | — | moraleDelta +1..+3 |
| `cd_lefty_region` | Unfinished Business | player_initiated | range 60-70 | — | false | — | companion, lefty_the_crook, region | 4 | 3 | — | +lefty_the_crook +1 | — | — | — | — |
| `cd_velma_checkin` | A Question Worth Asking | player_initiated | — | — | true | — | companion, velma, check_in | 4 | 3 | — | +velma +1 | — | — | — | moraleDelta +1 |
| `cd_velma_battle` | What Was Won | player_initiated | — | requiredFlag=battle_won_recently | false | — | companion, velma, post_battle | 4 | 3 | — | +velma +1 | — | — | — | — |
| `cd_velma_storm` | What the Storm Leaves | player_initiated | — | requiredFlag=storm_recently | false | — | companion, velma, storm | 4 | 3 | — | +velma +1 | — | — | — | moraleDelta +1 |
| `cd_velma_doubt` | An Answerless Riddle | player_initiated | — | maxMorale=35 | false | — | companion, velma, doubt | 4 | 3 | — | +velma +1 | — | — | — | moraleDelta +2..+3 |
| `cd_velma_region` | Halls of Yichesny | player_initiated | range 60-70 | — | false | — | companion, velma, region | 4 | 3 | — | +velma +1 | — | — | — | — |
| `cd_ivan_checkin` | Terms of the Contract | player_initiated | — | — | true | — | companion, ivan, check_in | 4 | 3 | — | — | — | — | — | moraleDelta +1 |
| `cd_ivan_battle` | Professional Assessment | player_initiated | — | requiredFlag=battle_won_recently | false | — | companion, ivan, post_battle | 4 | 3 | — | +ivan +1 | — | — | — | moraleDelta +1 |
| `cd_ivan_storm` | Seen Worse Weather | player_initiated | — | requiredFlag=storm_recently | false | — | companion, ivan, storm | 4 | 3 | — | — | — | — | — | moraleDelta +1 |
| `cd_ivan_doubt` | An Unreadable Crack | player_initiated | — | maxMorale=35 | false | — | companion, ivan, doubt | 4 | 3 | — | +ivan +1 | — | — | — | moraleDelta +1..+2 |
| `cd_ivan_region` | Where He Was Hired | player_initiated | range 85-95 | — | false | — | companion, ivan, region | 4 | 3 | — | +ivan +1 | — | — | — | moraleDelta +1 |
| `cd_ick_checkin` | An Odd Little Ritual | player_initiated | — | — | true | — | companion, ick_the_rat, check_in | 4 | 3 | — | — | — | — | — | moraleDelta +1..+2 |
| `cd_ick_battle` | Too Much Understanding | player_initiated | — | requiredFlag=battle_won_recently | false | — | companion, ick_the_rat, post_battle | 4 | 3 | — | +ick_the_rat +1 | — | — | — | moraleDelta +1 |
| `cd_ick_storm` | Surprisingly Composed | player_initiated | — | requiredFlag=storm_recently | false | — | companion, ick_the_rat, storm | 4 | 3 | — | +ick_the_rat +1 | — | — | — | moraleDelta +1 |
| `cd_ick_doubt` | A Small Comfort | player_initiated | — | maxMorale=35 | false | — | companion, ick_the_rat, doubt | 4 | 3 | — | +ick_the_rat +1 | — | — | — | moraleDelta +1..+3 |
| `cd_ick_region` | Recognition | player_initiated | range 90-100 | — | false | — | companion, ick_the_rat, region | 4 | 3 | — | +ick_the_rat +1 | — | — | — | moraleDelta +1 |
| `cd_glubglub_checkin` | A Glubglub Observation | player_initiated | — | — | true | — | companion, glubglub_the_goblin, check_in | 4 | 3 | — | +glubglub_the_goblin +1 | — | — | — | moraleDelta +2 |
| `cd_glubglub_battle` | Glubglub's Heroic Account | player_initiated | — | requiredFlag=battle_won_recently | false | — | companion, glubglub_the_goblin, post_battle | 4 | 3 | — | +glubglub_the_goblin +1 | — | — | — | moraleDelta +2 |
| `cd_glubglub_storm` | Wet Goblin, Bad Mood | player_initiated | — | requiredFlag=storm_recently | false | — | companion, glubglub_the_goblin, storm | 4 | 3 | — | +glubglub_the_goblin +1 | — | — | — | moraleDelta +1 |
| `cd_glubglub_doubt` | Glubglub Gets Quiet | player_initiated | — | maxMorale=35 | false | — | companion, glubglub_the_goblin, doubt | 4 | 3 | — | +glubglub_the_goblin +1 | — | — | — | moraleDelta +1..+3 |
| `cd_glubglub_region` | Glubglub's Home Turf | player_initiated | range 98-106 | — | false | — | companion, glubglub_the_goblin, region | 4 | 3 | — | +glubglub_the_goblin +1 | — | — | — | moraleDelta +1 |
| `cd_mira_checkin` | From the Treeline | player_initiated | — | — | true | — | companion, mira_thorn, check_in | 4 | 3 | — | +mira_thorn +1 | — | — | — | moraleDelta +1 |
| `cd_mira_battle` | Clean Work | player_initiated | — | requiredFlag=battle_won_recently | false | — | companion, mira_thorn, post_battle | 4 | 3 | — | +mira_thorn +1 | — | — | — | moraleDelta +1 |
| `cd_mira_storm` | Cover | player_initiated | — | requiredFlag=storm_recently | false | — | companion, mira_thorn, storm | 4 | 3 | — | +mira_thorn +1 | — | — | — | moraleDelta +1 |
| `cd_mira_doubt` | A Crack in the Shadow | player_initiated | — | maxMorale=35 | false | — | companion, mira_thorn, doubt | 4 | 3 | — | +mira_thorn +1 | — | — | — | moraleDelta +1..+3 |
| `cd_mira_region` | Familiar Danger | player_initiated | range 100-115 | — | false | — | companion, mira_thorn, region | 4 | 3 | — | +mira_thorn +1 | — | — | — | moraleDelta +1 |
| `sk_okuna_region` | Whispers From Inland | player_initiated | #1 Okuna | minDay=3 | true | — | shopkeeper, okuna_general | 4 | 3 | — | — | — | — | — | — |
| `sk_okuna_reputation` | A Familiar Face | player_initiated | #1 Okuna | minReputation=50 | true | — | shopkeeper, okuna_general | 4 | 3 | — | — | — | — | — | gold +10 |
| `sk_okuna_greeting` | The Dockside Trader | player_initiated | #1 Okuna | — | true | — | shopkeeper, okuna_general | 4 | 3 | — | — | — | — | — | — |
| `sk_amrik_region` | Talk of the War | player_initiated | #4 Village of Amrik | minDay=4 | true | — | shopkeeper, amrik_trader | 4 | 3 | — | — | — | — | — | reputationDelta +1 |
| `sk_amrik_reputation` | Word Travels | player_initiated | #4 Village of Amrik | minReputation=50 | true | — | shopkeeper, amrik_trader | 4 | 3 | — | — | — | — | — | gold +8 |
| `sk_amrik_greeting` | The Village Merchant | player_initiated | #4 Village of Amrik | — | true | — | shopkeeper, amrik_trader | 4 | 3 | — | — | — | — | — | — |
| `sk_kanlin_region` | Rough Travelers | player_initiated | #6 Kanlin's House Way Station | minDay=6 | true | — | shopkeeper, kanlin_waystation | 4 | 3 | — | — | — | — | — | reputationDelta +1 |
| `sk_kanlin_reputation` | A Cautious Welcome | player_initiated | #6 Kanlin's House Way Station | maxReputation=25 | true | — | shopkeeper, kanlin_waystation | 4 | 3 | — | — | — | — | — | — |
| `sk_kanlin_greeting` | Kanlin's Supplies | player_initiated | #6 Kanlin's House Way Station | — | true | — | shopkeeper, kanlin_waystation | 4 | 3 | — | — | — | — | — | — |
| `sk_lahonis_region` | News From the South | player_initiated | #9 Lahonis | minDay=9 | true | — | shopkeeper, lahonis_market | 4 | 3 | — | — | — | — | — | reputationDelta +1 |
| `sk_lahonis_reputation` | Market Talk | player_initiated | #9 Lahonis | minReputation=55 | true | — | shopkeeper, lahonis_market | 4 | 3 | — | — | — | — | — | gold +12 |
| `sk_lahonis_greeting` | The Lahonis Market | player_initiated | #9 Lahonis | — | true | — | shopkeeper, lahonis_market | 4 | 3 | — | — | — | — | — | — |
| `sk_zilam_region` | Movements | player_initiated | #19 Zilam | minDay=18 | true | — | shopkeeper, zilam_outfitters | 4 | 3 | — | — | — | — | — | — |
| `sk_zilam_reputation` | Soldier's Eye | player_initiated | #19 Zilam | minReputation=40 | true | — | shopkeeper, zilam_outfitters | 4 | 3 | — | — | — | — | — | gold +10 |
| `sk_zilam_greeting` | The Zilam Outfitters | player_initiated | #19 Zilam | — | true | — | shopkeeper, zilam_outfitters | 4 | 3 | — | — | — | — | — | — |
| `sk_sdrakam_region` | Something Out There | player_initiated | #27 Sdrakam | minDay=25 | true | — | shopkeeper, sdrakam_armory | 4 | 3 | — | — | — | — | — | — |
| `sk_sdrakam_reputation` | Cash Up Front | player_initiated | #27 Sdrakam | maxReputation=30 | true | — | shopkeeper, sdrakam_armory | 4 | 3 | — | — | — | — | — | — |
| `sk_sdrakam_greeting` | The Sdrakam Armory | player_initiated | #27 Sdrakam | — | true | — | shopkeeper, sdrakam_armory | 4 | 3 | — | — | — | — | — | — |
| `sk_kita_region` | The Mood in Kita | player_initiated | #35 Kita | minDay=30 | true | — | shopkeeper, kita_emporium | 4 | 3 | — | — | — | — | — | reputationDelta +1 |
| `sk_kita_reputation` | Reputation Precedes You | player_initiated | #35 Kita | minReputation=50 | true | — | shopkeeper, kita_emporium | 4 | 3 | — | — | — | — | — | gold +10 |
| `sk_kita_greeting` | The Kita Emporium | player_initiated | #35 Kita | — | true | — | shopkeeper, kita_emporium | 4 | 3 | — | — | — | — | — | — |
| `sk_nabis_region` | The Blasted Lands | player_initiated | #100 Nabis | minDay=55 | true | — | shopkeeper, nabis_vaults | 4 | 3 | — | — | — | — | — | gold +15 |
| `sk_nabis_reputation` | The Locked Case | player_initiated | #100 Nabis | minReputation=60 | true | — | shopkeeper, nabis_vaults | 4 | 3 | — | — | — | — | — | gold +20 |
| `sk_nabis_greeting` | The Nabis Vaults | player_initiated | #100 Nabis | — | true | — | shopkeeper, nabis_vaults | 4 | 3 | — | — | — | — | — | — |
| `rumor_mill_performers` | Tavern Talk — The Traveling Troupe | event_fired | types: town | — | true | — | dialogue, town, rumor | 2 | 2 | — | — | — | — | — | moraleDelta +2 |
| `rumor_mill_road_taxes` | Tavern Talk — The New Levies | event_fired | types: town | — | true | — | dialogue, town, rumor | 2 | 2 | — | — | — | — | — | moraleDelta +1 |
| `rumor_mill_barn_fire` | Tavern Talk — Smoke on the Wind | event_fired | types: town | — | true | — | dialogue, town, rumor | 2 | 2 | — | — | — | — | — | moraleDelta +1 |
| `rumor_mill_dakla_bohr` | Tavern Talk — Dakla Bohr | event_fired | range 55-*; types: town | — | true | — | dialogue, town, rumor | 2 | 2 | — | — | — | — | — | moraleDelta +1 |
| `traveler_news_performers` | News from a Troupe Member | event_fired | types: wilderness | — | true | — | npc_encounter, flavor | 3 | 3 | — | — | — | — | — | food -1; gold +2; moraleDelta +4 |
| `traveler_news_road_taxes` | News from a Toll Clerk | event_fired | types: wilderness | — | true | — | npc_encounter, flavor | 3 | 3 | — | — | — | — | — | food -1; gold +3; moraleDelta +3 |
| `traveler_news_barn_fire` | News from a Burned-Out Farm | event_fired | types: wilderness | — | true | — | npc_encounter, flavor | 3 | 3 | — | — | — | — | — | food -2; moraleDelta +2; reputationDelta +3 |
| `traveler_news_dakla_bohr` | News from a Dispatch Rider | event_fired | range 60-*; types: wilderness | — | true | — | npc_encounter, flavor | 3 | 3 | — | — | — | — | — | food -1; moraleDelta +2; reputationDelta +2 |
| `merchant_road_04` | Levies and Audiences | event_fired | — | — | true | — | npc_encounter, flavor, merchant | 3 | 3 | — | — | — | — | — | moraleDelta +1; gold -4; food +2 |
| `merchant_road_05` | Smoke and Dispatches | event_fired | range 55-* | — | true | — | npc_encounter, flavor, merchant | 3 | 3 | — | — | — | — | — | moraleDelta +1; food -3; gold +6 |
| `bard_road_04` | Ballads and Bulletins | event_fired | — | — | true | — | npc_encounter, flavor, bard | 3 | 3 | — | — | — | — | — | gold -2; moraleDelta +3 |
| `coron_priest_2` | Coron Returns | event_fired | — | requiredFlag=coron_priest_stage_1_done | false | — | story, priest | 2 | 2 | — | — | coron_priest_stage_2_done, coron_arc_complete | — | — | moraleDelta +8 |
| `detour_refugee_trail` | Refugee Trail | event_fired | — | — | false | — | detour, story | 1 | 2 | — | — | detour_refugee_trail | — | — | moraleDelta -3..+5; foodDelta -1 |
| `detour_marsh_abbey` | Abbey Ruins | event_fired | — | — | false | — | detour, story | 1 | 1 | — | — | detour_marsh_abbey | — | — | moraleDelta +8 |
| `detour_smuggler_debt` | Smuggler's Cut | event_fired | — | — | false | — | detour, story | 1 | 2 | — | — | detour_smuggler_debt | — | — | foodDelta -2; moraleDelta +3; healthDelta -8 |
| `detour_haunted_ford` | Haunted Ford | event_fired | — | — | false | — | detour, story | 1 | 1 | — | — | detour_haunted_ford | — | — | moraleDelta -5 |
| `dain_quest_deserter_1` | The Deserter's Trail | player_initiated | — | requiredCompanionId=dain | false | — | companion_quest, dain | 1 | 1 | — | — | dain_quest_step_0 | — | — | — |
| `dain_quest_deserter_2` | Confrontation | player_initiated | — | requiredCompanionId=dain | false | — | companion_quest, dain | 1 | 1 | — | — | dain_quest_complete | — | — | — |
| `dain_quest_heirloom_found` | Heirloom Found | player_initiated | — | requiredCompanionId=dain | false | — | companion_quest, dain | 1 | 1 | — | — | — | — | — | — |
| `dain_quest_heirloom_fail` | Heirloom Not Found | player_initiated | — | requiredCompanionId=dain | false | — | companion_quest, dain | 1 | 1 | — | — | — | — | — | — |
| `emmy_quest_herb_found` | Marsh Herb | player_initiated | — | requiredCompanionId=emmy | false | — | companion_quest, emmy | 1 | 1 | — | — | — | — | — | — |
| `lefty_quest_partner_1` | An Old Debt | player_initiated | — | requiredCompanionId=lefty_the_crook | false | — | companion_quest, lefty | 1 | 1 | — | — | — | — | — | — |
| `lefty_quest_partner_2` | Settled Debt | player_initiated | — | requiredCompanionId=lefty_the_crook | false | — | companion_quest, lefty | 1 | 1 | — | — | — | — | — | — |
| `saga_courier_1` | The Missing Courier | event_fired | — | — | false | — | saga, story | 1 | 1 | — | — | saga_courier_1_done | — | — | — |
| `saga_courier_2` | Courier Found | event_fired | — | requiredFlag=saga_courier_1_done | false | — | saga, story | 1 | 1 | — | — | saga_courier_complete | — | — | moraleDelta +5 |
| `saga_lights_1` | Strange Lights | event_fired | — | — | false | — | saga, story | 1 | 1 | — | — | saga_lights_1_done | — | — | — |
| `saga_lights_2` | Lights Again | event_fired | — | requiredFlag=saga_lights_1_done | false | — | saga, story | 1 | 1 | — | — | saga_lights_complete | — | — | moraleDelta +3 |
| `saga_bell_1` | Broken Bell | event_fired | — | — | false | — | saga, story | 1 | 1 | — | — | saga_bell_1_done | — | — | — |
| `saga_bell_2` | Bell's Origin | event_fired | — | requiredFlag=saga_bell_1_done | false | — | saga, story | 1 | 1 | — | — | saga_bell_complete | — | — | — |
| `finn_pickpocket_2` | Finn Returns | event_fired | — | requiredFlag=finn_pickpocket_stage_1_done | false | — | story, pickpocket | 1 | 2 | — | — | finn_pickpocket_stage_2_done, finn_granary_tip | — | — | food -1; moraleDelta +3 |
| `sylas_collector_2` | Sylas's Proposition | event_fired | — | requiredFlag=sylas_collector_stage_1_done | false | — | story, collector | 1 | 2 | — | — | sylas_collector_stage_2_done, sylas_partner | — | — | gold +10; reputationDelta -5 |
| `griselda_herbalist_2` | Griselda's Warning | event_fired | — | requiredFlag=griselda_herbalist_stage_1_done | false | — | story, herbalist | 1 | 2 | — | — | griselda_herbalist_stage_2_done, griselda_well_warning | — | — | moraleDelta +5 |
| `wounded_stranger_2` | The Stranger's Message | event_fired | — | requiredFlag=wounded_stranger_stage_1_done | false | — | story, reputation | 1 | 2 | — | — | wounded_stranger_stage_2_done, stranger_ridge_tip | — | — | gold +8; moraleDelta +4 |
| `wounded_stranger_3` | Echo at the Ridge | event_fired | — | requiredFlag=helped_wounded_stranger | false | — | story, reputation | 1 | 1 | — | — | wounded_stranger_stage_3_done, wounded_stranger_arc_complete | — | — | food +2 |
| `rex_the_dog_2` | Rex on the Scent | event_fired | — | requiredFlag=rex_the_dog_stage_1_done | false | — | story | 1 | 2 | — | — | rex_the_dog_stage_2_done, rex_bandit_tip | — | — | moraleDelta +3 |
| `dain_quest_deserter_defeat` | The Deserter Escapes | event_fired | — | requiredCompanionId=dain | false | — | companion_quest, dain | 1 | 1 | — | — | — | — | — | — |
| `emmy_quest_child_1` | The Fever Child | event_fired | — | requiredCompanionId=emmy | false | — | companion_quest, emmy | 1 | 1 | — | — | — | — | — | — |
| `emmy_quest_child_found` | Fever Broken | event_fired | — | requiredCompanionId=emmy | false | — | companion_quest, emmy | 1 | 1 | — | — | — | — | — | moraleDelta +4 |
| `lefty_quest_map_found` | Map Recovered | event_fired | — | requiredCompanionId=lefty_the_crook | false | — | companion_quest, lefty_the_crook | 1 | 1 | — | — | — | — | — | — |
| `lefty_quest_map_fail` | Empty Camp | event_fired | — | requiredCompanionId=lefty_the_crook | false | — | companion_quest, lefty_the_crook | 1 | 1 | — | — | — | — | — | — |

## Per-dialogue extra detail

Tone distribution, choice-level conditions, speakers and portraits per dialogue.

| id | tones | choice conditions | speakers | portraits | autoAdvance nodes | terminal nodes | root | other trigger/eventTrigger types |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `rex_the_dog` | heroic=1; pragmatic=2; villainous=1 | minFood=2 | Narrator | — | 4 | 4 | rex_01 | — |
| `wounded_stranger` | heroic=2; curious=1; villainous=1; pragmatic=2 | — | Narrator, Merchant | portrait_merchant_wounded | 2 | 2 | stranger_01 | — |
| `bandit_shakedown` | pragmatic=1; intimidating=1; villainous=1; cunning=1; heroic=1 | minGold=10 \| minReputation=70 \| maxReputation=25 \| minFood=4 | Bandit Leader | portrait_bandit | 4 | 4 | bandit_01 | — |
| `dain_recruitment` | heroic=1; cunning=1; curious=1; pragmatic=5 | — | Dain | portrait_dain | 2 | 2 | dain_01 | — |
| `lefty_recruitment` | cunning=2; pragmatic=5 | — | Lefty | portrait_lefty | 1 | 1 | lefty_01 | — |
| `branniks_tent` | — | — | Brannik | portrait_brannik | 3 | 3 | brannik_01 | — |
| `coron_priest` | curious=1; heroic=1; pragmatic=2 | minGold=10 \| minReputation=60 \| maxReputation=59 | Coron | portrait_coron | 3 | 3 | coron_01 | — |
| `sylas_collector` | cunning=1; pragmatic=2 | minGold=15 | Sylas | portrait_sylas | 2 | 2 | sylas_01 | — |
| `griselda_herbalist` | heroic=1; pragmatic=2 | minFood=1 \| minGold=10 | Griselda | portrait_griselda | 2 | 2 | griselda_01 | — |
| `finn_pickpocket` | intimidating=1; cunning=1; none=1 | — | Narrator, Finn | portrait_finn | 2 | 2 | finn_01 | — |
| `mc_wounded_refugee` | heroic=2; curious=1; villainous=1; pragmatic=2 | — | Narrator, Refugee Father | portrait_refugee_father | 2 | 2 | refugee_01 | — |
| `mc_burning_barn` | heroic=2; pragmatic=3; curious=1 | — | Narrator | — | 2 | 2 | barn_01 | — |
| `npc_road_encounter_human` | curious=1; heroic=1; pragmatic=1 | — | Narrator, Apprentice | — | 2 | 2 | traveler_01 | — |
| `npc_road_encounter_outcast` | heroic=2; curious=1; intimidating=2; pragmatic=1 | — | Narrator, Outcast | — | 2 | 2 | outcast_01 | — |
| `rumor_mill_town` | curious=1; pragmatic=1 | — | Narrator, Local | — | 1 | 1 | rumor_01 | — |
| `merchant_road_01` | cunning=1; heroic=1; pragmatic=1 | — | Narrator, Merchant | — | 1 | 1 | mr1_01 | — |
| `merchant_road_02` | curious=1; pragmatic=2 | — | Merchant | — | 2 | 2 | mr2_01 | — |
| `merchant_road_03` | heroic=1; humorous=1; pragmatic=1 | — | Narrator, Merchant | — | 2 | 2 | mr3_01 | — |
| `soldier_road_01` | heroic=1; curious=1; pragmatic=1 | — | Narrator, Soldier | — | 2 | 2 | sr1_01 | — |
| `soldier_road_02` | pragmatic=1; cunning=1; intimidating=1 | — | Soldier | — | 2 | 2 | sr2_01 | — |
| `soldier_road_03` | heroic=1; pragmatic=2 | — | Narrator, Soldier | — | 2 | 2 | sr3_01 | — |
| `refugee_road_01` | heroic=1; pragmatic=2 | — | Narrator, Refugee | — | 2 | 2 | rf1_01 | — |
| `refugee_road_02` | heroic=1; pragmatic=2 | — | Narrator, Refugee | — | 2 | 2 | rf2_01 | — |
| `refugee_road_03` | heroic=1; pragmatic=2 | — | Refugee | — | 2 | 2 | rf3_01 | — |
| `hermit_road_01` | curious=1; heroic=1; pragmatic=1 | — | Narrator, Hermit | — | 2 | 2 | hr1_01 | — |
| `hermit_road_02` | curious=1; humorous=1; pragmatic=1 | — | Hermit | — | 2 | 2 | hr2_01 | — |
| `hermit_road_03` | curious=1; pragmatic=1; humorous=1 | — | Hermit | — | 2 | 2 | hr3_01 | — |
| `bard_road_01` | heroic=1; cunning=1; pragmatic=1 | — | Narrator, Bard | — | 2 | 2 | br1_01 | — |
| `bard_road_02` | curious=1; cunning=1; pragmatic=1 | — | Bard | — | 2 | 2 | br2_01 | — |
| `bard_road_03` | curious=1; heroic=1; pragmatic=1 | — | Bard | — | 2 | 2 | br3_01 | — |
| `stranger_road_01` | intimidating=1; cunning=1; pragmatic=1 | — | Narrator | — | 2 | 2 | st1_01 | — |
| `stranger_road_02` | curious=1; pragmatic=1; intimidating=1 | — | Stranger | — | 2 | 2 | st2_01 | — |
| `stranger_road_03` | heroic=1; cunning=1; pragmatic=1 | — | Narrator | — | 2 | 2 | st3_01 | — |
| `pilgrim_road_01` | heroic=1; curious=1; pragmatic=1 | — | Narrator, Pilgrim | — | 2 | 2 | pl1_01 | — |
| `pilgrim_road_02` | curious=1; pragmatic=1; humorous=1 | — | Pilgrim | — | 3 | 3 | pl2_01 | — |
| `pilgrim_road_03` | heroic=1; curious=1; pragmatic=1 | minReputation=65 \| maxReputation=39 | Pilgrim | — | 2 | 2 | pl3_01 | — |
| `scout_road_01` | heroic=1; curious=1; pragmatic=1 | — | Narrator, Scout | — | 2 | 2 | sc1_01 | — |
| `scout_road_02` | pragmatic=2; cunning=1 | — | Scout | — | 2 | 2 | sc2_01 | — |
| `scout_road_03` | pragmatic=1; curious=1; intimidating=1 | — | Scout | — | 3 | 3 | sc3_01 | — |
| `noble_road_01` | pragmatic=2; humorous=1 | — | Narrator, Noble | — | 2 | 2 | nb1_01 | — |
| `noble_road_02` | heroic=1; pragmatic=1; humorous=1 | — | Narrator, Noble | — | 2 | 2 | nb2_01 | — |
| `noble_road_03` | pragmatic=1; humorous=1; intimidating=1 | — | Noble, Narrator | — | 2 | 2 | nb3_01 | — |
| `deserter_road_01` | heroic=1; curious=1; intimidating=1 | — | Narrator, Deserter | — | 3 | 3 | ds1_01 | — |
| `deserter_road_02` | heroic=1; cunning=1; pragmatic=1 | — | Deserter | — | 2 | 2 | ds2_01 | — |
| `deserter_road_03` | heroic=1; intimidating=1; cunning=1 | — | Deserter, Narrator | — | 3 | 3 | ds3_01 | — |
| `guard_road_01` | pragmatic=1; humorous=1; intimidating=1 | — | Guard | — | 3 | 3 | gd1_01 | — |
| `guard_road_02` | pragmatic=2; curious=1 | — | Guard | — | 2 | 2 | gd2_01 | — |
| `guard_road_03` | cunning=1; heroic=1; pragmatic=1 | — | Guard | — | 2 | 2 | gd3_01 | — |
| `healer_road_01` | curious=1; pragmatic=2 | — | Wandering Healer | — | 2 | 2 | hl1_01 | — |
| `healer_road_02` | heroic=1; curious=1; pragmatic=1 | — | Wandering Healer, Narrator | — | 3 | 3 | hl2_01 | — |
| `healer_road_03` | heroic=1; pragmatic=1; humorous=1 | — | Wandering Healer | — | 3 | 3 | hl3_01 | — |
| `caravan_road_01` | pragmatic=2; curious=1 | — | Caravan Master | — | 2 | 2 | cv1_01 | — |
| `caravan_road_02` | pragmatic=1; heroic=1; intimidating=1 | — | Caravan Guard | — | 3 | 3 | cv2_01 | — |
| `caravan_road_03` | heroic=1; pragmatic=1; cunning=1 | — | Caravan Master, Narrator | — | 2 | 2 | cv3_01 | — |
| `child_road_01` | heroic=1; curious=1; pragmatic=1 | — | Narrator, Child | — | 2 | 2 | ch1_01 | — |
| `child_road_02` | humorous=1; pragmatic=1; cunning=1 | — | Child | — | 2 | 2 | ch2_01 | — |
| `child_road_03` | humorous=1; pragmatic=1; heroic=1 | — | Child | — | 2 | 2 | ch3_01 | — |
| `cd_rex_checkin` | heroic=1; humorous=1; pragmatic=1 | — | Narrator | — | 2 | 2 | rex_ci_01 | — |
| `cd_rex_battle` | heroic=1; pragmatic=1; curious=1 | — | Narrator | — | 3 | 3 | rex_b_01 | — |
| `cd_rex_storm` | heroic=1; humorous=1; pragmatic=1 | — | Narrator | — | 2 | 2 | rex_s_01 | — |
| `cd_rex_doubt` | heroic=1; pragmatic=1; intimidating=1 | — | Narrator | — | 2 | 2 | rex_d_01 | — |
| `cd_rex_region` | curious=1; heroic=1; pragmatic=1 | — | Narrator | — | 2 | 2 | rex_r_01 | — |
| `cd_emmy_checkin` | heroic=1; pragmatic=1; humorous=1 | — | Emmy | — | 3 | 3 | emmy_ci_01 | — |
| `cd_emmy_battle` | heroic=1; curious=1; pragmatic=1 | — | Emmy | — | 3 | 3 | emmy_b_01 | — |
| `cd_emmy_storm` | curious=1; heroic=1; pragmatic=1 | — | Emmy | — | 2 | 2 | emmy_s_01 | — |
| `cd_emmy_doubt` | heroic=1; pragmatic=1; cunning=1 | — | Emmy | — | 3 | 3 | emmy_d_01 | — |
| `cd_emmy_region` | curious=1; heroic=1; pragmatic=1 | — | Emmy | — | 3 | 3 | emmy_r_01 | — |
| `cd_dain_checkin` | curious=1; pragmatic=1; humorous=1 | — | Narrator, Dain | — | 3 | 3 | dain_ci_01 | — |
| `cd_dain_battle` | heroic=1; curious=1; pragmatic=1 | — | Dain, Narrator | — | 3 | 3 | dain_b_01 | — |
| `cd_dain_storm` | curious=1; heroic=1; pragmatic=1 | — | Narrator, Dain | — | 3 | 3 | dain_s_01 | — |
| `cd_dain_doubt` | heroic=1; pragmatic=1; curious=1 | — | Dain | — | 3 | 3 | dain_d_01 | — |
| `cd_dain_region` | curious=1; heroic=1; pragmatic=1 | — | Dain | — | 3 | 3 | dain_r_01 | — |
| `cd_joe_checkin` | curious=1; humorous=1; pragmatic=1 | — | Joe | — | 3 | 3 | joe_ci_01 | — |
| `cd_joe_battle` | curious=1; heroic=1; humorous=1 | — | Joe | — | 3 | 3 | joe_b_01 | — |
| `cd_joe_storm` | curious=1; pragmatic=1; humorous=1 | — | Joe | — | 3 | 3 | joe_s_01 | — |
| `cd_joe_doubt` | heroic=1; pragmatic=1; humorous=1 | — | Joe | — | 3 | 3 | joe_d_01 | — |
| `cd_joe_region` | curious=1; heroic=1; humorous=1 | — | Joe | — | 3 | 3 | joe_r_01 | — |
| `cd_jenn_checkin` | curious=1; humorous=1; pragmatic=1 | — | Narrator, Jenn | — | 3 | 3 | jenn_ci_01 | — |
| `cd_jenn_battle` | heroic=1; humorous=1; curious=1 | — | Jenn | — | 3 | 3 | jenn_b_01 | — |
| `cd_jenn_storm` | heroic=1; curious=1; humorous=1 | — | Narrator, Jenn | — | 3 | 3 | jenn_s_01 | — |
| `cd_jenn_doubt` | heroic=1; pragmatic=1; humorous=1 | — | Jenn, Narrator | — | 3 | 3 | jenn_d_01 | — |
| `cd_jenn_region` | humorous=1; curious=1; heroic=1 | — | Jenn | — | 3 | 3 | jenn_r_01 | — |
| `cd_scarface_checkin` | intimidating=1; curious=1; humorous=1 | — | Scarface | — | 3 | 3 | scar_ci_01 | — |
| `cd_scarface_battle` | heroic=1; intimidating=1; humorous=1 | — | Scarface | — | 3 | 3 | scar_b_01 | — |
| `cd_scarface_storm` | curious=1; humorous=1; pragmatic=1 | — | Scarface | — | 3 | 3 | scar_s_01 | — |
| `cd_scarface_doubt` | heroic=1; pragmatic=1; intimidating=1 | — | Scarface, Narrator | — | 3 | 3 | scar_d_01 | — |
| `cd_scarface_region` | curious=1; heroic=1; humorous=1 | — | Scarface | — | 3 | 3 | scar_r_01 | — |
| `cd_lefty_checkin` | humorous=1; pragmatic=1; curious=1 | — | Lefty | — | 3 | 3 | lefty_ci_01 | — |
| `cd_lefty_battle` | heroic=1; humorous=1; pragmatic=1 | — | Lefty | — | 3 | 3 | lefty_b_01 | — |
| `cd_lefty_storm` | humorous=1; pragmatic=1; curious=1 | — | Lefty | — | 3 | 3 | lefty_s_01 | — |
| `cd_lefty_doubt` | heroic=1; curious=1; humorous=1 | — | Lefty | — | 3 | 3 | lefty_d_01 | — |
| `cd_lefty_region` | curious=1; heroic=1; humorous=1 | — | Lefty | — | 3 | 3 | lefty_r_01 | — |
| `cd_velma_checkin` | curious=1; heroic=1; humorous=1 | — | Velma | — | 3 | 3 | velma_ci_01 | — |
| `cd_velma_battle` | curious=1; heroic=1; pragmatic=1 | — | Velma | — | 3 | 3 | velma_b_01 | — |
| `cd_velma_storm` | curious=1; heroic=1; humorous=1 | — | Velma | — | 3 | 3 | velma_s_01 | — |
| `cd_velma_doubt` | heroic=1; pragmatic=1; curious=1 | — | Velma | — | 3 | 3 | velma_d_01 | — |
| `cd_velma_region` | curious=1; heroic=1; humorous=1 | — | Velma | — | 3 | 3 | velma_r_01 | — |
| `cd_ivan_checkin` | pragmatic=1; humorous=1; curious=1 | — | Ivan | — | 3 | 3 | ivan_ci_01 | — |
| `cd_ivan_battle` | heroic=1; humorous=1; pragmatic=1 | — | Ivan | — | 3 | 3 | ivan_b_01 | — |
| `cd_ivan_storm` | curious=1; humorous=1; pragmatic=1 | — | Ivan | — | 3 | 3 | ivan_s_01 | — |
| `cd_ivan_doubt` | heroic=1; pragmatic=1; humorous=1 | — | Ivan, Narrator | — | 3 | 3 | ivan_d_01 | — |
| `cd_ivan_region` | curious=1; heroic=1; humorous=1 | — | Ivan | — | 3 | 3 | ivan_r_01 | — |
| `cd_ick_checkin` | curious=1; humorous=1; pragmatic=1 | — | Narrator | — | 3 | 3 | ick_ci_01 | — |
| `cd_ick_battle` | curious=1; heroic=1; humorous=1 | — | Narrator | — | 3 | 3 | ick_b_01 | — |
| `cd_ick_storm` | humorous=1; curious=1; heroic=1 | — | Narrator | — | 3 | 3 | ick_s_01 | — |
| `cd_ick_doubt` | heroic=1; curious=1; humorous=1 | — | Narrator | — | 3 | 3 | ick_d_01 | — |
| `cd_ick_region` | curious=1; heroic=1; humorous=1 | — | Narrator | — | 3 | 3 | ick_r_01 | — |
| `cd_glubglub_checkin` | humorous=1; curious=1; heroic=1 | — | Glubglub | — | 3 | 3 | glub_ci_01 | — |
| `cd_glubglub_battle` | humorous=1; heroic=1; pragmatic=1 | — | Glubglub | — | 3 | 3 | glub_b_01 | — |
| `cd_glubglub_storm` | humorous=1; pragmatic=1; heroic=1 | — | Glubglub | — | 3 | 3 | glub_s_01 | — |
| `cd_glubglub_doubt` | heroic=1; humorous=1; pragmatic=1 | — | Glubglub | — | 3 | 3 | glub_d_01 | — |
| `cd_glubglub_region` | curious=1; heroic=1; humorous=1 | — | Glubglub | — | 3 | 3 | glub_r_01 | — |
| `cd_mira_checkin` | pragmatic=1; curious=1; heroic=1 | — | Mira, Narrator | — | 3 | 3 | mira_ci_01 | — |
| `cd_mira_battle` | curious=1; heroic=1; humorous=1 | — | Mira | — | 3 | 3 | mira_b_01 | — |
| `cd_mira_storm` | curious=1; humorous=1; heroic=1 | — | Mira | — | 3 | 3 | mira_s_01 | — |
| `cd_mira_doubt` | heroic=1; curious=1; pragmatic=1 | — | Mira | — | 3 | 3 | mira_d_01 | — |
| `cd_mira_region` | curious=1; heroic=1; humorous=1 | — | Mira | — | 3 | 3 | mira_r_01 | — |
| `sk_okuna_region` | curious=1; pragmatic=1; humorous=1 | — | The Dockside Trader | — | 3 | 3 | okuna_r_01 | — |
| `sk_okuna_reputation` | heroic=1; pragmatic=1; humorous=1 | — | The Dockside Trader | — | 3 | 3 | okuna_p_01 | — |
| `sk_okuna_greeting` | pragmatic=1; humorous=1; curious=1 | — | The Dockside Trader | — | 3 | 3 | okuna_g_01 | — |
| `sk_amrik_region` | curious=1; pragmatic=1; heroic=1 | — | The Village Merchant | — | 3 | 3 | amrik_r_01 | — |
| `sk_amrik_reputation` | heroic=1; humorous=1; pragmatic=1 | — | The Village Merchant | — | 3 | 3 | amrik_p_01 | — |
| `sk_amrik_greeting` | pragmatic=1; curious=1; humorous=1 | — | The Village Merchant | — | 3 | 3 | amrik_g_01 | — |
| `sk_kanlin_region` | pragmatic=1; curious=1; heroic=1 | — | Kanlin | — | 3 | 3 | kanlin_r_01 | — |
| `sk_kanlin_reputation` | intimidating=1; pragmatic=1; humorous=1 | — | Kanlin | — | 3 | 3 | kanlin_p_01 | — |
| `sk_kanlin_greeting` | pragmatic=1; curious=1; humorous=1 | — | Kanlin | — | 3 | 3 | kanlin_g_01 | — |
| `sk_lahonis_region` | curious=1; pragmatic=1; heroic=1 | — | The Lahonis Market | — | 3 | 3 | lahonis_r_01 | — |
| `sk_lahonis_reputation` | heroic=1; humorous=1; pragmatic=1 | — | The Lahonis Market | — | 3 | 3 | lahonis_p_01 | — |
| `sk_lahonis_greeting` | humorous=1; pragmatic=1; curious=1 | — | The Lahonis Market | — | 3 | 3 | lahonis_g_01 | — |
| `sk_zilam_region` | curious=1; pragmatic=1; heroic=1 | — | The Zilam Outfitters | — | 3 | 3 | zilam_r_01 | — |
| `sk_zilam_reputation` | heroic=1; pragmatic=1; humorous=1 | — | The Zilam Outfitters | — | 3 | 3 | zilam_p_01 | — |
| `sk_zilam_greeting` | pragmatic=1; humorous=1; curious=1 | — | The Zilam Outfitters | — | 3 | 3 | zilam_g_01 | — |
| `sk_sdrakam_region` | curious=1; pragmatic=1; heroic=1 | — | The Sdrakam Armory | — | 3 | 3 | sdrakam_r_01 | — |
| `sk_sdrakam_reputation` | intimidating=1; pragmatic=1; humorous=1 | — | The Sdrakam Armory | — | 3 | 3 | sdrakam_p_01 | — |
| `sk_sdrakam_greeting` | humorous=1; pragmatic=1; curious=1 | — | The Sdrakam Armory | — | 3 | 3 | sdrakam_g_01 | — |
| `sk_kita_region` | curious=1; pragmatic=1; heroic=1 | — | The Kita Emporium | — | 3 | 3 | kita_r_01 | — |
| `sk_kita_reputation` | heroic=1; humorous=1; pragmatic=1 | — | The Kita Emporium | — | 3 | 3 | kita_p_01 | — |
| `sk_kita_greeting` | humorous=1; pragmatic=1; curious=1 | — | The Kita Emporium | — | 3 | 3 | kita_g_01 | — |
| `sk_nabis_region` | heroic=1; curious=1; pragmatic=1 | — | The Nabis Vaults | — | 3 | 3 | nabis_r_01 | — |
| `sk_nabis_reputation` | heroic=1; curious=1; pragmatic=1 | — | The Nabis Vaults | — | 3 | 3 | nabis_p_01 | — |
| `sk_nabis_greeting` | pragmatic=1; curious=1; humorous=1 | — | The Nabis Vaults | — | 3 | 3 | nabis_g_01 | — |
| `rumor_mill_performers` | curious=1; pragmatic=1 | — | Narrator, Local | — | 1 | 1 | rumor_perf_01 | — |
| `rumor_mill_road_taxes` | curious=1; pragmatic=1 | — | Narrator, Innkeeper | — | 1 | 1 | rumor_tax_01 | — |
| `rumor_mill_barn_fire` | curious=1; pragmatic=1 | — | Narrator, Traveler | — | 1 | 1 | rumor_fire_01 | — |
| `rumor_mill_dakla_bohr` | curious=1; pragmatic=1 | — | Narrator, Old Soldier | — | 1 | 1 | rumor_db_01 | — |
| `traveler_news_performers` | curious=1; heroic=1; pragmatic=1 | — | Narrator, Performer | — | 2 | 2 | tnp_01 | — |
| `traveler_news_road_taxes` | curious=1; heroic=1; pragmatic=1 | — | Narrator, Clerk | — | 2 | 2 | tnt_01 | — |
| `traveler_news_barn_fire` | curious=1; heroic=1; pragmatic=1 | — | Narrator, Farmer | — | 2 | 2 | tnf_01 | — |
| `traveler_news_dakla_bohr` | curious=1; heroic=1; pragmatic=1 | — | Narrator, Rider | — | 2 | 2 | tnd_01 | — |
| `merchant_road_04` | curious=1; pragmatic=2 | — | Merchant | — | 2 | 2 | mr4_01 | — |
| `merchant_road_05` | curious=1; pragmatic=2 | — | Merchant | — | 2 | 2 | mr5_01 | — |
| `bard_road_04` | curious=1; heroic=1; pragmatic=1 | — | Bard | — | 2 | 2 | br4_01 | — |
| `coron_priest_2` | heroic=1; pragmatic=1 | — | Coron | portrait_coron | 1 | 1 | coron2_01 | — |
| `detour_refugee_trail` | heroic=1; pragmatic=1 | — | Refugee Elder | — | 0 | 0 | dt_ref_01 | — |
| `detour_marsh_abbey` | curious=1 | — | Narrator | — | 0 | 0 | dt_abbey_01 | — |
| `detour_smuggler_debt` | pragmatic=1; heroic=1 | — | Smuggler | — | 0 | 0 | dt_smug_01 | — |
| `detour_haunted_ford` | pragmatic=1 | — | Narrator | — | 0 | 0 | dt_ford_01 | — |
| `dain_quest_deserter_1` | heroic=1 | — | Dain | portrait_dain | 0 | 0 | dq_d1_01 | — |
| `dain_quest_deserter_2` | heroic=1 | — | Dain | portrait_dain | 0 | 0 | dq_d2_01 | — |
| `dain_quest_heirloom_found` | pragmatic=1 | — | Dain | — | 0 | 0 | dq_h_01 | — |
| `dain_quest_heirloom_fail` | pragmatic=1 | — | Dain | — | 0 | 0 | dq_hf_01 | — |
| `emmy_quest_herb_found` | pragmatic=1 | — | Emmy | — | 0 | 0 | eq_h_01 | — |
| `lefty_quest_partner_1` | cunning=1 | — | Lefty | — | 0 | 0 | lq_p1_01 | — |
| `lefty_quest_partner_2` | pragmatic=1 | — | Lefty | — | 0 | 0 | lq_p2_01 | — |
| `saga_courier_1` | curious=1 | — | Merchant | — | 0 | 0 | sg_c1_01 | — |
| `saga_courier_2` | heroic=1 | — | Narrator | — | 0 | 0 | sg_c2_01 | — |
| `saga_lights_1` | pragmatic=1 | — | Companion | — | 0 | 0 | sg_l1_01 | — |
| `saga_lights_2` | pragmatic=1 | — | Narrator | — | 0 | 0 | sg_l2_01 | — |
| `saga_bell_1` | curious=1 | — | Narrator | — | 0 | 0 | sg_b1_01 | — |
| `saga_bell_2` | pragmatic=1 | — | Old Soldier | — | 0 | 0 | sg_b2_01 | — |
| `finn_pickpocket_2` | pragmatic=1; intimidating=1 | — | Finn | portrait_finn | 0 | 0 | finn2_01 | — |
| `sylas_collector_2` | cunning=1; heroic=1 | — | Sylas | portrait_sylas | 0 | 0 | sylas2_01 | — |
| `griselda_herbalist_2` | heroic=1; pragmatic=1 | — | Griselda | portrait_griselda | 0 | 0 | gris2_01 | — |
| `wounded_stranger_2` | heroic=1; pragmatic=1 | — | Merchant | portrait_merchant_wounded | 0 | 0 | ws2_01 | — |
| `wounded_stranger_3` | pragmatic=1 | — | Narrator | — | 0 | 0 | ws3_01 | — |
| `rex_the_dog_2` | heroic=1; pragmatic=1 | — | Narrator | — | 0 | 0 | rex2_01 | — |
| `dain_quest_deserter_defeat` | pragmatic=1 | — | Dain | — | 0 | 0 | dq_des_def | — |
| `emmy_quest_child_1` | heroic=1 | — | Emmy | — | 0 | 0 | eq_ch_01 | — |
| `emmy_quest_child_found` | heroic=1 | — | Emmy | — | 0 | 0 | eq_ch_f | — |
| `lefty_quest_map_found` | cunning=1 | — | Lefty | — | 0 | 0 | lq_map_f | — |
| `lefty_quest_map_fail` | pragmatic=1 | — | Lefty | — | 0 | 0 | lq_map_x | — |
