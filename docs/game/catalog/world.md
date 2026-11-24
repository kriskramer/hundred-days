# World

Regions, boss checkpoints, shortcuts, detours, saga threads, quest premises, run-layout generation and config. Generated from `locations.json`, `config.json`, `shortcutScenarios.json`, `questPremises.json`, `src/engine/bosses.ts`, `src/engine/RunLayout.ts`.

## Regions

| region | location range | danger | locations | description |
| --- | --- | --- | --- | --- |
| Senin Valley | 1-9 | 1 | 9 | The familiar territory around the port city of Okuna. Relatively safe, with towns and farmland. |
| Qanisi Borderlands | 10-18 | 3 | 9 | The edge of Johloran control. Bandits and wild animals grow bolder here. |
| Qanisi Territory | 19-27 | 4 | 9 | Foreign lands with their own customs. Qanisi warriors patrol and the road grows dangerous. |
| Eastern Wilds | 28-45 | 5 | 18 | Lawless country where goblins, orcs, and outlaws hold sway. Civilization is a memory. |
| The Midlands | 46-65 | 6 | 20 | Wraiths begin to appear. The influence of Roachak is felt here for the first time. |
| The Dark Reaches | 66-85 | 8 | 20 | Ogres, zombies, and thralls roam freely. Few living souls remain in this blasted territory. |
| Edge of the Known World | 86-100 | 8 | 15 | The last scraps of civilization before the Blasted Lands. The White Horseman haunts these roads. |
| Colrandrir Mountains | 101-106 | 9 | 6 | A brutal mountain crossing before the final descent into darkness. |
| The Blasted Lands | 107-125 | 10 | 19 | Roachak's domain. Every step is contested. The final confrontation awaits. |

## Boss checkpoints (bosses.ts BOSS_EVENT_MAP)

| location | event id | event exists | event name | location bossLevel | hasBossFight | boss enemy def |
| --- | --- | --- | --- | --- | --- | --- |
| #32 Samson's Bridge | `boss_orc_warchief` | yes | The Orc Warchief | 3 | true | `orc_warchief` (The Orc Warchief) |
| #65 Vorishy's Bane | `boss_lich_of_vorishy` | yes | The Lich of Vorishy | 6 | true | `lich_of_vorishy` (The Lich of Vorishy) |
| #93 Black Honor Haunt | `boss_white_horseman` | yes | The White Horseman | 8 | true | `white_horseman` (The White Horseman) |
| #125 Inner Castle | `boss_dread_sovereign` | yes | Roachak | 10 | true | `dread_sovereign` (Roachak) |

RunLayout.ts `bossLocs` (elite-spawn exclusions): 32, 65, 93, 125

Boss enemy definitions (isBoss): `white_horseman`, `orc_warchief`, `lich_of_vorishy`, `dread_sovereign`

## Config (config.json)

```json
{
  "xpThresholds": [
    0,
    30,
    75,
    140,
    230,
    350,
    500,
    680,
    900,
    1200
  ],
  "startingResources": {
    "food": 8,
    "gold": 25,
    "health": 100,
    "maxInventorySlots": 8
  },
  "bossPowerThreshold": 180,
  "bossPowerIdeal": 240,
  "levelUpChoices": [
    {
      "id": "strength",
      "label": "Strength",
      "stat": "attack",
      "bonus": 3
    },
    {
      "id": "endurance",
      "label": "Endurance",
      "stat": "defense",
      "bonus": 3
    },
    {
      "id": "agility",
      "label": "Agility",
      "stat": "speed",
      "bonus": 3
    },
    {
      "id": "leadership",
      "label": "Leadership",
      "stat": "leadership",
      "bonus": 2
    },
    {
      "id": "vitality",
      "label": "Vitality",
      "stat": "maxHealth",
      "bonus": 15
    },
    {
      "id": "fortune",
      "label": "Fortune",
      "stat": "luck",
      "bonus": 5
    },
    {
      "id": "resilience",
      "label": "Resilience",
      "stat": "defense",
      "bonus": 2
    }
  ]
}
```

XP thresholds (level 1..10): 0, 30, 75, 140, 230, 350, 500, 680, 900, 1200

| id | label | stat | bonus |
| --- | --- | --- | --- |
| strength | Strength | attack | 3 |
| endurance | Endurance | defense | 3 |
| agility | Agility | speed | 3 |
| leadership | Leadership | leadership | 2 |
| vitality | Vitality | maxHealth | 15 |
| fortune | Fortune | luck | 5 |
| resilience | Resilience | defense | 2 |

## Shortcut scenarios (shortcutScenarios.json)

| id | food | morale | health | gold | used by RunLayout candidate | narrative |
| --- | --- | --- | --- | --- | --- | --- |
| `smugglers_pass` | 1 | -2 | — | — | 28->34 | The smuggler's pass is narrow and reeking of old smoke. Someone left a cache of rations hidden in a crevice — payment for silence, perhaps. |
| `shadowy_caves` | — | 8 | — | — | 96->102 | The caves swallow sound. Halfway through, you stumble on a shrine to a forgotten road-god. You leave an offering and feel oddly steadier. |
| `castle_moat_tunnel` | — | -5 | -5 | — | 104->110 | The moat tunnel drips with cold water. Bandits had the same idea — you slip past their sleeping sentry with your heart in your throat. |
| `12_16` | — | 3 | — | — | 12->16 | The hidden forest path is overgrown but passable. Birds scatter as you pass — a good omen, your companions say. |
| `28_34` | — | -2 | — | — | none | The smuggler's pass lives up to its name. Fresh wagon tracks suggest you are not the only ones in a hurry. |
| `96_102` | — | 4 | — | 5 | none | The shadowy caves echo with distant dripping. Something glints in the mud — a lucky coin, dropped by a prior traveler. |
| `104_110` | — | -3 | — | — | none | The castle moat tunnel smells of rust and rot. You emerge shaken but unscathed. |

## Shortcut candidates (RunLayout.ts)

| from | to | label | perception threshold | scenarioId | scenario defined |
| --- | --- | --- | --- | --- | --- |
| #12 Archer's Bend | #16 Sapphire Lake | The Hidden Forest Path | 4 | 12_16 | yes |
| #28 Ninka Outpost | #34 Efren's Fall | The Old Smuggler's Pass | 5 | smugglers_pass | yes |
| #40 Highforge | #46 ? | The Rocky Ravine Bypass | 6 | 40_46 | NO |
| #48 Korarawan | #54 Krulh Plateau | The Abandoned Mine Shaft | 5 | 48_54 | NO |
| #60 Ormwor's Peak | #64 Yichesny | The River Forging Shallows | 4 | 60_64 | NO |
| #68 Kaduvar Pass | #74 Innis Koag | The Overgrown Deer Trail | 6 | 68_74 | NO |
| #80 Deserter's Bane | #86 Dirid's Vines | The Forgotten Mountain Pass | 7 | 80_86 | NO |
| #88 Chasaya Creek | #92 Shishy's Tavern | The Whispering Woods Cut | 5 | 88_92 | NO |
| #96 Vesbelo Greens | #102 Aerinoth Hills | The Shadowy Caves Shortcut | 7 | shadowy_caves | yes |
| #104 Colrandrir Cliffs | #110 Fields of Woe | The Castle Moat Tunnel | 8 | castle_moat_tunnel | yes |
| #18 Rocqurk Pass | #24 Ivarna | The Sunken Meadow Shortcut | 4 | 18_24 | NO |
| #76 Ashga's Crypt | #82 Olden's Forge | The High Cliff Ledge | 6 | 76_82 | NO |

## Detour candidates (RunLayout.ts)

| threadId | label | fork | rejoin | dialogue | storyFlag | morale | food | rumor |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| refugee_trail | Refugee Trail | #22 Marblerock | #25 Athni's House | `detour_refugee_trail` | detour_refugee_trail | 5 | -1 | They say a side path near location 22 leads through a refugee camp — slower, but safer. |
| marsh_abbey | Abbey Ruins | #45 Jangas Field | #48 Korarawan | `detour_marsh_abbey` | detour_marsh_abbey | 8 | — | Pilgrims speak of abbey ruins off the road near location 45. |
| smuggler_debt | Smuggler's Cut | #72 Path to Innis Koag | #75 City of the Dead | `detour_smuggler_debt` | detour_smuggler_debt | -3 | 1 | A smuggler's cut bypasses the ridge near location 72 — if you dare. |
| haunted_ford | Haunted Ford | #88 Chasaya Creek | #91 Kayler's Hideaway | `detour_haunted_ford` | detour_haunted_ford | -5 | — | Locals avoid the ford near location 88. Some travelers swear by it. |

## Saga threads (RunLayout.ts)

### The Missing Courier (`missing_courier`)

| beat event | min loc | max loc | requiredFlag | forbiddenFlag | event exists |
| --- | --- | --- | --- | --- | --- |
| `saga_courier_1` | 12 | 28 | — | — | yes |
| `saga_courier_2` | 35 | 55 | saga_courier_1_done | — | yes |

### Strange Lights (`strange_lights`)

| beat event | min loc | max loc | requiredFlag | forbiddenFlag | event exists |
| --- | --- | --- | --- | --- | --- |
| `saga_lights_1` | 50 | 70 | — | — | yes |
| `saga_lights_2` | 75 | 95 | saga_lights_1_done | — | yes |

### The Broken Bell (`broken_bell`)

| beat event | min loc | max loc | requiredFlag | forbiddenFlag | event exists |
| --- | --- | --- | --- | --- | --- |
| `saga_bell_1` | 20 | 40 | — | — | yes |
| `saga_bell_2` | 60 | 80 | saga_bell_1_done | — | yes |

## Quest premises (questPremises.json)

### The Council's Letter (`council_letter`)

- Hook: The Okuna council seeks a courier for a sealed letter east — proof of mandate, and a target on your back.
- Rumor: The council's seal weighs heavier than your pack.
- Epilogue (complete): The council's letter reached its destination — and your name rode with it.

### Refugee Escort (`refugee_escort`)

- Hook: A family of refugees beg for an escort to the eastern garrison before the roads close.
- Rumor: Their prayers follow you eastward.
- Epilogue (complete): The refugees reached the garrison because you stayed on the road with them.

### Okuna Debt (`debt_collector`)

- Hook: A moneylender in Okuna reminds you: gold borrowed here must be repaid in Vorishy — with interest, if Roachak's shadow doesn't claim you first.
- Rumor: Every day on the road is a day closer to ruin or redemption.
- Epilogue (complete): You settled your debt in Vorishy — one worry fewer before Roachak.

### The Missing Rider (`lost_sibling`)

- Hook: Word on the road says your sibling rode east six months ago and never returned. Someone may know more along the way.
- Rumor: You tell yourself you are not chasing a ghost.
- Epilogue (complete): You found what became of your sibling — not the answer you hoped for, but an answer.

### Witness to the Fall (`penitent_pilgrim`)

- Hook: The priesthood offers absolution to any pilgrim who reaches Roachak and witnesses the sorcerer's fall — or dies trying.
- Rumor: Penance wears the shape of a hundred days.
- Epilogue (complete): The priesthood recorded your witness — penance earned on the hundredth mile.

### The Hidden Relic (`mercenary_contract`)

- Hook: A merchant consortium in Okuna pays well for escort work — a relic bound for Vorishy before the hundredth day.
- Rumor: The relic is hidden. The contract is not.
- Epilogue (complete): The relic reached Vorishy under your guard — and the consortium paid every coin promised.

### Roadside Oath (`village_hero`)

- Hook: After bandits burned your village, you swore to warn every traveler on this road — but the miles ahead will test that vow.
- Rumor: They called you fool. You called it duty.
- Epilogue (complete): Travelers along the road still speak of the fool who kept their oath.

### Forbidden Texts (`scholar_mission`)

- Hook: A scholar in Okuna believes texts in Roachak's vault could save or damn the world — and wants proof brought back.
- Rumor: The scholar's curiosity may outlive the scholar.
- Epilogue (complete): You brought back what the scholar sought — knowledge Roachak would rather have kept buried.

## Run layout generation rules (parsed from RunLayout.ts)

Formula lines found in `generateRunLayout` (rng-based counts):

- `numNpcSlots = 5 + Math.floor(rng() * 3)`
- `numMerchants = 3 + Math.floor(rng() * 2)`
- `activeShortcuts = shuffledShortcuts.slice(0, 3)`
- `activeDetours = shuffledDetours.slice(0, 2 + Math.floor(rng() * 2))`
- `sagaThreads = shuffledSaga.slice(0, 2)`
- `numElites = 6 + Math.floor(rng() * 3)`

Location scans: 10-120 (merchants/elites, in source order) and 15-110. Merchant candidates exclude permanent shop locations (1, 4, 6, 9, 19, 27, 35, 100); elite candidates additionally exclude roaming merchant and boss locations.

NPC slot candidates (see npcs.md) are shuffled and the first N taken; each npcEventId gets arc stages 1..k by ascending location.

Elite enemy name pool: Giant Spiders, Wild Dogs, Bandits, Wolves, Qanisi Warrior, Goblins, Orcs, Ogres, Wraiths, Zombies, Thralls

Roaming merchant archetypes: roadside-provisions, battlefield-surplus, pilgrim-curios, shadow-peddler (stock in shops.md).
