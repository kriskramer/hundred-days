# Items

28 items. Generated from `src/data/items.json`, `shops.json`, `enemies.json`, `dialogues.json` and `src/engine/RunLayout.ts`.

Counts by category: consumable 10, weapon 4, armor 3, gear 4, trinket 5, quest_item 2

Counts by rarity: common 8, uncommon 11, rare 5, unique 4

## Overview

| id | name | category | slot | rarity | price | stack | passive effects | active effects | flags |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `dried_rations` | Dried Rations | consumable | none | common | 5 | 5 | — | Food Restore +3 | road, consumable, stealable |
| `hearty_meal` | Hearty Meal | consumable | none | uncommon | 12 | 3 | — | Food Restore +6; Grants Status Effect: well_fed; Status Duration Turns +3 | road, consumable |
| `hunters_jerky` | Hunter's Jerky | consumable | none | common | 8 | 4 | — | Food Restore +5 | road, combat, consumable, stealable |
| `healing_potion` | Healing Potion | consumable | none | uncommon | 20 | 3 | — | Health Restore +25 | road, combat, consumable, stealable |
| `greater_healing_potion` | Greater Healing Potion | consumable | none | rare | 45 | 2 | — | Health Restore +50; Clears Status Effect: wounded | road, combat, consumable |
| `spirit_tonic` | Spirit Tonic | consumable | none | uncommon | 18 | 3 | — | Morale Restore +20; Clears Status Effect: fatigued | road, combat, consumable, stealable |
| `battle_draught` | Battle Draught | consumable | none | uncommon | 25 | 2 | — | Temp Attack Bonus +6; Temp Speed Bonus +4; Buff Duration Rounds +3 | combat, consumable |
| `flash_powder` | Flash Powder | consumable | none | uncommon | 15 | 3 | — | Combat Damage 0; Combat Effect: stun | combat, consumable |
| `smoke_bomb` | Smoke Bomb | consumable | none | uncommon | 22 | 2 | — | Combat Damage 0; Combat Effect: stun | combat, consumable |
| `holy_water` | Holy Water | consumable | none | rare | 30 | 2 | — | Combat Damage +30 | combat, consumable |
| `travelers_blade` | Traveler's Blade | weapon | hand | common | 25 | 1 | Attack Bonus +4 | — | — |
| `hunters_bow` | Hunter's Bow | weapon | hand | common | 30 | 1 | Attack Bonus +3; Foraging Bonus +2 | — | — |
| `silver_blade` | Silver-Edged Blade | weapon | hand | rare | 65 | 1 | Attack Bonus +5 | — | — |
| `relic_blade` | The Relic Blade | weapon | hand | unique | not sold | 1 | Attack Bonus +8; Physical Resistance Bonus +0.5 | — | — |
| `leather_armor` | Leather Armor | armor | body | common | 20 | 1 | Defense Bonus +4 | — | — |
| `chainmail` | Chainmail | armor | body | uncommon | 55 | 1 | Defense Bonus +8; Forced March Cost Reduction -0.3 | — | — |
| `shadow_shroud` | Shadow Shroud | armor | body | rare | not sold | 1 | Defense Bonus +5; Speed Bonus +3 | — | — |
| `warm_cloak` | Warm Cloak | gear | back | common | 18 | 1 | Weather Protection | — | — |
| `travelers_pack` | Traveler's Pack | gear | back | uncommon | 35 | 1 | Food Cost Reduction +0.1 | — | — |
| `scout_kit` | Scout's Kit | gear | back | uncommon | 40 | 1 | Luck Modifier +0.05; Reveal Hidden Locations | — | — |
| `foragers_satchel` | Forager's Satchel | gear | back | common | 22 | 1 | Foraging Bonus +3 | — | — |
| `lucky_coin` | Lucky Coin | trinket | finger | uncommon | 30 | 1 | Luck Modifier +0.08 | — | — |
| `companionship_token` | Companionship Token | trinket | neck | unique | not sold | 1 | Companion Loyalty Bonus +0.3 | — | — |
| `amulet_of_resolve` | Amulet of Resolve | trinket | neck | rare | 50 | 1 | Immune To Terrify | — | — |
| `merchants_ring` | Merchant's Ring | trinket | finger | uncommon | 40 | 1 | Gold Find Bonus +0.03 | — | — |
| `stone_of_comfort` | Stone of Comfort | trinket | finger | common | 15 | 1 | Morale Per Turn +1 | — | — |
| `letter_of_passage` | Letter of Passage | quest_item | none | unique | not sold | 1 | — | — | consumable |
| `stone_figure` | Stone Figure | quest_item | none | unique | not sold | 1 | Luck Modifier +0.05 | — | — |

## Detail and sources

### Dried Rations (`dried_rations`)

> Hard bread and preserved meat. Not good, but filling.

- Category / slot / rarity: consumable / none / common
- Shop price: 5; max stack: 5; icon: `rations`
- Flags: usableOnRoad=true, usableInCombat=false, isConsumable=true, stealable=true, combatUsesPerBattle=null
- Active: Food Restore +3  (raw: `{"foodRestore":3}`)
- foundInRegions: Senin Valley, Qanisi Borderlands
- Where obtainable: 
  - shop `okuna_general` @ #1 Okuna (The Dockside Trader, max 5, price 5)
  - shop `amrik_trader` @ #4 Village of Amrik (The Village Merchant, max 4, price 5)
  - shop `kanlin_waystation` @ #6 Kanlin's House Way Station (Kanlin's Supplies, max 5, price 5)
  - shop `lahonis_market` @ #9 Lahonis (The Lahonis Market, max 4, price 5)
  - shop `zilam_outfitters` @ #19 Zilam (The Zilam Outfitters, max 3, price 5)
  - roaming merchant archetype `roadside-provisions` (max 5)
  - stealable from merchants/NPCs (stealable=true)
  - regional find table: Senin Valley, Qanisi Borderlands

### Hearty Meal (`hearty_meal`)

> A proper cooked meal. Restores 6 food and grants Well-Fed status for 3 turns.

- Category / slot / rarity: consumable / none / uncommon
- Shop price: 12; max stack: 3; icon: `meal`
- Flags: usableOnRoad=true, usableInCombat=false, isConsumable=true, stealable=false, combatUsesPerBattle=null
- Active: Food Restore +6; Grants Status Effect: well_fed; Status Duration Turns +3  (raw: `{"foodRestore":6,"grantsStatusEffect":"well_fed","statusDurationTurns":3}`)
- foundInRegions: Senin Valley, Qanisi Territory
- Where obtainable: 
  - shop `lahonis_market` @ #9 Lahonis (The Lahonis Market, max 2, price 12)
  - shop `zilam_outfitters` @ #19 Zilam (The Zilam Outfitters, max 2, price 12)
  - shop `sdrakam_armory` @ #27 Sdrakam (The Sdrakam Armory, max 2, price 12)
  - roaming merchant archetype `pilgrim-curios` (max 2)
  - regional find table: Senin Valley, Qanisi Territory

### Hunter's Jerky (`hunters_jerky`)

> Dense salted meat. Restores 5 food. Can be eaten even in combat.

- Category / slot / rarity: consumable / none / common
- Shop price: 8; max stack: 4; icon: `jerky`
- Flags: usableOnRoad=true, usableInCombat=true, isConsumable=true, stealable=true, combatUsesPerBattle=null
- Active: Food Restore +5  (raw: `{"foodRestore":5}`)
- foundInRegions: —
- Where obtainable: 
  - shop `amrik_trader` @ #4 Village of Amrik (The Village Merchant, max 2, price 8)
  - shop `kanlin_waystation` @ #6 Kanlin's House Way Station (Kanlin's Supplies, max 3, price 8)
  - roaming merchant archetype `roadside-provisions` (max 3)
  - enemy drop: Wolves (`wolves`)
  - enemy drop: Wild Dogs (`wild_dogs`)
  - stealable from merchants/NPCs (stealable=true)

### Healing Potion (`healing_potion`)

> A red vial of alchemical preparation. Restores 25 health immediately.

- Category / slot / rarity: consumable / none / uncommon
- Shop price: 20; max stack: 3; icon: `potion_red`
- Flags: usableOnRoad=true, usableInCombat=true, isConsumable=true, stealable=true, combatUsesPerBattle=2
- Active: Health Restore +25  (raw: `{"healthRestore":25}`)
- foundInRegions: Qanisi Territory, Eastern Wilds, The Midlands
- Where obtainable: 
  - shop `okuna_general` @ #1 Okuna (The Dockside Trader, max 3, price 20)
  - shop `amrik_trader` @ #4 Village of Amrik (The Village Merchant, max 2, price 20)
  - shop `kanlin_waystation` @ #6 Kanlin's House Way Station (Kanlin's Supplies, max 2, price 20)
  - shop `lahonis_market` @ #9 Lahonis (The Lahonis Market, max 3, price 20)
  - shop `zilam_outfitters` @ #19 Zilam (The Zilam Outfitters, max 3, price 20)
  - shop `sdrakam_armory` @ #27 Sdrakam (The Sdrakam Armory, max 3, price 20)
  - shop `kita_emporium` @ #35 Kita (The Kita Emporium, max 2, price 20)
  - roaming merchant archetype `roadside-provisions` (max 2)
  - roaming merchant archetype `battlefield-surplus` (max 2)
  - stealable from merchants/NPCs (stealable=true)
  - regional find table: Qanisi Territory, Eastern Wilds, The Midlands

### Greater Healing Potion (`greater_healing_potion`)

> Restores 50 health and clears the Wounded status.

- Category / slot / rarity: consumable / none / rare
- Shop price: 45; max stack: 2; icon: `potion_red_large`
- Flags: usableOnRoad=true, usableInCombat=true, isConsumable=true, stealable=false, combatUsesPerBattle=1
- Active: Health Restore +50; Clears Status Effect: wounded  (raw: `{"healthRestore":50,"clearsStatusEffect":"wounded"}`)
- foundInRegions: The Midlands, The Dark Reaches
- Where obtainable: 
  - shop `kita_emporium` @ #35 Kita (The Kita Emporium, max 1, price 45)
  - shop `nabis_vaults` @ #100 Nabis (The Nabis Vaults, max 3, price 45)
  - roaming merchant archetype `shadow-peddler` (max 1)
  - boss loot: The Lich of Vorishy (`lich_of_vorishy`)
  - regional find table: The Midlands, The Dark Reaches

### Spirit Tonic (`spirit_tonic`)

> A bracing herbal brew. Restores 20 morale and clears Fatigued.

- Category / slot / rarity: consumable / none / uncommon
- Shop price: 18; max stack: 3; icon: `potion_blue`
- Flags: usableOnRoad=true, usableInCombat=true, isConsumable=true, stealable=true, combatUsesPerBattle=null
- Active: Morale Restore +20; Clears Status Effect: fatigued  (raw: `{"moraleRestore":20,"clearsStatusEffect":"fatigued"}`)
- foundInRegions: Eastern Wilds, The Midlands
- Where obtainable: 
  - shop `lahonis_market` @ #9 Lahonis (The Lahonis Market, max 2, price 18)
  - shop `zilam_outfitters` @ #19 Zilam (The Zilam Outfitters, max 2, price 18)
  - shop `sdrakam_armory` @ #27 Sdrakam (The Sdrakam Armory, max 2, price 18)
  - roaming merchant archetype `pilgrim-curios` (max 2)
  - stealable from merchants/NPCs (stealable=true)
  - regional find table: Eastern Wilds, The Midlands

### Battle Draught (`battle_draught`)

> A sharp, burning liquid. Grants +6 attack and +4 speed for 3 combat rounds.

- Category / slot / rarity: consumable / none / uncommon
- Shop price: 25; max stack: 2; icon: `potion_orange`
- Flags: usableOnRoad=false, usableInCombat=true, isConsumable=true, stealable=false, combatUsesPerBattle=1
- Active: Temp Attack Bonus +6; Temp Speed Bonus +4; Buff Duration Rounds +3  (raw: `{"tempAttackBonus":6,"tempSpeedBonus":4,"buffDurationRounds":3}`)
- foundInRegions: Eastern Wilds, The Midlands, The Dark Reaches
- Where obtainable: 
  - shop `zilam_outfitters` @ #19 Zilam (The Zilam Outfitters, max 2, price 25)
  - shop `sdrakam_armory` @ #27 Sdrakam (The Sdrakam Armory, max 2, price 25)
  - shop `kita_emporium` @ #35 Kita (The Kita Emporium, max 3, price 25)
  - shop `nabis_vaults` @ #100 Nabis (The Nabis Vaults, max 3, price 25)
  - roaming merchant archetype `battlefield-surplus` (max 2)
  - roaming merchant archetype `shadow-peddler` (max 2)
  - regional find table: Eastern Wilds, The Midlands, The Dark Reaches

### Flash Powder (`flash_powder`)

> Throw at enemies to stun them for one round. Useless against undead.

- Category / slot / rarity: consumable / none / uncommon
- Shop price: 15; max stack: 3; icon: `flash`
- Flags: usableOnRoad=false, usableInCombat=true, isConsumable=true, stealable=false, combatUsesPerBattle=null
- Active: Combat Damage 0; Combat Effect: stun  (raw: `{"combatDamage":0,"combatEffect":"stun"}`)
- foundInRegions: —
- Where obtainable: 
  - shop `kanlin_waystation` @ #6 Kanlin's House Way Station (Kanlin's Supplies, max 1, price 15)
  - shop `zilam_outfitters` @ #19 Zilam (The Zilam Outfitters, max 2, price 15)
  - shop `kita_emporium` @ #35 Kita (The Kita Emporium, max 2, price 15)
  - shop `nabis_vaults` @ #100 Nabis (The Nabis Vaults, max 2, price 15)
  - roaming merchant archetype `battlefield-surplus` (max 2)

### Smoke Bomb (`smoke_bomb`)

> Guarantees flee success when thrown. One use.

- Category / slot / rarity: consumable / none / uncommon
- Shop price: 22; max stack: 2; icon: `smoke`
- Flags: usableOnRoad=false, usableInCombat=true, isConsumable=true, stealable=false, combatUsesPerBattle=null
- Active: Combat Damage 0; Combat Effect: stun  (raw: `{"combatDamage":0,"combatEffect":"stun"}`)
- foundInRegions: —
- Where obtainable: 
  - shop `sdrakam_armory` @ #27 Sdrakam (The Sdrakam Armory, max 2, price 22)
  - shop `kita_emporium` @ #35 Kita (The Kita Emporium, max 2, price 22)
  - shop `nabis_vaults` @ #100 Nabis (The Nabis Vaults, max 2, price 22)
  - roaming merchant archetype `battlefield-surplus` (max 2)
  - enemy drop: Bandits (`bandits`)
  - enemy drop: Goblins (`goblins`)

### Holy Water (`holy_water`)

> Deals 30 damage to undead and spectral enemies. Useless against the living.

- Category / slot / rarity: consumable / none / rare
- Shop price: 30; max stack: 2; icon: `holy_water`
- Flags: usableOnRoad=false, usableInCombat=true, isConsumable=true, stealable=false, combatUsesPerBattle=null
- Active: Combat Damage +30  (raw: `{"combatDamage":30}`)
- foundInRegions: Edge of the Known World, Colrandrir Mountains
- Where obtainable: 
  - shop `nabis_vaults` @ #100 Nabis (The Nabis Vaults, max 2, price 30)
  - roaming merchant archetype `pilgrim-curios` (max 1)
  - regional find table: Edge of the Known World, Colrandrir Mountains

### Traveler's Blade (`travelers_blade`)

> A short, practical sword. Nothing fancy, nothing broken. +4 attack.

- Category / slot / rarity: weapon / hand / common
- Shop price: 25; max stack: 1; icon: `sword_short`
- Flags: usableOnRoad=false, usableInCombat=false, isConsumable=false, stealable=false, combatUsesPerBattle=null
- Passive: Attack Bonus +4  (raw: `{"attackBonus":4}`)
- foundInRegions: Senin Valley, Qanisi Borderlands
- Where obtainable: 
  - shop `okuna_general` @ #1 Okuna (The Dockside Trader, max 1, price 25)
  - boss loot: The Orc Warchief (`orc_warchief`)
  - regional find table: Senin Valley, Qanisi Borderlands

### Hunter's Bow (`hunters_bow`)

> +3 attack in combat and +2 food when hunting — arrows bring down game cleanly.

- Category / slot / rarity: weapon / hand / common
- Shop price: 30; max stack: 1; icon: `bow`
- Flags: usableOnRoad=false, usableInCombat=false, isConsumable=false, stealable=false, combatUsesPerBattle=null
- Passive: Attack Bonus +3; Foraging Bonus +2  (raw: `{"attackBonus":3,"foragingBonus":2}`)
- foundInRegions: Qanisi Borderlands, Qanisi Territory
- Where obtainable: 
  - shop `lahonis_market` @ #9 Lahonis (The Lahonis Market, max 1, price 30)
  - regional find table: Qanisi Borderlands, Qanisi Territory

### Silver-Edged Blade (`silver_blade`)

> +5 attack. +8 attack against undead and spectral enemies.

- Category / slot / rarity: weapon / hand / rare
- Shop price: 65; max stack: 1; icon: `sword_silver`
- Flags: usableOnRoad=false, usableInCombat=false, isConsumable=false, stealable=false, combatUsesPerBattle=null
- Passive: Attack Bonus +5  (raw: `{"attackBonus":5}`)
- foundInRegions: The Midlands, The Dark Reaches
- Where obtainable: 
  - shop `kita_emporium` @ #35 Kita (The Kita Emporium, max 1, price 65)
  - shop `nabis_vaults` @ #100 Nabis (The Nabis Vaults, max 1, price 65)
  - roaming merchant archetype `shadow-peddler` (max 1)
  - boss loot: The Lich of Vorishy (`lich_of_vorishy`)
  - regional find table: The Midlands, The Dark Reaches

### The Relic Blade (`relic_blade`)

> An ancient weapon of unknown origin. +8 attack. Wraiths take full physical damage — their resistance means nothing to this blade.

- Category / slot / rarity: weapon / hand / unique
- Shop price: none; max stack: 1; icon: `sword_relic`
- Flags: usableOnRoad=false, usableInCombat=false, isConsumable=false, stealable=false, combatUsesPerBattle=null
- Passive: Attack Bonus +8; Physical Resistance Bonus +0.5  (raw: `{"attackBonus":8,"physicalResistanceBonus":0.5}`)
- foundInRegions: —
- Where obtainable: 
  - boss loot: Roachak (`dread_sovereign`)

### Leather Armor (`leather_armor`)

> Light protection. +4 defense. Does not slow you down.

- Category / slot / rarity: armor / body / common
- Shop price: 20; max stack: 1; icon: `armor_leather`
- Flags: usableOnRoad=false, usableInCombat=false, isConsumable=false, stealable=false, combatUsesPerBattle=null
- Passive: Defense Bonus +4  (raw: `{"defenseBonus":4}`)
- foundInRegions: Senin Valley, Qanisi Borderlands
- Where obtainable: 
  - shop `okuna_general` @ #1 Okuna (The Dockside Trader, max 1, price 20)
  - shop `lahonis_market` @ #9 Lahonis (The Lahonis Market, max 1, price 20)
  - boss loot: The Orc Warchief (`orc_warchief`)
  - regional find table: Senin Valley, Qanisi Borderlands

### Chainmail (`chainmail`)

> +8 defense. Heavy — increases forced march food cost by 0.3.

- Category / slot / rarity: armor / body / uncommon
- Shop price: 55; max stack: 1; icon: `armor_chain`
- Flags: usableOnRoad=false, usableInCombat=false, isConsumable=false, stealable=false, combatUsesPerBattle=null
- Passive: Defense Bonus +8; Forced March Cost Reduction -0.3  (raw: `{"defenseBonus":8,"forcedMarchCostReduction":-0.3}`)
- foundInRegions: Eastern Wilds, The Midlands
- Where obtainable: 
  - shop `zilam_outfitters` @ #19 Zilam (The Zilam Outfitters, max 1, price 55)
  - shop `sdrakam_armory` @ #27 Sdrakam (The Sdrakam Armory, max 1, price 55)
  - roaming merchant archetype `battlefield-surplus` (max 1)
  - regional find table: Eastern Wilds, The Midlands

### Shadow Shroud (`shadow_shroud`)

> +5 defense, +3 speed. Increases flee success by 15%.

- Category / slot / rarity: armor / body / rare
- Shop price: none; max stack: 1; icon: `armor_shadow`
- Flags: usableOnRoad=false, usableInCombat=false, isConsumable=false, stealable=false, combatUsesPerBattle=null
- Passive: Defense Bonus +5; Speed Bonus +3  (raw: `{"defenseBonus":5,"speedBonus":3}`)
- foundInRegions: —
- Where obtainable: 
  - boss loot: The White Horseman (`white_horseman`)
  - enemy drop: Bandits (`bandits`)

### Warm Cloak (`warm_cloak`)

> Downgrades Severe weather to Poor for movement purposes. Storms slow you, but no longer stop you.

- Category / slot / rarity: gear / back / common
- Shop price: 18; max stack: 1; icon: `cloak_warm`
- Flags: usableOnRoad=false, usableInCombat=false, isConsumable=false, stealable=false, combatUsesPerBattle=null
- Passive: Weather Protection  (raw: `{"weatherProtection":true}`)
- foundInRegions: Senin Valley, Qanisi Borderlands
- Where obtainable: 
  - shop `amrik_trader` @ #4 Village of Amrik (The Village Merchant, max 1, price 18)
  - roaming merchant archetype `roadside-provisions` (max 1)
  - regional find table: Senin Valley, Qanisi Borderlands

### Traveler's Pack (`travelers_pack`)

> Increases inventory to 10 slots and reduces daily food consumption by 10%.

- Category / slot / rarity: gear / back / uncommon
- Shop price: 35; max stack: 1; icon: `pack`
- Flags: usableOnRoad=false, usableInCombat=false, isConsumable=false, stealable=false, combatUsesPerBattle=null
- Passive: Food Cost Reduction +0.1  (raw: `{"foodCostReduction":0.1}`)
- foundInRegions: Senin Valley, Qanisi Territory
- Where obtainable: 
  - shop `kanlin_waystation` @ #6 Kanlin's House Way Station (Kanlin's Supplies, max 1, price 35)
  - roaming merchant archetype `roadside-provisions` (max 1)
  - regional find table: Senin Valley, Qanisi Territory

### Scout's Kit (`scout_kit`)

> Maps, rope, a good compass. +5% luck threshold and reveals hidden cache events.

- Category / slot / rarity: gear / back / uncommon
- Shop price: 40; max stack: 1; icon: `scout_kit`
- Flags: usableOnRoad=false, usableInCombat=false, isConsumable=false, stealable=false, combatUsesPerBattle=null
- Passive: Luck Modifier +0.05; Reveal Hidden Locations  (raw: `{"luckModifier":0.05,"revealHiddenLocations":true}`)
- foundInRegions: Qanisi Territory, Eastern Wilds
- Where obtainable: 
  - shop `zilam_outfitters` @ #19 Zilam (The Zilam Outfitters, max 1, price 40)
  - roaming merchant archetype `shadow-peddler` (max 1)
  - regional find table: Qanisi Territory, Eastern Wilds

### Forager's Satchel (`foragers_satchel`)

> Nets, snares, and drying racks. Adds +3 food to every hunt or forage action.

- Category / slot / rarity: gear / back / common
- Shop price: 22; max stack: 1; icon: `satchel`
- Flags: usableOnRoad=false, usableInCombat=false, isConsumable=false, stealable=false, combatUsesPerBattle=null
- Passive: Foraging Bonus +3  (raw: `{"foragingBonus":3}`)
- foundInRegions: Senin Valley, Qanisi Borderlands, Qanisi Territory
- Where obtainable: 
  - shop `lahonis_market` @ #9 Lahonis (The Lahonis Market, max 1, price 22)
  - regional find table: Senin Valley, Qanisi Borderlands, Qanisi Territory

### Lucky Coin (`lucky_coin`)

> A coin that always lands the way you want. +8% luck threshold.

- Category / slot / rarity: trinket / finger / uncommon
- Shop price: 30; max stack: 1; icon: `coin_gold`
- Flags: usableOnRoad=false, usableInCombat=false, isConsumable=false, stealable=false, combatUsesPerBattle=null
- Passive: Luck Modifier +0.08  (raw: `{"luckModifier":0.08}`)
- foundInRegions: Qanisi Territory, Eastern Wilds
- Where obtainable: 
  - shop `lahonis_market` @ #9 Lahonis (The Lahonis Market, max 1, price 30)
  - shop `kita_emporium` @ #35 Kita (The Kita Emporium, max 1, price 30)
  - roaming merchant archetype `pilgrim-curios` (max 1)
  - regional find table: Qanisi Territory, Eastern Wilds

### Companionship Token (`companionship_token`)

> A carved wooden disc passed between friends. All companion loyalty gains +30%.

- Category / slot / rarity: trinket / neck / unique
- Shop price: none; max stack: 1; icon: `token`
- Flags: usableOnRoad=false, usableInCombat=false, isConsumable=false, stealable=false, combatUsesPerBattle=null
- Passive: Companion Loyalty Bonus +0.3  (raw: `{"companionLoyaltyBonus":0.3}`)
- foundInRegions: —
- Where obtainable: 
  - boss loot: Roachak (`dread_sovereign`)

### Amulet of Resolve (`amulet_of_resolve`)

> Cold iron on a leather cord. Immune to the Terrify effect from ogres and wraiths.

- Category / slot / rarity: trinket / neck / rare
- Shop price: 50; max stack: 1; icon: `amulet`
- Flags: usableOnRoad=false, usableInCombat=false, isConsumable=false, stealable=false, combatUsesPerBattle=null
- Passive: Immune To Terrify  (raw: `{"immuneToTerrify":true}`)
- foundInRegions: The Dark Reaches, Edge of the Known World
- Where obtainable: 
  - shop `sdrakam_armory` @ #27 Sdrakam (The Sdrakam Armory, max 1, price 50)
  - shop `nabis_vaults` @ #100 Nabis (The Nabis Vaults, max 1, price 50)
  - boss loot: The White Horseman (`white_horseman`)
  - regional find table: The Dark Reaches, Edge of the Known World

### Merchant's Ring (`merchants_ring`)

> A guild signet. Shop prices reduced by 20% and a small chance of extra gold in towns.

- Category / slot / rarity: trinket / finger / uncommon
- Shop price: 40; max stack: 1; icon: `ring_merchant`
- Flags: usableOnRoad=false, usableInCombat=false, isConsumable=false, stealable=false, combatUsesPerBattle=null
- Passive: Gold Find Bonus +0.03  (raw: `{"goldFindBonus":0.03}`)
- foundInRegions: Senin Valley, Qanisi Territory
- Where obtainable: 
  - shop `zilam_outfitters` @ #19 Zilam (The Zilam Outfitters, max 1, price 40)
  - shop `sdrakam_armory` @ #27 Sdrakam (The Sdrakam Armory, max 1, price 40)
  - roaming merchant archetype `shadow-peddler` (max 1)
  - regional find table: Senin Valley, Qanisi Territory

### Stone of Comfort (`stone_of_comfort`)

> A smooth river stone worn by worry. +1 morale per turn.

- Category / slot / rarity: trinket / finger / common
- Shop price: 15; max stack: 1; icon: `stone`
- Flags: usableOnRoad=false, usableInCombat=false, isConsumable=false, stealable=false, combatUsesPerBattle=null
- Passive: Morale Per Turn +1  (raw: `{"moralePerTurn":1}`)
- foundInRegions: Senin Valley
- Where obtainable: 
  - shop `okuna_general` @ #1 Okuna (The Dockside Trader, max 2, price 15)
  - shop `nabis_vaults` @ #100 Nabis (The Nabis Vaults, max 2, price 15)
  - roaming merchant archetype `pilgrim-curios` (max 1)
  - regional find table: Senin Valley

### Letter of Passage (`letter_of_passage`)

> An official document with an important seal. Allows passage through Qanisi checkpoints without incident.

- Category / slot / rarity: quest_item / none / unique
- Shop price: none; max stack: 1; icon: `letter`
- Flags: usableOnRoad=false, usableInCombat=false, isConsumable=true, stealable=false, combatUsesPerBattle=null
- foundInRegions: —
- Where obtainable: NONE FOUND IN DATA

### Stone Figure (`stone_figure`)

> "For luck," a child said in Nabis. +5% luck. You will not sell this.

- Category / slot / rarity: quest_item / none / unique
- Shop price: none; max stack: 1; icon: `stone_figure`
- Flags: usableOnRoad=false, usableInCombat=false, isConsumable=false, stealable=false, combatUsesPerBattle=null
- Passive: Luck Modifier +0.05  (raw: `{"luckModifier":0.05}`)
- foundInRegions: —
- Where obtainable: NONE FOUND IN DATA
