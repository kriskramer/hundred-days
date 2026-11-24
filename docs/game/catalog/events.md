# Events

38 events. Types: weather_change 3, resource_find 3, resource_loss 3, morale_shift 3, boss_encounter 4, combat 2, dialogue 12, moral_choice 2, npc_encounter 6. Generated from `events.json`.

## Event table

| id | name | type | resolution | handler | conditions | passive outcome | repeatable | tags | pools |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `weather_storm_rolls_in` | Storm Rolls In | weather_change | passive | — | probability=0.15; forbiddenStatusEffects=in_storm | weatherOverride=severe; statusEffectsAdded=in_storm; narrativeText=The storm settles in. Movement will be slow and dangerous today. | true | weather, danger | town |
| `weather_clears` | Skies Clear | weather_change | passive | — | probability=0.5; requiredStatusEffects=in_storm | weatherOverride=good; statusEffectsRemoved=in_storm; narrativeText=The storm passes. The road ahead looks clear. | true | weather, positive | — |
| `weather_ideal` | Perfect Travelling Weather | weather_change | passive | — | probability=0.08; forbiddenStatusEffects=in_storm | weatherOverride=ideal; resourceDelta=morale=3; narrativeText=The weather is perfect. The party moves with unusual spirit. | true | weather, positive | — |
| `find_abandoned_camp` | Abandoned Camp | resource_find | passive | — | probability=0.12; locationTypes=wilderness; maxDay=85 | resourceDelta=food=3; gold=5; narrativeText=You rifle through the camp and find some dried provisions and a small purse. | true | wilderness, resource, positive | wilderness |
| `find_hidden_stash` | Hidden Stash | resource_find | passive | — | probability=0.06; minLocationId=20 | resourceDelta=gold=15; narrativeText=A tidy sum of gold, wrapped in oilskin. Someone's rainy day fund — now yours. | true | resource, positive, rare | — |
| `forage_roadside` | Roadside Foraging | resource_find | passive | — | probability=0.18; requiredWeather=good, ideal; locationTypes=wilderness | resourceDelta=food=2; narrativeText=You pick as you walk, arriving at camp with a welcome handful of food. | true | wilderness, resource, food, positive | wilderness |
| `food_spoils` | Supplies Spoil | resource_loss | passive | — | probability=0.1; minFood=4; requiredWeather=poor, severe | resourceDelta=food=-2; narrativeText=You open your pack to find half your food has gone bad. A bitter loss. | true | resource, danger, food | wilderness |
| `toll_road` | Toll Road | resource_loss | passive | — | probability=0.08; locationTypes=wilderness, town; maxLocationId=60 | resourceDelta=gold=-8; narrativeText=You pay the toll and cross. An unwelcome but unavoidable expense. | true | gold, resource, neutral | town |
| `pickpocket` | Pickpocketed | resource_loss | passive | — | probability=0.07; locationTypes=town; minLocationId=10 | resourceDelta=gold=-10; narrativeText=You reach for your gold and find far less than you left with. Someone had nimble fingers. | true | gold, town, danger | town |
| `inspiring_vista` | Inspiring Vista | morale_shift | passive | — | probability=0.1; locationTypes=wilderness; requiredWeather=good, ideal | resourceDelta=morale=10; narrativeText=For a moment, the weight of the quest lifts. You feel equal to the challenge ahead. | true | morale, positive, wilderness | wilderness |
| `bad_dream` | Troubled Sleep | morale_shift | passive | — | probability=0.08; minDay=30 | resourceDelta=morale=-8; statusEffectsAdded=fatigued; narrativeText=You wake unrested, the nightmare clinging to you. The road feels longer today. | true | morale, danger, status | wilderness, town, dungeon |
| `dread_milestone` | The Clock Ticks | morale_shift | passive | — | probability=0.25; minDay=70 | resourceDelta=morale=-5; narrativeText=The days are running short. Every hour feels stolen. | true | morale, dread | — |
| `boss_orc_warchief` | The Orc Warchief | boss_encounter | interactive | combat_handler | probability=1; minLocationId=32 | null | false | boss, combat | — |
| `boss_lich_of_vorishy` | The Lich of Vorishy | boss_encounter | interactive | combat_handler | probability=1; minLocationId=65 | null | false | boss, combat | — |
| `boss_white_horseman` | The White Horseman | boss_encounter | interactive | combat_handler | probability=1; minLocationId=93 | null | false | boss, combat | — |
| `boss_dread_sovereign` | Roachak | boss_encounter | interactive | combat_handler | probability=1; minLocationId=125 | null | false | boss, combat | — |
| `bandit_ambush` | Bandit Ambush | combat | interactive | combat_handler | probability=0.1; locationTypes=wilderness; minLocationId=6; minDay=3 | null | true | combat, wilderness, danger, bandit | wilderness, dungeon |
| `wolf_attack` | Wolf Pack | combat | interactive | combat_handler | probability=0.085; locationTypes=wilderness; minLocationId=10 | null | true | combat, wilderness, wolves | wilderness, dungeon |
| `wounded_stranger` | Someone Needs Help | dialogue | interactive | dialogue_handler | probability=1; minLocationId=10; maxLocationId=80 | null | false | dialogue, story | — |
| `mc_wounded_refugee` | A Family on the Road | moral_choice | interactive | dialogue_handler | probability=1; minLocationId=15; maxLocationId=105 | null | false | dialogue, moral_choice, story | — |
| `mc_burning_barn` | Smoke on the Horizon | moral_choice | interactive | dialogue_handler | probability=1; minLocationId=25; maxLocationId=115 | null | false | dialogue, moral_choice, story, danger | — |
| `npc_road_encounter_human` | A Fellow Traveler | npc_encounter | interactive | dialogue_handler | probability=0.05; locationTypes=wilderness | null | true | dialogue, npc_encounter, flavor | wilderness |
| `npc_road_encounter_outcast` | A Solitary Figure | npc_encounter | interactive | dialogue_handler | probability=0.04; locationTypes=wilderness | null | true | dialogue, npc_encounter, flavor | wilderness |
| `rumor_mill_town` | Tavern Talk | dialogue | interactive | dialogue_handler | probability=0.12; locationTypes=town | null | true | dialogue, town, rumor | town |
| `rumor_mill_performers` | Tavern Talk | dialogue | interactive | dialogue_handler | probability=0.1; locationTypes=town | null | true | dialogue, town, rumor | town |
| `rumor_mill_road_taxes` | Tavern Talk | dialogue | interactive | dialogue_handler | probability=0.1; locationTypes=town | null | true | dialogue, town, rumor | town |
| `rumor_mill_barn_fire` | Tavern Talk | dialogue | interactive | dialogue_handler | probability=0.1; locationTypes=town | null | true | dialogue, town, rumor | town |
| `rumor_mill_dakla_bohr` | Tavern Talk | dialogue | interactive | dialogue_handler | probability=0.1; locationTypes=town; minLocationId=55 | null | true | dialogue, town, rumor | town |
| `traveler_news_performers` | A Fellow Traveler | npc_encounter | interactive | dialogue_handler | probability=0.04; locationTypes=wilderness | null | true | dialogue, npc_encounter, flavor | wilderness |
| `traveler_news_road_taxes` | A Fellow Traveler | npc_encounter | interactive | dialogue_handler | probability=0.04; locationTypes=wilderness | null | true | dialogue, npc_encounter, flavor | wilderness |
| `traveler_news_barn_fire` | A Fellow Traveler | npc_encounter | interactive | dialogue_handler | probability=0.04; locationTypes=wilderness | null | true | dialogue, npc_encounter, flavor | wilderness |
| `traveler_news_dakla_bohr` | A Fellow Traveler | npc_encounter | interactive | dialogue_handler | probability=0.04; locationTypes=wilderness; minLocationId=60 | null | true | dialogue, npc_encounter, flavor | wilderness |
| `saga_courier_1` | Missing Courier | dialogue | interactive | dialogue_handler | probability=1; minLocationId=12; maxLocationId=28 | null | false | dialogue, saga | — |
| `saga_courier_2` | Courier's Satchel | dialogue | interactive | dialogue_handler | probability=1; minLocationId=35; maxLocationId=55; requiredFlag=saga_courier_1_done | null | false | dialogue, saga | — |
| `saga_lights_1` | Strange Lights | dialogue | interactive | dialogue_handler | probability=1; minLocationId=50; maxLocationId=70 | null | false | dialogue, saga | — |
| `saga_lights_2` | Lights Return | dialogue | interactive | dialogue_handler | probability=1; minLocationId=75; maxLocationId=95; requiredFlag=saga_lights_1_done | null | false | dialogue, saga | — |
| `saga_bell_1` | Broken Bell | dialogue | interactive | dialogue_handler | probability=1; minLocationId=20; maxLocationId=40 | null | false | dialogue, saga | — |
| `saga_bell_2` | Bell's Origin | dialogue | interactive | dialogue_handler | probability=1; minLocationId=60; maxLocationId=80; requiredFlag=saga_bell_1_done | null | false | dialogue, saga | — |

## Descriptions

- `weather_storm_rolls_in` — Dark clouds gather and a cold rain begins to fall.
- `weather_clears` — The clouds part and warm sunlight breaks through.
- `weather_ideal` — A rare day of clear skies and good road.
- `find_abandoned_camp` — You stumble upon an abandoned campsite.
- `find_hidden_stash` — A loose stone catches your eye.
- `forage_roadside` — The hedgerows are thick with berries.
- `food_spoils` — The heat and damp have gotten to your provisions.
- `toll_road` — A bridge keeper demands a toll.
- `pickpocket` — A jostling crowd and a light hand.
- `inspiring_vista` — You crest a hill and the view takes your breath away.
- `bad_dream` — Dark dreams leave you shaken come morning.
- `dread_milestone` — The deadline presses.
- `boss_orc_warchief` — The warlord who holds Samson's Bridge.
- `boss_lich_of_vorishy` — An ancient sorcerer who refused death.
- `boss_white_horseman` — One of Roachak's heralds. It has been following you.
- `boss_dread_sovereign` — The final confrontation at the Inner Castle.
- `bandit_ambush` — Armed figures step out from the treeline.
- `wolf_attack` — Yellow eyes in the dark. Then more yellow eyes.
- `wounded_stranger` — A figure is slumped at the side of the road.
- `mc_wounded_refugee` — A frightened family huddles beside a broken-down cart.
- `mc_burning_barn` — A barn near the road is engulfed in flame.
- `npc_road_encounter_human` — Someone is walking the same road as you.
- `npc_road_encounter_outcast` — Someone sits alone at the roadside, away from the path.
- `rumor_mill_town` — Locals are talking about something up ahead.
- `rumor_mill_performers` — Locals are still buzzing about a traveling troupe.
- `rumor_mill_road_taxes` — Patrons are arguing about new road levies.
- `rumor_mill_barn_fire` — A traveler reeks of smoke and bad news.
- `rumor_mill_dakla_bohr` — An old soldier mutters about Dakla Bohr.
- `traveler_news_performers` — A performer hurries past with news from the road.
- `traveler_news_road_taxes` — A toll clerk rests by the roadside with sealed notices.
- `traveler_news_barn_fire` — A soot-stained farmer trudges west with grim news.
- `traveler_news_dakla_bohr` — A dispatch rider pauses with news of the gathering battle.
- `saga_courier_1` — A merchant speaks of a courier who never arrived.
- `saga_courier_2` — Something glints in a roadside ditch.
- `saga_lights_1` — Pale lights drift above the marsh.
- `saga_lights_2` — The marsh lights appear again — closer.
- `saga_bell_1` — A cracked bell hangs from a dead tree.
- `saga_bell_2` — An old soldier recognizes the bell's crest.

## Event pools by location type (eventPoolsByType)

### wilderness (13)

- `bandit_ambush` — Bandit Ambush
- `wolf_attack` — Wolf Pack
- `find_abandoned_camp` — Abandoned Camp
- `forage_roadside` — Roadside Foraging
- `food_spoils` — Supplies Spoil
- `inspiring_vista` — Inspiring Vista
- `bad_dream` — Troubled Sleep
- `npc_road_encounter_human` — A Fellow Traveler
- `npc_road_encounter_outcast` — A Solitary Figure
- `traveler_news_performers` — A Fellow Traveler
- `traveler_news_road_taxes` — A Fellow Traveler
- `traveler_news_barn_fire` — A Fellow Traveler
- `traveler_news_dakla_bohr` — A Fellow Traveler

### town (9)

- `pickpocket` — Pickpocketed
- `toll_road` — Toll Road
- `weather_storm_rolls_in` — Storm Rolls In
- `bad_dream` — Troubled Sleep
- `rumor_mill_town` — Tavern Talk
- `rumor_mill_performers` — Tavern Talk
- `rumor_mill_road_taxes` — Tavern Talk
- `rumor_mill_barn_fire` — Tavern Talk
- `rumor_mill_dakla_bohr` — Tavern Talk

### dungeon (3)

- `bandit_ambush` — Bandit Ambush
- `wolf_attack` — Wolf Pack
- `bad_dream` — Troubled Sleep
