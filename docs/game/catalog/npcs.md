# NPCs

14 road-NPC archetypes, 96 dialogues with a displayName (NPC dialogues), 21 travel dialogues.

## npc_encounters.json archetypes

| id | name | tags | region range (loc id) | base probability | dialogue pool |
| --- | --- | --- | --- | --- | --- |
| `traveling_merchant` | Traveling Merchant | human, trade | 1-100 | 0.13 | `merchant_road_01`, `merchant_road_02`, `merchant_road_03`, `merchant_road_04`, `merchant_road_05` |
| `weary_soldier` | Weary Soldier | human, military | 10-90 | 0.1 | `soldier_road_01`, `soldier_road_02`, `soldier_road_03` |
| `refugee_family` | Refugee Family | human, displaced | 20-85 | 0.085 | `refugee_road_01`, `refugee_road_02`, `refugee_road_03` |
| `wandering_hermit` | Wandering Hermit | human, recluse | 15-100 | 0.07 | `hermit_road_01`, `hermit_road_02`, `hermit_road_03` |
| `road_bard` | Road Bard | human, performer | 1-70 | 0.085 | `bard_road_01`, `bard_road_02`, `bard_road_03`, `bard_road_04` |
| `suspicious_stranger` | Suspicious Stranger | human, unknown | 10-100 | 0.08 | `stranger_road_01`, `stranger_road_02`, `stranger_road_03` |
| `pilgrim` | Pilgrim | human, religious | 1-80 | 0.08 | `pilgrim_road_01`, `pilgrim_road_02`, `pilgrim_road_03` |
| `injured_scout` | Injured Scout | human, military | 25-100 | 0.085 | `scout_road_01`, `scout_road_02`, `scout_road_03` |
| `noble_traveler` | Noble Traveler | human, nobility | 1-50 | 0.06 | `noble_road_01`, `noble_road_02`, `noble_road_03` |
| `deserter` | Deserter | human, military | 30-100 | 0.07 | `deserter_road_01`, `deserter_road_02`, `deserter_road_03` |
| `road_guard` | Road Guard | human, authority | 1-60 | 0.085 | `guard_road_01`, `guard_road_02`, `guard_road_03` |
| `wandering_healer` | Wandering Healer | human, medicine | 5-90 | 0.07 | `healer_road_01`, `healer_road_02`, `healer_road_03` |
| `merchant_caravan` | Merchant Caravan | human, trade, group | 1-65 | 0.06 | `caravan_road_01`, `caravan_road_02`, `caravan_road_03` |
| `lost_child` | Lost Child | human, child | 1-45 | 0.05 | `child_road_01`, `child_road_02`, `child_road_03` |

## NPC dialogues (dialogues with displayName)

| dialogue id | displayName | title | trigger | location conditions | other conditions | repeatable | canSteal | nodes | choices | speakers | portraits |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `rex_the_dog` | Rex | Rex Wants to Come | location_enter | #2 Okuna Outskirts, #3 Osiran Fields, #4 Village of Amrik | notAlreadyMet=true; forbiddenCompanionId=rex_the_dog | false | false | 5 | 4 | Narrator | — |
| `wounded_stranger` | Wounded Stranger | Someone Needs Help | event_fired | range 5-30 | — | false | true | 4 | 6 | Narrator, Merchant | portrait_merchant_wounded |
| `dain_recruitment` | Dain | The Qanisi Warrior | location_enter | #19 Zilam | notAlreadyMet=true; minReputation=0 | false | true | 5 | 8 | Dain | portrait_dain |
| `lefty_recruitment` | Lefty | Lefty Has a Proposition | location_enter | #64 Yichesny | maxReputation=45; notAlreadyMet=true | false | true | 4 | 7 | Lefty | portrait_lefty |
| `branniks_tent` | Brannik | Brannik Speaks | location_enter | #118 Brannik's Tent | notAlreadyMet=true | false | true | 3 | 0 | Brannik | portrait_brannik |
| `coron_priest` | Coron | Coron, the Wandering Priest | event_fired | — | notAlreadyMet=true | false | true | 4 | 4 | Coron | portrait_coron |
| `sylas_collector` | Sylas | Sylas, the Shady Collector | event_fired | — | notAlreadyMet=true | false | true | 3 | 3 | Sylas | portrait_sylas |
| `griselda_herbalist` | Griselda | Griselda, the Herbalist | event_fired | — | notAlreadyMet=true | false | true | 3 | 3 | Griselda | portrait_griselda |
| `finn_pickpocket` | Finn | Finn, the Quick-Fingered Kid | event_fired | — | notAlreadyMet=true | false | true | 3 | 3 | Narrator, Finn | portrait_finn |
| `mc_wounded_refugee` | Refugee Family | A Family on the Road | event_fired | range 15-105 | — | false | false | 4 | 6 | Narrator, Refugee Father | portrait_refugee_father |
| `mc_burning_barn` | Burning Barn | Smoke on the Horizon | event_fired | range 25-115 | — | false | false | 4 | 6 | Narrator | — |
| `npc_road_encounter_human` | Fellow Traveler | A Fellow Traveler | event_fired | types: wilderness | — | true | true | 3 | 3 | Narrator, Apprentice | — |
| `npc_road_encounter_outcast` | Outcast | The Outcast | event_fired | types: wilderness | — | true | true | 4 | 6 | Narrator, Outcast | — |
| `rumor_mill_town` | Tavern Talk | Tavern Talk | event_fired | types: town | — | true | false | 2 | 2 | Narrator, Local | — |
| `merchant_road_01` | Traveling Merchant | A Sharp-Eyed Trader | event_fired | — | — | true | true | 2 | 3 | Narrator, Merchant | — |
| `merchant_road_02` | Traveling Merchant | News from the Capital | event_fired | — | — | true | true | 3 | 3 | Merchant | — |
| `merchant_road_03` | Traveling Merchant | Cart Trouble | event_fired | — | — | true | true | 3 | 3 | Narrator, Merchant | — |
| `soldier_road_01` | Weary Soldier | By the Roadside Fire | event_fired | — | — | true | true | 3 | 3 | Narrator, Soldier | — |
| `soldier_road_02` | Weary Soldier | Patrol Warning | event_fired | — | — | true | true | 3 | 3 | Soldier | — |
| `soldier_road_03` | Weary Soldier | An Old Wound | event_fired | — | — | true | true | 3 | 3 | Narrator, Soldier | — |
| `refugee_road_01` | Refugee Family | Asking Directions | event_fired | — | — | true | true | 3 | 3 | Narrator, Refugee | — |
| `refugee_road_02` | Refugee Family | Around the Fire | event_fired | — | — | true | true | 3 | 3 | Narrator, Refugee | — |
| `refugee_road_03` | Refugee Family | Have You Seen...? | event_fired | — | — | true | true | 3 | 3 | Refugee | — |
| `hermit_road_01` | Wandering Hermit | Words of the Hermit | event_fired | — | — | true | true | 3 | 3 | Narrator, Hermit | — |
| `hermit_road_02` | Wandering Hermit | An Omen | event_fired | — | — | true | true | 3 | 3 | Hermit | — |
| `hermit_road_03` | Wandering Hermit | A Trade of Sorts | event_fired | — | — | true | true | 3 | 3 | Hermit | — |
| `bard_road_01` | Road Bard | A Song for the Road | event_fired | — | — | true | true | 3 | 3 | Narrator, Bard | — |
| `bard_road_02` | Road Bard | Material for a Ballad | event_fired | — | — | true | true | 3 | 3 | Bard | — |
| `bard_road_03` | Road Bard | Gossip and Tune | event_fired | — | — | true | true | 3 | 3 | Bard | — |
| `stranger_road_01` | Suspicious Stranger | Watching Eyes | event_fired | — | — | true | false | 3 | 3 | Narrator | — |
| `stranger_road_02` | Suspicious Stranger | A Quiet Offer | event_fired | — | — | true | false | 3 | 3 | Stranger | — |
| `stranger_road_03` | Suspicious Stranger | Footsteps Behind You | event_fired | — | — | true | false | 3 | 3 | Narrator | — |
| `pilgrim_road_01` | Pilgrim | A Fellow Pilgrim | event_fired | — | — | true | true | 3 | 3 | Narrator, Pilgrim | — |
| `pilgrim_road_02` | Pilgrim | A Quiet Prayer | event_fired | — | — | true | true | 4 | 3 | Pilgrim | — |
| `pilgrim_road_03` | Pilgrim | Judged | event_fired | — | — | true | true | 3 | 3 | Pilgrim | — |
| `scout_road_01` | Injured Scout | Wounded and Alone | event_fired | — | — | true | true | 3 | 3 | Narrator, Scout | — |
| `scout_road_02` | Injured Scout | Marked Routes | event_fired | — | — | true | true | 3 | 3 | Scout | — |
| `scout_road_03` | Injured Scout | Enemy Sighting | event_fired | — | — | true | true | 4 | 3 | Scout | — |
| `noble_road_01` | Noble Traveler | An Air of Superiority | event_fired | — | — | true | true | 3 | 3 | Narrator, Noble | — |
| `noble_road_02` | Noble Traveler | A Small Errand | event_fired | — | — | true | true | 3 | 3 | Narrator, Noble | — |
| `noble_road_03` | Noble Traveler | Unwanted Attention | event_fired | — | — | true | true | 3 | 3 | Noble, Narrator | — |
| `deserter_road_01` | Deserter | A Frightened Soldier | event_fired | — | — | true | true | 4 | 3 | Narrator, Deserter | — |
| `deserter_road_02` | Deserter | Desperate Bargain | event_fired | — | — | true | true | 3 | 3 | Deserter | — |
| `deserter_road_03` | Deserter | Cornered | event_fired | — | — | true | true | 4 | 3 | Deserter, Narrator | — |
| `guard_road_01` | Road Guard | Routine Check | event_fired | — | — | true | true | 4 | 3 | Guard | — |
| `guard_road_02` | Road Guard | A Word of Warning | event_fired | — | — | true | true | 3 | 3 | Guard | — |
| `guard_road_03` | Road Guard | A "Toll" | event_fired | — | — | true | true | 3 | 3 | Guard | — |
| `healer_road_01` | Wandering Healer | A Healer's Offer | event_fired | — | — | true | true | 3 | 3 | Wandering Healer | — |
| `healer_road_02` | Wandering Healer | Herb Gathering | event_fired | — | — | true | true | 4 | 3 | Wandering Healer, Narrator | — |
| `healer_road_03` | Wandering Healer | Hard Times | event_fired | — | — | true | true | 4 | 3 | Wandering Healer | — |
| `caravan_road_01` | Merchant Caravan | A Caravan Passes | event_fired | — | — | true | true | 3 | 3 | Caravan Master | — |
| `caravan_road_02` | Merchant Caravan | Bandit Warning | event_fired | — | — | true | true | 4 | 3 | Caravan Guard | — |
| `caravan_road_03` | Merchant Caravan | Travel Together | event_fired | — | — | true | true | 3 | 3 | Caravan Master, Narrator | — |
| `child_road_01` | Lost Child | Lost | event_fired | — | — | true | false | 3 | 3 | Narrator, Child | — |
| `child_road_02` | Lost Child | A Shortcut? | event_fired | — | — | true | false | 3 | 3 | Child | — |
| `child_road_03` | Lost Child | A Game | event_fired | — | — | true | false | 3 | 3 | Child | — |
| `rumor_mill_performers` | Tavern Talk | Tavern Talk — The Traveling Troupe | event_fired | types: town | — | true | false | 2 | 2 | Narrator, Local | — |
| `rumor_mill_road_taxes` | Tavern Talk | Tavern Talk — The New Levies | event_fired | types: town | — | true | false | 2 | 2 | Narrator, Innkeeper | — |
| `rumor_mill_barn_fire` | Tavern Talk | Tavern Talk — Smoke on the Wind | event_fired | types: town | — | true | false | 2 | 2 | Narrator, Traveler | — |
| `rumor_mill_dakla_bohr` | Tavern Talk | Tavern Talk — Dakla Bohr | event_fired | range 55-*; types: town | — | true | false | 2 | 2 | Narrator, Old Soldier | — |
| `traveler_news_performers` | Fellow Traveler | News from a Troupe Member | event_fired | types: wilderness | — | true | true | 3 | 3 | Narrator, Performer | — |
| `traveler_news_road_taxes` | Fellow Traveler | News from a Toll Clerk | event_fired | types: wilderness | — | true | true | 3 | 3 | Narrator, Clerk | — |
| `traveler_news_barn_fire` | Fellow Traveler | News from a Burned-Out Farm | event_fired | types: wilderness | — | true | true | 3 | 3 | Narrator, Farmer | — |
| `traveler_news_dakla_bohr` | Fellow Traveler | News from a Dispatch Rider | event_fired | range 60-*; types: wilderness | — | true | true | 3 | 3 | Narrator, Rider | — |
| `merchant_road_04` | Traveling Merchant | Levies and Audiences | event_fired | — | — | true | true | 3 | 3 | Merchant | — |
| `merchant_road_05` | Traveling Merchant | Smoke and Dispatches | event_fired | range 55-* | — | true | true | 3 | 3 | Merchant | — |
| `bard_road_04` | Road Bard | Ballads and Bulletins | event_fired | — | — | true | true | 3 | 3 | Bard | — |
| `coron_priest_2` | Coron | Coron Returns | event_fired | — | requiredFlag=coron_priest_stage_1_done | false | false | 2 | 2 | Coron | portrait_coron |
| `detour_refugee_trail` | Refugee Elder | Refugee Trail | event_fired | — | — | false | false | 1 | 2 | Refugee Elder | — |
| `detour_marsh_abbey` | Abbey Ruins | Abbey Ruins | event_fired | — | — | false | false | 1 | 1 | Narrator | — |
| `detour_smuggler_debt` | Smuggler | Smuggler's Cut | event_fired | — | — | false | false | 1 | 2 | Smuggler | — |
| `detour_haunted_ford` | Haunted Ford | Haunted Ford | event_fired | — | — | false | false | 1 | 1 | Narrator | — |
| `dain_quest_deserter_1` | Dain | The Deserter's Trail | player_initiated | — | requiredCompanionId=dain | false | false | 1 | 1 | Dain | portrait_dain |
| `dain_quest_deserter_2` | Dain | Confrontation | player_initiated | — | requiredCompanionId=dain | false | false | 1 | 1 | Dain | portrait_dain |
| `dain_quest_heirloom_found` | Dain | Heirloom Found | player_initiated | — | requiredCompanionId=dain | false | false | 1 | 1 | Dain | — |
| `dain_quest_heirloom_fail` | Dain | Heirloom Not Found | player_initiated | — | requiredCompanionId=dain | false | false | 1 | 1 | Dain | — |
| `emmy_quest_herb_found` | Emmy | Marsh Herb | player_initiated | — | requiredCompanionId=emmy | false | false | 1 | 1 | Emmy | — |
| `lefty_quest_partner_1` | Lefty | An Old Debt | player_initiated | — | requiredCompanionId=lefty_the_crook | false | false | 1 | 1 | Lefty | — |
| `lefty_quest_partner_2` | Lefty | Settled Debt | player_initiated | — | requiredCompanionId=lefty_the_crook | false | false | 1 | 1 | Lefty | — |
| `saga_courier_1` | Merchant | The Missing Courier | event_fired | — | — | false | false | 1 | 1 | Merchant | — |
| `saga_courier_2` | Courier Satchel | Courier Found | event_fired | — | requiredFlag=saga_courier_1_done | false | false | 1 | 1 | Narrator | — |
| `saga_lights_1` | Marsh Lights | Strange Lights | event_fired | — | — | false | false | 1 | 1 | Companion | — |
| `saga_lights_2` | Marsh Lights | Lights Again | event_fired | — | requiredFlag=saga_lights_1_done | false | false | 1 | 1 | Narrator | — |
| `saga_bell_1` | Broken Bell | Broken Bell | event_fired | — | — | false | false | 1 | 1 | Narrator | — |
| `saga_bell_2` | Old Soldier | Bell's Origin | event_fired | — | requiredFlag=saga_bell_1_done | false | false | 1 | 1 | Old Soldier | — |
| `finn_pickpocket_2` | Finn | Finn Returns | event_fired | — | requiredFlag=finn_pickpocket_stage_1_done | false | true | 1 | 2 | Finn | portrait_finn |
| `sylas_collector_2` | Sylas | Sylas's Proposition | event_fired | — | requiredFlag=sylas_collector_stage_1_done | false | true | 1 | 2 | Sylas | portrait_sylas |
| `griselda_herbalist_2` | Griselda | Griselda's Warning | event_fired | — | requiredFlag=griselda_herbalist_stage_1_done | false | true | 1 | 2 | Griselda | portrait_griselda |
| `wounded_stranger_2` | Merchant | The Stranger's Message | event_fired | — | requiredFlag=wounded_stranger_stage_1_done | false | true | 1 | 2 | Merchant | portrait_merchant_wounded |
| `wounded_stranger_3` | Cairn | Echo at the Ridge | event_fired | — | requiredFlag=helped_wounded_stranger | false | false | 1 | 1 | Narrator | — |
| `rex_the_dog_2` | Rex | Rex on the Scent | event_fired | — | requiredFlag=rex_the_dog_stage_1_done | false | false | 1 | 2 | Narrator | — |
| `dain_quest_deserter_defeat` | Dain | The Deserter Escapes | event_fired | — | requiredCompanionId=dain | false | false | 1 | 1 | Dain | — |
| `emmy_quest_child_1` | Emmy | The Fever Child | event_fired | — | requiredCompanionId=emmy | false | false | 1 | 1 | Emmy | — |
| `emmy_quest_child_found` | Emmy | Fever Broken | event_fired | — | requiredCompanionId=emmy | false | false | 1 | 1 | Emmy | — |
| `lefty_quest_map_found` | Lefty | Map Recovered | event_fired | — | requiredCompanionId=lefty_the_crook | false | false | 1 | 1 | Lefty | — |
| `lefty_quest_map_fail` | Lefty | Empty Camp | event_fired | — | requiredCompanionId=lefty_the_crook | false | false | 1 | 1 | Lefty | — |

### Distinct NPC display names

- **Abbey Ruins** (1): `detour_marsh_abbey`
- **Brannik** (1): `branniks_tent`
- **Broken Bell** (1): `saga_bell_1`
- **Burning Barn** (1): `mc_burning_barn`
- **Cairn** (1): `wounded_stranger_3`
- **Coron** (2): `coron_priest`, `coron_priest_2`
- **Courier Satchel** (1): `saga_courier_2`
- **Dain** (6): `dain_recruitment`, `dain_quest_deserter_1`, `dain_quest_deserter_2`, `dain_quest_heirloom_found`, `dain_quest_heirloom_fail`, `dain_quest_deserter_defeat`
- **Deserter** (3): `deserter_road_01`, `deserter_road_02`, `deserter_road_03`
- **Emmy** (3): `emmy_quest_herb_found`, `emmy_quest_child_1`, `emmy_quest_child_found`
- **Fellow Traveler** (5): `npc_road_encounter_human`, `traveler_news_performers`, `traveler_news_road_taxes`, `traveler_news_barn_fire`, `traveler_news_dakla_bohr`
- **Finn** (2): `finn_pickpocket`, `finn_pickpocket_2`
- **Griselda** (2): `griselda_herbalist`, `griselda_herbalist_2`
- **Haunted Ford** (1): `detour_haunted_ford`
- **Injured Scout** (3): `scout_road_01`, `scout_road_02`, `scout_road_03`
- **Lefty** (5): `lefty_recruitment`, `lefty_quest_partner_1`, `lefty_quest_partner_2`, `lefty_quest_map_found`, `lefty_quest_map_fail`
- **Lost Child** (3): `child_road_01`, `child_road_02`, `child_road_03`
- **Marsh Lights** (2): `saga_lights_1`, `saga_lights_2`
- **Merchant Caravan** (3): `caravan_road_01`, `caravan_road_02`, `caravan_road_03`
- **Merchant** (2): `saga_courier_1`, `wounded_stranger_2`
- **Noble Traveler** (3): `noble_road_01`, `noble_road_02`, `noble_road_03`
- **Old Soldier** (1): `saga_bell_2`
- **Outcast** (1): `npc_road_encounter_outcast`
- **Pilgrim** (3): `pilgrim_road_01`, `pilgrim_road_02`, `pilgrim_road_03`
- **Refugee Elder** (1): `detour_refugee_trail`
- **Refugee Family** (4): `mc_wounded_refugee`, `refugee_road_01`, `refugee_road_02`, `refugee_road_03`
- **Rex** (2): `rex_the_dog`, `rex_the_dog_2`
- **Road Bard** (4): `bard_road_01`, `bard_road_02`, `bard_road_03`, `bard_road_04`
- **Road Guard** (3): `guard_road_01`, `guard_road_02`, `guard_road_03`
- **Smuggler** (1): `detour_smuggler_debt`
- **Suspicious Stranger** (3): `stranger_road_01`, `stranger_road_02`, `stranger_road_03`
- **Sylas** (2): `sylas_collector`, `sylas_collector_2`
- **Tavern Talk** (5): `rumor_mill_town`, `rumor_mill_performers`, `rumor_mill_road_taxes`, `rumor_mill_barn_fire`, `rumor_mill_dakla_bohr`
- **Traveling Merchant** (5): `merchant_road_01`, `merchant_road_02`, `merchant_road_03`, `merchant_road_04`, `merchant_road_05`
- **Wandering Healer** (3): `healer_road_01`, `healer_road_02`, `healer_road_03`
- **Wandering Hermit** (3): `hermit_road_01`, `hermit_road_02`, `hermit_road_03`
- **Weary Soldier** (3): `soldier_road_01`, `soldier_road_02`, `soldier_road_03`
- **Wounded Stranger** (1): `wounded_stranger`

### Dialogues without a displayName (not NPC-labelled)

85 dialogues; see dialogues.md. Speaker names used across all dialogue nodes:

| speaker | # dialogues | dialogue ids |
| --- | --- | --- |
| Narrator | 62 | `rex_the_dog`, `wounded_stranger`, `finn_pickpocket`, `mc_wounded_refugee`, `mc_burning_barn`, `npc_road_encounter_human`, `npc_road_encounter_outcast`, `rumor_mill_town`, `merchant_road_01`, `merchant_road_03`, `soldier_road_01`, `soldier_road_03`, `refugee_road_01`, `refugee_road_02`, `hermit_road_01`, `bard_road_01`, `stranger_road_01`, `stranger_road_03`, `pilgrim_road_01`, `scout_road_01`, `noble_road_01`, `noble_road_02`, `noble_road_03`, `deserter_road_01`, `deserter_road_03`, `healer_road_02`, `caravan_road_03`, `child_road_01`, `cd_rex_checkin`, `cd_rex_battle`, `cd_rex_storm`, `cd_rex_doubt`, `cd_rex_region`, `cd_dain_checkin`, `cd_dain_battle`, `cd_dain_storm`, `cd_jenn_checkin`, `cd_jenn_storm`, `cd_jenn_doubt`, `cd_scarface_doubt`, `cd_ivan_doubt`, `cd_ick_checkin`, `cd_ick_battle`, `cd_ick_storm`, `cd_ick_doubt`, `cd_ick_region`, `cd_mira_checkin`, `rumor_mill_performers`, `rumor_mill_road_taxes`, `rumor_mill_barn_fire`, `rumor_mill_dakla_bohr`, `traveler_news_performers`, `traveler_news_road_taxes`, `traveler_news_barn_fire`, `traveler_news_dakla_bohr`, `detour_marsh_abbey`, `detour_haunted_ford`, `saga_courier_2`, `saga_lights_2`, `saga_bell_1`, `wounded_stranger_3`, `rex_the_dog_2` |
| Dain | 11 | `dain_recruitment`, `cd_dain_checkin`, `cd_dain_battle`, `cd_dain_storm`, `cd_dain_doubt`, `cd_dain_region`, `dain_quest_deserter_1`, `dain_quest_deserter_2`, `dain_quest_heirloom_found`, `dain_quest_heirloom_fail`, `dain_quest_deserter_defeat` |
| Lefty | 10 | `lefty_recruitment`, `cd_lefty_checkin`, `cd_lefty_battle`, `cd_lefty_storm`, `cd_lefty_doubt`, `cd_lefty_region`, `lefty_quest_partner_1`, `lefty_quest_partner_2`, `lefty_quest_map_found`, `lefty_quest_map_fail` |
| Emmy | 8 | `cd_emmy_checkin`, `cd_emmy_battle`, `cd_emmy_storm`, `cd_emmy_doubt`, `cd_emmy_region`, `emmy_quest_herb_found`, `emmy_quest_child_1`, `emmy_quest_child_found` |
| Merchant | 8 | `wounded_stranger`, `merchant_road_01`, `merchant_road_02`, `merchant_road_03`, `merchant_road_04`, `merchant_road_05`, `saga_courier_1`, `wounded_stranger_2` |
| Glubglub | 5 | `cd_glubglub_checkin`, `cd_glubglub_battle`, `cd_glubglub_storm`, `cd_glubglub_doubt`, `cd_glubglub_region` |
| Ivan | 5 | `cd_ivan_checkin`, `cd_ivan_battle`, `cd_ivan_storm`, `cd_ivan_doubt`, `cd_ivan_region` |
| Jenn | 5 | `cd_jenn_checkin`, `cd_jenn_battle`, `cd_jenn_storm`, `cd_jenn_doubt`, `cd_jenn_region` |
| Joe | 5 | `cd_joe_checkin`, `cd_joe_battle`, `cd_joe_storm`, `cd_joe_doubt`, `cd_joe_region` |
| Mira | 5 | `cd_mira_checkin`, `cd_mira_battle`, `cd_mira_storm`, `cd_mira_doubt`, `cd_mira_region` |
| Scarface | 5 | `cd_scarface_checkin`, `cd_scarface_battle`, `cd_scarface_storm`, `cd_scarface_doubt`, `cd_scarface_region` |
| Velma | 5 | `cd_velma_checkin`, `cd_velma_battle`, `cd_velma_storm`, `cd_velma_doubt`, `cd_velma_region` |
| Bard | 4 | `bard_road_01`, `bard_road_02`, `bard_road_03`, `bard_road_04` |
| Child | 3 | `child_road_01`, `child_road_02`, `child_road_03` |
| Deserter | 3 | `deserter_road_01`, `deserter_road_02`, `deserter_road_03` |
| Guard | 3 | `guard_road_01`, `guard_road_02`, `guard_road_03` |
| Hermit | 3 | `hermit_road_01`, `hermit_road_02`, `hermit_road_03` |
| Kanlin | 3 | `sk_kanlin_region`, `sk_kanlin_reputation`, `sk_kanlin_greeting` |
| Noble | 3 | `noble_road_01`, `noble_road_02`, `noble_road_03` |
| Pilgrim | 3 | `pilgrim_road_01`, `pilgrim_road_02`, `pilgrim_road_03` |
| Refugee | 3 | `refugee_road_01`, `refugee_road_02`, `refugee_road_03` |
| Scout | 3 | `scout_road_01`, `scout_road_02`, `scout_road_03` |
| Soldier | 3 | `soldier_road_01`, `soldier_road_02`, `soldier_road_03` |
| The Dockside Trader | 3 | `sk_okuna_region`, `sk_okuna_reputation`, `sk_okuna_greeting` |
| The Kita Emporium | 3 | `sk_kita_region`, `sk_kita_reputation`, `sk_kita_greeting` |
| The Lahonis Market | 3 | `sk_lahonis_region`, `sk_lahonis_reputation`, `sk_lahonis_greeting` |
| The Nabis Vaults | 3 | `sk_nabis_region`, `sk_nabis_reputation`, `sk_nabis_greeting` |
| The Sdrakam Armory | 3 | `sk_sdrakam_region`, `sk_sdrakam_reputation`, `sk_sdrakam_greeting` |
| The Village Merchant | 3 | `sk_amrik_region`, `sk_amrik_reputation`, `sk_amrik_greeting` |
| The Zilam Outfitters | 3 | `sk_zilam_region`, `sk_zilam_reputation`, `sk_zilam_greeting` |
| Wandering Healer | 3 | `healer_road_01`, `healer_road_02`, `healer_road_03` |
| Caravan Master | 2 | `caravan_road_01`, `caravan_road_03` |
| Coron | 2 | `coron_priest`, `coron_priest_2` |
| Finn | 2 | `finn_pickpocket`, `finn_pickpocket_2` |
| Griselda | 2 | `griselda_herbalist`, `griselda_herbalist_2` |
| Local | 2 | `rumor_mill_town`, `rumor_mill_performers` |
| Old Soldier | 2 | `rumor_mill_dakla_bohr`, `saga_bell_2` |
| Sylas | 2 | `sylas_collector`, `sylas_collector_2` |
| Apprentice | 1 | `npc_road_encounter_human` |
| Bandit Leader | 1 | `bandit_shakedown` |
| Brannik | 1 | `branniks_tent` |
| Caravan Guard | 1 | `caravan_road_02` |
| Clerk | 1 | `traveler_news_road_taxes` |
| Companion | 1 | `saga_lights_1` |
| Farmer | 1 | `traveler_news_barn_fire` |
| Innkeeper | 1 | `rumor_mill_road_taxes` |
| Outcast | 1 | `npc_road_encounter_outcast` |
| Performer | 1 | `traveler_news_performers` |
| Refugee Elder | 1 | `detour_refugee_trail` |
| Refugee Father | 1 | `mc_wounded_refugee` |
| Rider | 1 | `traveler_news_dakla_bohr` |
| Smuggler | 1 | `detour_smuggler_debt` |
| Stranger | 1 | `stranger_road_02` |
| Traveler | 1 | `rumor_mill_barn_fire` |

## Travel dialogues (travelDialogues.json)

| id | speakerType | speakerName | speakerArchetype | weight | repeatable | tags | conditions | text |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `npc_reputation_heroic_town_01` | npc | Passing Merchant | — | 3 | false | npc, reputation, town | minReputation=75; locationTypes=town, settlement; minLocationId=5 | If half the stories are true, maybe the east still has a chance. |
| `npc_reputation_fearful_settlement_01` | npc | Anxious Villager | — | 3 | false | npc, reputation, town | maxReputation=25; locationTypes=town, settlement; minLocationId=8 | Keep your hands where I can see them, traveler. The road already bleeds enough. |
| `npc_wilderness_warning_late_01` | npc | Gaunt Traveler | — | 2 | true | npc, wilderness, morale | minLocationId=55; locationTypes=wilderness; maxMorale=45 | If you're still heading east after all this, then either you're brave or too tired to turn around. |
| `npc_storm_town_mutter_01` | npc | Stablehand | — | 2 | true | npc, weather, town | requiredWeather=poor, severe; locationTypes=town, settlement | Bad sky for marching. Bad year for everything, really. |
| `companion_general_high_morale_01` | companion | — | — | 3 | true | companion, morale | requiredAnyCompanion=true; minMorale=80 | Feels like the road is finally giving something back. |
| `companion_general_low_morale_01` | companion | — | — | 4 | true | companion, morale | requiredAnyCompanion=true; maxMorale=35 | We've gone quiet. That's how I know this stretch is getting to everyone. |
| `companion_loyalty_frayed_mercenary_01` | companion | — | mercenary | 5 | true | companion, loyalty, mercenary | requiredAnyCompanion=true; requiredCompanionArchetype=mercenary; maxCompanionLoyalty=35; maxMorale=45 | This is the sort of march people start regretting out loud. |
| `companion_loyalty_frayed_general_01` | companion | — | — | 4 | true | companion, loyalty | requiredAnyCompanion=true; maxCompanionLoyalty=35 | Keep pushing like this and someone is going to decide the dark behind us looks friendlier than the road ahead. |
| `companion_reputation_high_warrior_01` | companion | — | warrior | 3 | true | companion, reputation, warrior | requiredAnyCompanion=true; requiredCompanionArchetype=warrior; minReputation=70 | People are standing straighter when we pass. They think we might actually finish this. |
| `companion_reputation_low_rogue_01` | companion | — | rogue | 3 | true | companion, reputation, rogue | requiredAnyCompanion=true; requiredCompanionArchetype=rogue; maxReputation=30 | Useful look, that fear. Unpleasant. Useful. |
| `companion_bard_high_morale_01` | companion | — | bard | 3 | true | companion, bard, morale | requiredAnyCompanion=true; requiredCompanionArchetype=bard; minMorale=75 | Give me another mile like this and I can make the whole march rhyme. |
| `companion_bard_low_morale_01` | companion | — | bard | 3 | true | companion, bard, morale | requiredAnyCompanion=true; requiredCompanionArchetype=bard; maxMorale=40 | I had a better line for this morning. I think the mud swallowed it. |
| `companion_healer_high_rep_01` | companion | — | healer | 3 | true | companion, healer, reputation | requiredAnyCompanion=true; requiredCompanionArchetype=healer; minReputation=65; locationTypes=town, settlement | People keep offering directions instead of excuses. That's new. |
| `companion_scout_wilderness_01` | companion | — | scout | 2 | true | companion, scout, wilderness | requiredAnyCompanion=true; requiredCompanionArchetype=scout; locationTypes=wilderness; minLocationId=10 | Tracks are old. Good. I'd rather follow trouble than have it follow us. |
| `companion_sage_late_road_01` | companion | — | sage | 2 | true | companion, sage, late_game | requiredAnyCompanion=true; requiredCompanionArchetype=sage; minLocationId=45 | Every league east strips away another illusion. I suppose that is its own kind of mercy. |
| `companion_animal_high_morale_01` | companion | — | animal | 3 | true | companion, animal, morale | requiredAnyCompanion=true; requiredCompanionArchetype=animal; minMorale=70 | lets out a happy bark and runs a little ahead before circling back. |
| `companion_animal_low_morale_01` | companion | — | animal | 3 | true | companion, animal, morale | requiredAnyCompanion=true; requiredCompanionArchetype=animal; maxMorale=35 | whines softly and stays close to your heel. |
| `npc_town_performers_01` | npc | Drunk Patron | — | 2 | true | npc, town, rumor | locationTypes=town, settlement; minLocationId=8 | A drunk at the inn door is still humming a tune from the Crimson Circuit. "Best juggler I ever saw. Worst pickpocket I ever met. Same person, probably." |
| `npc_town_road_taxes_01` | npc | Angry Merchant | — | 2 | true | npc, town, rumor | locationTypes=town, settlement; minLocationId=12 | A merchant unloading crates mutters loud enough for you to hear. "War levy, they call it. I call it theft with a seal on it. Third toll increase this season." |
| `npc_town_barn_fire_01` | npc | Worried Farmer | — | 2 | true | npc, town, rumor | locationTypes=town, settlement; minLocationId=15 | A farmer at the market sniffs the air and frowns. "Smell that? Smoke from Harrow's Rest, three days east. Barn fire took half their stores. Prices'll jump by week's end." |
| `npc_town_dakla_bohr_01` | npc | Veteran at the Bar | — | 3 | true | npc, town, rumor, late_game | locationTypes=town, settlement; minLocationId=55 | An old soldier nursing ale doesn't look at you when he speaks. "Dakla Bohr. Armies gathering. You hear that name often enough, start making plans that don't involve going south." |

## Run-layout NPC slots (RunLayout.ts `npcCandidates`)

Each run picks a random subset (see world.md) of these; arc stages are assigned per npcEventId by ascending location.

| npcEventId | min loc | max loc | matching dialogue | matching event |
| --- | --- | --- | --- | --- |
| `coron_priest` | 15 | 30 | yes | no |
| `coron_priest` | 40 | 55 | yes | no |
| `coron_priest` | 75 | 90 | yes | no |
| `finn_pickpocket` | 35 | 50 | yes | no |
| `finn_pickpocket` | 55 | 70 | yes | no |
| `finn_pickpocket` | 80 | 95 | yes | no |
| `sylas_collector` | 45 | 60 | yes | no |
| `sylas_collector` | 65 | 80 | yes | no |
| `sylas_collector` | 95 | 110 | yes | no |
| `griselda_herbalist` | 70 | 85 | yes | no |
| `griselda_herbalist` | 85 | 100 | yes | no |
| `griselda_herbalist` | 100 | 115 | yes | no |
| `rex_the_dog` | 2 | 10 | yes | no |
| `rex_the_dog` | 10 | 20 | yes | no |
| `rex_the_dog` | 20 | 30 | yes | no |
| `wounded_stranger` | 10 | 25 | yes | yes |
| `wounded_stranger` | 30 | 45 | yes | yes |
| `wounded_stranger` | 50 | 65 | yes | yes |
