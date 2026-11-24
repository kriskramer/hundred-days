# Enemies and Bosses

17 definitions (4 bosses, 13 regular). Generated from `enemies.json`, `locations.json`, `items.json`, `bosses.ts`.

## Overview

| id | name | boss | HP | ATK | DEF | SPD | behavior | minLoc | scale | phys.res | morale on sight | XP | gold | food | flags | tags |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `small_rats` | Small Rats | — | 8 | 3 | 1 | 6 | pack | 1 | 1 | 0 | 0 | 5 | 0 | 0 | no-negotiate | beast |
| `giant_spiders` | Giant Spiders | — | 14 | 5 | 2 | 8 | opportunist | 1 | 1.05 | 0 | 2 | 8 | 0 | 0 | no-negotiate | beast |
| `wild_dogs` | Wild Dogs | — | 12 | 6 | 2 | 7 | pack | 3 | 1.1 | 0 | 0 | 8 | 0 | 2 | no-negotiate | beast |
| `bandits` | Bandits | — | 22 | 8 | 4 | 5 | opportunist | 6 | 1.15 | 0 | 3 | 18 | 10 | 1 | — | humanoid |
| `wolves` | Wolves | — | 20 | 9 | 3 | 9 | pack | 10 | 1.15 | 0 | 2 | 20 | 0 | 3 | no-negotiate | beast |
| `qanisi_warrior` | Qanisi Warrior | — | 28 | 10 | 6 | 6 | defensive | 13 | 1.2 | 0 | 0 | 22 | 8 | 0 | — | humanoid |
| `goblins` | Goblins | — | 16 | 7 | 3 | 8 | pack | 21 | 1.2 | 0 | 0 | 16 | 5 | 0 | — | humanoid |
| `orcs` | Orcs | — | 40 | 14 | 8 | 4 | aggressive | 32 | 1.25 | 0 | 5 | 28 | 12 | 0 | — | humanoid |
| `ogres` | Ogres | — | 60 | 18 | 10 | 3 | aggressive | 62 | 1.3 | 0 | 8 | 38 | 5 | 0 | no-negotiate | giant |
| `wraiths` | Wraiths | — | 35 | 12 | 6 | 7 | spectral | 46 | 1.25 | 0.4 | 10 | 35 | 0 | 0 | no-negotiate | undead, spectral |
| `zombies` | Zombies | — | 45 | 11 | 5 | 2 | undead | 67 | 1.2 | 0.2 | 8 | 30 | 0 | 0 | no-negotiate | undead |
| `thralls` | Thralls | — | 50 | 16 | 12 | 5 | aggressive | 79 | 1.3 | 0 | 6 | 40 | 15 | 2 | no-negotiate | humanoid |
| `white_horseman` | The White Horseman | yes | 80 | 22 | 15 | 8 | spectral | 93 | 1.2 | 0.5 | 15 | 55 | 0 | 0 | no-negotiate | undead, spectral |
| `orc_warchief` | The Orc Warchief | yes | 120 | 13 | 8 | 5 | aggressive | 32 | 1 | 0 | 6 | 50 | 20 | 3 | no-negotiate, fixedStats | humanoid |
| `lich_of_vorishy` | The Lich of Vorishy | yes | 90 | 20 | 12 | 6 | spectral | 65 | 1 | 0.4 | 12 | 70 | 0 | 0 | no-negotiate | undead, spectral |
| `dread_sovereign` | Roachak | yes | 200 | 28 | 16 | 7 | aggressive | 125 | 1 | 0.25 | 25 | 500 | 0 | 0 | no-negotiate, no-flee | giant, undead |
| `deserter_soldier` | Deserter Soldier | — | 28 | 9 | 4 | 7 | aggressive | 30 | 1.1 | 0.1 | 0 | 25 | 8 | 0 | — | humanoid, quest_boss |

## Detail

### Small Rats (`small_rats`)

> A skittering swarm — more nuisance than threat.

- Stats: HP 8, ATK 3, DEF 1, SPD 6; scaleFactor 1; physicalResistance 0
- Behavior: pack; minLocationId 1; moraleDamageOnSight 0
- Immunities: negotiate=true, flee=false; fixedStats=unset
- Pack call: spawn none, max per combat none
- Rewards: 5 XP, 0 gold, 0 food
- Boss loot: —
- Item drops (items.dropSources): —
- Tags: beast
- Abilities:
  - Swarm (`swarm`): p=0.3, damage x1.2, effect stun
- Spawns at (5 locations): aggro 0%: 1, 4, 9 | aggro 10%: 2 | aggro 30%: 5
- isCompanion mob flag set at: 2
- Encounter texts:
  - A swarm of rats boils up from a drain, teeth bared.
  - Dozens of small eyes catch the light. Then they rush.
  - The scratching under the floorboards gets louder. Then it gets closer.
- Defeat text: The rats scatter back into the dark.
- Victory text (player loses): You've been overwhelmed by rats. Embarrassing, but painful.

### Giant Spiders (`giant_spiders`)

> Fast, venomous, and disturbingly clever about ambush.

- Stats: HP 14, ATK 5, DEF 2, SPD 8; scaleFactor 1.05; physicalResistance 0
- Behavior: opportunist; minLocationId 1; moraleDamageOnSight 2
- Immunities: negotiate=true, flee=false; fixedStats=unset
- Pack call: spawn none, max per combat none
- Rewards: 8 XP, 0 gold, 0 food
- Boss loot: —
- Item drops (items.dropSources): —
- Tags: beast
- Abilities:
  - Venom Bite (`venom_bite`): p=0.35, damage x0.8, effect stun
  - Web (`web`): p=0.25, damage x0, effect stun
- Spawns at (3 locations): aggro 0%: 1, 4, 9
- Eligible as per-run elite spawn (RunLayout enemyTypes, matched by name)
- Encounter texts:
  - Something large drops from the branches above you.
  - You walk through a web. The shaking brings its owner.
  - Eight eyes open in the darkness ahead. They don't blink.
- Defeat text: The spider curls and goes still.
- Victory text (player loses): The venom does its work before you can find help.

### Wild Dogs (`wild_dogs`)

> Feral and hungry. They travel in packs.

- Stats: HP 12, ATK 6, DEF 2, SPD 7; scaleFactor 1.1; physicalResistance 0
- Behavior: pack; minLocationId 3; moraleDamageOnSight 0
- Immunities: negotiate=true, flee=false; fixedStats=unset
- Pack call: spawn Wild Dogs (`wild_dogs`), max per combat 1
- Rewards: 8 XP, 0 gold, 2 food
- Boss loot: —
- Item drops (items.dropSources): Hunter's Jerky (`hunters_jerky`)
- Tags: beast
- Abilities:
  - Pack Surge (`pack_surge`): p=0.3, damage x1.3, effect pack_call
- Spawns at (7 locations): aggro 15%: 8 | aggro 20%: 3, 10-11, 16-17, 55
- Eligible as per-run elite spawn (RunLayout enemyTypes, matched by name)
- Encounter texts:
  - A pack of gaunt dogs circles you, growling low.
  - Something has been following you. Several somethings.
  - You hear padding paws on all sides before you see them.
- Defeat text: The pack breaks and retreats into the brush.
- Victory text (player loses): The pack brings you down through sheer numbers.

### Bandits (`bandits`)

> Desperate men with weapons and nothing to lose.

- Stats: HP 22, ATK 8, DEF 4, SPD 5; scaleFactor 1.15; physicalResistance 0
- Behavior: opportunist; minLocationId 6; moraleDamageOnSight 3
- Immunities: negotiate=false, flee=false; fixedStats=unset
- Pack call: spawn none, max per combat none
- Rewards: 18 XP, 10 gold, 1 food
- Boss loot: —
- Item drops (items.dropSources): Smoke Bomb (`smoke_bomb`), Shadow Shroud (`shadow_shroud`)
- Tags: humanoid
- Abilities:
  - Shakedown (`shakedown`): p=0.25, damage x0.5, effect steal_gold magnitude 8
  - Grab the Pack (`grab_pack`): p=0.2, damage x0.3, effect steal_food magnitude 2
  - Heavy Blow (`heavy_blow`): p=0.3, damage x1.5, effect none
- Spawns at (27 locations): aggro 10%: 6, 27, 35, 100 | aggro 15%: 10, 20, 30, 64 | aggro 20%: 7, 11, 18, 23, 29, 38, 45, 56, 70, 92 | aggro 25%: 28, 40 | aggro 30%: 12, 15, 22, 42 | aggro 35%: 13-14, 24
- Eligible as per-run elite spawn (RunLayout enemyTypes, matched by name)
- Encounter texts:
  - Armed figures step out from behind the rocks. "Toll road," one says.
  - "Empty your pockets and we let you walk." The blade makes it less optional.
  - A figure drops from the tree above. Two more step out of the brush.
  - You smell them before you see them. Then they're everywhere.
- Defeat text: The bandits cut their losses and scatter.
- Victory text (player loses): There were more of them than you counted. The road takes you.

### Wolves (`wolves`)

> Silent, coordinated, and utterly without mercy.

- Stats: HP 20, ATK 9, DEF 3, SPD 9; scaleFactor 1.15; physicalResistance 0
- Behavior: pack; minLocationId 10; moraleDamageOnSight 2
- Immunities: negotiate=true, flee=false; fixedStats=unset
- Pack call: spawn Wolves (`wolves`), max per combat 1
- Rewards: 20 XP, 0 gold, 3 food
- Boss loot: —
- Item drops (items.dropSources): Hunter's Jerky (`hunters_jerky`)
- Tags: beast
- Abilities:
  - Hamstring (`hamstring`): p=0.3, damage x0.8, effect stun
  - Howl (`howl`): p=0.2, damage x0, effect pack_call
- Spawns at (15 locations): aggro 15%: 16 | aggro 20%: 17, 20, 25, 33, 49 | aggro 25%: 21, 26, 31, 43, 45, 52-53 | aggro 30%: 29, 44
- Eligible as per-run elite spawn (RunLayout enemyTypes, matched by name)
- Encounter texts:
  - Yellow eyes in the dark. Then more yellow eyes.
  - The howl comes from your left. The pack comes from your right.
  - A wolf steps into the moonlight ahead. It is not alone.
- Defeat text: The wolves melt back into the forest.
- Victory text (player loses): The pack closes in from all sides.

### Qanisi Warrior (`qanisi_warrior`)

> A disciplined fighter from the eastern clans. Territorial, not evil.

- Stats: HP 28, ATK 10, DEF 6, SPD 6; scaleFactor 1.2; physicalResistance 0
- Behavior: defensive; minLocationId 13; moraleDamageOnSight 0
- Immunities: negotiate=false, flee=false; fixedStats=unset
- Pack call: spawn none, max per combat none
- Rewards: 22 XP, 8 gold, 0 food
- Boss loot: —
- Item drops (items.dropSources): —
- Tags: humanoid
- Abilities:
  - Shield Bash (`shield_bash`): p=0.3, damage x0.7, effect stun
  - Precision Strike (`precision_strike`): p=0.25, damage x1.6, effect none
- Spawns at (7 locations): aggro 10%: 19 | aggro 15%: 27 | aggro 20%: 13 | aggro 25%: 14 | aggro 30%: 15, 18 | aggro 35%: 28
- Eligible as per-run elite spawn (RunLayout enemyTypes, matched by name)
- Encounter texts:
  - A Qanisi warrior steps into the road, hand on weapon.
  - "This land is not yours to cross." The warrior draws.
  - The warrior emerges from the treeline. No words. Just a raised blade.
- Defeat text: The warrior steps aside and lets you pass.
- Victory text (player loses): The warrior's discipline outlasts your endurance.

### Goblins (`goblins`)

> Small, fast, annoyingly numerous.

- Stats: HP 16, ATK 7, DEF 3, SPD 8; scaleFactor 1.2; physicalResistance 0
- Behavior: pack; minLocationId 21; moraleDamageOnSight 0
- Immunities: negotiate=false, flee=false; fixedStats=unset
- Pack call: spawn Goblins (`goblins`), max per combat 1
- Rewards: 16 XP, 5 gold, 0 food
- Boss loot: —
- Item drops (items.dropSources): Smoke Bomb (`smoke_bomb`)
- Tags: humanoid
- Abilities:
  - Swarm Attack (`swarm_attack`): p=0.35, damage x1.1, effect pack_call
  - Steal Shiny (`steal_shiny`): p=0.2, damage x0, effect steal_gold magnitude 5
- Spawns at (18 locations): aggro 10%: 35 | aggro 15%: 25, 55 | aggro 20%: 21-22, 26 | aggro 25%: 23-24, 29, 32, 34, 38-39, 41 | aggro 30%: 31, 33, 36 | aggro 35%: 37
- Eligible as per-run elite spawn (RunLayout enemyTypes, matched by name)
- Encounter texts:
  - High-pitched cackling from the undergrowth. Then small shapes, rushing.
  - Something throws a rock. Then everything starts throwing rocks.
  - "Get it! Get it! Get it!" They're already on you.
- Defeat text: The goblins trip over themselves retreating, shrieking.
- Victory text (player loses): There were simply too many of them.

### Orcs (`orcs`)

> Large, organised, angry. They don't flee.

- Stats: HP 40, ATK 14, DEF 8, SPD 4; scaleFactor 1.25; physicalResistance 0
- Behavior: aggressive; minLocationId 32; moraleDamageOnSight 5
- Immunities: negotiate=false, flee=false; fixedStats=unset
- Pack call: spawn none, max per combat none
- Rewards: 28 XP, 12 gold, 0 food
- Boss loot: —
- Item drops (items.dropSources): —
- Tags: humanoid
- Abilities:
  - Brutal Strike (`brutal_strike`): p=0.3, damage x1.8, effect none
  - War Cry (`war_cry`): p=0.2, damage x0, effect terrify magnitude 8
- Spawns at (29 locations): aggro 15%: 32, 56 | aggro 20%: 33-34, 36, 53 | aggro 25%: 37, 49, 63 | aggro 30%: 39-40, 44, 48, 51, 58, 62 | aggro 35%: 38, 41, 43, 45, 47, 50, 54, 57, 59, 61 | aggro 40%: 42, 46, 60
- Eligible as per-run elite spawn (RunLayout enemyTypes, matched by name)
- Encounter texts:
  - An orc steps out from behind a ruin. It doesn't say anything.
  - The orc was waiting. It has been waiting a long time.
  - Three of them. They fan out to cut off your retreat.
- Defeat text: The orc goes down hard, shaking the ground.
- Victory text (player loses): The orc's strike ends it.

### Ogres (`ogres`)

> Huge, slow, devastating. One hit can end a fight.

- Stats: HP 60, ATK 18, DEF 10, SPD 3; scaleFactor 1.3; physicalResistance 0
- Behavior: aggressive; minLocationId 62; moraleDamageOnSight 8
- Immunities: negotiate=true, flee=false; fixedStats=unset
- Pack call: spawn none, max per combat none
- Rewards: 38 XP, 5 gold, 0 food
- Boss loot: —
- Item drops (items.dropSources): —
- Tags: giant
- Abilities:
  - Crushing Blow (`crushing_blow`): p=0.25, damage x2.2, effect none
  - Terrifying Roar (`terrifying_roar`): p=0.3, damage x0, effect terrify magnitude 10
- Spawns at (22 locations): aggro 15%: 62, 70 | aggro 20%: 63 | aggro 25%: 65, 67, 77, 84, 87 | aggro 30%: 66, 69, 75, 81-82, 89-90, 103 | aggro 35%: 68, 71, 78 | aggro 40%: 72-73 | aggro 45%: 74
- Eligible as per-run elite spawn (RunLayout enemyTypes, matched by name)
- Encounter texts:
  - The ground shakes before you see it. Then you see it.
  - The trees ahead have been snapped like twigs. Fresh.
  - It hears you long before you hear it. It was ready.
- Defeat text: The ogre crashes to its knees, then sideways.
- Victory text (player loses): One swing. That's all it took.

### Wraiths (`wraiths`)

> The lingering dead. Physical attacks barely slow them.

- Stats: HP 35, ATK 12, DEF 6, SPD 7; scaleFactor 1.25; physicalResistance 0.4
- Behavior: spectral; minLocationId 46; moraleDamageOnSight 10
- Immunities: negotiate=true, flee=false; fixedStats=unset
- Pack call: spawn none, max per combat none
- Rewards: 35 XP, 0 gold, 0 food
- Boss loot: —
- Item drops (items.dropSources): —
- Tags: undead, spectral
- Abilities:
  - Life Drain (`life_drain`): p=0.4, damage x1, effect drain_health
  - Terror Gaze (`terror_gaze`): p=0.3, damage x0, effect morale_damage magnitude 12
- Spawns at (66 locations): aggro 20%: 46, 64 | aggro 25%: 47-48, 58 | aggro 30%: 49-50, 52, 54, 57, 59-60, 63 | aggro 35%: 51, 53, 61-62, 66, 68, 71-72 | aggro 40%: 65, 69, 73-74, 87-88, 96, 99 | aggro 45%: 67, 75-76, 79-80, 85-86, 90-91, 94, 101-102, 104 | aggro 50%: 77-78, 81, 83-84, 89, 93, 106-107, 109 | aggro 55%: 108, 110, 114 | aggro 60%: 111, 113, 119 | aggro 65%: 112, 116, 120 | aggro 70%: 117, 121 | aggro 75%: 122-123 | aggro 80%: 124
- Eligible as per-run elite spawn (RunLayout enemyTypes, matched by name)
- Encounter texts:
  - The temperature drops. A shape that isn't quite a shape drifts toward you.
  - Your torch gutters and dies. Something in the dark notices.
  - The whispers started miles back. They've been leading you here.
- Defeat text: The wraith tears apart with a sound like a long exhale.
- Victory text (player loses): Cold. Darkness. The road ends here.

### Zombies (`zombies`)

> Slow but relentless. They heal what you deal.

- Stats: HP 45, ATK 11, DEF 5, SPD 2; scaleFactor 1.2; physicalResistance 0.2
- Behavior: undead; minLocationId 67; moraleDamageOnSight 8
- Immunities: negotiate=true, flee=false; fixedStats=unset
- Pack call: spawn none, max per combat none
- Rewards: 30 XP, 0 gold, 0 food
- Boss loot: —
- Item drops (items.dropSources): —
- Tags: undead
- Abilities:
  - Rend (`rend`): p=0.3, damage x1.2, effect none
  - Undying (`undying`): p=0.4, damage x0, effect drain_health magnitude 8
- Spawns at (12 locations): aggro 20%: 67 | aggro 25%: 71, 73 | aggro 30%: 74, 78, 80, 85, 97 | aggro 35%: 79 | aggro 40%: 77 | aggro 45%: 75 | aggro 50%: 76
- Eligible as per-run elite spawn (RunLayout enemyTypes, matched by name)
- Encounter texts:
  - Something that used to be a person lurches toward you.
  - The smell reaches you first. Then the sounds. Then they do.
  - There's one. Then there are five. They were waiting in the ditch.
- Defeat text: It collapses and stays down. Finally.
- Victory text (player loses): There were too many and they would not stop.

### Thralls (`thralls`)

> Soldiers broken to Roachak's will. Trained precision, dead eyes.

- Stats: HP 50, ATK 16, DEF 12, SPD 5; scaleFactor 1.3; physicalResistance 0
- Behavior: aggressive; minLocationId 79; moraleDamageOnSight 6
- Immunities: negotiate=true, flee=false; fixedStats=unset
- Pack call: spawn none, max per combat none
- Rewards: 40 XP, 15 gold, 2 food
- Boss loot: —
- Item drops (items.dropSources): —
- Tags: humanoid
- Abilities:
  - Disciplined Strike (`disciplined_strike`): p=0.3, damage x1.5, effect none
  - Dark Mark (`dark_mark`): p=0.25, damage x0.5, effect morale_damage magnitude 8
- Spawns at (45 locations): aggro 15%: 100 | aggro 20%: 92 | aggro 30%: 79 | aggro 35%: 80, 82, 85, 87-88 | aggro 40%: 81, 83-84, 86, 89-90 | aggro 45%: 91, 103 | aggro 50%: 93-99, 101-102, 104-108 | aggro 55%: 109, 111 | aggro 60%: 110, 112, 114-115 | aggro 65%: 116, 119 | aggro 70%: 117, 120-121 | aggro 75%: 122 | aggro 80%: 123 | aggro 85%: 124 | aggro 90%: 125
- Eligible as per-run elite spawn (RunLayout enemyTypes, matched by name)
- Encounter texts:
  - Soldiers march toward you in formation. Their eyes are wrong.
  - Roachak's mark is burned into their armor. They don't slow down.
  - They don't speak. They don't hesitate. They just advance.
- Defeat text: The thrall crumples. Whatever was left of the person inside is released.
- Victory text (player loses): The formation breaks over you like a wave.

### The White Horseman (`white_horseman`) — BOSS

> One of Roachak's heralds. It has been following you.

- Stats: HP 80, ATK 22, DEF 15, SPD 8; scaleFactor 1.2; physicalResistance 0.5
- Behavior: spectral; minLocationId 93; moraleDamageOnSight 15
- Immunities: negotiate=true, flee=false; fixedStats=unset
- Pack call: spawn none, max per combat none
- Rewards: 55 XP, 0 gold, 0 food
- Boss loot: Shadow Shroud (`shadow_shroud`), Amulet of Resolve (`amulet_of_resolve`)
- Item drops (items.dropSources): —
- Tags: undead, spectral
- Abilities:
  - Herald Strike (`herald_strike`): p=0.3, damage x1.8, effect none
  - Soul Chill (`soul_chill`): p=0.35, damage x0.5, effect morale_damage magnitude 15
  - Drain Will (`drain_will`): p=0.25, damage x1, effect drain_health
- Spawns at (31 locations): aggro 20%: 93 | aggro 25%: 94, 97 | aggro 30%: 95-96 | aggro 35%: 98, 101, 103 | aggro 40%: 99, 102, 104 | aggro 45%: 105, 108, 111 | aggro 50%: 106-107, 109-110, 112 | aggro 55%: 113-114, 116 | aggro 60%: 115, 117 | aggro 65%: 119 | aggro 70%: 120-121 | aggro 75%: 122 | aggro 80%: 123 | aggro 85%: 124 | aggro 90%: 125
- Boss event/location (by id match): #93 Black Honor Haunt -> `boss_white_horseman`
- Encounter texts:
  - A pale rider crests the hill and turns its hollow gaze on you.
  - The horse makes no sound. Neither does its rider. They have been behind you for days.
  - The horizon dims where it rides. It has found what it was looking for.
- Defeat text: The Horseman dissolves with a sound like wind through a keyhole.
- Victory text (player loses): The Horseman's chill finds every weakness.

### The Orc Warchief (`orc_warchief`) — BOSS

> The warlord who holds Samson's Bridge. Armies have broken against him.

- Stats: HP 120, ATK 13, DEF 8, SPD 5; scaleFactor 1; physicalResistance 0
- Behavior: aggressive; minLocationId 32; moraleDamageOnSight 6
- Immunities: negotiate=true, flee=false; fixedStats=true
- Pack call: spawn Orcs (`orcs`), max per combat 2
- Rewards: 50 XP, 20 gold, 3 food
- Boss loot: Leather Armor (`leather_armor`), Traveler's Blade (`travelers_blade`)
- Item drops (items.dropSources): —
- Tags: humanoid
- Abilities:
  - Warchief Strike (`warchief_strike`): p=0.3, damage x1.5, effect none
  - War Drum (`war_drum`): p=0.25, damage x0.3, effect pack_call
  - Shield Wall (`shield_wall`): p=0.2, damage x0, effect stun
- Spawns at: no location mob table
- Boss event/location (by id match): #32 Samson's Bridge -> `boss_orc_warchief`
- Encounter texts:
  - The bridge is blocked by a figure twice your height. He doesn't move.
  - The Orc Warchief stands at the centre of the bridge, arms crossed, waiting.
  - "No one crosses. Not today. Not you." He draws a weapon the size of a door.
- Defeat text: The Warchief crashes to his knees. The bridge is yours.
- Victory text (player loses): The Warchief's blow sends you over the railing.

### The Lich of Vorishy (`lich_of_vorishy`) — BOSS

> An ancient sorcerer who refused death. The bane the road is named for.

- Stats: HP 90, ATK 20, DEF 12, SPD 6; scaleFactor 1; physicalResistance 0.4
- Behavior: spectral; minLocationId 65; moraleDamageOnSight 12
- Immunities: negotiate=true, flee=false; fixedStats=unset
- Pack call: spawn none, max per combat none
- Rewards: 70 XP, 0 gold, 0 food
- Boss loot: Greater Healing Potion (`greater_healing_potion`), Silver-Edged Blade (`silver_blade`)
- Item drops (items.dropSources): —
- Tags: undead, spectral
- Abilities:
  - Soul Rend (`soul_rend`): p=0.35, damage x1.3, effect drain_health
  - Dread Gaze (`dread_gaze`): p=0.3, damage x0, effect morale_damage magnitude 15
  - Necrotic Burst (`necrotic_burst`): p=0.25, damage x1.7, effect none
- Spawns at: no location mob table
- Boss event/location (by id match): #65 Vorishy's Bane -> `boss_lich_of_vorishy`
- Encounter texts:
  - The sunken road fills with cold light. A figure rises from the mud — old, wrong, patient.
  - "I have been here since before your ancestors had names." The Lich raises one hand.
  - The ground beneath Vorishy's Bane cracks open. Something old crawls out.
- Defeat text: The Lich collapses into dust and old bones. Whatever bound it here is gone.
- Victory text (player loses): The cold takes you. Another soul to feed the Lich's eternity.

### Roachak (`dread_sovereign`) — BOSS

> Ancient evil made manifest. The reason this journey began.

- Stats: HP 200, ATK 28, DEF 16, SPD 7; scaleFactor 1; physicalResistance 0.25
- Behavior: aggressive; minLocationId 125; moraleDamageOnSight 25
- Immunities: negotiate=true, flee=true; fixedStats=unset
- Pack call: spawn none, max per combat none
- Rewards: 500 XP, 0 gold, 0 food
- Boss loot: The Relic Blade (`relic_blade`), Companionship Token (`companionship_token`)
- Item drops (items.dropSources): —
- Tags: giant, undead
- Abilities:
  - Dark Smite (`dark_smite`): p=0.3, damage x2, effect none
  - Terrifying Presence (`terrifying_presence`): p=0.25, damage x0.4, effect terrify
  - Soul Drain (`soul_drain`): p=0.2, damage x0.8, effect drain_health
  - Dread Shout (`dread_shout`): p=0.25, damage x0.5, effect morale_damage magnitude 20
- Spawns at: no location mob table
- Boss event/location (by id match): #125 Inner Castle -> `boss_dread_sovereign`
- Encounter texts:
  - The Dread Sovereign rises from its throne of shadow. The air turns cold. This is what the world feared.
  - The shadow at the end of the world has a face. It is looking at you.
- Defeat text: The Sovereign collapses, its form unravelling into dark smoke. It is over.
- Victory text (player loses): Your strength was not enough. The world falls into shadow.

### Deserter Soldier (`deserter_soldier`)

> A trained soldier who chose the road over his unit — and won't go quietly.

- Stats: HP 28, ATK 9, DEF 4, SPD 7; scaleFactor 1.1; physicalResistance 0.1
- Behavior: aggressive; minLocationId 30; moraleDamageOnSight 0
- Immunities: negotiate=false, flee=false; fixedStats=unset
- Pack call: spawn none, max per combat none
- Rewards: 25 XP, 8 gold, 0 food
- Boss loot: —
- Item drops (items.dropSources): —
- Tags: humanoid, quest_boss
- Abilities:
  - Desperate Strike (`desperate_strike`): p=0.3, damage x1.4, effect none
- Spawns at: no location mob table
- Encounter texts:
  - A soldier in mismatched armour blocks the path. "I know why you're here. Dain sent you."
  - The deserter draws steel before you finish speaking. No surrender in his eyes.
- Defeat text: The deserter falls. Dain is silent a long moment, then nods once.
- Victory text (player loses): The deserter's blade finds its mark. Dain curses under his breath.

## Elite spawn pool (RunLayout.ts `enemyTypes`)

Names used for per-run elite spawns (6-8 per run, locations 15-110). Matched against enemy `name`:

| name in RunLayout | matches enemy |
| --- | --- |
| Giant Spiders | `giant_spiders` |
| Wild Dogs | `wild_dogs` |
| Bandits | `bandits` |
| Wolves | `wolves` |
| Qanisi Warrior | `qanisi_warrior` |
| Goblins | `goblins` |
| Orcs | `orcs` |
| Ogres | `ogres` |
| Wraiths | `wraiths` |
| Zombies | `zombies` |
| Thralls | `thralls` |
