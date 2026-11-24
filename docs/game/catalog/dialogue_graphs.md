# Dialogue graphs

Full node and choice listing for every dialogue. Node text is truncated to 120 characters; choice text is full. Generated from `dialogues.json`.

## Rex Wants to Come (`rex_the_dog`)

Trigger: location_enter; conditions: locationIds=2, 3, 4; notAlreadyMet=true; forbiddenCompanionId=rex_the_dog; root `rex_01`; repeatable false; displayName Rex; canSteal false; tags companion, early_game, animal

- **`rex_01`** [Narrator]: A scruffy brown dog has been following you since Okuna. As you leave the outskirts he sits in the road ahead of you, ...
  - (heroic) `rex_take` ""Alright. Come on then." (Lose 2 Food)" [if minFood=2] -> `rex_joins` {moraleDelta=5; resourceDelta=food=-2; companionEffect=type=recruit; companionId=rex_the_dog; flagsSet=rex_recruited, rex_the_dog_stage_1_done}
  - (pragmatic) `rex_food` "Give him some food and send him home." -> `rex_stays` {resourceDelta=food=-1; flagsSet=rex_fed_stayed, rex_the_dog_stage_1_done}
  - (pragmatic) `rex_shoo` "Shoo him away. No place for a dog." -> `rex_dismissed` {flagsSet=rex_dismissed_early, rex_the_dog_stage_1_done}
  - (villainous) `rex_kick` "Kick the fleabag until it leaves you alone." -> `rex_abused` {reputationDelta=-8; flagsSet=rex_abused_early, rex_the_dog_stage_1_done}
- **`rex_joins`** [Narrator] autoAdvance -> `end`: Rex eagerly devours the food you offer, leaps forward and falls into step beside you, tail still going. He immediatel...
- **`rex_stays`** [Narrator] autoAdvance -> `end`: Rex eats the food enthusiastically, watches you go, and sits down in the road. He will find his own way.
- **`rex_dismissed`** [Narrator] autoAdvance -> `end`: Rex watches you walk away with a look of profound, tail-drooping disappointment. You feel it between your shoulder bl...
- **`rex_abused`** [Narrator] autoAdvance -> `end`: Rex yelps and scrambles away from you, all trust shattered in an instant. The sound lingers in the air long after he ...

## Someone Needs Help (`wounded_stranger`)

Trigger: event_fired; conditions: minLocationId=5; maxLocationId=30; root `stranger_01`; repeatable false; displayName Wounded Stranger; canSteal true; tags moral_choice, reputation, early_mid_game

- **`stranger_01`** [Narrator]: A figure is slumped against a milestone at the side of the road. Alive — barely. A travelling merchant by the look of...
  - (heroic) `stranger_help` "Help them to the next town. (Lose 2 Food, 1 Day)" -> `stranger_helped` {resourceDelta=food=-2; daysSpent=1; reputationDelta=8; moraleDelta=5; xpGained=8; flagsSet=helped_wounded_stranger, wounded_stranger_stage_1_done}
  - (curious) `stranger_ask` ""What happened to you?"" -> `stranger_explains`
  - (villainous) `stranger_take` "Search their pack while they're too weak to stop you." -> `stranger_robbed` {resourceDelta=food=3; gold=12; reputationDelta=-10; moraleDelta=-8; flagsSet=wounded_stranger_stage_1_done, wounded_stranger_robbed}
  - (pragmatic) `stranger_pass` "Keep walking. You cannot save everyone." -> `end` {reputationDelta=-3; flagsSet=wounded_stranger_stage_1_done, wounded_stranger_ignored}
- **`stranger_explains`** [Merchant / portrait_merchant_wounded]: "Bandits. Three of them, back on the Archer's Bend road. Took most of my coin. Left me the pack — said the goods were...
  - (heroic) `stranger_help_after` "Help them to the next town. (Lose 2 Food, 1 Day)" -> `stranger_helped` {resourceDelta=food=-2; daysSpent=1; reputationDelta=8; moraleDelta=5; xpGained=8; flagsSet=helped_wounded_stranger, wounded_stranger_stage_1_done}
  - (pragmatic) `stranger_info_only` ""I'll watch out for those bandits. Good luck."" -> `end` {flagsSet=knows_archers_bend_bandits, wounded_stranger_stage_1_done}
- **`stranger_helped`** [Merchant] autoAdvance -> `end`: "Bless you." After a full day of resting and sharing your rations, he sits up straighter, colour returning. "I've not...
- **`stranger_robbed`** [Narrator] autoAdvance -> `end`: The merchant is too weak to resist. He watches you go through his pack with dull, defeated eyes. "I thought—" he star...

## Bandits on the Road (`bandit_shakedown`)

Trigger: combat_precursor; conditions: minLocationId=6; maxLocationId=80; root `bandit_01`; repeatable true; tags combat_precursor, bandit, reputation

- **`bandit_01`** [Bandit Leader / portrait_bandit]: "End of the road, friend. Gold and food — leave it on the ground and walk away. We're not looking for trouble."
  - (pragmatic) `bandit_pay` "Pay them off." [if minGold=10] -> `bandit_paid` {resourceDelta=gold=-10; reputationDelta=-3; moraleDelta=-5}
  - (intimidating) `bandit_intimidate` ""You clearly don't know who I am."" [if minReputation=70] -> `bandit_intimidated`
  - (villainous) `bandit_villain_rep` "Let your reputation speak for itself." [if maxReputation=25] -> `bandit_backs_down`
  - (cunning) `bandit_negotiate_food` "Offer food instead of gold." [if minFood=4] -> `bandit_deal_food` {resourceDelta=food=-3; xpGained=5}
  - (heroic) `bandit_fight` "Draw your weapon." -> `end` {eventTrigger=type=combat; payload=bandits; xpGained=0}
- **`bandit_paid`** [Bandit Leader] autoAdvance -> `end`: He counts the gold, nods, and steps aside. "Pleasure doing business." The others laugh. You keep walking.
- **`bandit_intimidated`** [Bandit Leader] autoAdvance -> `end`: He squints at you. Something clicks. His eyes widen slightly. "Let them through. Let them through." They step aside. ...
- **`bandit_backs_down`** [Bandit Leader] autoAdvance -> `end`: The blood drains from his face. He's heard the name. He's heard the stories. "We don't want trouble," he says quietly...
- **`bandit_deal_food`** [Bandit Leader] autoAdvance -> `end`: He looks at the food, looks at you, and makes the practical decision. "Move on." A couple of the others look almost g...

## The Qanisi Warrior (`dain_recruitment`)

Trigger: location_enter; conditions: locationId=19; notAlreadyMet=true; minReputation=0; root `dain_01`; repeatable false; displayName Dain; canSteal true; tags companion, good_alignment, mid_game

- **`dain_01`** [Dain / portrait_dain]: "You move like someone who knows where they're going but not what's ahead of them. I've walked the eastern road furth...
  - (heroic) `dain_recruit` ""Then walk with me."" -> `dain_joins` {moraleDelta=8; xpGained=10; companionEffect=type=recruit; companionId=dain}
  - (cunning) `dain_ask_price` ""What would you want in return?"" -> `dain_pitch`
  - (curious) `dain_ask_info` ""Tell me about the road ahead first."" -> `dain_info`
  - (pragmatic) `dain_decline` "Decline politely and move on." -> `dain_refused`
- **`dain_pitch`** [Dain]: "Nothing beyond fair passage and honest purpose," he says. "I travel east in any case. Call it aligned interests."
  - (pragmatic) `dain_accept_after_pitch` ""Alright. Keep up."" -> `dain_joins` {moraleDelta=5; xpGained=10; companionEffect=type=recruit; companionId=dain}
  - (pragmatic) `dain_still_decline` ""Still no."" -> `dain_refused`
- **`dain_info`** [Dain]: "The Badlands ahead are worse than the maps say. Two bridges are out. And something moves in the Brownback Wilds that...
  - (pragmatic) `dain_accept_after_info` ""Fair enough. Come along."" -> `dain_joins` {moraleDelta=5; xpGained=12; companionEffect=type=recruit; companionId=dain; flagsSet=knows_badlands_bridges_out}
  - (pragmatic) `dain_info_decline` ""Good to know. I'll go alone."" -> `dain_refused` {flagsSet=knows_badlands_bridges_out}
- **`dain_joins`** [Dain] autoAdvance -> `end`: "Then I walk with you." He falls into step, movements practiced and quiet. The party feels steadier already.
- **`dain_refused`** [Dain] autoAdvance -> `end`: "The road is yours to walk as you choose." He returns to his post without looking back.

## Lefty Has a Proposition (`lefty_recruitment`)

Trigger: location_enter; conditions: locationId=64; maxReputation=45; notAlreadyMet=true; root `lefty_01`; repeatable false; displayName Lefty; canSteal true; tags companion, evil_alignment, mid_game

- **`lefty_01`** [Lefty / portrait_lefty]: A lean man with quick eyes and a missing finger leans against a wall. "Heard about you. Word travels. You've made som...
  - (cunning) `lefty_interested` ""What are you offering?"" -> `lefty_pitch`
  - (pragmatic) `lefty_suspicious` ""I don't trust anyone who opens with flattery."" -> `lefty_pushback`
  - (pragmatic) `lefty_walk` "Keep walking without acknowledging him." -> `end`
- **`lefty_pitch`** [Lefty]: "I know which merchants short-weigh, which innkeepers water the ale, and which guards can be... reasoned with. I'm go...
  - (cunning) `lefty_recruit` ""You're in. Try not to steal from me."" -> `lefty_joins` {moraleDelta=-3; xpGained=8; companionEffect=type=recruit; companionId=lefty_the_crook}
  - (pragmatic) `lefty_no_thanks` ""I work alone."" -> `end`
- **`lefty_pushback`** [Lefty]: He raises his hands. "Fair. No flattery then. You need someone who knows how to survive in places that want you dead....
  - (pragmatic) `lefty_convinced` ""Alright. Keep up."" -> `lefty_joins` {xpGained=8; companionEffect=type=recruit; companionId=lefty_the_crook}
  - (pragmatic) `lefty_still_no` ""Still no."" -> `end`
- **`lefty_joins`** [Lefty] autoAdvance -> `end`: "Good call." He peels off the wall, pockets something you didn't see him pick up, and falls into step. "By the way — ...

## Brannik Speaks (`branniks_tent`)

Trigger: location_enter; conditions: locationId=118; notAlreadyMet=true; root `brannik_01`; repeatable false; displayName Brannik; canSteal true; tags story, endgame, no_choices

- **`brannik_01`** [Brannik / portrait_brannik] autoAdvance -> `brannik_02` (2200ms): The old man doesn't look up from his fire. "Sit for a moment." It isn't a question. You sit.
- **`brannik_02`** [Brannik] autoAdvance -> `brannik_03` (3000ms): "I've watched a hundred people walk this road. Some came back. Most didn't. You want to know the difference?" He poke...
- **`brannik_03`** [Brannik] autoAdvance -> `end` (2800ms): "Roachak knows you're coming. Has for a while. He's not afraid. That's his mistake." He goes back to his fire. "You s...

## Coron, the Wandering Priest (`coron_priest`)

Trigger: event_fired; conditions: notAlreadyMet=true; root `coron_01`; repeatable false; displayName Coron; canSteal true; tags story, priest

- **`coron_01`** [Coron / portrait_coron]: A gentle-faced priest in travel-worn robes stands at the wayside. "Peace be with you, traveler. The road is dark and ...
  - (curious) `coron_heal` ""I require healing." (Costs 10 Gold)" [if minGold=10] -> `coron_healed` {resourceDelta=gold=-10; health=30; moraleDelta=5; flagsSet=coron_priest_stage_1_done}
  - (heroic) `coron_bless` ""I seek your blessing."" [if minReputation=60] -> `coron_blessed` {moraleDelta=15; flagsSet=coron_priest_stage_1_done}
  - (pragmatic) `coron_no_rep` ""I seek your blessing."" [if maxReputation=59] -> `coron_refuse_blessing` {flagsSet=coron_priest_stage_1_done}
  - (pragmatic) `coron_leave` ""I need nothing. Farewell."" -> `end` {flagsSet=coron_priest_stage_1_done}
- **`coron_healed`** [Coron] autoAdvance -> `end`: "May your body be restored for the journey ahead," he prays, placing his warm hands upon your brow. You feel a soothi...
- **`coron_blessed`** [Coron] autoAdvance -> `end`: "Your noble deeds on this road precede you," he smiles, tracing a sign of protection in the air. "Go with the light, ...
- **`coron_refuse_blessing`** [Coron] autoAdvance -> `end`: He looks at you with sad eyes. "I sense conflict and dark rumors in your wake, traveler. I pray that you find your wa...

## Sylas, the Shady Collector (`sylas_collector`)

Trigger: event_fired; conditions: notAlreadyMet=true; root `sylas_01`; repeatable false; displayName Sylas; canSteal true; tags story, collector

- **`sylas_01`** [Sylas / portrait_sylas]: A sharp-looking man in fine silk coat stands beside a covered cart. "Ah, a fellow wanderer! I collect... rare curios....
  - (cunning) `sylas_buy_map` ""Sell me a treasure map." (Costs 15 Gold)" [if minGold=15] -> `sylas_bought` {resourceDelta=gold=-15; moraleDelta=5; reputationDelta=-2; flagsSet=sylas_collector_stage_1_done}
  - (pragmatic) `sylas_sell_scraps` ""I have some trinkets to sell."" -> `sylas_sold` {resourceDelta=gold=12; flagsSet=sylas_collector_stage_1_done}
  - (pragmatic) `sylas_leave` ""I must keep moving."" -> `end` {flagsSet=sylas_collector_stage_1_done}
- **`sylas_bought`** [Sylas] autoAdvance -> `end`: He winks and hands you a dusty parchment map. "A fine choice! Let's hope it leads you to fortune, and not to your doom."
- **`sylas_sold`** [Sylas] autoAdvance -> `end`: He looks over your gear, nodding greedily, and hands you some gold coins. "A pleasure doing business with you, travel...

## Griselda, the Herbalist (`griselda_herbalist`)

Trigger: event_fired; conditions: notAlreadyMet=true; root `griselda_01`; repeatable false; displayName Griselda; canSteal true; tags story, herbalist

- **`griselda_01`** [Griselda / portrait_griselda]: An old woman is crouching by a patch of wildflowers, humming quietly. She looks up with a pleasant smile. "Hello, tra...
  - (heroic) `griselda_share` ""Here is some of my food." (Lose 1 Food)" [if minFood=1] -> `griselda_thankful` {resourceDelta=food=-1; reputationDelta=8; moraleDelta=10; flagsSet=griselda_herbalist_stage_1_done}
  - (pragmatic) `griselda_ask` ""Do you have any potions to sell?"" [if minGold=10] -> `griselda_sold` {resourceDelta=gold=-10; flagsSet=griselda_herbalist_stage_1_done}
  - (pragmatic) `griselda_leave` "Nod politely and continue walking." -> `end` {flagsSet=griselda_herbalist_stage_1_done}
- **`griselda_thankful`** [Griselda] autoAdvance -> `end`: "Bless your kind soul!" she beams, taking the food. "Here, take this herbal poultice. It will soothe your burns and h...
- **`griselda_sold`** [Griselda] autoAdvance -> `end`: She reaches into her pocket and pulls out a small green bottle of herbal tincture. "Drink this when you are weary, it...

## Finn, the Quick-Fingered Kid (`finn_pickpocket`)

Trigger: event_fired; conditions: notAlreadyMet=true; root `finn_01`; repeatable false; displayName Finn; canSteal true; tags story, pickpocket

- **`finn_01`** [Narrator]: A young boy in dirty rags bumps hard into you as he runs past, muttering a quick apology before ducking into an alley...
  - (intimidating) `finn_confront` "Confront him about your coin purse." -> `finn_caught` {flagsSet=finn_pickpocket_stage_1_done}
  - (cunning) `finn_steal_back` "Pickpocket him back as he passes." -> `finn_stole_back` {resourceDelta=gold=10; reputationDelta=-2; flagsSet=finn_pickpocket_stage_1_done}
  - (no tone) `undefined` "(NO TEXT)" -> `end` {flagsSet=finn_pickpocket_stage_1_done}
- **`finn_caught`** [Finn / portrait_finn] autoAdvance -> `end`: You grab his shoulder. He looks up in panic, showing a missing coin purse. "Alright, alright! Take it back! Don't cal...
- **`finn_stole_back`** [Narrator] autoAdvance -> `end`: With supreme stealth, you snatch his own pouch as he brushes past. Inside you find 10 gold. You feel a small thrill o...

## A Family on the Road (`mc_wounded_refugee`)

Trigger: event_fired; conditions: minLocationId=15; maxLocationId=105; root `refugee_01`; repeatable false; displayName Refugee Family; canSteal false; tags moral_choice, reputation, story

- **`refugee_01`** [Narrator]: A family huddles beside a cart with a shattered wheel — a man, a woman, and two children, their belongings scattered ...
  - (heroic) `refugee_help` "Help repair the cart and share supplies. (Lose 4 Food, 1 Day)" -> `refugee_helped` {resourceDelta=food=-4; daysSpent=1; reputationDelta=10; moraleDelta=6; xpGained=10}
  - (curious) `refugee_ask` ""What happened? Where are you headed?"" -> `refugee_explains`
  - (villainous) `refugee_take` "While they're distracted with the wheel, take what looks valuable." -> `refugee_robbed` {resourceDelta=food=4; gold=6; reputationDelta=-12; moraleDelta=-10}
  - (pragmatic) `refugee_pass` "Keep walking. You have your own road to worry about." -> `end` {reputationDelta=-3}
- **`refugee_explains`** [Refugee Father / portrait_refugee_father]: "Soldiers came through our village three days back," he says, voice flat. "Said they were requisitioning for 'the war...
  - (heroic) `refugee_help_after` "Help repair the cart and share supplies. (Lose 4 Food, 1 Day)" -> `refugee_helped` {resourceDelta=food=-4; daysSpent=1; reputationDelta=10; moraleDelta=6; xpGained=10}
  - (pragmatic) `refugee_wish_luck` "Wish them well and continue on your way." -> `end` {reputationDelta=-1}
- **`refugee_helped`** [Refugee Father] autoAdvance -> `end`: Between the two of you, the wheel is repaired, but it takes two full days of work and sharing your supplies to get th...
- **`refugee_robbed`** [Narrator] autoAdvance -> `end`: You slip a few coins and a wrapped parcel of food from beneath the cart while the family struggles with the wheel. No...

## Smoke on the Horizon (`mc_burning_barn`)

Trigger: event_fired; conditions: minLocationId=25; maxLocationId=115; root `barn_01`; repeatable false; displayName Burning Barn; canSteal false; tags moral_choice, reputation, story, danger

- **`barn_01`** [Narrator]: Black smoke billows from a barn just off the road. Through the crackle of flame you hear it — a hoarse voice, shoutin...
  - (heroic) `barn_rescue_person` "Rush in and rescue them. (Lose 8 Health, 1 Day)" -> `barn_rescued` {resourceDelta=health=-8; daysSpent=1; reputationDelta=12; moraleDelta=8; xpGained=12}
  - (pragmatic) `barn_free_animals` "Throw open the stalls and free the animals first." -> `barn_animals` {resourceDelta=health=-4; reputationDelta=6; moraleDelta=4; xpGained=6}
  - (curious) `barn_look_around` "Look for anyone else nearby before risking the fire." -> `barn_search`
  - (pragmatic) `barn_walk_away` "The fire is too dangerous. Keep moving." -> `end` {reputationDelta=-5; moraleDelta=-3}
- **`barn_search`** [Narrator]: You scan the surrounding fields. No one else is coming — whatever happens here, it's on you. The shouting from inside...
  - (heroic) `barn_search_go` "Go in. There's no one else. (Lose 8 Health, 1 Day)" -> `barn_rescued` {resourceDelta=health=-8; daysSpent=1; reputationDelta=12; moraleDelta=8; xpGained=12}
  - (pragmatic) `barn_search_leave` "It isn't worth your life. Walk away." -> `end` {reputationDelta=-8; moraleDelta=-6}
- **`barn_rescued`** [Narrator] autoAdvance -> `end`: You wade through smoke and heat, dragging a coughing farmer out through the door moments before a beam crashes down b...
- **`barn_animals`** [Narrator] autoAdvance -> `end`: You wrench the stall doors open one by one. Goats and a terrified mule bolt past you into the open field, safe. The f...

## A Fellow Traveler (`npc_road_encounter_human`)

Trigger: event_fired; conditions: locationTypes=wilderness; root `traveler_01`; repeatable true; displayName Fellow Traveler; canSteal true; tags npc_encounter, flavor

- **`traveler_01`** [Narrator]: A traveler approaches from the opposite direction — a merchant's apprentice, by the satchel slung across their should...
  - (curious) `traveler_news` "Ask for news from the road ahead." -> `traveler_news_node`
  - (heroic) `traveler_meal` "Share a meal and trade stories." -> `traveler_meal_node` {resourceDelta=food=-1; gold=3; moraleDelta=4}
  - (pragmatic) `traveler_pass` "Nod and continue on without stopping." -> `end`
- **`traveler_news_node`** [Apprentice] autoAdvance -> `end`: "News? The Crimson Circuit came through last week — jugglers, sword-dancers, the whole spectacle. Lovely show, emptie...
- **`traveler_meal_node`** [Apprentice] autoAdvance -> `end`: You share a portion of your food, and in turn the apprentice presses a few coins into your palm. "Least I can do for ...

## The Outcast (`npc_road_encounter_outcast`)

Trigger: event_fired; conditions: locationTypes=wilderness; root `outcast_01`; repeatable true; displayName Outcast; canSteal true; tags npc_encounter, flavor

- **`outcast_01`** [Narrator]: Off the road, half-hidden in the brush, a lone figure sits with their back against a tree — tattered clothes, a crude...
  - (heroic) `outcast_offer_food` "Approach slowly and offer some food." -> `outcast_grateful` {resourceDelta=food=-2; reputationDelta=5; moraleDelta=3; xpGained=5}
  - (curious) `outcast_ask` "Ask what happened to them." -> `outcast_story`
  - (intimidating) `outcast_demand` "They're alone and unguarded. Demand whatever coin they're carrying." -> `outcast_threatened` {resourceDelta=gold=4; reputationDelta=-8; moraleDelta=-5}
  - (pragmatic) `outcast_leave` "Keep your distance and move on." -> `end`
- **`outcast_story`** [Outcast]: "Branded a thief in my home village," they say, voice flat, like they've told it a hundred times. "For a crime I didn...
  - (heroic) `outcast_sympathy` ""That's a hard thing to carry. Safe travels."" -> `end` {moraleDelta=1}
  - (intimidating) `outcast_doubt` ""Everyone has a story. Doesn't make it true."" -> `end` {reputationDelta=-1}
- **`outcast_grateful`** [Outcast] autoAdvance -> `end`: They take the food without a word at first, turning it over in their hands like they don't quite believe it. Then, qu...
- **`outcast_threatened`** [Outcast] autoAdvance -> `end`: They flinch back against the tree, fumble a few coins from a hidden fold of cloth, and shove them at you with shaking...

## Tavern Talk (`rumor_mill_town`)

Trigger: event_fired; conditions: locationTypes=town; root `rumor_01`; repeatable true; displayName Tavern Talk; canSteal false; tags dialogue, town, rumor

- **`rumor_01`** [Narrator]: The common room hums with low conversation. A weathered local at the next table leans toward you, lowering their voice.
  - (curious) `rumor_listen` "Lean in and listen." -> `rumor_told` {moraleDelta=2; flagsSet=heard_about_boss_ahead}
  - (pragmatic) `rumor_ignore` "You don't have time for gossip." -> `end`
- **`rumor_told`** [Local] autoAdvance -> `end`: "Something's been stirring further down the road," they mutter. "Old stories, the kind nobody believed — until folk w...

## A Sharp-Eyed Trader (`merchant_road_01`)

Trigger: event_fired; conditions: ; root `mr1_01`; repeatable true; displayName Traveling Merchant; canSteal true; tags npc_encounter, flavor, merchant

- **`mr1_01`** [Narrator]: A merchant with a heavily laden cart hails you from the roadside, eager to make one more sale before nightfall.
  - (cunning) `mr1_haggle` "Haggle hard for a better price." -> `mr1_done` {resourceDelta=gold=-3; food=3; reputationDelta=-1}
  - (heroic) `mr1_pay` "Pay the asking price without complaint." -> `mr1_done` {resourceDelta=gold=-6; food=4; reputationDelta=2}
  - (pragmatic) `mr1_decline` "Decline and continue on your way." -> `end`
- **`mr1_done`** [Merchant] autoAdvance -> `end`: "Pleasure doing business," the merchant says, wrapping a parcel of provisions and pressing it into your hands before ...

## News from the Capital (`merchant_road_02`)

Trigger: event_fired; conditions: ; root `mr2_01`; repeatable true; displayName Traveling Merchant; canSteal true; tags npc_encounter, flavor, merchant

- **`mr2_01`** [Merchant]: "You there! Care for some news from the capital? Or—" she gestures at her cart "—I could always use a buyer for surpl...
  - (curious) `mr2_news` ""What news do you have?"" -> `mr2_news_node` {moraleDelta=1}
  - (pragmatic) `mr2_sell` "Sell her some of your own surplus food." -> `mr2_sell_node` {resourceDelta=food=-3; gold=5}
  - (pragmatic) `mr2_decline` ""Not today."" -> `end`
- **`mr2_news_node`** [Merchant] autoAdvance -> `end`: "Grain and salt are up, same as everywhere — the barn fire at Harrow's Rest didn't help. Performers came through and ...
- **`mr2_sell_node`** [Merchant] autoAdvance -> `end`: She inspects your goods with a practiced eye, counts out coin without haggling, and tucks the food away among her own...

## Cart Trouble (`merchant_road_03`)

Trigger: event_fired; conditions: ; root `mr3_01`; repeatable true; displayName Traveling Merchant; canSteal true; tags npc_encounter, flavor, merchant

- **`mr3_01`** [Narrator]: A merchant's cart has thrown a wheel into a deep rut. He strains against the frame alone, cursing under his breath, h...
  - (heroic) `mr3_help` "Help push the cart free." -> `mr3_helped` {resourceDelta=gold=4; reputationDelta=3; moraleDelta=2}
  - (humorous) `mr3_advice` "Offer advice from a safe distance." -> `mr3_advice_node` {moraleDelta=1}
  - (pragmatic) `mr3_pass` "Keep walking. Not your cart, not your problem." -> `end` {reputationDelta=-1}
- **`mr3_helped`** [Merchant] autoAdvance -> `end`: Together you heave the wheel free of the rut. The merchant claps the dust from his hands, breathing hard, and digs a ...
- **`mr3_advice_node`** [Merchant] autoAdvance -> `end`: "Helpful," he grunts, not looking up, as he wedges a branch under the axle and levers the cart free himself. "Real he...

## By the Roadside Fire (`soldier_road_01`)

Trigger: event_fired; conditions: ; root `sr1_01`; repeatable true; displayName Weary Soldier; canSteal true; tags npc_encounter, flavor, soldier

- **`sr1_01`** [Narrator]: A soldier sits hunched over a small fire just off the road, armor dented and travel-stained, staring into the flames ...
  - (heroic) `sr1_share` "Share a meal with them." -> `sr1_share_node` {resourceDelta=food=-2; moraleDelta=3; reputationDelta=3}
  - (curious) `sr1_ask` ""Rough fight?"" -> `sr1_ask_node`
  - (pragmatic) `sr1_leave` "Leave them to their thoughts." -> `end`
- **`sr1_share_node`** [Soldier] autoAdvance -> `end`: They take the food without much ceremony, but something in their shoulders eases. "Been a while since anyone shared a...
- **`sr1_ask_node`** [Soldier] autoAdvance -> `end`: "Rough enough." They poke the fire with a stick. "Lost half my unit to something that came out of the dark and didn't...

## Patrol Warning (`soldier_road_02`)

Trigger: event_fired; conditions: ; root `sr2_01`; repeatable true; displayName Weary Soldier; canSteal true; tags npc_encounter, flavor, soldier

- **`sr2_01`** [Soldier]: A soldier flags you down at a bend in the road. "Heads up — there's a checkpoint ahead, and they've been thorough lat...
  - (pragmatic) `sr2_thanks` "Thank them for the warning." -> `sr2_thanks_node` {moraleDelta=1}
  - (cunning) `sr2_around` ""Is there a way around it?"" -> `sr2_around_node`
  - (intimidating) `sr2_brush` "Brush past — you don't answer to checkpoints." -> `end` {reputationDelta=-2}
- **`sr2_thanks_node`** [Soldier] autoAdvance -> `end`: "Don't mention it. Just keep your papers handy and you'll be through in no time." They give a tired nod and continue ...
- **`sr2_around_node`** [Soldier] autoAdvance -> `end`: They glance around before lowering their voice. "There's a track through the trees that skirts the checkpoint, but I ...

## An Old Wound (`soldier_road_03`)

Trigger: event_fired; conditions: ; root `sr3_01`; repeatable true; displayName Weary Soldier; canSteal true; tags npc_encounter, flavor, soldier

- **`sr3_01`** [Narrator]: A soldier limps along the road ahead of you, favoring one leg. As you draw closer you see a bandage at the thigh has ...
  - (heroic) `sr3_help` "Stop and help redress the wound." -> `sr3_help_node` {resourceDelta=food=-1; reputationDelta=5; moraleDelta=3; xpGained=5}
  - (pragmatic) `sr3_point` "Point them toward the next town." -> `sr3_point_node`
  - (pragmatic) `sr3_ignore` "Keep moving — it's not your concern." -> `end` {reputationDelta=-1}
- **`sr3_help_node`** [Soldier] autoAdvance -> `end`: You tear a strip of cloth and bind the wound properly, tight enough to slow the bleeding. The soldier grits their tee...
- **`sr3_point_node`** [Soldier] autoAdvance -> `end`: "Town, right. That's the plan." They grimace and keep limping forward, jaw set, clearly intent on getting there under...

## Asking Directions (`refugee_road_01`)

Trigger: event_fired; conditions: ; root `rf1_01`; repeatable true; displayName Refugee Family; canSteal true; tags npc_encounter, flavor, refugee

- **`rf1_01`** [Narrator]: A small family pauses on the road ahead, packs heavy on their backs. The eldest raises a hand in greeting. "Pardon — ...
  - (heroic) `rf1_share` "Share what you know of the road ahead." -> `rf1_share_node` {moraleDelta=2; reputationDelta=2}
  - (pragmatic) `rf1_caution` ""Just be careful," and continue on." -> `rf1_caution_node`
  - (pragmatic) `rf1_ignore` "Walk past without answering." -> `end`
- **`rf1_share_node`** [Refugee] autoAdvance -> `end`: You describe the route as best you can — where the road forks, where the footing turns bad. The family listens intent...
- **`rf1_caution_node`** [Refugee] autoAdvance -> `end`: "Careful. Right." The family exchanges a tired look, gathers themselves, and presses on regardless — careful being a ...

## Around the Fire (`refugee_road_02`)

Trigger: event_fired; conditions: ; root `rf2_01`; repeatable true; displayName Refugee Family; canSteal true; tags npc_encounter, flavor, refugee

- **`rf2_01`** [Narrator]: Evening finds a family camped just off the road, a small fire crackling. They wave you over. "Not much, but you're we...
  - (heroic) `rf2_accept` "Accept gladly, and add some of your own food to the pot." -> `rf2_accept_node` {resourceDelta=food=-1; moraleDelta=5; reputationDelta=3}
  - (pragmatic) `rf2_polite` "Politely decline — you don't want to take their food." -> `rf2_polite_node` {moraleDelta=1}
  - (pragmatic) `rf2_decline` "Decline and continue down the road." -> `end`
- **`rf2_accept_node`** [Refugee] autoAdvance -> `end`: The pooled meal stretches further than anyone expected, and for a little while the fire feels less like a refugee cam...
- **`rf2_polite_node`** [Refugee] autoAdvance -> `end`: "Suit yourself," they say, not unkindly, and budge over to make room at the fire anyway. You warm yourself for a few ...

## Have You Seen...? (`refugee_road_03`)

Trigger: event_fired; conditions: ; root `rf3_01`; repeatable true; displayName Refugee Family; canSteal true; tags npc_encounter, flavor, refugee

- **`rf3_01`** [Refugee]: A worried-looking woman hurries toward you. "Please — have you seen a boy on the road, about ten years old, brown coa...
  - (heroic) `rf3_promise` "Promise to keep an eye out for him." -> `rf3_promise_node` {moraleDelta=1; reputationDelta=2}
  - (pragmatic) `rf3_no` "Tell her you haven't, and wish her luck." -> `rf3_no_node`
  - (pragmatic) `rf3_busy` "You don't have time for this." -> `end` {reputationDelta=-1}
- **`rf3_promise_node`** [Refugee] autoAdvance -> `end`: "Bless you. Brown coat, dark hair, answers to Tomas." She presses on past you, calling his name into the trees, voice...
- **`rf3_no_node`** [Refugee] autoAdvance -> `end`: Her face falls, just slightly, before she steadies herself. "No. Right. Thank you anyway." She hurries on down the ro...

## Words of the Hermit (`hermit_road_01`)

Trigger: event_fired; conditions: ; root `hr1_01`; repeatable true; displayName Wandering Hermit; canSteal true; tags npc_encounter, flavor, hermit

- **`hr1_01`** [Narrator]: An old hermit sits cross-legged beside a small cairn of stones, eyes closed, lips moving in some private litany. They...
  - (curious) `hr1_ask` "Ask for their wisdom." -> `hr1_ask_node` {moraleDelta=3}
  - (heroic) `hr1_offer` "Leave an offering of food by the cairn." -> `hr1_offer_node` {resourceDelta=food=-1; moraleDelta=4; reputationDelta=2}
  - (pragmatic) `hr1_pass` "Walk past quietly and leave them undisturbed." -> `end`
- **`hr1_ask_node`** [Hermit] autoAdvance -> `end`: One eye opens. "Wisdom." They consider this. "The road behind you is fixed. The road ahead is not. Most people have t...
- **`hr1_offer_node`** [Hermit] autoAdvance -> `end`: Without opening their eyes, the hermit inclines their head a fraction. "The cairn remembers kindness, even if the han...

## An Omen (`hermit_road_02`)

Trigger: event_fired; conditions: ; root `hr2_01`; repeatable true; displayName Wandering Hermit; canSteal true; tags npc_encounter, flavor, hermit

- **`hr2_01`** [Hermit]: The hermit's hand shoots out and grips your sleeve as you pass. "Wait. The birds went quiet an hour ago and haven't s...
  - (curious) `hr2_heed` "Thank them and heed the warning." -> `hr2_heed_node` {moraleDelta=2}
  - (humorous) `hr2_laugh` "Laugh it off — birds are birds." -> `hr2_laugh_node` {moraleDelta=1}
  - (pragmatic) `hr2_pull` "Pull your sleeve free and keep walking." -> `end`
- **`hr2_heed_node`** [Hermit] autoAdvance -> `end`: The hermit releases your sleeve, satisfied. "Good. Eyes open, then." They settle back against the cairn, already retu...
- **`hr2_laugh_node`** [Hermit] autoAdvance -> `end`: "Laugh if you like." The hermit shrugs, entirely unbothered. "The birds won't mind either way." You continue on, stil...

## A Trade of Sorts (`hermit_road_03`)

Trigger: event_fired; conditions: ; root `hr3_01`; repeatable true; displayName Wandering Hermit; canSteal true; tags npc_encounter, flavor, hermit

- **`hr3_01`** [Hermit]: The hermit holds out an open palm, weathered and steady. "A blessing, for a bit of food. Old magic, older roads. Cost...
  - (curious) `hr3_accept` "Accept the trade." -> `hr3_accept_node` {resourceDelta=food=-2; moraleDelta=5}
  - (pragmatic) `hr3_decline` "Politely decline." -> `end`
  - (humorous) `hr3_mock` "Scoff at the idea of "old magic."" -> `hr3_mock_node` {reputationDelta=-1; moraleDelta=-1}
- **`hr3_accept_node`** [Hermit] autoAdvance -> `end`: The hermit takes the food and presses two fingers briefly to your forehead, murmuring something in a language you don...
- **`hr3_mock_node`** [Hermit] autoAdvance -> `end`: The hermit's outstretched hand withdraws without complaint. "As you like." They close their eyes again, and somehow t...

## A Song for the Road (`bard_road_01`)

Trigger: event_fired; conditions: ; root `br1_01`; repeatable true; displayName Road Bard; canSteal true; tags npc_encounter, flavor, bard

- **`br1_01`** [Narrator]: A bard sits beneath a roadside tree, lute across one knee, voice raised in an old traveling song. They catch your eye...
  - (heroic) `br1_tip` "Toss a coin and stay to listen." -> `br1_tip_node` {resourceDelta=gold=-1; moraleDelta=5}
  - (cunning) `br1_free` "Ask for a song, coinless." -> `br1_free_node` {moraleDelta=2; reputationDelta=-1}
  - (pragmatic) `br1_walk` "Walk on without stopping." -> `end`
- **`br1_tip_node`** [Bard] autoAdvance -> `end`: The coin lands in their open case with a satisfying clink, and the bard rewards you with a grin and a song that swell...
- **`br1_free_node`** [Bard] autoAdvance -> `end`: The bard raises an eyebrow but plays anyway — a shorter tune, noticeably less enthusiastic, ending with a pointed loo...

## Material for a Ballad (`bard_road_02`)

Trigger: event_fired; conditions: ; root `br2_01`; repeatable true; displayName Road Bard; canSteal true; tags npc_encounter, flavor, bard

- **`br2_01`** [Bard]: "You've the look of someone with stories to tell," the bard says, tuning a string. "Care to share one? Good material ...
  - (curious) `br2_true` "Share a true story from your travels." -> `br2_true_node` {reputationDelta=3; moraleDelta=2}
  - (cunning) `br2_exaggerate` "Exaggerate wildly for effect." -> `br2_exaggerate_node` {reputationDelta=1; moraleDelta=2}
  - (pragmatic) `br2_decline` "You're not in a storytelling mood." -> `end`
- **`br2_true_node`** [Bard] autoAdvance -> `end`: The bard listens with genuine interest, occasionally humming a phrase as if testing how it might fit a melody. "That'...
- **`br2_exaggerate_node`** [Bard] autoAdvance -> `end`: By the time you finish, the bard is grinning ear to ear, scribbling furiously on a scrap of parchment. "A *dragon*, y...

## Gossip and Tune (`bard_road_03`)

Trigger: event_fired; conditions: ; root `br3_01`; repeatable true; displayName Road Bard; canSteal true; tags npc_encounter, flavor, bard

- **`br3_01`** [Bard]: Between songs, the bard leans on their lute and lowers their voice conspiratorially. "Word of advice — the innkeeper ...
  - (curious) `br3_listen` "Listen to the gossip." -> `br3_listen_node`
  - (heroic) `br3_tip` "Tip them for the information." -> `br3_tip_node` {resourceDelta=gold=-2; moraleDelta=2}
  - (pragmatic) `br3_move` "Move along." -> `end`
- **`br3_listen_node`** [Bard] autoAdvance -> `end`: The bard happily rattles off a string of small-town scandals — the troupe that stole every heart and purse, the toll ...
- **`br3_tip_node`** [Bard] autoAdvance -> `end`: The bard pockets the coin with a wink and leans in even closer, dropping their voice further still — as if the gossip...

## Watching Eyes (`stranger_road_01`)

Trigger: event_fired; conditions: ; root `st1_01`; repeatable true; displayName Suspicious Stranger; canSteal false; tags npc_encounter, flavor, stranger

- **`st1_01`** [Narrator]: A hooded figure stands motionless at the far side of the road, watching you. They make no move to approach — but they...
  - (intimidating) `st1_confront` "Approach and ask what they want." -> `st1_confront_node`
  - (cunning) `st1_pickpocket` "Try to lift their coin purse as you pass." -> `st1_pickpocket_node` {resourceDelta=gold=5; reputationDelta=-5}
  - (pragmatic) `st1_walk` "Keep walking, eyes forward." -> `end`
- **`st1_confront_node`** [Narrator] autoAdvance -> `end`: You cross the road, squaring your shoulders. The figure flinches back a step, mutters something that might be an apol...
- **`st1_pickpocket_node`** [Narrator] autoAdvance -> `end`: A practiced brush of the shoulder as you pass, and their purse is suddenly in your sleeve. By the time they notice th...

## A Quiet Offer (`stranger_road_02`)

Trigger: event_fired; conditions: ; root `st2_01`; repeatable true; displayName Suspicious Stranger; canSteal false; tags npc_encounter, flavor, stranger

- **`st2_01`** [Stranger]: A figure falls into step beside you, voice pitched low. "I know things. Things worth knowing, for the right traveler....
  - (curious) `st2_pay` "Pay for the information." -> `st2_pay_node` {resourceDelta=gold=-4}
  - (pragmatic) `st2_refuse` "Refuse and step away." -> `end`
  - (intimidating) `st2_threaten` "Make it clear they should talk for free." -> `st2_threaten_node` {reputationDelta=-4}
- **`st2_pay_node`** [Stranger] autoAdvance -> `end`: The coin disappears into their sleeve. "Smart traveler keeps to well-lit roads after dark, this season." That's it — ...
- **`st2_threaten_node`** [Stranger] autoAdvance -> `end`: They go very still, then laugh — a thin, humorless sound. "Fine, fine. Free advice: don't threaten people who know th...

## Footsteps Behind You (`stranger_road_03`)

Trigger: event_fired; conditions: ; root `st3_01`; repeatable true; displayName Suspicious Stranger; canSteal false; tags npc_encounter, flavor, stranger

- **`st3_01`** [Narrator]: You've had the prickling sense of being followed for the better part of an hour. Glancing back confirms it — a cloake...
  - (heroic) `st3_confront` "Turn and confront them directly." -> `st3_confront_node`
  - (cunning) `st3_lose` "Duck off the road and lose them." -> `st3_lose_node`
  - (pragmatic) `st3_ignore` "Ignore it and hope they lose interest." -> `end` {moraleDelta=-2}
- **`st3_confront_node`** [Narrator] autoAdvance -> `end`: You spin to face them, hand drifting to your weapon. The figure freezes, then turns and bolts back the way they came,...
- **`st3_lose_node`** [Narrator] autoAdvance -> `end`: You slip behind a stand of trees and wait, breath held. Footsteps approach, slow, then pass — and a moment later, an ...

## A Fellow Pilgrim (`pilgrim_road_01`)

Trigger: event_fired; conditions: ; root `pl1_01`; repeatable true; displayName Pilgrim; canSteal true; tags npc_encounter, flavor, pilgrim

- **`pl1_01`** [Narrator]: A robed pilgrim walks the road ahead of you at a steady, unhurried pace, prayer beads clicking softly through their f...
  - (heroic) `pl1_walk` "Match their pace and walk together a while." -> `pl1_walk_node` {moraleDelta=3; reputationDelta=2}
  - (curious) `pl1_ask` "Ask where they are headed, and why." -> `pl1_ask_node`
  - (pragmatic) `pl1_pace` "Continue at your own pace." -> `end`
- **`pl1_walk_node`** [Pilgrim] autoAdvance -> `end`: Neither of you says much, but the company is its own kind of comfort. After a mile or so, the pilgrim murmurs a soft ...
- **`pl1_ask_node`** [Pilgrim] autoAdvance -> `end`: "There is a shrine, some days from here, said to grant clarity to those who reach it with an honest heart." They smil...

## A Quiet Prayer (`pilgrim_road_02`)

Trigger: event_fired; conditions: ; root `pl2_01`; repeatable true; displayName Pilgrim; canSteal true; tags npc_encounter, flavor, pilgrim

- **`pl2_01`** [Pilgrim]: The pilgrim pauses at a roadside shrine, weathered by years of rain, and glances at you. "Would you like a moment of ...
  - (curious) `pl2_accept` "Accept the prayer." -> `pl2_accept_node` {moraleDelta=4}
  - (pragmatic) `pl2_decline` "Politely decline — it's not your faith." -> `pl2_decline_node` {moraleDelta=1}
  - (humorous) `pl2_scoff` "Scoff at the offer." -> `pl2_scoff_node` {reputationDelta=-1}
- **`pl2_accept_node`** [Pilgrim] autoAdvance -> `end`: They speak a few quiet words over the worn stone, hand resting briefly on your shoulder. It is a small thing — and ye...
- **`pl2_decline_node`** [Pilgrim] autoAdvance -> `end`: "As you wish — the offer costs nothing to make, and nothing to decline." They say their own prayer quietly, alone, an...
- **`pl2_scoff_node`** [Pilgrim] autoAdvance -> `end`: The pilgrim doesn't rise to it. "Faith asks nothing of those who lack it," they say mildly, and turn back to the shri...

## Judged (`pilgrim_road_03`)

Trigger: event_fired; conditions: ; root `pl3_01`; repeatable true; displayName Pilgrim; canSteal true; tags npc_encounter, flavor, pilgrim

- **`pl3_01`** [Pilgrim]: The pilgrim stops mid-stride and studies you for a long moment, head tilted, as though weighing something only they c...
  - (heroic) `pl3_blessed` "Hold their gaze and wait." [if minReputation=65] -> `pl3_blessed_node` {moraleDelta=5}
  - (curious) `pl3_concerned` "Hold their gaze and wait." [if maxReputation=39] -> `pl3_concerned_node` {moraleDelta=-2}
  - (pragmatic) `pl3_nod` "Nod and continue past." -> `end`
- **`pl3_blessed_node`** [Pilgrim] autoAdvance -> `end`: The pilgrim's expression softens into something like reverence. "A light walks with you," they murmur, bowing their h...
- **`pl3_concerned_node`** [Pilgrim] autoAdvance -> `end`: Their eyes narrow, and they take a half-step back. "Walk carefully," they say, voice quieter than before. "Shadows cl...

## Wounded and Alone (`scout_road_01`)

Trigger: event_fired; conditions: ; root `sc1_01`; repeatable true; displayName Injured Scout; canSteal true; tags npc_encounter, flavor, scout

- **`sc1_01`** [Narrator]: A scout leans against a roadside tree, leg bound in a crude, blood-soaked bandage, a map case still strapped tight ac...
  - (heroic) `sc1_help` "Stop and help tend the wound properly." -> `sc1_help_node` {resourceDelta=food=-1; reputationDelta=5; moraleDelta=3; xpGained=5}
  - (curious) `sc1_ask` "Ask what happened." -> `sc1_ask_node`
  - (pragmatic) `sc1_leave` "Leave them be." -> `end` {reputationDelta=-1}
- **`sc1_help_node`** [Scout] autoAdvance -> `end`: You clean and rebind the wound with what you can spare. The scout hisses through their teeth but holds still, watchin...
- **`sc1_ask_node`** [Scout] autoAdvance -> `end`: "Got too close to something I shouldn't have, scouting the ridgeline back there." They jerk a thumb vaguely behind th...

## Marked Routes (`scout_road_02`)

Trigger: event_fired; conditions: ; root `sc2_01`; repeatable true; displayName Injured Scout; canSteal true; tags npc_encounter, flavor, scout

- **`sc2_01`** [Scout]: A scout has a battered map spread across their knees, marking it with quick, practiced strokes. "Got the safer routes...
  - (pragmatic) `sc2_trade` "Trade food for the route information." -> `sc2_trade_node` {resourceDelta=food=-2; moraleDelta=2}
  - (cunning) `sc2_ask` "Just ask for directions, no trade." -> `sc2_ask_node`
  - (pragmatic) `sc2_decline` "Not interested." -> `end`
- **`sc2_trade_node`** [Scout] autoAdvance -> `end`: They eat gratefully while talking you through the safest paths ahead — where the ground holds, where it doesn't, wher...
- **`sc2_ask_node`** [Scout] autoAdvance -> `end`: They give you a flat look — but answer anyway, albeit more briefly than they might have otherwise. "Stick to the high...

## Enemy Sighting (`scout_road_03`)

Trigger: event_fired; conditions: ; root `sc3_01`; repeatable true; displayName Injured Scout; canSteal true; tags npc_encounter, flavor, scout

- **`sc3_01`** [Scout]: A scout jogs up the road toward you, breathing hard. "Careful up ahead — spotted movement off the road, more than one...
  - (pragmatic) `sc3_thanks` "Thank them and stay alert." -> `sc3_thanks_node` {moraleDelta=1}
  - (curious) `sc3_details` "Ask for more details." -> `sc3_details_node`
  - (intimidating) `sc3_shrug` "You can handle yourself." -> `sc3_shrug_node` {moraleDelta=-1}
- **`sc3_thanks_node`** [Scout] autoAdvance -> `end`: "Smart. Better cautious than caught off guard." They give you a quick nod and continue down the road at the same urge...
- **`sc3_details_node`** [Scout] autoAdvance -> `end`: "Three, maybe four. Moving in a loose line, not a patrol formation — could be travelers, could be something else enti...
- **`sc3_shrug_node`** [Scout] autoAdvance -> `end`: "Sure. Your call." The scout doesn't argue further, just moves on with a faintly worried backward glance — the kind o...

## An Air of Superiority (`noble_road_01`)

Trigger: event_fired; conditions: ; root `nb1_01`; repeatable true; displayName Noble Traveler; canSteal true; tags npc_encounter, flavor, noble

- **`nb1_01`** [Narrator]: A finely dressed noble passes in a small carriage with a modest guard escort, nose wrinkled at the state of the road ...
  - (pragmatic) `nb1_bow` "Bow respectfully as they pass." -> `nb1_bow_node` {reputationDelta=1}
  - (pragmatic) `nb1_ignore` "Ignore them entirely." -> `end`
  - (humorous) `nb1_remark` "Make a cutting remark about their escort's posture." -> `nb1_remark_node` {reputationDelta=-2; moraleDelta=2}
- **`nb1_bow_node`** [Noble] autoAdvance -> `end`: The noble offers the barest acknowledgment — a single curt nod, as if granting you a great favor by noticing you at a...
- **`nb1_remark_node`** [Narrator] autoAdvance -> `end`: The guard in question goes red; the noble goes redder. The carriage picks up speed noticeably as it passes, and you w...

## A Small Errand (`noble_road_02`)

Trigger: event_fired; conditions: ; root `nb2_01`; repeatable true; displayName Noble Traveler; canSteal true; tags npc_encounter, flavor, noble

- **`nb2_01`** [Narrator]: A noble's carriage sits at an awkward angle, a wheel pin fallen loose in the mud. The guards stand around looking unc...
  - (heroic) `nb2_fix` "Offer to fix it yourself." -> `nb2_fix_node` {resourceDelta=gold=8; reputationDelta=3}
  - (pragmatic) `nb2_direct` "Direct them to the nearest town for help." -> `nb2_direct_node`
  - (humorous) `nb2_enjoy` "Enjoy the spectacle and move on." -> `end` {moraleDelta=1}
- **`nb2_fix_node`** [Noble] autoAdvance -> `end`: You find the missing pin in the mud and hammer it back into place with a rock. The noble watches from inside the carr...
- **`nb2_direct_node`** [Narrator] autoAdvance -> `end`: You point out the town visible on the horizon and continue on your way. Behind you, the noble begins loudly instructi...

## Unwanted Attention (`noble_road_03`)

Trigger: event_fired; conditions: ; root `nb3_01`; repeatable true; displayName Noble Traveler; canSteal true; tags npc_encounter, flavor, noble

- **`nb3_01`** [Noble]: A noble traveler eyes your worn gear as you pass and remarks, just loudly enough to be heard, "I do wonder why such r...
  - (pragmatic) `nb3_slide` "Let the insult slide." -> `end`
  - (humorous) `nb3_wit` "Respond with cutting wit." -> `nb3_wit_node` {reputationDelta=-1; moraleDelta=3}
  - (intimidating) `nb3_step` "Step menacingly closer until they reconsider." -> `nb3_step_node` {reputationDelta=-3}
- **`nb3_wit_node`** [Narrator] autoAdvance -> `end`: "Funny," you reply, "I was just thinking the same about people who travel with three guards because they're afraid of...
- **`nb3_step_node`** [Narrator] autoAdvance -> `end`: You take one slow step toward them. The noble's composure evaporates entirely, and they practically scramble back int...

## A Frightened Soldier (`deserter_road_01`)

Trigger: event_fired; conditions: ; root `ds1_01`; repeatable true; displayName Deserter; canSteal true; tags npc_encounter, flavor, deserter

- **`ds1_01`** [Narrator]: A man in a torn, unmarked uniform startles badly at your approach, hand flying to an empty scabbard at his hip before...
  - (heroic) `ds1_calm` "Tell him you mean no harm." -> `ds1_calm_node` {moraleDelta=2; reputationDelta=2}
  - (curious) `ds1_ask` "Ask why he ran." -> `ds1_ask_node`
  - (intimidating) `ds1_threaten` "Remind him deserters are hanged — maybe someone should know where he is." -> `ds1_threaten_node` {reputationDelta=-3}
- **`ds1_calm_node`** [Deserter] autoAdvance -> `end`: His shoulders drop, just slightly. "Sorry. Sorry — you just... you can't be too careful." He doesn't explain further,...
- **`ds1_ask_node`** [Deserter] autoAdvance -> `end`: "Why does anyone run." It isn't really a question. "Saw enough. Did enough. Couldn't do any more of it." He won't mee...
- **`ds1_threaten_node`** [Narrator] autoAdvance -> `end`: All the color drains from his face. Without a word, he turns and bolts into the underbrush, crashing through branches...

## Desperate Bargain (`deserter_road_02`)

Trigger: event_fired; conditions: ; root `ds2_01`; repeatable true; displayName Deserter; canSteal true; tags npc_encounter, flavor, deserter

- **`ds2_01`** [Deserter]: The deserter falls into step a short distance away, keeping his eyes on the road. "I know things — troop movements, p...
  - (heroic) `ds2_give` "Give him food and let him go, no questions." -> `ds2_give_node` {resourceDelta=food=-2; reputationDelta=3; moraleDelta=2}
  - (cunning) `ds2_take` "Take the information but give nothing in return." -> `ds2_take_node` {reputationDelta=-3}
  - (pragmatic) `ds2_walk` "Walk away — not your problem." -> `end`
- **`ds2_give_node`** [Deserter] autoAdvance -> `end`: He takes the food with both hands, like it might be snatched away. "You didn't have to—" he starts, then just nods in...
- **`ds2_take_node`** [Deserter] autoAdvance -> `end`: Hope flickers across his face as he talks — patrol routes, changing of the guard, all of it tumbling out in a rush. W...

## Cornered (`deserter_road_03`)

Trigger: event_fired; conditions: ; root `ds3_01`; repeatable true; displayName Deserter; canSteal true; tags npc_encounter, flavor, deserter

- **`ds3_01`** [Deserter]: A gaunt figure steps out from behind a roadside boulder, a rusted knife shaking visibly in his grip. "I — I just need...
  - (heroic) `ds3_give` "Hand over a little food to defuse the situation." -> `ds3_give_node` {resourceDelta=food=-2}
  - (intimidating) `ds3_stand` "Stand your ground — he's too scared to follow through." -> `ds3_stand_node`
  - (cunning) `ds3_disarm` "Step in close and twist the knife from his grip." -> `ds3_disarm_node` {reputationDelta=1; xpGained=3}
- **`ds3_give_node`** [Deserter] autoAdvance -> `end`: He grabs the food and stumbles back immediately, knife clattering forgotten to the ground. "I'm sorry — I'm so sorry—...
- **`ds3_stand_node`** [Deserter] autoAdvance -> `end`: You don't move, don't flinch. The knife trembles harder in his grip — and then his nerve breaks entirely. He turns an...
- **`ds3_disarm_node`** [Narrator] autoAdvance -> `end`: Before he can react, you step inside his guard and twist the knife free in one motion. He collapses against the bould...

## Routine Check (`guard_road_01`)

Trigger: event_fired; conditions: ; root `gd1_01`; repeatable true; displayName Road Guard; canSteal true; tags npc_encounter, flavor, guard

- **`gd1_01`** [Guard]: A guard at a small roadside post waves you down. "Routine check, won't take but a moment. Just need to see what you'r...
  - (pragmatic) `gd1_cooperate` "Cooperate fully." -> `gd1_cooperate_node`
  - (humorous) `gd1_chat` "Make idle conversation while they check." -> `gd1_chat_node` {moraleDelta=1}
  - (intimidating) `gd1_annoyed` "Sigh loudly and act put out by the delay." -> `gd1_annoyed_node` {reputationDelta=-1}
- **`gd1_cooperate_node`** [Guard] autoAdvance -> `end`: The guard gives your pack a cursory glance, nods, and waves you through without further comment. The whole thing take...
- **`gd1_chat_node`** [Guard] autoAdvance -> `end`: The guard, clearly bored out of their mind, brightens considerably and chats amiably while poking through your pack —...
- **`gd1_annoyed_node`** [Guard] autoAdvance -> `end`: The guard's expression flattens, and the "routine" check becomes noticeably more thorough — every pocket, every fold ...

## A Word of Warning (`guard_road_02`)

Trigger: event_fired; conditions: ; root `gd2_01`; repeatable true; displayName Road Guard; canSteal true; tags npc_encounter, flavor, guard

- **`gd2_01`** [Guard]: A guard leaning against a post calls out as you pass. "Heads up — there's a curfew in the next town after dark. Patro...
  - (pragmatic) `gd2_thanks` "Thank them for the heads up." -> `gd2_thanks_node` {moraleDelta=1}
  - (curious) `gd2_why` "Ask what's caused the trouble." -> `gd2_why_node`
  - (pragmatic) `gd2_brush` "Brush it off." -> `end`
- **`gd2_thanks_node`** [Guard] autoAdvance -> `end`: "No trouble. Just trying to keep folk from getting an arrow in the dark over a misunderstanding." They give a small w...
- **`gd2_why_node`** [Guard] autoAdvance -> `end`: "Couple of break-ins, some unrest down by the market square. Nothing official, but the captain doesn't like surprises...

## A "Toll" (`guard_road_03`)

Trigger: event_fired; conditions: ; root `gd3_01`; repeatable true; displayName Road Guard; canSteal true; tags npc_encounter, flavor, guard

- **`gd3_01`** [Guard]: A guard blocks the road with a lazy gesture. "Road maintenance fee. New policy." There is, you note, no sign, no ledg...
  - (cunning) `gd3_pay` "Pay up to avoid the hassle." -> `gd3_pay_node` {resourceDelta=gold=-3}
  - (heroic) `gd3_refuse` "Refuse and demand to see their superior." -> `gd3_refuse_node` {reputationDelta=2}
  - (pragmatic) `gd3_walk` "Walk past without acknowledging the "fee."" -> `end` {reputationDelta=-1}
- **`gd3_pay_node`** [Guard] autoAdvance -> `end`: The coin disappears into a pocket with practiced speed, and the guard steps aside with a thin smile. "Pleasure doing ...
- **`gd3_refuse_node`** [Guard] autoAdvance -> `end`: The guard's confident smirk falters. "...Right. Course. Just, ah — just doing my rounds, then." They step aside hasti...

## A Healer's Offer (`healer_road_01`)

Trigger: event_fired; conditions: ; root `hl1_01`; repeatable true; displayName Wandering Healer; canSteal true; tags npc_encounter, flavor, healer

- **`hl1_01`** [Wandering Healer]: A traveler with a satchel of jars and bundled herbs slung across their back smiles as you approach. "You look like yo...
  - (curious) `hl1_accept` "Accept the offer." -> `hl1_accept_node` {resourceDelta=health=5; moraleDelta=2}
  - (pragmatic) `hl1_decline` "Politely decline — you're fine." -> `end`
  - (pragmatic) `hl1_trade` "Ask for a remedy in trade for a few coins." -> `hl1_trade_node` {resourceDelta=gold=-2; health=3}
- **`hl1_accept_node`** [Wandering Healer] autoAdvance -> `end`: Quick, practiced hands check your pulse, your eyes, the set of your shoulders. "Tired, but sound," they pronounce, an...
- **`hl1_trade_node`** [Wandering Healer] autoAdvance -> `end`: They mix a small vial from their satchel — bitter-smelling, but it settles warm in your stomach and eases the ache in...

## Herb Gathering (`healer_road_02`)

Trigger: event_fired; conditions: ; root `hl2_01`; repeatable true; displayName Wandering Healer; canSteal true; tags npc_encounter, flavor, healer

- **`hl2_01`** [Wandering Healer]: You find the healer crouched at the roadside, carefully sorting through a patch of low-growing plants. "Ah — good tim...
  - (heroic) `hl2_help` "Help search through the underbrush." -> `hl2_help_node` {moraleDelta=3; reputationDelta=2; xpGained=4}
  - (curious) `hl2_point` "Point out a patch you noticed earlier." -> `hl2_point_node` {moraleDelta=1}
  - (pragmatic) `hl2_decline` "Decline — you wouldn't know what to look for." -> `end`
- **`hl2_help_node`** [Wandering Healer] autoAdvance -> `hl2_remedy`: Between the two of you, the right roots turn up before long. The healer beams and presses a small bundled remedy into...
- **`hl2_remedy`** [Narrator] autoAdvance -> `end`: The remedy proves immediately useful — applied to a half-healed scrape, it numbs the ache almost instantly.
- **`hl2_point_node`** [Wandering Healer] autoAdvance -> `end`: "Oh — yes, that'll do nicely, thank you!" They hurry off toward the patch you indicated, already murmuring happily to...

## Hard Times (`healer_road_03`)

Trigger: event_fired; conditions: ; root `hl3_01`; repeatable true; displayName Wandering Healer; canSteal true; tags npc_encounter, flavor, healer

- **`hl3_01`** [Wandering Healer]: The healer sits on a milestone, satchel mostly empty beside them. "Slow season," they admit when you pass. "Folk don'...
  - (heroic) `hl3_give` "Give them a few coins." -> `hl3_give_node` {resourceDelta=gold=-3; reputationDelta=4; moraleDelta=2}
  - (pragmatic) `hl3_sympathy` "Offer sympathy, nothing more." -> `hl3_sympathy_node` {moraleDelta=1}
  - (humorous) `hl3_suggest` "Suggest they charge more for their work." -> `hl3_suggest_node` {moraleDelta=1}
- **`hl3_give_node`** [Wandering Healer] autoAdvance -> `end`: They stare at the coins in their palm for a moment before closing their fingers around them. "That's — thank you. Tru...
- **`hl3_sympathy_node`** [Wandering Healer] autoAdvance -> `end`: "It'll turn around. It always does, eventually." They say it more for their own benefit than yours, by the sound of i...
- **`hl3_suggest_node`** [Wandering Healer] autoAdvance -> `end`: They let out a tired laugh. "Charge more, and watch everyone walk straight past me to the next healer down the road. ...

## A Caravan Passes (`caravan_road_01`)

Trigger: event_fired; conditions: ; root `cv1_01`; repeatable true; displayName Merchant Caravan; canSteal true; tags npc_encounter, flavor, caravan

- **`cv1_01`** [Caravan Master]: A small merchant caravan rumbles past — three wagons, well-guarded, piled with goods under canvas. The lead driver ca...
  - (pragmatic) `cv1_buy` "Buy some travel provisions." -> `cv1_buy_node` {resourceDelta=gold=-5; food=6}
  - (curious) `cv1_ask` "Ask where they are headed." -> `cv1_ask_node`
  - (pragmatic) `cv1_wave` "Wave them on without stopping." -> `end`
- **`cv1_buy_node`** [Caravan Master] autoAdvance -> `end`: The driver tosses down a sack of provisions without even slowing the wagon much, catching your coins in the same moti...
- **`cv1_ask_node`** [Caravan Master] autoAdvance -> `end`: "Markets further down the road — good prices on grain this season, or so we're hoping!" The driver grins, clearly an ...

## Bandit Warning (`caravan_road_02`)

Trigger: event_fired; conditions: ; root `cv2_01`; repeatable true; displayName Merchant Caravan; canSteal true; tags npc_encounter, flavor, caravan

- **`cv2_01`** [Caravan Guard]: A caravan guard flags you down as their wagons roll to a brief halt. "Word of warning — bandits hit a caravan not far...
  - (pragmatic) `cv2_thanks` "Thank them and stay alert." -> `cv2_thanks_node` {moraleDelta=1}
  - (heroic) `cv2_scout` "Offer to scout ahead for trouble." -> `cv2_scout_node` {reputationDelta=3; moraleDelta=2; xpGained=4}
  - (intimidating) `cv2_handle` "Tell them you can handle a few bandits." -> `cv2_handle_node` {moraleDelta=1}
- **`cv2_thanks_node`** [Caravan Guard] autoAdvance -> `end`: "Smart. Eyes open, that's all anyone can do out here." The guard nods and climbs back aboard the wagon as the caravan...
- **`cv2_scout_node`** [Caravan Guard] autoAdvance -> `end`: You move ahead a short distance, checking the treeline and the bends in the road, before waving the caravan onward. "...
- **`cv2_handle_node`** [Caravan Guard] autoAdvance -> `end`: The guard raises an eyebrow but doesn't argue. "Confidence. I like that." They climb back aboard, and the caravan tru...

## Travel Together (`caravan_road_03`)

Trigger: event_fired; conditions: ; root `cv3_01`; repeatable true; displayName Merchant Caravan; canSteal true; tags npc_encounter, flavor, caravan

- **`cv3_01`** [Caravan Master]: The caravan master slows their wagon alongside you. "Heading the same direction, looks like. Roads are safer in numbe...
  - (heroic) `cv3_accept` "Accept gladly." -> `cv3_accept_node` {moraleDelta=4; reputationDelta=1}
  - (pragmatic) `cv3_decline` "Decline — you'll move faster alone." -> `end`
  - (cunning) `cv3_guard` "Accept, but keep a hand near your coin purse." -> `cv3_guard_node` {moraleDelta=2}
- **`cv3_accept_node`** [Caravan Master] autoAdvance -> `end`: The next stretch of road passes easily in the company of the caravan — idle conversation, shared rations, the rhythmi...
- **`cv3_guard_node`** [Narrator] autoAdvance -> `end`: You walk alongside the caravan, friendly enough but watchful — old habits. Nothing untoward happens, of course, and b...

## Lost (`child_road_01`)

Trigger: event_fired; conditions: ; root `ch1_01`; repeatable true; displayName Lost Child; canSteal false; tags npc_encounter, flavor, child

- **`ch1_01`** [Narrator]: A small child sits at the edge of the road, knees pulled up to their chest, crying quietly. There's no one else in si...
  - (heroic) `ch1_help` "Stop and help them find their family." -> `ch1_help_node` {reputationDelta=8; moraleDelta=5; xpGained=8}
  - (curious) `ch1_ask` "Ask what happened." -> `ch1_ask_node` {reputationDelta=6; moraleDelta=4; xpGained=6}
  - (pragmatic) `ch1_move` "You can't help everyone — keep moving." -> `end` {reputationDelta=-5; moraleDelta=-3}
- **`ch1_help_node`** [Narrator] autoAdvance -> `end`: You crouch down, speak gently, and after a few false starts the child manages to point out a path off the main road —...
- **`ch1_ask_node`** [Child] autoAdvance -> `end`: "We were picking berries and I — I couldn't find anyone anymore," the child hiccups. You help them retrace their step...

## A Shortcut? (`child_road_02`)

Trigger: event_fired; conditions: ; root `ch2_01`; repeatable true; displayName Lost Child; canSteal false; tags npc_encounter, flavor, child

- **`ch2_01`** [Child]: A child sitting on a fence post calls out as you pass. "Hey! I know a secret shortcut through the woods! I'll tell yo...
  - (humorous) `ch2_pay` "Pay for the tip." -> `ch2_pay_node` {resourceDelta=gold=-1; moraleDelta=3}
  - (pragmatic) `ch2_decline` "Decline politely." -> `end`
  - (cunning) `ch2_free` "Ask if they'll tell you for free." -> `ch2_free_node` {moraleDelta=1}
- **`ch2_pay_node`** [Child] autoAdvance -> `end`: The child pockets the coin with great solemnity, then leans in conspiratorially. "Okay, so — if you go past the big r...
- **`ch2_free_node`** [Child] autoAdvance -> `end`: The child considers this with great seriousness, then shakes their head firmly. "Nope! Information costs money. That'...

## A Game (`child_road_03`)

Trigger: event_fired; conditions: ; root `ch3_01`; repeatable true; displayName Lost Child; canSteal false; tags npc_encounter, flavor, child

- **`ch3_01`** [Child]: A child runs up alongside you, holding both fists out. "Guess which hand! If you win, you're really smart. If you los...
  - (humorous) `ch3_play` "Play along." -> `ch3_play_node` {moraleDelta=4}
  - (pragmatic) `ch3_no` "No time for games." -> `end`
  - (heroic) `ch3_lose` "Play, and let them win on purpose." -> `ch3_lose_node` {moraleDelta=3; reputationDelta=1}
- **`ch3_play_node`** [Child] autoAdvance -> `end`: You guess wrong — both hands turn out to be empty, which the child finds absolutely hilarious. "You have to admit I'm...
- **`ch3_lose_node`** [Child] autoAdvance -> `end`: You guess "wrong" with theatrical dismay, and the child positively glows with triumph, declaring themselves the smart...

## A Found Treasure (`cd_rex_checkin`)

Trigger: player_initiated; conditions: ; root `rex_ci_01`; repeatable true; tags companion, rex_the_dog, check_in

- **`rex_ci_01`** [Narrator]: Rex trots up and drops something at your feet with enormous pride — a stick, by the look of it, though it's hard to b...
  - (heroic) `rex_ci_throw` "Take the stick and give it a proper throw." -> `rex_ci_throw_node` {moraleDelta=2}
  - (humorous) `rex_ci_admire` "Admire it like the rare treasure he believes it to be." -> `rex_ci_admire_node` {moraleDelta=3}
  - (pragmatic) `rex_ci_ignore` "Step over it and keep walking." -> `end`
- **`rex_ci_throw_node`** [Narrator] autoAdvance -> `end`: Rex tears off after it with the single-minded joy of a creature who has never once considered that this might be a tr...
- **`rex_ci_admire_node`** [Narrator] autoAdvance -> `end`: You turn the stick over with great solemnity, as though appraising fine craftsmanship. Rex's tail nearly knocks you o...

## Still Wound Up (`cd_rex_battle`)

Trigger: player_initiated; conditions: requiredFlag=battle_won_recently; root `rex_b_01`; repeatable false; tags companion, rex_the_dog, post_battle

- **`rex_b_01`** [Narrator]: Rex is still riding the high of the fight, circling you at a trot and occasionally barking at nothing in particular, ...
  - (heroic) `rex_b_ruffle` "Ruffle his fur — he did good." -> `rex_b_ruffle_node` {moraleDelta=2; companionEffect=type=loyalty_boost; companionId=rex_the_dog; magnitude=1}
  - (pragmatic) `rex_b_settle` "Tell him to settle down — eyes on the road." -> `rex_b_settle_node`
  - (curious) `rex_b_sniff` "Let him sniff around the aftermath." -> `rex_b_sniff_node`
- **`rex_b_ruffle_node`** [Narrator] autoAdvance -> `end`: He leans into your hand, tongue lolling, entirely too pleased with himself — and, frankly, he earned it.
- **`rex_b_settle_node`** [Narrator] autoAdvance -> `end`: He quiets, mostly, though his ears stay pricked and alert for several minutes afterward — a habit that's saved you bo...
- **`rex_b_sniff_node`** [Narrator] autoAdvance -> `end`: He noses through the scene with great purpose, learns nothing of obvious value, and seems entirely satisfied with tha...

## Soaked Through (`cd_rex_storm`)

Trigger: player_initiated; conditions: requiredFlag=storm_recently; root `rex_s_01`; repeatable false; tags companion, rex_the_dog, storm

- **`rex_s_01`** [Narrator]: Rex is still drying out from the storm, fur standing up in damp clumps, and he presses himself against your leg with ...
  - (heroic) `rex_s_towel` "Towel him off properly with a spare cloth." -> `rex_s_towel_node` {moraleDelta=2; companionEffect=type=loyalty_boost; companionId=rex_the_dog; magnitude=2}
  - (humorous) `rex_s_rub` "Give him a brisk, undignified rubdown." -> `rex_s_rub_node` {moraleDelta=1}
  - (pragmatic) `rex_s_ignore` "He'll dry on his own eventually." -> `end` {companionEffect=type=loyalty_loss; companionId=rex_the_dog; magnitude=1}
- **`rex_s_towel_node`** [Narrator] autoAdvance -> `end`: He stands very still for it, which for Rex is practically a religious experience, and emerges looking marginally more...
- **`rex_s_rub_node`** [Narrator] autoAdvance -> `end`: He shakes indignantly halfway through, spraying water everywhere, then flops down looking thoroughly betrayed but som...

## Reading the Room (`cd_rex_doubt`)

Trigger: player_initiated; conditions: maxMorale=35; root `rex_d_01`; repeatable false; tags companion, rex_the_dog, doubt

- **`rex_d_01`** [Narrator]: Rex doesn't bound up the way he usually does. Instead he sits a short distance away, ears low, watching you with the ...
  - (heroic) `rex_d_sit` "Sit down with him for a moment." -> `rex_d_sit_node` {moraleDelta=3; companionEffect=type=loyalty_boost; companionId=rex_the_dog; magnitude=1}
  - (pragmatic) `rex_d_pat` "Give him a reassuring pat and keep moving." -> `rex_d_pat_node` {moraleDelta=1}
  - (intimidating) `rex_d_dismiss` "Tell him to knock it off — not now." -> `end` {moraleDelta=-1; companionEffect=type=loyalty_loss; companionId=rex_the_dog; magnitude=1}
- **`rex_d_sit_node`** [Narrator] autoAdvance -> `end`: He shuffles closer and rests his head on your knee, and for a few minutes neither of you needs to be anywhere else. I...
- **`rex_d_pat_node`** [Narrator] autoAdvance -> `end`: He leans into the touch briefly before falling back into step beside you — not fixed, exactly, but a little steadier.

## Familiar Ground (`cd_rex_region`)

Trigger: player_initiated; conditions: minLocationId=1; maxLocationId=10; root `rex_r_01`; repeatable false; tags companion, rex_the_dog, region

- **`rex_r_01`** [Narrator]: Rex's nose goes into overdrive as you pass through the country near Okuna — old scents, old ground. He keeps glancing...
  - (curious) `rex_r_miss` "Wonder if he misses it." -> `rex_r_miss_node`
  - (heroic) `rex_r_home` "Tell him this is home now, wherever you're walking." -> `rex_r_home_node` {moraleDelta=2; companionEffect=type=loyalty_boost; companionId=rex_the_dog; magnitude=1}
  - (pragmatic) `rex_r_keep` "Keep walking — he'll catch up." -> `end`
- **`rex_r_miss_node`** [Narrator] autoAdvance -> `end`: If he does, he doesn't show it for long — by the time you've gone another mile, his attention's already three smells ...
- **`rex_r_home_node`** [Narrator] autoAdvance -> `end`: He looks up at you for a long moment, then presses against your leg once, hard, before trotting on ahead — tail up, l...

## Taking Stock (`cd_emmy_checkin`)

Trigger: player_initiated; conditions: ; root `emmy_ci_01`; repeatable true; tags companion, emmy, check_in

- **`emmy_ci_01`** [Emmy]: Emmy is crouched over her satchel, sorting dried herbs into neat little bundles by feel as much as sight. "How are yo...
  - (heroic) `emmy_ci_honest` "Tell her honestly how you're feeling." -> `emmy_ci_honest_node` {moraleDelta=2}
  - (pragmatic) `emmy_ci_fine` "Say you're fine and change the subject." -> `emmy_ci_fine_node`
  - (humorous) `emmy_ci_joke` "Ask if she has anything for "general weariness of the soul."" -> `emmy_ci_joke_node` {moraleDelta=1}
- **`emmy_ci_honest_node`** [Emmy] autoAdvance -> `end`: She listens without interrupting, nods once when you finish, and tucks a small dried sprig into your pack without com...
- **`emmy_ci_fine_node`** [Emmy] autoAdvance -> `end`: "Mm," she says, in a tone that makes it clear she doesn't believe you for a second — but she lets it go, and goes bac...
- **`emmy_ci_joke_node`** [Emmy] autoAdvance -> `end`: "Afraid not — that one's chronic." She allows herself the ghost of a smile before returning to her sorting.

## After the Fight (`cd_emmy_battle`)

Trigger: player_initiated; conditions: requiredFlag=battle_won_recently; requiredCompanionId=emmy; requiredConversationId=cd_emmy_region; root `emmy_b_01`; repeatable false; chapterOrder 2; tags companion, emmy, post_battle

- **`emmy_b_01`** [Emmy]: Emmy checks you over with quick, practiced hands before you've even fully caught your breath, muttering half to herse...
  - (heroic) `emmy_b_thanks` "Thank her for the fast work." -> `emmy_b_thanks_node` {moraleDelta=1}
  - (curious) `emmy_b_calm` "Ask how she stays so calm in a fight." -> `emmy_b_calm_node`
  - (pragmatic) `emmy_b_wave` "Wave off the fuss — you're fine." -> `emmy_b_wave_node`
- **`emmy_b_thanks_node`** [Emmy] autoAdvance -> `end`: "Don't thank me yet — thank me if none of this gets infected." But there's warmth under the brisk tone, and she finis...
- **`emmy_b_calm_node`** [Emmy] autoAdvance -> `end`: "Practice. And the alternative is panicking, which has never once stitched a wound." She ties off the bandage with a ...
- **`emmy_b_wave_node`** [Emmy] autoAdvance -> `end`: "You're fine until you're not," she says, unmoved, and finishes checking your arm anyway. You let her. It's easier th...

## Keeping Things Dry (`cd_emmy_storm`)

Trigger: player_initiated; conditions: requiredFlag=storm_recently; root `emmy_s_01`; repeatable false; tags companion, emmy, storm

- **`emmy_s_01`** [Emmy]: Emmy spends a long while after the storm carefully unwrapping oilcloth from her satchel, checking each bundle of herb...
  - (curious) `emmy_s_ask` "Ask how bad it would have been if they'd spoiled." -> `emmy_s_ask_node`
  - (heroic) `emmy_s_help` "Offer to help her re-wrap everything properly." -> `emmy_s_help_node` {moraleDelta=1; companionEffect=type=loyalty_boost; companionId=emmy; magnitude=1}
  - (pragmatic) `emmy_s_leave` "Leave her to it." -> `end`
- **`emmy_s_ask_node`** [Emmy] autoAdvance -> `end`: "Weeks of gathering, gone in an afternoon. It's happened before." She says it lightly, but you notice she double-wrap...
- **`emmy_s_help_node`** [Emmy] autoAdvance -> `end`: Between the two of you it goes quickly, and she seems genuinely grateful for the extra hands — and, perhaps, the comp...

## A Quiet Worry (`cd_emmy_doubt`)

Trigger: player_initiated; conditions: maxMorale=35; requiredCompanionId=emmy; requiredConversationId=cd_emmy_battle; minCompanionLoyalty=20; root `emmy_d_01`; repeatable false; chapterOrder 3; tags companion, emmy, doubt

- **`emmy_d_01`** [Emmy]: Emmy doesn't say anything for a while, just walks beside you with her satchel held a little tighter than usual. Event...
  - (heroic) `emmy_d_together` "Tell her you'll figure it out together." -> `emmy_d_together_node` {moraleDelta=3; companionEffect=type=loyalty_boost; companionId=emmy; magnitude=1}
  - (pragmatic) `emmy_d_admit` "Admit you're worried too, but keep moving." -> `emmy_d_admit_node` {moraleDelta=1}
  - (cunning) `emmy_d_reassure` "Tell her not to worry — you'll find more supplies on the way." -> `emmy_d_reassure_node`
- **`emmy_d_together_node`** [Emmy] autoAdvance -> `end`: She glances at you, surprised, then nods slowly. "Together. Right." It's a small thing, but her shoulders ease a litt...
- **`emmy_d_admit_node`** [Emmy] autoAdvance -> `end`: "At least it's not just me, then," she says, with something like relief, and the two of you walk on without needing t...
- **`emmy_d_reassure_node`** [Emmy] autoAdvance -> `end`: She gives you a long, level look — the kind that suggests she's heard that particular promise before, from people who...

## Near Lahonis (`cd_emmy_region`)

Trigger: player_initiated; conditions: minLocationId=5; maxLocationId=15; requiredCompanionId=emmy; root `emmy_r_01`; repeatable false; chapterOrder 1; tags companion, emmy, region

- **`emmy_r_01`** [Emmy]: Emmy slows as the road curves toward familiar country. "Lahonis isn't far from here. I learned most of what I know ab...
  - (curious) `emmy_r_visit` "Ask if you'll pass close enough to visit." -> `emmy_r_visit_node`
  - (heroic) `emmy_r_stop` "Suggest making time to stop, if she'd like." -> `emmy_r_stop_node` {moraleDelta=2; companionEffect=type=loyalty_boost; companionId=emmy; magnitude=1}
  - (pragmatic) `emmy_r_no` "Note that the road doesn't really allow for detours." -> `emmy_r_no_node`
- **`emmy_r_visit_node`** [Emmy] autoAdvance -> `end`: "Maybe close enough to see the rooftops. That'll have to do, I think." She says it without much disappointment — more...
- **`emmy_r_stop_node`** [Emmy] autoAdvance -> `end`: She seems caught off guard by the offer, then shakes her head, smiling faintly. "Another time, maybe. But — thank you...
- **`emmy_r_no_node`** [Emmy] autoAdvance -> `end`: "No, I know," she says, and that's the end of it — though she watches the horizon a little longer than usual before t...

## Maintaining the Edge (`cd_dain_checkin`)

Trigger: player_initiated; conditions: ; root `dain_ci_01`; repeatable true; tags companion, dain, check_in

- **`dain_ci_01`** [Narrator]: Dain sits apart from the others, running a whetstone along his blade in slow, even strokes — a ritual more than a nec...
  - (curious) `dain_ci_ask` "Ask what he's thinking about." -> `dain_ci_ask_node`
  - (pragmatic) `dain_ci_silence` "Sit with him in companionable silence." -> `dain_ci_silence_node`
  - (humorous) `dain_ci_joke` "Ask if the blade is offended by how much attention it gets." -> `dain_ci_joke_node` {moraleDelta=1}
- **`dain_ci_ask_node`** [Dain] autoAdvance -> `end`: Dain pauses. "The road behind. The road ahead. Which parts of each I'd rather forget." He doesn't elaborate, but does...
- **`dain_ci_silence_node`** [Narrator] autoAdvance -> `end`: He nods once, acknowledging you, and the two of you sit without speaking until the stone's rhythm becomes its own kin...
- **`dain_ci_joke_node`** [Dain] autoAdvance -> `end`: A long pause. "It has never complained." He doesn't smile, but something in his eyes suggests he might be enjoying th...

## After the Steel (`cd_dain_battle`)

Trigger: player_initiated; conditions: requiredFlag=battle_won_recently; requiredCompanionId=dain; requiredConversationId=cd_dain_region; root `dain_b_01`; repeatable false; chapterOrder 2; tags companion, dain, post_battle

- **`dain_b_01`** [Dain]: Dain cleans his blade with the same unhurried care he gives everything, eyes fixed on some middle distance. "Clean ki...
  - (heroic) `dain_b_aspire` "Tell him you're trying to live up to that standard." -> `dain_b_aspire_node` {moraleDelta=1; companionEffect=type=loyalty_boost; companionId=dain; magnitude=1}
  - (curious) `dain_b_ask` "Ask what "wasted motion" means to a warrior like him." -> `dain_b_ask_node`
  - (pragmatic) `dain_b_nod` "Just nod and move on." -> `dain_b_nod_node`
- **`dain_b_aspire_node`** [Dain] autoAdvance -> `end`: He studies you for a moment, then gives the smallest of nods — from Dain, this is practically a parade.
- **`dain_b_ask_node`** [Dain] autoAdvance -> `end`: "Fear. Anger. Both make you slower, not faster, whatever the songs say. Strip those away, and what's left is just... ...
- **`dain_b_nod_node`** [Narrator] autoAdvance -> `end`: He returns to his blade without further comment, which from Dain is its own kind of approval.

## Weathering It (`cd_dain_storm`)

Trigger: player_initiated; conditions: requiredFlag=storm_recently; root `dain_s_01`; repeatable false; tags companion, dain, storm

- **`dain_s_01`** [Narrator]: Dain stands at the edge of camp long after the storm passes, watching the clouds break apart over the horizon, seemin...
  - (curious) `dain_s_ask` "Ask if storms like that bother the Qanisi." -> `dain_s_ask_node`
  - (heroic) `dain_s_dry` "Suggest he get out of the wet clothes before he catches a chill." -> `dain_s_dry_node` {companionEffect=type=loyalty_boost; companionId=dain; magnitude=1}
  - (pragmatic) `dain_s_remark` "Comment that he looks like he's carved from the same stone as the cliffs." -> `dain_s_remark_node`
- **`dain_s_ask_node`** [Dain] autoAdvance -> `end`: "The mountains where I trained see worse, more often. This—" he gestures at the dripping camp "—is a light afternoon."
- **`dain_s_dry_node`** [Dain] autoAdvance -> `end`: He glances down at himself as if noticing for the first time, then allows, "...A reasonable point," before finally mo...
- **`dain_s_remark_node`** [Dain] autoAdvance -> `end`: He doesn't quite smile, but something near it crosses his face. "I've been called worse."

## The Weight of It (`cd_dain_doubt`)

Trigger: player_initiated; conditions: maxMorale=35; requiredCompanionId=dain; requiredConversationId=cd_dain_battle; minCompanionLoyalty=20; root `dain_d_01`; repeatable false; chapterOrder 3; tags companion, dain, doubt

- **`dain_d_01`** [Dain]: Dain falls into step beside you without a word, matching his pace to yours. After a while: "Morale is a resource, sam...
  - (heroic) `dain_d_ask` "Ask what he did, in those companies, to hold things together." -> `dain_d_ask_node` {moraleDelta=3; companionEffect=type=loyalty_boost; companionId=dain; magnitude=1}
  - (pragmatic) `dain_d_admit` "Admit you don't have an easy answer for that." -> `dain_d_admit_node` {moraleDelta=1}
  - (curious) `dain_d_worried` "Ask if he's worried about this company." -> `dain_d_worried_node`
- **`dain_d_ask_node`** [Dain] autoAdvance -> `end`: "Small things. Shared a meal. Told a bad joke. Reminded people why they started." He pauses. "It worked more often th...
- **`dain_d_admit_node`** [Dain] autoAdvance -> `end`: "No one does, until it's tested," he says — not unkindly. "That's not a failure. It's just where we are."
- **`dain_d_worried_node`** [Dain] autoAdvance -> `end`: He's quiet for a long moment. "Worried isn't the word. Watchful." He doesn't say more, but he doesn't need to.

## The Eastern Road (`cd_dain_region`)

Trigger: player_initiated; conditions: minLocationId=15; maxLocationId=25; requiredCompanionId=dain; root `dain_r_01`; repeatable false; chapterOrder 1; tags companion, dain, region

- **`dain_r_01`** [Dain]: Dain studies the terrain as it changes, something almost like recognition in his expression. "I've walked this stretc...
  - (curious) `dain_r_company` "Ask about the company he walked it with before." -> `dain_r_company_node`
  - (heroic) `dain_r_glad` "Ask if he's glad to be walking it again." -> `dain_r_glad_node` {companionEffect=type=loyalty_boost; companionId=dain; magnitude=1}
  - (pragmatic) `dain_r_changed` "Ask if anything's changed, then." -> `dain_r_changed_node`
- **`dain_r_company_node`** [Dain] autoAdvance -> `end`: "Soldiers. Most of them aren't anymore — discharged, or worse. I think about them when I pass through here. Hard not ...
- **`dain_r_glad_node`** [Dain] autoAdvance -> `end`: He considers this longer than the question seems to warrant. "...Yes. I think I am." It sounds like it costs him some...
- **`dain_r_changed_node`** [Dain] autoAdvance -> `end`: "The road, no. What I notice now that I didn't then — that does." He doesn't elaborate, but he walks a little straigh...

## Scouting Ahead (`cd_joe_checkin`)

Trigger: player_initiated; conditions: ; root `joe_ci_01`; repeatable true; tags companion, joe, check_in

- **`joe_ci_01`** [Joe]: Joe falls into step beside you, already talking. "So I was thinking — the road forks up ahead, and I scouted both rou...
  - (curious) `joe_ci_boring` "The boring details, please." -> `joe_ci_boring_node` {moraleDelta=1}
  - (humorous) `joe_ci_short` "Just the short version — surprise me." -> `joe_ci_short_node` {moraleDelta=2}
  - (pragmatic) `joe_ci_fast` "Whichever route is faster." -> `joe_ci_fast_node`
- **`joe_ci_boring_node`** [Joe] autoAdvance -> `end`: He launches into an enthusiastic, occasionally tangent-heavy breakdown of grade, footing, and one suspicious-looking ...
- **`joe_ci_short_node`** [Joe] autoAdvance -> `end`: "Left fork's got a great view. Right fork's got a guy selling suspiciously good pies. That's the whole report." He lo...
- **`joe_ci_fast_node`** [Joe] autoAdvance -> `end`: "Right fork, easy. Wanted an excuse to mention the pies though."

## Reading the Fight (`cd_joe_battle`)

Trigger: player_initiated; conditions: requiredFlag=battle_won_recently; requiredCompanionId=joe; requiredConversationId=cd_joe_region; root `joe_b_01`; repeatable false; chapterOrder 2; tags companion, joe, post_battle

- **`joe_b_01`** [Joe]: Joe's already replaying the fight in his head, gesturing at the terrain where it happened. "Did you see how they trie...
  - (curious) `joe_b_what` "Ask what happened to that caravan." -> `joe_b_what_node`
  - (heroic) `joe_b_watch` "Ask him to keep an eye out for the same trick in future." -> `joe_b_watch_node` {companionEffect=type=loyalty_boost; companionId=joe; magnitude=1}
  - (humorous) `joe_b_expert` "Ask if he's secretly an expert on every kind of ambush." -> `joe_b_expert_node` {moraleDelta=1}
- **`joe_b_what_node`** [Joe] autoAdvance -> `end`: "Lost two wagons before someone finally spotted the second group. Lesson stuck, though — that's why I'm always checki...
- **`joe_b_watch_node`** [Joe] autoAdvance -> `end`: "Already on it," he says, with the satisfaction of someone whose job has just been validated. "Knew that habit would ...
- **`joe_b_expert_node`** [Joe] autoAdvance -> `end`: "Expert's a strong word. 'Survivor with good instincts' is more accurate. But I'll take expert."

## Reading the Sky (`cd_joe_storm`)

Trigger: player_initiated; conditions: requiredFlag=storm_recently; root `joe_s_01`; repeatable false; tags companion, joe, storm

- **`joe_s_01`** [Joe]: Joe squints up at the clearing sky with the air of someone reviewing his own work. "Saw that one coming, for what it'...
  - (curious) `joe_s_explain` "Ask him to explain the warning signs for next time." -> `joe_s_explain_node` {moraleDelta=1}
  - (pragmatic) `joe_s_fine` "Tell him not to worry about it — storms happen." -> `joe_s_fine_node`
  - (humorous) `joe_s_feeling` "Ask if he has a 'feeling' about tomorrow's weather too." -> `joe_s_feeling_node` {moraleDelta=1}
- **`joe_s_explain_node`** [Joe] autoAdvance -> `end`: He talks you through it — cloud color, wind shift, the particular quiet that settles over birds before a storm. It's ...
- **`joe_s_fine_node`** [Joe] autoAdvance -> `end`: "Appreciate that. Still gonna mention it next time, though. Old habit."
- **`joe_s_feeling_node`** [Joe] autoAdvance -> `end`: He squints theatrically at the horizon. "...Feeling's saying 'probably fine.' Strong endorsement, I know."

## Forced Cheer (`cd_joe_doubt`)

Trigger: player_initiated; conditions: maxMorale=35; requiredCompanionId=joe; requiredConversationId=cd_joe_battle; minCompanionLoyalty=20; root `joe_d_01`; repeatable false; chapterOrder 3; tags companion, joe, doubt

- **`joe_d_01`** [Joe]: Joe's usual stream of chatter has thinned to almost nothing, which is somehow more noticeable than if he'd stopped ta...
  - (heroic) `joe_d_good` "Ask him to tell you something good — anything." -> `joe_d_good_node` {moraleDelta=3; companionEffect=type=loyalty_boost; companionId=joe; magnitude=1}
  - (pragmatic) `joe_d_agree` "Agree, and ask if he's doing alright too." -> `joe_d_agree_node` {moraleDelta=1}
  - (humorous) `joe_d_thanks` "Tell him his commentary is part of what's keeping people going." -> `joe_d_thanks_node`
- **`joe_d_good_node`** [Joe] autoAdvance -> `end`: He thinks for a moment, then brightens — genuinely this time. "Okay — okay, I've got one." And he does have one, and ...
- **`joe_d_agree_node`** [Joe] autoAdvance -> `end`: "Yeah. Mostly." He manages a small, real smile. "Thanks for asking, though. Means something."
- **`joe_d_thanks_node`** [Joe] autoAdvance -> `end`: He looks startled, then genuinely pleased. "Yeah? Okay. Yeah, I can do that." And, true to form, he does.

## Almost Home (`cd_joe_region`)

Trigger: player_initiated; conditions: minLocationId=30; maxLocationId=40; requiredCompanionId=joe; root `joe_r_01`; repeatable false; chapterOrder 1; tags companion, joe, region

- **`joe_r_01`** [Joe]: Joe's pace picks up noticeably as Kita comes into view in the distance. "There it is. Used to scout these roads for h...
  - (curious) `joe_r_miss` "Ask if he misses it." -> `joe_r_miss_node`
  - (heroic) `joe_r_stop` "Ask if he wants to stop in, even briefly." -> `joe_r_stop_node` {companionEffect=type=loyalty_boost; companionId=joe; magnitude=1}
  - (humorous) `joe_r_jenn` "Ask if Jenn still owes him money from whatever bet they had going." -> `joe_r_jenn_node` {moraleDelta=1}
- **`joe_r_miss_node`** [Joe] autoAdvance -> `end`: "Sometimes. Mostly I miss knowing every street and every shortcut. Out here, I'm just guessing like everyone else." H...
- **`joe_r_stop_node`** [Joe] autoAdvance -> `end`: He hesitates, clearly tempted, then shakes his head. "Better to keep moving. But — thanks for offering. Means somethi...
- **`joe_r_jenn_node`** [Joe] autoAdvance -> `end`: He laughs. "She'll say I owe HER. We've been 'settling that bet' for two years. I think we both just like the excuse ...

## A Verse in Progress (`cd_jenn_checkin`)

Trigger: player_initiated; conditions: ; root `jenn_ci_01`; repeatable true; tags companion, jenn, check_in

- **`jenn_ci_01`** [Narrator]: Jenn walks with her eyes half-closed, lips moving silently as she works through some internal verse, occasionally mut...
  - (curious) `jenn_ci_ask` "Ask what she's working on." -> `jenn_ci_ask_node` {moraleDelta=1}
  - (humorous) `jenn_ci_rhyme` "Suggest a terrible rhyme, just to see her reaction." -> `jenn_ci_rhyme_node` {moraleDelta=2}
  - (pragmatic) `jenn_ci_leave` "Leave her to it — looks important." -> `jenn_ci_leave_node`
- **`jenn_ci_ask_node`** [Jenn] autoAdvance -> `end`: "Something about the road. Or maybe about the people on it. Still arguing with myself over which." She doesn't stop m...
- **`jenn_ci_rhyme_node`** [Jenn] autoAdvance -> `end`: She actually pauses, considers your terrible rhyme with theatrical horror, then bursts out laughing. "That's awful. I...
- **`jenn_ci_leave_node`** [Narrator] autoAdvance -> `end`: She gives you a grateful nod, already half-gone again into whatever she's composing.

## Already a Story (`cd_jenn_battle`)

Trigger: player_initiated; conditions: requiredFlag=battle_won_recently; root `jenn_b_01`; repeatable false; tags companion, jenn, post_battle

- **`jenn_b_01`** [Jenn]: Jenn is already humming something under her breath, fitting words to a half-formed tune about the fight you just surv...
  - (heroic) `jenn_b_hear` "Ask to hear how it goes so far." -> `jenn_b_hear_node` {moraleDelta=2; companionEffect=type=loyalty_boost; companionId=jenn; magnitude=1}
  - (humorous) `jenn_b_impress` "Ask her to make you sound more impressive than you actually were." -> `jenn_b_impress_node` {moraleDelta=1}
  - (curious) `jenn_b_neat` "Ask what makes a story 'too neat.'" -> `jenn_b_neat_node`
- **`jenn_b_hear_node`** [Jenn] autoAdvance -> `end`: She hums a few bars, voice low, just for you — rough, unfinished, but already carrying something of what just happene...
- **`jenn_b_impress_node`** [Jenn] autoAdvance -> `end`: "Oh, don't worry," she says, grinning. "By the third verse you'll have personally defeated twice as many of them. Art...
- **`jenn_b_neat_node`** [Jenn] autoAdvance -> `end`: "When everything works out exactly as planned, with no cost. Nobody believes those, and nobody remembers them either."

## Singing Through It (`cd_jenn_storm`)

Trigger: player_initiated; conditions: requiredFlag=storm_recently; root `jenn_s_01`; repeatable false; tags companion, jenn, storm

- **`jenn_s_01`** [Narrator]: Jenn is hoarse — she sang through most of the storm, an old call-and-response meant for exactly this kind of misery, ...
  - (heroic) `jenn_s_thanks` "Thank her for keeping spirits up." -> `jenn_s_thanks_node` {moraleDelta=2; companionEffect=type=loyalty_boost; companionId=jenn; magnitude=1}
  - (curious) `jenn_s_learn` "Ask where she learned that song." -> `jenn_s_learn_node`
  - (humorous) `jenn_s_crow` "Tell her she sounds like a drowned crow now." -> `jenn_s_crow_node` {moraleDelta=1}
- **`jenn_s_thanks_node`** [Jenn] autoAdvance -> `end`: "That's the job," she rasps, but she looks pleased — the kind of pleased that comes from doing something that actuall...
- **`jenn_s_learn_node`** [Jenn] autoAdvance -> `end`: "My grandmother. Sang it on washing day, of all things. Funny what sticks." She smiles, voice cracking slightly on th...
- **`jenn_s_crow_node`** [Jenn] autoAdvance -> `end`: She laughs, which turns into a cough, which turns into more laughing. "A drowned crow who KEPT EVERYONE WALKING, than...

## Running Out of Verses (`cd_jenn_doubt`)

Trigger: player_initiated; conditions: maxMorale=35; root `jenn_d_01`; repeatable false; tags companion, jenn, doubt

- **`jenn_d_01`** [Jenn]: Jenn doesn't hum today. She walks quietly, and when you catch her eye she gives a small, tired shrug. "Even I run out...
  - (heroic) `jenn_d_ok` "Tell her it's alright not to perform today." -> `jenn_d_ok_node` {moraleDelta=3; companionEffect=type=loyalty_boost; companionId=jenn; magnitude=1}
  - (pragmatic) `jenn_d_quiet` "Ask if there's a quiet song instead of a cheerful one." -> `jenn_d_quiet_node` {moraleDelta=2}
  - (humorous) `jenn_d_terrible` "Offer to hum something terrible so she has something to react to." -> `jenn_d_terrible_node` {moraleDelta=2}
- **`jenn_d_ok_node`** [Jenn] autoAdvance -> `end`: Something in her shoulders loosens. "...Thank you. I think I needed someone to say that." She walks beside you in com...
- **`jenn_d_quiet_node`** [Narrator] autoAdvance -> `end`: She thinks about it, then begins something low and slow — not cheerful, but not hopeless either. Just honest. It suit...
- **`jenn_d_terrible_node`** [Jenn] autoAdvance -> `end`: She actually laughs — a real one. "That's... surprisingly close to working. Alright. Maybe I'm not completely out aft...

## Songs From Kita (`cd_jenn_region`)

Trigger: player_initiated; conditions: minLocationId=30; maxLocationId=40; root `jenn_r_01`; repeatable false; tags companion, jenn, region

- **`jenn_r_01`** [Jenn]: Jenn brightens as the road bends toward Kita. "Half my best material came from that town. Drunken arguments, terrible...
  - (humorous) `jenn_r_goat` "Ask about the goat incident specifically." -> `jenn_r_goat_node` {moraleDelta=2}
  - (curious) `jenn_r_perform` "Ask if she'll perform there again someday." -> `jenn_r_perform_node`
  - (heroic) `jenn_r_write` "Suggest she write the goat one down right now, before she forgets." -> `jenn_r_write_node` {companionEffect=type=loyalty_boost; companionId=jenn; magnitude=1}
- **`jenn_r_goat_node`** [Jenn] autoAdvance -> `end`: "Absolutely not. Some stories are better as legend than as fact. You'll just have to imagine the worst version and as...
- **`jenn_r_perform_node`** [Jenn] autoAdvance -> `end`: "Maybe. Joe keeps saying I should. I think he just wants to hear the goat song again, honestly."
- **`jenn_r_write_node`** [Jenn] autoAdvance -> `end`: She actually pulls out a scrap of paper and starts scribbling, tongue between her teeth in concentration. "...You kno...

## Eyes on the Road (`cd_scarface_checkin`)

Trigger: player_initiated; conditions: ; root `scar_ci_01`; repeatable true; tags companion, scarface, check_in

- **`scar_ci_01`** [Scarface]: Scarface walks a half-step behind you, eyes constantly moving — rooftops, treelines, anyone who looks twice. "You wal...
  - (intimidating) `scar_ci_dare` "Tell him you'd like to see someone try." -> `scar_ci_dare_node` {moraleDelta=1; companionEffect=type=loyalty_boost; companionId=scarface; magnitude=1}
  - (curious) `scar_ci_watching` "Ask what he's actually watching for." -> `scar_ci_watching_node`
  - (humorous) `scar_ci_which` "Ask which one he's leaning toward — impressive or concerning." -> `scar_ci_which_node`
- **`scar_ci_dare_node`** [Scarface] autoAdvance -> `end`: He gives a short, genuine laugh — rare for him. "There it is. Alright. Maybe you're not as soft as you look."
- **`scar_ci_watching_node`** [Scarface] autoAdvance -> `end`: "Anyone too interested in your pack. Anyone too interested in not being noticed. Same instinct, different angle." He ...
- **`scar_ci_which_node`** [Scarface] autoAdvance -> `end`: "Concerning. Definitely concerning." But there's no real edge to it — just Scarface being Scarface.

## No Complaints (`cd_scarface_battle`)

Trigger: player_initiated; conditions: requiredFlag=battle_won_recently; root `scar_b_01`; repeatable false; tags companion, scarface, post_battle

- **`scar_b_01`** [Scarface]: Scarface checks the bodies with brisk efficiency — pockets, belts, anything worth taking — before you've even finishe...
  - (heroic) `scar_b_ask` "Ask what he'd have done differently." -> `scar_b_ask_node` {companionEffect=type=loyalty_boost; companionId=scarface; magnitude=1}
  - (intimidating) `scar_b_quiet` "Tell him you don't need the commentary." -> `scar_b_quiet_node`
  - (humorous) `scar_b_praise` "Ask if 'not bad' is the highest praise he's capable of giving." -> `scar_b_praise_node` {moraleDelta=1}
- **`scar_b_ask_node`** [Scarface] autoAdvance -> `end`: He actually answers, briskly but seriously — a couple of small, practical points about positioning. It's the closest ...
- **`scar_b_quiet_node`** [Scarface] autoAdvance -> `end`: He raises both hands, mock-surrender, the ghost of a smirk on his face. "Fine, fine. Just an observation." He goes ba...
- **`scar_b_praise_node`** [Scarface] autoAdvance -> `end`: "From me? Yeah, pretty much. Don't let it go to your head." The almost-smile suggests he doesn't entirely mean that.

## Seen Worse (`cd_scarface_storm`)

Trigger: player_initiated; conditions: requiredFlag=storm_recently; root `scar_s_01`; repeatable false; tags companion, scarface, storm

- **`scar_s_01`** [Scarface]: Scarface barely seems to register the storm's aftermath, already wringing out his coat with the bored efficiency of s...
  - (curious) `scar_s_ask` "Ask what that was like." -> `scar_s_ask_node`
  - (humorous) `scar_s_personal` "Tell him that sounds like a personal problem." -> `scar_s_personal_node` {moraleDelta=1}
  - (pragmatic) `scar_s_agree` "Agree that it could be worse, and leave it at that." -> `scar_s_agree_node`
- **`scar_s_ask_node`** [Scarface] autoAdvance -> `end`: His expression flickers — somewhere between memory and old habit of not talking about it. "Cold. Loud. Better than th...
- **`scar_s_personal_node`** [Scarface] autoAdvance -> `end`: "It WAS a personal problem. Several, actually." He almost smiles, which for Scarface counts as an emotional breakthro...
- **`scar_s_agree_node`** [Scarface] autoAdvance -> `end`: "Could always be worse," he agrees, and goes back to wringing out his coat like the conversation never happened.

## Not Going Soft (`cd_scarface_doubt`)

Trigger: player_initiated; conditions: maxMorale=35; root `scar_d_01`; repeatable false; tags companion, scarface, doubt

- **`scar_d_01`** [Scarface]: Scarface notices the mood before anyone says anything — he always does. He doesn't offer comfort, exactly. Instead: "...
  - (heroic) `scar_d_kind` "Tell him that's oddly close to a kind thing to say." -> `scar_d_kind_node` {moraleDelta=2; companionEffect=type=loyalty_boost; companionId=scarface; magnitude=1}
  - (pragmatic) `scar_d_suggest` "Ask if he has a better suggestion, then." -> `scar_d_suggest_node` {moraleDelta=1}
  - (intimidating) `scar_d_mind` "Tell him to mind his own business." -> `scar_d_mind_node`
- **`scar_d_kind_node`** [Scarface] autoAdvance -> `end`: "Don't push it," he mutters, but there's no real heat in it, and he doesn't walk away either — which, from Scarface, ...
- **`scar_d_suggest_node`** [Scarface] autoAdvance -> `end`: "Find something to actually do. Standing around feeling bad just gives it more time to sink in." Blunt. Also, annoyin...
- **`scar_d_mind_node`** [Narrator] autoAdvance -> `end`: He shrugs, entirely unbothered. "Fine by me." But he doesn't leave, and neither does the observation, which lingers a...

## Old Business in Ualla (`cd_scarface_region`)

Trigger: player_initiated; conditions: minLocationId=50; maxLocationId=60; root `scar_r_01`; repeatable false; tags companion, scarface, region

- **`scar_r_01`** [Scarface]: Scarface goes quiet as the road nears Ualla, eyes flicking toward the town with something more wary than nostalgic. "...
  - (curious) `scar_r_worried` "Ask if you should be worried." -> `scar_r_worried_node`
  - (heroic) `scar_r_handle` "Offer to handle it together if it comes to that." -> `scar_r_handle_node` {companionEffect=type=loyalty_boost; companionId=scarface; magnitude=1}
  - (humorous) `scar_r_list` "Ask exactly how long the list of people is." -> `scar_r_list_node` {moraleDelta=1}
- **`scar_r_worried_node`** [Scarface] autoAdvance -> `end`: "Probably not. Probably." He doesn't sound entirely convinced, but he also doesn't slow down, so you take that as goo...
- **`scar_r_handle_node`** [Scarface] autoAdvance -> `end`: He glances at you, surprised, then shrugs in a way that doesn't quite hide how much that landed. "...Yeah. Alright. G...
- **`scar_r_list_node`** [Scarface] autoAdvance -> `end`: "Long enough that I stopped counting. Short enough that we'll probably be fine." Reassuring. Mostly.

## Light Fingers (`cd_lefty_checkin`)

Trigger: player_initiated; conditions: ; root `lefty_ci_01`; repeatable true; tags companion, lefty_the_crook, check_in

- **`lefty_ci_01`** [Lefty]: Lefty falls into step beside you, hands doing that idle thing they always do — testing the weight of pouches, countin...
  - (humorous) `lefty_ci_probably` "Ask if 'probably' is supposed to be reassuring." -> `lefty_ci_probably_node` {moraleDelta=1}
  - (pragmatic) `lefty_ci_hands` "Tell him to keep his hands where you can see them." -> `lefty_ci_hands_node`
  - (curious) `lefty_ci_offswitch` "Ask if he can ever actually turn it off." -> `lefty_ci_offswitch_node` {moraleDelta=1}
- **`lefty_ci_probably_node`** [Lefty] autoAdvance -> `end`: "It's the best I've got," he admits, grinning. "Take it or leave it."
- **`lefty_ci_hands_node`** [Lefty] autoAdvance -> `end`: He holds both hands up, exaggeratedly visible, still grinning. "There. Happy?"
- **`lefty_ci_offswitch_node`** [Lefty] autoAdvance -> `end`: "Sometimes. On good days. This isn't one of those days, but don't worry — yours is safe. Mostly."

## Spoils (`cd_lefty_battle`)

Trigger: player_initiated; conditions: requiredFlag=battle_won_recently; root `lefty_b_01`; repeatable false; tags companion, lefty_the_crook, post_battle

- **`lefty_b_01`** [Lefty]: Lefty is already moving through the aftermath with practiced speed, pockets, packs, anything not nailed down. "Hey, c...
  - (heroic) `lefty_b_credit` "Tell him 'his job' isn't the only one that mattered." -> `lefty_b_credit_node` {companionEffect=type=loyalty_boost; companionId=lefty_the_crook; magnitude=1}
  - (humorous) `lefty_b_thanks` "Ask if that's his version of a thank-you." -> `lefty_b_thanks_node` {moraleDelta=1}
  - (pragmatic) `lefty_b_loot` "Ask if he found anything good." -> `lefty_b_loot_node`
- **`lefty_b_credit_node`** [Lefty] autoAdvance -> `end`: He pauses, actually looks up from the loot for a second. "...Yeah. Yeah, fair. Wasn't trying to take anything away fr...
- **`lefty_b_thanks_node`** [Lefty] autoAdvance -> `end`: "Obviously. What, you want flowers too?" But he says it without any real bite.
- **`lefty_b_loot_node`** [Lefty] autoAdvance -> `end`: He holds up a small pouch with a satisfied grin. "Enough to make the day worthwhile. Don't ask too many questions abo...

## Wet Pockets (`cd_lefty_storm`)

Trigger: player_initiated; conditions: requiredFlag=storm_recently; root `lefty_s_01`; repeatable false; tags companion, lefty_the_crook, storm

- **`lefty_s_01`** [Lefty]: Lefty is in a foul mood, picking through a sodden pack with visible disgust. "Everything's wet. Everything. You know ...
  - (humorous) `lefty_s_hardship` "Tell him that sounds like a real hardship." -> `lefty_s_hardship_node` {moraleDelta=1}
  - (pragmatic) `lefty_s_dry` "Suggest he dry his gear by the fire." -> `lefty_s_dry_node`
  - (curious) `lefty_s_history` "Ask how he got into this profession in the first place." -> `lefty_s_history_node`
- **`lefty_s_hardship_node`** [Lefty] autoAdvance -> `end`: "It IS," he insists, completely serious, and somehow that makes it funnier.
- **`lefty_s_dry_node`** [Lefty] autoAdvance -> `end`: "Already on it," he grumbles, already arranging his things near the flames with surprising care for someone so carele...
- **`lefty_s_history_node`** [Lefty] autoAdvance -> `end`: His usual grin falters, just slightly. "Long story. Short version — when nobody's going to give you anything, you lea...

## Why He Bothers (`cd_lefty_doubt`)

Trigger: player_initiated; conditions: maxMorale=35; root `lefty_d_01`; repeatable false; tags companion, lefty_the_crook, doubt

- **`lefty_d_01`** [Lefty]: Lefty isn't his usual chatty self today — he walks with his hands in his pockets, quiet, until he finally says, almos...
  - (heroic) `lefty_d_good` "Tell him that's not a bad thing to have changed." -> `lefty_d_good_node` {moraleDelta=3; companionEffect=type=loyalty_boost; companionId=lefty_the_crook; magnitude=1}
  - (curious) `lefty_d_changed` "Ask what changed." -> `lefty_d_changed_node`
  - (humorous) `lefty_d_soft` "Tell him not to go soft on you now." -> `lefty_d_soft_node` {moraleDelta=1}
- **`lefty_d_good_node`** [Lefty] autoAdvance -> `end`: He looks at you sideways, like he's checking if you're mocking him. You're not. "...Yeah. Maybe not." He doesn't say ...
- **`lefty_d_changed_node`** [Lefty] autoAdvance -> `end`: "Dunno, exactly. Just... started mattering, who made it through the day. Didn't used to." He shrugs, like the admissi...
- **`lefty_d_soft_node`** [Lefty] autoAdvance -> `end`: "Wouldn't dream of it," he says, with a flicker of his old grin. "Just having a moment. I'll be insufferable again by...

## Unfinished Business (`cd_lefty_region`)

Trigger: player_initiated; conditions: minLocationId=60; maxLocationId=70; root `lefty_r_01`; repeatable false; tags companion, lefty_the_crook, region

- **`lefty_r_01`** [Lefty]: Lefty goes quiet as you near Yichesny, eyes scanning the skyline with something colder than his usual mischief. "Some...
  - (curious) `lefty_r_history` "Ask what kind of history." -> `lefty_r_history_node`
  - (heroic) `lefty_r_back` "Tell him you've got his back if it comes up." -> `lefty_r_back_node` {companionEffect=type=loyalty_boost; companionId=lefty_the_crook; magnitude=1}
  - (humorous) `lefty_r_powerful` "Ask if 'the powerful' is code for someone specific." -> `lefty_r_powerful_node`
- **`lefty_r_history_node`** [Lefty] autoAdvance -> `end`: "The kind where I had nothing, and they had everything, and they made very sure I'd stay that way." His voice is flat...
- **`lefty_r_back_node`** [Lefty] autoAdvance -> `end`: He glances at you, and for once there's no joke ready. "...Thanks. Means something, that."
- **`lefty_r_powerful_node`** [Lefty] autoAdvance -> `end`: "Could be a lot of people, honestly. I was very thorough about making enemies here." The grin returns, but it doesn't...

## A Question Worth Asking (`cd_velma_checkin`)

Trigger: player_initiated; conditions: ; root `velma_ci_01`; repeatable true; tags companion, velma, check_in

- **`velma_ci_01`** [Velma]: Velma walks with her eyes on the horizon, and without any preamble: "Here's one for you — what walks the same road ev...
  - (curious) `velma_ci_river` "Guess: 'a river.'" -> `velma_ci_river_node` {moraleDelta=1}
  - (heroic) `velma_ci_person` "Guess: 'a person who's changed.'" -> `velma_ci_person_node` {companionEffect=type=loyalty_boost; companionId=velma; magnitude=1}
  - (humorous) `velma_ci_noidea` "Admit you have no idea, and ask if there's a prize." -> `velma_ci_noidea_node` {moraleDelta=1}
- **`velma_ci_river_node`** [Velma] autoAdvance -> `end`: "Close. Rivers do that by nature. People have to choose to." She smiles faintly, the riddle apparently only half-answ...
- **`velma_ci_person_node`** [Velma] autoAdvance -> `end`: She looks at you with something like approval. "Better than most answers I get. You've been paying attention."
- **`velma_ci_noidea_node`** [Velma] autoAdvance -> `end`: "The prize is the question itself," she says serenely. "I know. Deeply unsatisfying. I get that a lot."

## What Was Won (`cd_velma_battle`)

Trigger: player_initiated; conditions: requiredFlag=battle_won_recently; root `velma_b_01`; repeatable false; tags companion, velma, post_battle

- **`velma_b_01`** [Velma]: Velma surveys the aftermath without triumph, expression unreadable. "A fight ends. The reasons for it rarely do. I wo...
  - (curious) `velma_b_why` "Ask if she has an answer to that 'why.'" -> `velma_b_why_node`
  - (heroic) `velma_b_safe` "Say that today, at least, it kept people safe." -> `velma_b_safe_node` {companionEffect=type=loyalty_boost; companionId=velma; magnitude=1}
  - (pragmatic) `velma_b_later` "Tell her that's a question for another day." -> `velma_b_later_node`
- **`velma_b_why_node`** [Velma] autoAdvance -> `end`: "Pieces of one. Enough to know it's bigger than any of us. Not enough to know what to do about it yet." She says it w...
- **`velma_b_safe_node`** [Velma] autoAdvance -> `end`: "Today, yes," she agrees, and for once there's no riddle in it — just quiet acknowledgment.
- **`velma_b_later_node`** [Velma] autoAdvance -> `end`: "Most are," she says, with something almost like a smile. "Doesn't stop me asking them anyway."

## What the Storm Leaves (`cd_velma_storm`)

Trigger: player_initiated; conditions: requiredFlag=storm_recently; root `velma_s_01`; repeatable false; tags companion, velma, storm

- **`velma_s_01`** [Velma]: Velma watches the clearing sky with unusual focus. "Everything changes after a storm — the ground, the river's path, ...
  - (curious) `velma_s_literal` "Ask if she means that literally or as a metaphor." -> `velma_s_literal_node` {moraleDelta=1}
  - (heroic) `velma_s_hope` "Say you hope whatever's different is for the better." -> `velma_s_hope_node` {companionEffect=type=loyalty_boost; companionId=velma; magnitude=1}
  - (humorous) `velma_s_dry` "Tell her you were mostly just trying to stay dry." -> `velma_s_dry_node` {moraleDelta=1}
- **`velma_s_literal_node`** [Velma] autoAdvance -> `end`: "Both, usually. That's rather the point." She says it lightly, but there's real thought behind the words.
- **`velma_s_hope_node`** [Velma] autoAdvance -> `end`: "So do I," she says, quietly, and for a moment the careful distance she usually keeps seems to soften.
- **`velma_s_dry_node`** [Velma] autoAdvance -> `end`: She laughs — a rare, genuine sound. "A perfectly reasonable priority. The metaphors can wait until you're dry."

## An Answerless Riddle (`cd_velma_doubt`)

Trigger: player_initiated; conditions: maxMorale=35; root `velma_d_01`; repeatable false; tags companion, velma, doubt

- **`velma_d_01`** [Velma]: Velma doesn't offer a riddle today — and somehow that's more unsettling than anything she might have said. When you a...
  - (heroic) `velma_d_noneed` "Tell her she doesn't need to have all the answers." -> `velma_d_noneed_node` {moraleDelta=3; companionEffect=type=loyalty_boost; companionId=velma; magnitude=1}
  - (pragmatic) `velma_d_honest` "Tell her that not knowing is sometimes the honest answer." -> `velma_d_honest_node` {moraleDelta=2}
  - (curious) `velma_d_question` "Ask what the question even was." -> `velma_d_question_node`
- **`velma_d_noneed_node`** [Velma] autoAdvance -> `end`: She looks at you for a long moment, something unreadable crossing her face. "...No. I suppose I don't." It isn't reli...
- **`velma_d_honest_node`** [Velma] autoAdvance -> `end`: "Perhaps," she allows, slowly. "I'm not entirely comfortable with that kind of honesty. But perhaps."
- **`velma_d_question_node`** [Velma] autoAdvance -> `end`: "Whether we're enough for what's coming." She shakes her head, almost to herself. "Not the kind of thing I can riddle...

## Halls of Yichesny (`cd_velma_region`)

Trigger: player_initiated; conditions: minLocationId=60; maxLocationId=70; root `velma_r_01`; repeatable false; tags companion, velma, region

- **`velma_r_01`** [Velma]: Velma's pace slows as Yichesny comes into view, something almost wistful in her expression. "I spent years in the arc...
  - (curious) `velma_r_useless` "Ask what she learned that wasn't useful." -> `velma_r_useless_node`
  - (heroic) `velma_r_visit` "Ask if she'd like to visit the archives again." -> `velma_r_visit_node` {companionEffect=type=loyalty_boost; companionId=velma; magnitude=1}
  - (humorous) `velma_r_quiet` "Ask if she misses the quiet." -> `velma_r_quiet_node`
- **`velma_r_useless_node`** [Velma] autoAdvance -> `end`: "Mostly, that knowing things and being able to act on them are very different skills. The archives taught me the firs...
- **`velma_r_visit_node`** [Velma] autoAdvance -> `end`: She considers this, surprised by the offer. "...Perhaps. If there's time. Thank you for asking."
- **`velma_r_quiet_node`** [Velma] autoAdvance -> `end`: "Some days, terribly," she admits, with a small smile. "Other days, I remember how loud the silence could be, and I'm...

## Terms of the Contract (`cd_ivan_checkin`)

Trigger: player_initiated; conditions: ; root `ivan_ci_01`; repeatable true; tags companion, ivan, check_in

- **`ivan_ci_01`** [Ivan]: Ivan walks with the steady, unhurried pace of a man who has been paid by the day for a very long time. "Still on sche...
  - (pragmatic) `ivan_ci_confirm` "Confirm that yes, the terms still stand." -> `ivan_ci_confirm_node`
  - (humorous) `ivan_ci_else` "Ask if he ever thinks about anything besides the contract." -> `ivan_ci_else_node` {moraleDelta=1}
  - (curious) `ivan_ci_stopped` "Ask what he'd do if the pay stopped." -> `ivan_ci_stopped_node`
- **`ivan_ci_confirm_node`** [Ivan] autoAdvance -> `end`: "Good." That's it. That's the whole response. He keeps walking, apparently satisfied.
- **`ivan_ci_else_node`** [Ivan] autoAdvance -> `end`: He actually considers this, like it's a more interesting question than he expected. "Sometimes. Usually about food. G...
- **`ivan_ci_stopped_node`** [Ivan] autoAdvance -> `end`: "Then I'd have a different conversation with whoever stopped paying it." He says it without menace — just fact. "Hasn...

## Professional Assessment (`cd_ivan_battle`)

Trigger: player_initiated; conditions: requiredFlag=battle_won_recently; root `ivan_b_01`; repeatable false; tags companion, ivan, post_battle

- **`ivan_b_01`** [Ivan]: Ivan wipes down his weapon with brisk, practiced motions, already running through the fight in his head. "Sloppy in p...
  - (heroic) `ivan_b_sloppy` "Ask what was sloppy, specifically." -> `ivan_b_sloppy_node` {companionEffect=type=loyalty_boost; companionId=ivan; magnitude=1}
  - (humorous) `ivan_b_nicest` "Tell him 'acceptable' might be the nicest thing he's said." -> `ivan_b_nicest_node` {moraleDelta=1}
  - (pragmatic) `ivan_b_alive` "Agree — nobody died, that's what matters." -> `ivan_b_alive_node`
- **`ivan_b_sloppy_node`** [Ivan] autoAdvance -> `end`: He gives you an actual rundown — short, clipped, but genuinely useful, the kind of feedback that comes from someone w...
- **`ivan_b_nicest_node`** [Ivan] autoAdvance -> `end`: "Don't get used to it," he says, but there's the faintest twitch at the corner of his mouth that might, charitably, b...
- **`ivan_b_alive_node`** [Ivan] autoAdvance -> `end`: "That's what matters," he agrees, sheathing his weapon. "Everything else is just notes for next time."

## Seen Worse Weather (`cd_ivan_storm`)

Trigger: player_initiated; conditions: requiredFlag=storm_recently; root `ivan_s_01`; repeatable false; tags companion, ivan, storm

- **`ivan_s_01`** [Ivan]: Ivan barely breaks stride through the storm's aftermath, mud and all, like it's simply part of the day's work. "Worke...
  - (curious) `ivan_s_kell` "Ask about the Kell border." -> `ivan_s_kell_node`
  - (humorous) `ivan_s_fazes` "Ask if anything actually fazes him." -> `ivan_s_fazes_node` {moraleDelta=1}
  - (pragmatic) `ivan_s_worse` "Agree it could be worse and move on." -> `ivan_s_worse_node`
- **`ivan_s_kell_node`** [Ivan] autoAdvance -> `end`: "Cold enough to crack steel. Contracts up there paid well for a reason." He doesn't elaborate further, but there's a ...
- **`ivan_s_fazes_node`** [Ivan] autoAdvance -> `end`: He actually pauses to consider this, seriously. "Running out of arrows. That's about it."
- **`ivan_s_worse_node`** [Ivan] autoAdvance -> `end`: "Could be worse," he agrees, and that's the end of the conversation, as far as he's concerned.

## An Unreadable Crack (`cd_ivan_doubt`)

Trigger: player_initiated; conditions: maxMorale=35; root `ivan_d_01`; repeatable false; tags companion, ivan, doubt

- **`ivan_d_01`** [Ivan]: Ivan doesn't usually have much to say about morale — that's not his department, as far as he's concerned. But today, ...
  - (heroic) `ivan_d_alright` "Ask if he's alright too." -> `ivan_d_alright_node` {moraleDelta=2; companionEffect=type=loyalty_boost; companionId=ivan; magnitude=1}
  - (pragmatic) `ivan_d_agree` "Agree, and leave it at that." -> `ivan_d_agree_node`
  - (humorous) `ivan_d_human` "Tell him that's the most human thing you've ever heard him say." -> `ivan_d_human_node` {moraleDelta=1}
- **`ivan_d_alright_node`** [Ivan] autoAdvance -> `end`: He's quiet for a moment. "...Fine. Just an observation." But he doesn't walk away immediately, and that, for Ivan, sa...
- **`ivan_d_agree_node`** [Narrator] autoAdvance -> `end`: He nods once, like that settles something, and the two of you walk on without further words. Sometimes that's enough.
- **`ivan_d_human_node`** [Ivan] autoAdvance -> `end`: "Don't get used to it," he mutters, and the brief crack in his composure seals back over — but not quite as completel...

## Where He Was Hired (`cd_ivan_region`)

Trigger: player_initiated; conditions: minLocationId=85; maxLocationId=95; root `ivan_r_01`; repeatable false; tags companion, ivan, region

- **`ivan_r_01`** [Ivan]: Ivan slows slightly as the road nears Shishy's Tavern, eyes scanning the building with something like recognition. "P...
  - (curious) `ivan_r_info` "Ask what kind of information you can get at a place like that." -> `ivan_r_info_node`
  - (heroic) `ivan_r_regret` "Ask if he ever regrets taking this particular job." -> `ivan_r_regret_node` {companionEffect=type=loyalty_boost; companionId=ivan; magnitude=1}
  - (humorous) `ivan_r_ale` "Ask if the ale's really that good." -> `ivan_r_ale_node` {moraleDelta=1}
- **`ivan_r_info_node`** [Ivan] autoAdvance -> `end`: "Who's hiring, who's hiding, who's about to be neither." He says it like a simple statement of fact, which, to him, i...
- **`ivan_r_regret_node`** [Ivan] autoAdvance -> `end`: He's quiet for a moment, actually thinking about it. "No," he says finally. "Strange, given how it started. But no."
- **`ivan_r_ale_node`** [Ivan] autoAdvance -> `end`: "It's ale," he says, with the air of a man who has had much worse and is therefore satisfied with merely adequate.

## An Odd Little Ritual (`cd_ick_checkin`)

Trigger: player_initiated; conditions: ; root `ick_ci_01`; repeatable true; tags companion, ick_the_rat, check_in

- **`ick_ci_01`** [Narrator]: Ick is arranging small stones in a careful spiral near the camp, pausing every so often to consider his work with wha...
  - (curious) `ick_ci_watch` "Watch and try to figure out the pattern." -> `ick_ci_watch_node` {moraleDelta=1}
  - (humorous) `ick_ci_addstone` "Add a stone of your own and see what happens." -> `ick_ci_addstone_node` {moraleDelta=2}
  - (pragmatic) `ick_ci_leave` "Leave him to it — probably best not to disturb whatever this is." -> `ick_ci_leave_node`
- **`ick_ci_watch_node`** [Narrator] autoAdvance -> `end`: The longer you watch, the less random it seems — and the more you start to wonder if that's a comforting thought or n...
- **`ick_ci_addstone_node`** [Narrator] autoAdvance -> `end`: Ick studies your stone for a long moment, then very deliberately moves it to what is, you have to admit, a much bette...
- **`ick_ci_leave_node`** [Narrator] autoAdvance -> `end`: Ick doesn't look up, but his tail gives a single approving flick, as though grading your judgment and finding it acce...

## Too Much Understanding (`cd_ick_battle`)

Trigger: player_initiated; conditions: requiredFlag=battle_won_recently; root `ick_b_01`; repeatable false; tags companion, ick_the_rat, post_battle

- **`ick_b_01`** [Narrator]: While everyone else catches their breath, Ick sits very still, staring at the fallen enemies with an expression that ...
  - (curious) `ick_b_watch` "Watch to see what he does next." -> `ick_b_watch_node`
  - (heroic) `ick_b_nudge` "Nudge him gently, just to break the moment." -> `ick_b_nudge_node` {companionEffect=type=loyalty_boost; companionId=ick_the_rat; magnitude=1}
  - (humorous) `ick_b_joke` "Joke that he's planning something." -> `ick_b_joke_node` {moraleDelta=1}
- **`ick_b_watch_node`** [Narrator] autoAdvance -> `end`: Eventually Ick simply turns away and trots back toward you, tail held normally again, as if nothing happened at all. ...
- **`ick_b_nudge_node`** [Narrator] autoAdvance -> `end`: Ick blinks, shakes himself once, and is suddenly, completely himself again — scurrying over for attention like any or...
- **`ick_b_joke_node`** [Narrator] autoAdvance -> `end`: Ick looks up at you, and you could swear — just for a second — there's something amused in those small dark eyes. The...

## Surprisingly Composed (`cd_ick_storm`)

Trigger: player_initiated; conditions: requiredFlag=storm_recently; root `ick_s_01`; repeatable false; tags companion, ick_the_rat, storm

- **`ick_s_01`** [Narrator]: While the rest of camp shivers and grumbles through the storm's aftermath, Ick burrows contentedly into the folds of ...
  - (humorous) `ick_s_share` "Ask him to share whatever secret he knows about staying warm." -> `ick_s_share_node` {moraleDelta=1}
  - (curious) `ick_s_what` "Wonder, not for the first time, what exactly he is." -> `ick_s_what_node`
  - (heroic) `ick_s_glad` "Be glad, at least, that someone's comfortable." -> `ick_s_glad_node` {companionEffect=type=loyalty_boost; companionId=ick_the_rat; magnitude=1}
- **`ick_s_share_node`** [Narrator] autoAdvance -> `end`: Ick says nothing, obviously, but he does shuffle over very slightly to share the warmest spot in the pack — which fee...
- **`ick_s_what_node`** [Narrator] autoAdvance -> `end`: Not for the first time, you get no answer — just a small, dark-eyed look that seems to say the question is the wrong ...
- **`ick_s_glad_node`** [Narrator] autoAdvance -> `end`: Ick peeks out at you, and — you could swear — does something that looks remarkably like a shrug, before burrowing bac...

## A Small Comfort (`cd_ick_doubt`)

Trigger: player_initiated; conditions: maxMorale=35; root `ick_d_01`; repeatable false; tags companion, ick_the_rat, doubt

- **`ick_d_01`** [Narrator]: As the mood around camp turns heavy, Ick climbs, unprompted, onto your shoulder, and simply stays there — a small, wa...
  - (heroic) `ick_d_let` "Let him stay, and feel a little steadier for it." -> `ick_d_let_node` {moraleDelta=3; companionEffect=type=loyalty_boost; companionId=ick_the_rat; magnitude=1}
  - (curious) `ick_d_how` "Wonder how he always seems to know." -> `ick_d_how_node` {moraleDelta=1}
  - (humorous) `ick_d_thanks` "Thank him formally, like he's a tiny, furry counselor." -> `ick_d_thanks_node` {moraleDelta=1}
- **`ick_d_let_node`** [Narrator] autoAdvance -> `end`: He stays there for a long while, through the worst of it, and somehow that's exactly enough.
- **`ick_d_how_node`** [Narrator] autoAdvance -> `end`: You don't get an answer, of course — just that same knowing stillness. But you've stopped being surprised by it, and ...
- **`ick_d_thanks_node`** [Narrator] autoAdvance -> `end`: Ick tilts his head at you, entirely unbothered by the absurdity, and stays exactly where he is. Apparently the appoin...

## Recognition (`cd_ick_region`)

Trigger: player_initiated; conditions: minLocationId=90; maxLocationId=100; root `ick_r_01`; repeatable false; tags companion, ick_the_rat, region

- **`ick_r_01`** [Narrator]: As the Glittering Gate looms into view, Ick goes utterly still on your shoulder — more still than you've ever seen hi...
  - (curious) `ick_r_recognize` "Ask, quietly, if he recognizes this place." -> `ick_r_recognize_node`
  - (heroic) `ick_r_close` "Stay close to him, just in case." -> `ick_r_close_node` {companionEffect=type=loyalty_boost; companionId=ick_the_rat; magnitude=1}
  - (humorous) `ick_r_dramatic` "Tell him it's just a gate, nothing to be dramatic about." -> `ick_r_dramatic_node` {moraleDelta=1}
- **`ick_r_recognize_node`** [Narrator] autoAdvance -> `end`: He doesn't answer, of course. But the stillness lasts until the Gate is well behind you, and only then does he relax,...
- **`ick_r_close_node`** [Narrator] autoAdvance -> `end`: He presses closer against you, and for once, you don't get the sense he's entirely unbothered. Whatever this place me...
- **`ick_r_dramatic_node`** [Narrator] autoAdvance -> `end`: Ick does not dignify this with any reaction whatsoever, which — given everything else about him — feels like a reacti...

## A Glubglub Observation (`cd_glubglub_checkin`)

Trigger: player_initiated; conditions: ; root `glub_ci_01`; repeatable true; tags companion, glubglub_the_goblin, check_in

- **`glub_ci_01`** [Glubglub]: Glubglub bounces along beside you, talking mostly to himself. "Glubglub thinks today is a good day for walking! Very ...
  - (humorous) `glub_ci_word` "Tell him 'roadly' is definitely a word now." -> `glub_ci_word_node` {moraleDelta=2}
  - (curious) `glub_ci_what` "Ask what makes a road 'roadly.'" -> `glub_ci_what_node`
  - (heroic) `glub_ci_agree` "Agree it's a good day for walking." -> `glub_ci_agree_node` {companionEffect=type=loyalty_boost; companionId=glubglub_the_goblin; magnitude=1}
- **`glub_ci_word_node`** [Glubglub] autoAdvance -> `end`: "Glubglub knew it! Glubglub is very good with words. Mostly."
- **`glub_ci_what_node`** [Glubglub] autoAdvance -> `end`: He thinks hard, tongue poking out the side of his mouth. "...Glubglub doesn't know. But this road has it. Other roads...
- **`glub_ci_agree_node`** [Glubglub] autoAdvance -> `end`: "Yes! Yes, exactly!" He practically vibrates with agreement, delighted that someone understands his very important po...

## Glubglub's Heroic Account (`cd_glubglub_battle`)

Trigger: player_initiated; conditions: requiredFlag=battle_won_recently; root `glub_b_01`; repeatable false; tags companion, glubglub_the_goblin, post_battle

- **`glub_b_01`** [Glubglub]: Glubglub is reenacting the battle with enthusiastic, wildly inaccurate gestures. "And THEN Glubglub jumped — like THI...
  - (humorous) `glub_b_six` "Ask if it was really six." -> `glub_b_six_node` {moraleDelta=2}
  - (heroic) `glub_b_remember` "Tell him you definitely remember it that way too." -> `glub_b_remember_node` {companionEffect=type=loyalty_boost; companionId=glubglub_the_goblin; magnitude=1}
  - (pragmatic) `glub_b_note` "Gently note that you don't remember six." -> `glub_b_note_node`
- **`glub_b_six_node`** [Glubglub] autoAdvance -> `end`: "...Maybe two," Glubglub admits, slightly deflating, before perking right back up. "But they were BIG twos!"
- **`glub_b_remember_node`** [Glubglub] autoAdvance -> `end`: Glubglub's whole face lights up. "You SAW it?! Glubglub knew someone saw it!" He looks ready to burst with pride.
- **`glub_b_note_node`** [Glubglub] autoAdvance -> `end`: "Glubglub remembers it different," he says, completely unbothered, already moving on to recounting it a third, even m...

## Wet Goblin, Bad Mood (`cd_glubglub_storm`)

Trigger: player_initiated; conditions: requiredFlag=storm_recently; root `glub_s_01`; repeatable false; tags companion, glubglub_the_goblin, storm

- **`glub_s_01`** [Glubglub]: Glubglub is thoroughly soaked and thoroughly unhappy about it, muttering to himself. "No silver cloud. No silver clou...
  - (humorous) `glub_s_correct` "Gently correct him — it's 'silver lining.'" -> `glub_s_correct_node` {moraleDelta=1}
  - (pragmatic) `glub_s_cloak` "Offer him a dry cloak from your pack." -> `glub_s_cloak_node`
  - (heroic) `glub_s_solidarity` "Tell him you don't approve of it either, for solidarity." -> `glub_s_solidarity_node` {companionEffect=type=loyalty_boost; companionId=glubglub_the_goblin; magnitude=1}
- **`glub_s_correct_node`** [Glubglub] autoAdvance -> `end`: "That is what Glubglub said," he insists, completely unconvinced, water dripping steadily off his nose.
- **`glub_s_cloak_node`** [Glubglub] autoAdvance -> `end`: Glubglub's whole demeanor brightens immediately. "Glubglub accepts! Glubglub accepts very much!" He wraps himself in ...
- **`glub_s_solidarity_node`** [Glubglub] autoAdvance -> `end`: Glubglub looks genuinely touched. "Glubglub is glad someone else also does not approve. Makes the not-approving feel ...

## Glubglub Gets Quiet (`cd_glubglub_doubt`)

Trigger: player_initiated; conditions: maxMorale=35; root `glub_d_01`; repeatable false; tags companion, glubglub_the_goblin, doubt

- **`glub_d_01`** [Glubglub]: Glubglub isn't talking to himself today, which is somehow more worrying than anything he could have said. When you ch...
  - (heroic) `glub_d_notjob` "Tell him it's not his job to fix it, and that's okay." -> `glub_d_notjob_node` {moraleDelta=3; companionEffect=type=loyalty_boost; companionId=glubglub_the_goblin; magnitude=1}
  - (humorous) `glub_d_joke` "Ask for one of his terrible jokes anyway." -> `glub_d_joke_node` {moraleDelta=2}
  - (pragmatic) `glub_d_walking` "Tell him just walking with everyone helps more than he thinks." -> `glub_d_walking_node` {moraleDelta=1}
- **`glub_d_notjob_node`** [Glubglub] autoAdvance -> `end`: Glubglub looks up at you, eyes a little too bright. "...Okay," he says, quietly, and for once doesn't have anything e...
- **`glub_d_joke_node`** [Glubglub] autoAdvance -> `end`: He thinks hard, then offers, very seriously: "Why did the chicken... Glubglub forgets the rest. But it was funny!" So...
- **`glub_d_walking_node`** [Glubglub] autoAdvance -> `end`: Glubglub considers this for a long moment, then nods slowly, looking a little less small. "...Okay. Glubglub can do t...

## Glubglub's Home Turf (`cd_glubglub_region`)

Trigger: player_initiated; conditions: minLocationId=98; maxLocationId=106; root `glub_r_01`; repeatable false; tags companion, glubglub_the_goblin, region

- **`glub_r_01`** [Glubglub]: As the road climbs toward Colrandrir, Glubglub gets noticeably twitchy — equal parts excited and nervous, talking fas...
  - (curious) `glub_r_growup` "Ask what it was like growing up here." -> `glub_r_growup_node`
  - (heroic) `glub_r_guide` "Tell him you're glad he's showing you around." -> `glub_r_guide_node` {companionEffect=type=loyalty_boost; companionId=glubglub_the_goblin; magnitude=1}
  - (humorous) `glub_r_downparts` "Ask what 'the down parts' means exactly." -> `glub_r_downparts_node` {moraleDelta=1}
- **`glub_r_growup_node`** [Glubglub] autoAdvance -> `end`: His enthusiasm dims, just slightly. "Cold. And big. Everything was very big, when Glubglub was little. Still is, real...
- **`glub_r_guide_node`** [Glubglub] autoAdvance -> `end`: Glubglub puffs up with pride immediately, all nerves forgotten. "Glubglub is an excellent guide! The BEST guide! Prob...
- **`glub_r_downparts_node`** [Glubglub] autoAdvance -> `end`: "The parts that are down," Glubglub explains, with the patient tone of someone explaining something very obvious. "As...

## From the Treeline (`cd_mira_checkin`)

Trigger: player_initiated; conditions: ; root `mira_ci_01`; repeatable true; tags companion, mira_thorn, check_in

- **`mira_ci_01`** [Mira]: You don't hear Mira approach — you never do. She's just suddenly there, at the edge of your vision, watching the road...
  - (pragmatic) `mira_ci_relax` "Ask if she ever relaxes." -> `mira_ci_relax_node` {moraleDelta=1}
  - (curious) `mira_ci_lookfor` "Ask what she's looking for, exactly." -> `mira_ci_lookfor_node`
  - (heroic) `mira_ci_thanks` "Thank her for keeping watch." -> `mira_ci_thanks_node` {companionEffect=type=loyalty_boost; companionId=mira_thorn; magnitude=1}
- **`mira_ci_relax_node`** [Mira] autoAdvance -> `end`: "When it's clear," she says. It takes you a moment to realize that, by her own definition, this is her relaxing.
- **`mira_ci_lookfor_node`** [Mira] autoAdvance -> `end`: "Anything that doesn't belong. Usually it's nothing. The times it isn't nothing are why I keep looking."
- **`mira_ci_thanks_node`** [Narrator] autoAdvance -> `end`: She gives you the smallest possible nod — barely a movement at all — but you get the sense it means more than it look...

## Clean Work (`cd_mira_battle`)

Trigger: player_initiated; conditions: requiredFlag=battle_won_recently; root `mira_b_01`; repeatable false; tags companion, mira_thorn, post_battle

- **`mira_b_01`** [Mira]: Mira is already wiping down her blades, expression unreadable as she reviews the fight in her head. "Efficient. Almos...
  - (curious) `mira_b_efficient` "Ask what 'too efficient' means." -> `mira_b_efficient_node`
  - (heroic) `mira_b_needed` "Tell her efficient is exactly what you needed." -> `mira_b_needed_node` {companionEffect=type=loyalty_boost; companionId=mira_thorn; magnitude=1}
  - (humorous) `mira_b_complaining` "Ask if she's complaining about winning too easily." -> `mira_b_complaining_node` {moraleDelta=1}
- **`mira_b_efficient_node`** [Mira] autoAdvance -> `end`: She's quiet for a moment. "Means I didn't have to think. Just... reacted. That's useful. It's also how people stop no...
- **`mira_b_needed_node`** [Mira] autoAdvance -> `end`: "Good," she says simply, and the corner of her mouth moves in something that might, on anyone else, be called a smile.
- **`mira_b_complaining_node`** [Mira] autoAdvance -> `end`: She gives you a long, flat look that suggests she has heard this joke before and was not amused the first time either...

## Cover (`cd_mira_storm`)

Trigger: player_initiated; conditions: requiredFlag=storm_recently; root `mira_s_01`; repeatable false; tags companion, mira_thorn, storm

- **`mira_s_01`** [Mira]: While everyone else huddles miserably against the rain, Mira has already found the best cover available — a rock over...
  - (curious) `mira_s_findspots` "Ask how she always finds spots like this." -> `mira_s_findspots_node`
  - (humorous) `mira_s_practical` "Tell her that's a very practical way to look at being soaked." -> `mira_s_practical_node` {moraleDelta=1}
  - (heroic) `mira_s_settle` "Settle in next to her and say nothing — just keep her company." -> `mira_s_settle_node` {companionEffect=type=loyalty_boost; companionId=mira_thorn; magnitude=1}
- **`mira_s_findspots_node`** [Mira] autoAdvance -> `end`: "Practice. And paying attention to where I'd hide, if I needed to." She says it so matter-of-factly that you're not s...
- **`mira_s_practical_node`** [Mira] autoAdvance -> `end`: She almost smiles. "Someone has to."
- **`mira_s_settle_node`** [Mira] autoAdvance -> `end`: She glances at you, surprised, then says nothing — but she doesn't move away either, and the silence between you feel...

## A Crack in the Shadow (`cd_mira_doubt`)

Trigger: player_initiated; conditions: maxMorale=35; root `mira_d_01`; repeatable false; tags companion, mira_thorn, doubt

- **`mira_d_01`** [Mira]: Mira is harder to find than usual today — even for her. When you do find her, she's sitting alone, just watching the ...
  - (heroic) `mira_d_alright` "Tell her it's alright to just focus on the walking sometimes." -> `mira_d_alright_node` {moraleDelta=3; companionEffect=type=loyalty_boost; companionId=mira_thorn; magnitude=1}
  - (curious) `mira_d_picture` "Ask what she pictures, when she does remember." -> `mira_d_picture_node`
  - (pragmatic) `mira_d_mostpeople` "Tell her that's probably how most people get through it." -> `mira_d_mostpeople_node` {moraleDelta=1}
- **`mira_d_alright_node`** [Mira] autoAdvance -> `end`: She's quiet for a long moment. "...Okay." It's barely a word, but something in her posture eases, just slightly, and ...
- **`mira_d_picture_node`** [Mira] autoAdvance -> `end`: "Nothing good," she says quietly, and doesn't elaborate. But she doesn't pull away when you stay either.
- **`mira_d_mostpeople_node`** [Mira] autoAdvance -> `end`: She considers this, then gives the smallest nod. "...Maybe. That's something, at least."

## Familiar Danger (`cd_mira_region`)

Trigger: player_initiated; conditions: minLocationId=100; maxLocationId=115; root `mira_r_01`; repeatable false; tags companion, mira_thorn, region

- **`mira_r_01`** [Mira]: As the road grows rougher and the shadows longer, Mira seems, if anything, more at ease — moving with quiet familiari...
  - (curious) `mira_r_whatplaces` "Ask what kind of places, exactly." -> `mira_r_whatplaces_node`
  - (heroic) `mira_r_glad` "Tell her you're glad to have someone who knows this ground." -> `mira_r_glad_node` {companionEffect=type=loyalty_boost; companionId=mira_thorn; magnitude=1}
  - (humorous) `mira_r_tips` "Ask if she has any tips for looking that unbothered." -> `mira_r_tips_node` {moraleDelta=1}
- **`mira_r_whatplaces_node`** [Mira] autoAdvance -> `end`: "The kind most people try not to think about." Her tone doesn't invite follow-up, and you don't push — but she doesn'...
- **`mira_r_glad_node`** [Mira] autoAdvance -> `end`: She glances at you, something unreadable in her expression. "...Yeah. Glad to be useful for it." It's as close to war...
- **`mira_r_tips_node`** [Mira] autoAdvance -> `end`: "Stop expecting things to go wrong, and they will anyway. Expect it, and sometimes you're pleasantly surprised." She ...

## Whispers From Inland (`sk_okuna_region`)

Trigger: player_initiated; conditions: locationId=1; minDay=3; root `okuna_r_01`; repeatable true; tags shopkeeper, okuna_general

- **`okuna_r_01`** [The Dockside Trader]: The Dockside Trader leans against a crate, watching the road inland with a frown. "Been hearing odd things from trave...
  - (curious) `okuna_r_what` "Ask what kind of 'odd things.'" -> `okuna_r_what_node`
  - (pragmatic) `okuna_r_thanks` "Thank him for the warning and move on." -> `okuna_r_thanks_node`
  - (humorous) `okuna_r_upsell` "Ask if he's just trying to upsell you on supplies." -> `okuna_r_upsell_node`
- **`okuna_r_what_node`** [The Dockside Trader] autoAdvance -> `end`: "Hard to say, exactly. Soldiers moving the wrong direction. Refugees moving faster than they should. Things that don'...
- **`okuna_r_thanks_node`** [The Dockside Trader] autoAdvance -> `end`: "Mm. Stay sharp, that's all," he says, already turning back to his crates.
- **`okuna_r_upsell_node`** [The Dockside Trader] autoAdvance -> `end`: He barks a short laugh. "Caught me. Mostly. But the warning's real too. Believe what you like."

## A Familiar Face (`sk_okuna_reputation`)

Trigger: player_initiated; conditions: locationId=1; minReputation=50; root `okuna_p_01`; repeatable true; tags shopkeeper, okuna_general

- **`okuna_p_01`** [The Dockside Trader]: The Dockside Trader's eyes light up with recognition as you approach. "Heard your name 'round the docks, you know. Go...
  - (heroic) `okuna_p_thanks` "Thank him for the kind words." -> `okuna_p_thanks_node`
  - (pragmatic) `okuna_p_goodstuff` "Ask what 'the good stuff' is." -> `okuna_p_goodstuff_node` {resourceDelta=gold=10}
  - (humorous) `okuna_p_mostly` "Ask what 'mostly' is doing in that sentence." -> `okuna_p_mostly_node`
- **`okuna_p_thanks_node`** [The Dockside Trader] autoAdvance -> `end`: He waves it off, looking pleased anyway. "Just saying what I hear. Stock's a bit better today, if you're looking."
- **`okuna_p_goodstuff_node`** [The Dockside Trader] autoAdvance -> `end`: He gestures vaguely toward a crate that looks identical to the others, and slides a few coins back across the counter...
- **`okuna_p_mostly_node`** [The Dockside Trader] autoAdvance -> `end`: "Mostly," he repeats, with a wink, and says nothing further — which is somehow more concerning than reassuring.

## The Dockside Trader (`sk_okuna_greeting`)

Trigger: player_initiated; conditions: locationId=1; root `okuna_g_01`; repeatable true; tags shopkeeper, okuna_general

- **`okuna_g_01`** [The Dockside Trader]: The Dockside Trader looks up from sorting crates, giving you an appraising once-over. "Help you find something? Got t...
  - (pragmatic) `okuna_g_selling` "Ask what's selling well lately." -> `okuna_g_selling_node`
  - (humorous) `okuna_g_browsing` "Tell him you're just browsing — for now." -> `okuna_g_browsing_node`
  - (curious) `okuna_g_howlong` "Ask how long he's run this place." -> `okuna_g_howlong_node`
- **`okuna_g_selling_node`** [The Dockside Trader] autoAdvance -> `end`: "Rations, mostly. Folk heading inland buy up everything that doesn't spoil. Smart, really." He nods toward his shelves.
- **`okuna_g_browsing_node`** [The Dockside Trader] autoAdvance -> `end`: "Take your time," he says, already losing interest, going back to his crates.
- **`okuna_g_howlong_node`** [The Dockside Trader] autoAdvance -> `end`: "Long enough to know most faces that come through here. Yours is new. We'll see if it sticks around."

## Talk of the War (`sk_amrik_region`)

Trigger: player_initiated; conditions: locationId=4; minDay=4; root `amrik_r_01`; repeatable true; tags shopkeeper, amrik_trader

- **`amrik_r_01`** [The Village Merchant]: The Village Merchant lowers her voice as she wraps your purchase. "More soldiers passing through than usual lately. N...
  - (curious) `amrik_r_worried` "Ask if she's worried." -> `amrik_r_worried_node`
  - (pragmatic) `amrik_r_useful` "Ask if there's anything useful she's heard specifically." -> `amrik_r_useful_node`
  - (heroic) `amrik_r_doSomething` "Tell her you intend to do something about it." -> `amrik_r_doSomething_node` {reputationDelta=1}
- **`amrik_r_worried_node`** [The Village Merchant] autoAdvance -> `end`: "Always am, a little. But worry doesn't stock shelves, does it?" She manages a tired smile and keeps wrapping.
- **`amrik_r_useful_node`** [The Village Merchant] autoAdvance -> `end`: "Not really — mostly just nerves and rumor. But when this many people get nervous at once, it's usually for a reason."
- **`amrik_r_doSomething_node`** [The Village Merchant] autoAdvance -> `end`: She pauses, looking at you properly for the first time. "...Well. Good. Somebody should." She seems to mean it.

## Word Travels (`sk_amrik_reputation`)

Trigger: player_initiated; conditions: locationId=4; minReputation=50; root `amrik_p_01`; repeatable true; tags shopkeeper, amrik_trader

- **`amrik_p_01`** [The Village Merchant]: The Village Merchant's expression brightens as she recognizes you. "Oh — it's you! We've heard a bit about what you'v...
  - (heroic) `amrik_p_thanks` "Thank her, a little embarrassed by the attention." -> `amrik_p_thanks_node`
  - (humorous) `amrik_p_heard` "Ask exactly what she's heard." -> `amrik_p_heard_node`
  - (pragmatic) `amrik_p_accept` "Accept the discount gratefully and move on." -> `amrik_p_accept_node` {resourceDelta=gold=8}
- **`amrik_p_thanks_node`** [The Village Merchant] autoAdvance -> `end`: "Don't be shy about it," she says warmly. "Good news is rare enough out here. Let people enjoy it."
- **`amrik_p_heard_node`** [The Village Merchant] autoAdvance -> `end`: She grins. "Enough to know you're worth being nice to. That's really all that matters to a shopkeeper."
- **`amrik_p_accept_node`** [The Village Merchant] autoAdvance -> `end`: "Of course," she says, already adjusting the price with practiced ease. "Least I can do."

## The Village Merchant (`sk_amrik_greeting`)

Trigger: player_initiated; conditions: locationId=4; root `amrik_g_01`; repeatable true; tags shopkeeper, amrik_trader

- **`amrik_g_01`** [The Village Merchant]: The Village Merchant greets you with the easy warmth of someone who's spent years getting to know everyone who passes...
  - (pragmatic) `amrik_g_popular` "Ask what's been popular with other travelers." -> `amrik_g_popular_node`
  - (curious) `amrik_g_news` "Ask if she's heard any interesting news lately." -> `amrik_g_news_node`
  - (humorous) `amrik_g_shelves` "Tell her you're mostly here to admire the shelves." -> `amrik_g_shelves_node`
- **`amrik_g_popular_node`** [The Village Merchant] autoAdvance -> `end`: "Healing potions, mostly, and warm cloaks once the nights start getting colder. Practical types, travelers."
- **`amrik_g_news_node`** [The Village Merchant] autoAdvance -> `end`: "Oh, plenty. A traveling troupe — the Crimson Circuit — camped two towns east and left everyone poorer and happier. T...
- **`amrik_g_shelves_node`** [The Village Merchant] autoAdvance -> `end`: She laughs warmly. "Well, they are very nice shelves. I dust them myself."

## Rough Travelers (`sk_kanlin_region`)

Trigger: player_initiated; conditions: locationId=6; minDay=6; root `kanlin_r_01`; repeatable true; tags shopkeeper, kanlin_waystation

- **`kanlin_r_01`** [Kanlin]: Kanlin glances toward the door before speaking, voice lowered. "Been seeing rougher sorts coming through the waystati...
  - (pragmatic) `kanlin_r_thanks` "Thank him for the heads-up." -> `kanlin_r_thanks_node`
  - (curious) `kanlin_r_trouble` "Ask if he's had any trouble himself." -> `kanlin_r_trouble_node`
  - (heroic) `kanlin_r_offer` "Offer to keep an eye out for trouble while you're here." -> `kanlin_r_offer_node` {reputationDelta=1}
- **`kanlin_r_thanks_node`** [Kanlin] autoAdvance -> `end`: "Just looking out for paying customers," he says, with a small nod, already moving on to the next task.
- **`kanlin_r_trouble_node`** [Kanlin] autoAdvance -> `end`: "Nothing I couldn't handle. But it adds up, you know? Wears on a place, having to watch the door all the time."
- **`kanlin_r_offer_node`** [Kanlin] autoAdvance -> `end`: He looks genuinely relieved. "That'd... actually help, honestly. Appreciated."

## A Cautious Welcome (`sk_kanlin_reputation`)

Trigger: player_initiated; conditions: locationId=6; maxReputation=25; root `kanlin_p_01`; repeatable true; tags shopkeeper, kanlin_waystation

- **`kanlin_p_01`** [Kanlin]: Kanlin's friendly demeanor cools noticeably as he recognizes you. "...Heard a few things about you, traveler. Nothing...
  - (intimidating) `kanlin_p_notrouble` "Tell him you're not here to cause trouble." -> `kanlin_p_notrouble_node`
  - (pragmatic) `kanlin_p_agree` "Agree — quick and simple works fine." -> `kanlin_p_agree_node`
  - (humorous) `kanlin_p_heard` "Ask exactly what he's heard, out of curiosity." -> `kanlin_p_heard_node`
- **`kanlin_p_notrouble_node`** [Kanlin] autoAdvance -> `end`: He holds up both hands, stepping back slightly. "Didn't say you were! Just— being careful. No offense meant." He rela...
- **`kanlin_p_agree_node`** [Kanlin] autoAdvance -> `end`: "Good," he says, visibly relieved, and gets through the transaction with brisk efficiency.
- **`kanlin_p_heard_node`** [Kanlin] autoAdvance -> `end`: "Things I'd rather not repeat to your face," he says, with a thin smile that doesn't reach his eyes. "Let's just leav...

## Kanlin's Supplies (`sk_kanlin_greeting`)

Trigger: player_initiated; conditions: locationId=6; root `kanlin_g_01`; repeatable true; tags shopkeeper, kanlin_waystation

- **`kanlin_g_01`** [Kanlin]: Kanlin looks up from restocking shelves, offering a businesslike nod. "Waystation's open. Take what you need — just d...
  - (pragmatic) `kanlin_g_fastest` "Ask what sells fastest here." -> `kanlin_g_fastest_node`
  - (curious) `kanlin_g_busy` "Ask how busy the waystation usually gets." -> `kanlin_g_busy_node`
  - (humorous) `kanlin_g_personal` "Tell him you'll try not to take it personally." -> `kanlin_g_personal_node`
- **`kanlin_g_fastest_node`** [Kanlin] autoAdvance -> `end`: "Rations and healing potions, same as everywhere. Travelers don't get creative with their priorities, generally."
- **`kanlin_g_busy_node`** [Kanlin] autoAdvance -> `end`: "Depends on the season. Right now? Busier than I'd like. Good for business, bad for my feet."
- **`kanlin_g_personal_node`** [Kanlin] autoAdvance -> `end`: He snorts, almost a laugh. "Wasn't personal. Mostly."

## News From the South (`sk_lahonis_region`)

Trigger: player_initiated; conditions: locationId=9; minDay=9; root `lahonis_r_01`; repeatable true; tags shopkeeper, lahonis_market

- **`lahonis_r_01`** [The Lahonis Market]: The market vendor counting your coins pauses, glancing south along the road. "Funny thing — used to get news from the...
  - (curious) `lahonis_r_alt` "Ask what the alternative is." -> `lahonis_r_alt_node`
  - (pragmatic) `lahonis_r_luck` "Suggest maybe it's just bad luck with messengers." -> `lahonis_r_luck_node`
  - (heroic) `lahonis_r_findout` "Say you'll find out, one way or another." -> `lahonis_r_findout_node` {reputationDelta=1}
- **`lahonis_r_alt_node`** [The Lahonis Market] autoAdvance -> `end`: "...Or something's stopping the news from getting through. I'd rather it was the first one, honestly. But I wouldn't ...
- **`lahonis_r_luck_node`** [The Lahonis Market] autoAdvance -> `end`: "Maybe," the vendor allows, though they don't sound convinced. "Let's hope that's all it is."
- **`lahonis_r_findout_node`** [The Lahonis Market] autoAdvance -> `end`: The vendor looks at you for a long moment, then nods slowly. "...Yeah. Maybe you will, at that."

## Market Talk (`sk_lahonis_reputation`)

Trigger: player_initiated; conditions: locationId=9; minReputation=55; root `lahonis_p_01`; repeatable true; tags shopkeeper, lahonis_market

- **`lahonis_p_01`** [The Lahonis Market]: Word seems to travel fast through the Lahonis Market — several vendors nod respectfully as you pass, and the one help...
  - (heroic) `lahonis_p_what` "Ask what makes a customer 'valued.'" -> `lahonis_p_what_node`
  - (humorous) `lahonis_p_play` "Play along and ask to see the good stuff." -> `lahonis_p_play_node` {resourceDelta=gold=12}
  - (pragmatic) `lahonis_p_normal` "Just thank them and continue browsing normally." -> `lahonis_p_normal_node`
- **`lahonis_p_what_node`** [The Lahonis Market] autoAdvance -> `end`: "Reputation, mostly. And good manners. You've got both, from what I hear — and what I've seen just now." They seem ge...
- **`lahonis_p_play_node`** [The Lahonis Market] autoAdvance -> `end`: They produce a small, neatly wrapped selection of goods from beneath the counter with a flourish. "Ta-da. Don't tell ...
- **`lahonis_p_normal_node`** [The Lahonis Market] autoAdvance -> `end`: "Suit yourself," they say, easygoing about it, though they leave the offer open with a knowing look.

## The Lahonis Market (`sk_lahonis_greeting`)

Trigger: player_initiated; conditions: locationId=9; root `lahonis_g_01`; repeatable true; tags shopkeeper, lahonis_market

- **`lahonis_g_01`** [The Lahonis Market]: The Lahonis Market is loud and crowded as always, vendors calling out over each other. The one nearest you waves you ...
  - (humorous) `lahonis_g_worth` "Ask how much that guarantee is actually worth." -> `lahonis_g_worth_node`
  - (pragmatic) `lahonis_g_buy` "Ask what's worth buying here specifically." -> `lahonis_g_buy_node`
  - (curious) `lahonis_g_history` "Ask how long the market's been here." -> `lahonis_g_history_node`
- **`lahonis_g_worth_node`** [The Lahonis Market] autoAdvance -> `end`: "Absolutely nothing, officially," they admit cheerfully. "But I stand by it anyway. Good faith and all that."
- **`lahonis_g_buy_node`** [The Lahonis Market] autoAdvance -> `end`: "Honestly? Whatever you can carry. We get a bit of everything through here — better selection than most places you'll...
- **`lahonis_g_history_node`** [The Lahonis Market] autoAdvance -> `end`: "Generations, they say. My grandmother sold here, and hers before that. Lahonis has always been a crossroads."

## Movements (`sk_zilam_region`)

Trigger: player_initiated; conditions: locationId=19; minDay=18; root `zilam_r_01`; repeatable true; tags shopkeeper, zilam_outfitters

- **`zilam_r_01`** [The Zilam Outfitters]: The Zilam Outfitters' owner glances over a shipping manifest with a furrowed brow. "Orders for gear are up. Way up. S...
  - (curious) `zilam_r_who` "Ask who's placing the orders." -> `zilam_r_who_node`
  - (pragmatic) `zilam_r_prices` "Ask if that means prices are going up too." -> `zilam_r_prices_node`
  - (heroic) `zilam_r_know` "Ask if there's anything you should know before heading further." -> `zilam_r_know_node`
- **`zilam_r_who_node`** [The Zilam Outfitters] autoAdvance -> `end`: "Officially? Couldn't say. Unofficially?" They lower their voice. "Military types, mostly. Lot of them."
- **`zilam_r_prices_node`** [The Zilam Outfitters] autoAdvance -> `end`: "Afraid so. Demand does that. Lucky for you, I like you enough to hold the line a bit longer than I should."
- **`zilam_r_know_node`** [The Zilam Outfitters] autoAdvance -> `end`: They consider this seriously. "Mostly — be ready. Whatever's building, it's building toward something. Better to have...

## Soldier's Eye (`sk_zilam_reputation`)

Trigger: player_initiated; conditions: locationId=19; minReputation=40; root `zilam_p_01`; repeatable true; tags shopkeeper, zilam_outfitters

- **`zilam_p_01`** [The Zilam Outfitters]: The Zilam Outfitters' owner looks you over with the practiced eye of someone who's outfitted a lot of soldiers. "You ...
  - (heroic) `zilam_p_thanks` "Thank them for the consideration." -> `zilam_p_thanks_node`
  - (pragmatic) `zilam_p_meaning` "Ask what 'properly equipped' means in practice." -> `zilam_p_meaning_node`
  - (humorous) `zilam_p_discount` "Ask if you get a discount for looking the part." -> `zilam_p_discount_node` {resourceDelta=gold=10}
- **`zilam_p_thanks_node`** [The Zilam Outfitters] autoAdvance -> `end`: "Don't thank me yet," they say, with a faint smile. "Thank me if it actually helps out there."
- **`zilam_p_meaning_node`** [The Zilam Outfitters] autoAdvance -> `end`: "Means matching gear to what you're actually facing, not just what looks impressive on a shelf. I've got opinions. St...
- **`zilam_p_discount_node`** [The Zilam Outfitters] autoAdvance -> `end`: "For looking the part AND being the part? Sure, why not." They wave off your protest before you can make one.

## The Zilam Outfitters (`sk_zilam_greeting`)

Trigger: player_initiated; conditions: locationId=19; root `zilam_g_01`; repeatable true; tags shopkeeper, zilam_outfitters

- **`zilam_g_01`** [The Zilam Outfitters]: The Zilam Outfitters is all business — racks of armor and weapons arranged with military precision. The owner nods at...
  - (pragmatic) `zilam_g_recommend` "Ask what's recommended for the road ahead." -> `zilam_g_recommend_node`
  - (humorous) `zilam_g_mostly` "Ask what 'mostly accurately' covers." -> `zilam_g_mostly_node`
  - (curious) `zilam_g_served` "Ask if they served, before this." -> `zilam_g_served_node`
- **`zilam_g_recommend_node`** [The Zilam Outfitters] autoAdvance -> `end`: "Depends where you're headed and what you're expecting to fight. Come find me if you want specifics — I've got opinio...
- **`zilam_g_mostly_node`** [The Zilam Outfitters] autoAdvance -> `end`: Finally they look up, with the ghost of a smile. "One mislabeled crate, years ago. I've never lived it down. Vow of t...
- **`zilam_g_served_node`** [The Zilam Outfitters] autoAdvance -> `end`: "Long enough ago that it doesn't matter much anymore," they say, in a tone that closes the subject without being unfr...

## Something Out There (`sk_sdrakam_region`)

Trigger: player_initiated; conditions: locationId=27; minDay=25; root `sdrakam_r_01`; repeatable true; tags shopkeeper, sdrakam_armory

- **`sdrakam_r_01`** [The Sdrakam Armory]: The Sdrakam Armory's smith doesn't look up from the forge as you enter. "Had someone through here last week. Wouldn't...
  - (curious) `sdrakam_r_alright` "Ask if they're alright now." -> `sdrakam_r_alright_node`
  - (pragmatic) `sdrakam_r_theories` "Ask if the smith has any theories." -> `sdrakam_r_theories_node`
  - (heroic) `sdrakam_r_careful` "Say you'll be careful." -> `sdrakam_r_careful_node`
- **`sdrakam_r_alright_node`** [The Sdrakam Armory] autoAdvance -> `end`: "Walking, last I saw. Wouldn't call it 'alright.'" The smith finally glances up. "Whatever it was, it left a mark."
- **`sdrakam_r_theories_node`** [The Sdrakam Armory] autoAdvance -> `end`: The smith shrugs, hammer never quite stopping. "Got theories. None I like. Won't waste your time with them."
- **`sdrakam_r_careful_node`** [The Sdrakam Armory] autoAdvance -> `end`: The smith pauses, actually meeting your eyes for the first time. "...Good. Do that." Then back to the forge.

## Cash Up Front (`sk_sdrakam_reputation`)

Trigger: player_initiated; conditions: locationId=27; maxReputation=30; root `sdrakam_p_01`; repeatable true; tags shopkeeper, sdrakam_armory

- **`sdrakam_p_01`** [The Sdrakam Armory]: The Sdrakam Armory's smith eyes you with open suspicion as you approach. "Heard your name before. Heard it in ways th...
  - (intimidating) `sdrakam_p_necessary` "Ask if that's really necessary." -> `sdrakam_p_necessary_node`
  - (pragmatic) `sdrakam_p_agree` "Agree — coin up front is fine." -> `sdrakam_p_agree_node`
  - (humorous) `sdrakam_p_curious` "Ask what exactly they heard, out of curiosity." -> `sdrakam_p_curious_node`
- **`sdrakam_p_necessary_node`** [The Sdrakam Armory] autoAdvance -> `end`: The smith doesn't flinch, but doesn't back down either. "For you? Yeah. Necessary." The hammer doesn't stop, but the ...
- **`sdrakam_p_agree_node`** [The Sdrakam Armory] autoAdvance -> `end`: "Appreciated," the smith says, somewhat surprised by the lack of argument, and the transaction proceeds without furth...
- **`sdrakam_p_curious_node`** [The Sdrakam Armory] autoAdvance -> `end`: "Things I choose not to repeat while you're standing in my shop," the smith says flatly, and goes back to the forge.

## The Sdrakam Armory (`sk_sdrakam_greeting`)

Trigger: player_initiated; conditions: locationId=27; root `sdrakam_g_01`; repeatable true; tags shopkeeper, sdrakam_armory

- **`sdrakam_g_01`** [The Sdrakam Armory]: The Sdrakam Armory rings with the steady clang of hammer on steel. The smith barely glances up. "Browse if you want. ...
  - (humorous) `sdrakam_g_promise` "Promise not to touch the glowing stuff." -> `sdrakam_g_promise_node`
  - (pragmatic) `sdrakam_g_fresh` "Ask what's fresh off the forge." -> `sdrakam_g_fresh_node`
  - (curious) `sdrakam_g_howlong` "Ask how long they've been smithing." -> `sdrakam_g_howlong_node`
- **`sdrakam_g_promise_node`** [The Sdrakam Armory] autoAdvance -> `end`: "Wise," the smith says, without a trace of humor, though something in their shoulders relaxes slightly.
- **`sdrakam_g_fresh_node`** [The Sdrakam Armory] autoAdvance -> `end`: The smith gestures with the hammer toward a rack near the back. "That lot, this morning. Still settling. Good work, i...
- **`sdrakam_g_howlong_node`** [The Sdrakam Armory] autoAdvance -> `end`: "Since I was younger than I'd like to admit. Forge doesn't care how old you are, as long as the work's good."

## The Mood in Kita (`sk_kita_region`)

Trigger: player_initiated; conditions: locationId=35; minDay=30; root `kita_r_01`; repeatable true; tags shopkeeper, kita_emporium

- **`kita_r_01`** [The Kita Emporium]: The Kita Emporium's keeper sighs, glancing out at the street. "Used to be Kita stayed out of all this. Lately, though...
  - (curious) `kita_r_saying` "Ask what people are saying, specifically." -> `kita_r_saying_node`
  - (pragmatic) `kita_r_affected` "Ask if the shop's been affected." -> `kita_r_affected_node`
  - (heroic) `kita_r_whyOut` "Say that's exactly why you're out here." -> `kita_r_whyOut_node` {reputationDelta=1}
- **`kita_r_saying_node`** [The Kita Emporium] autoAdvance -> `end`: "Mostly just worry, dressed up as gossip. But worry like that doesn't usually come from nothing."
- **`kita_r_affected_node`** [The Kita Emporium] autoAdvance -> `end`: "A bit. Some goods are harder to get than they used to be. Nothing dire yet. 'Yet' being the word that worries me."
- **`kita_r_whyOut_node`** [The Kita Emporium] autoAdvance -> `end`: The keeper looks at you for a moment, then nods slowly. "...Good. I hope that's enough. I really do."

## Reputation Precedes You (`sk_kita_reputation`)

Trigger: player_initiated; conditions: locationId=35; minReputation=50; root `kita_p_01`; repeatable true; tags shopkeeper, kita_emporium

- **`kita_p_01`** [The Kita Emporium]: The Kita Emporium's keeper brightens as you enter. "Ah — so you're the one! Word's made it even out here. Joe mention...
  - (heroic) `kita_p_joe` "Ask how Joe's doing." -> `kita_p_joe_node`
  - (humorous) `kita_p_said` "Ask what exactly Joe said." -> `kita_p_said_node`
  - (pragmatic) `kita_p_stock` "Thank them and ask about today's stock." -> `kita_p_stock_node` {resourceDelta=gold=10}
- **`kita_p_joe_node`** [The Kita Emporium] autoAdvance -> `end`: "Same as ever — in and out, never quite where you expect. But fond of you, clearly. That's rare, from him."
- **`kita_p_said_node`** [The Kita Emporium] autoAdvance -> `end`: "Something like 'don't sell them the cursed dagger, they don't deserve that.' High praise, from Joe."
- **`kita_p_stock_node`** [The Kita Emporium] autoAdvance -> `end`: "Of course! And let me say — for someone with your reputation, I think we can do a little better on price today."

## The Kita Emporium (`sk_kita_greeting`)

Trigger: player_initiated; conditions: locationId=35; root `kita_g_01`; repeatable true; tags shopkeeper, kita_emporium

- **`kita_g_01`** [The Kita Emporium]: The Kita Emporium is a delightful clutter of shelves, each one a different kind of chaos. The keeper smiles warmly. "...
  - (humorous) `kita_g_lost` "Admit you're already lost." -> `kita_g_lost_node`
  - (pragmatic) `kita_g_buy` "Ask what's actually worth buying here." -> `kita_g_buy_node`
  - (curious) `kita_g_shelf` "Ask about the strange items on the high shelf." -> `kita_g_shelf_node`
- **`kita_g_lost_node`** [The Kita Emporium] autoAdvance -> `end`: "Wonderful! Everyone is, the first time. Here, let me walk you through it — it really does make sense, I promise."
- **`kita_g_buy_node`** [The Kita Emporium] autoAdvance -> `end`: "Depends what you need! But the potions are reliable, and I don't sell anything I wouldn't use myself. Mostly."
- **`kita_g_shelf_node`** [The Kita Emporium] autoAdvance -> `end`: "Oh, those? Some of those have been up there longer than I've owned the shop. I keep meaning to find out what they ac...

## The Blasted Lands (`sk_nabis_region`)

Trigger: player_initiated; conditions: locationId=100; minDay=55; root `nabis_r_01`; repeatable true; tags shopkeeper, nabis_vaults

- **`nabis_r_01`** [The Nabis Vaults]: The Nabis Vaults' keeper speaks in a low, careful voice, as though the walls themselves might be listening. "Past her...
  - (heroic) `nabis_r_prepare` "Ask if there's any way to prepare for what's ahead." -> `nabis_r_prepare_node` {resourceDelta=gold=15}
  - (curious) `nabis_r_different` "Ask what they mean by 'different plans.'" -> `nabis_r_different_node`
  - (pragmatic) `nabis_r_safer` "Ask if there's a safer route around." -> `nabis_r_safer_node`
- **`nabis_r_prepare_node`** [The Nabis Vaults] autoAdvance -> `end`: The keeper studies you for a long moment, then turns toward a locked case behind the counter. "...Maybe. Let's see wh...
- **`nabis_r_different_node`** [The Nabis Vaults] autoAdvance -> `end`: "The land changes people, out there. Not always for the worse. But always." They don't elaborate further, and you don...
- **`nabis_r_safer_node`** [The Nabis Vaults] autoAdvance -> `end`: "There's always a way around," the keeper says slowly, "but 'around' tends to take you somewhere else just as bad. So...

## The Locked Case (`sk_nabis_reputation`)

Trigger: player_initiated; conditions: locationId=100; minReputation=60; root `nabis_p_01`; repeatable true; tags shopkeeper, nabis_vaults

- **`nabis_p_01`** [The Nabis Vaults]: The Nabis Vaults' keeper studies you with unusual intensity, then, seemingly satisfied by what they see, moves toward...
  - (heroic) `nabis_p_whatsin` "Ask what's in the case." -> `nabis_p_whatsin_node` {resourceDelta=gold=20}
  - (curious) `nabis_p_how` "Ask how they know what you've done." -> `nabis_p_how_node`
  - (pragmatic) `nabis_p_wait` "Wait quietly to see what they bring out." -> `nabis_p_wait_node`
- **`nabis_p_whatsin_node`** [The Nabis Vaults] autoAdvance -> `end`: The keeper unlocks it carefully, revealing a small selection of items that practically hum with quality — clearly the...
- **`nabis_p_how_node`** [The Nabis Vaults] autoAdvance -> `end`: "Word travels strangely, this close to the edge of things. People remember names, out here. Especially names attached...
- **`nabis_p_wait_node`** [The Nabis Vaults] autoAdvance -> `end`: The keeper returns with a small selection of items set carefully on a velvet cloth — clearly not the usual stock, and...

## The Nabis Vaults (`sk_nabis_greeting`)

Trigger: player_initiated; conditions: locationId=100; root `nabis_g_01`; repeatable true; tags shopkeeper, nabis_vaults

- **`nabis_g_01`** [The Nabis Vaults]: The Nabis Vaults are quiet, dim, and orderly — a sharp contrast to the wilder country beyond. The keeper inclines the...
  - (pragmatic) `nabis_g_recommend` "Ask what's recommended for travelers headed further out." -> `nabis_g_recommend_node`
  - (curious) `nabis_g_howcame` "Ask how the vaults came to be all the way out here." -> `nabis_g_howcame_node`
  - (humorous) `nabis_g_example` "Ask for an example of something you 'don't realize you need.'" -> `nabis_g_example_node`
- **`nabis_g_recommend_node`** [The Nabis Vaults] autoAdvance -> `end`: "Anything that keeps you alive in places where help isn't coming. I'd start there, if I were you."
- **`nabis_g_howcame_node`** [The Nabis Vaults] autoAdvance -> `end`: "Someone, long ago, decided the edge of the known world needed a well-stocked shop. Whether that was wisdom or madnes...
- **`nabis_g_example_node`** [The Nabis Vaults] autoAdvance -> `end`: The keeper produces a small, plain stone and sets it on the counter. "This, for example. Most people laugh. Most peop...

## Tavern Talk — The Traveling Troupe (`rumor_mill_performers`)

Trigger: event_fired; conditions: locationTypes=town; root `rumor_perf_01`; repeatable true; displayName Tavern Talk; canSteal false; tags dialogue, town, rumor

- **`rumor_perf_01`** [Narrator]: The common room is louder than usual. A table of locals is still arguing about last night's performance — whether the...
  - (curious) `rumor_perf_listen` "Ask what troupe they're talking about." -> `rumor_perf_told` {moraleDelta=2}
  - (pragmatic) `rumor_perf_ignore` "You don't have time for gossip." -> `end`
- **`rumor_perf_told`** [Local] autoAdvance -> `end`: "The Crimson Circuit — acrobats, jugglers, a lute player who can make grown men weep. They came through from the east...

## Tavern Talk — The New Levies (`rumor_mill_road_taxes`)

Trigger: event_fired; conditions: locationTypes=town; root `rumor_tax_01`; repeatable true; displayName Tavern Talk; canSteal false; tags dialogue, town, rumor

- **`rumor_tax_01`** [Narrator]: Two locals at the bar are going at it over a stack of stamped toll receipts — voices low but sharp, the kind of argum...
  - (curious) `rumor_tax_listen` "Ask what the fuss is about." -> `rumor_tax_told` {moraleDelta=1}
  - (pragmatic) `rumor_tax_ignore` "You don't have time for gossip." -> `end`
- **`rumor_tax_told`** [Innkeeper] autoAdvance -> `end`: "Crown doubled the road tax at three checkposts east of here — 'war levy,' they call it." The innkeeper wipes a mug h...

## Tavern Talk — Smoke on the Wind (`rumor_mill_barn_fire`)

Trigger: event_fired; conditions: locationTypes=town; root `rumor_fire_01`; repeatable true; displayName Tavern Talk; canSteal false; tags dialogue, town, rumor

- **`rumor_fire_01`** [Narrator]: A traveler by the hearth still smells of smoke. They stare into their cup like they're trying to read the future in t...
  - (curious) `rumor_fire_listen` "Ask what happened." -> `rumor_fire_told` {moraleDelta=1}
  - (pragmatic) `rumor_fire_ignore` "You don't have time for gossip." -> `end`
- **`rumor_fire_told`** [Traveler] autoAdvance -> `end`: "Granary barn at Harrow's Rest — three towns east — went up in the night. Half the winter stores with it." They rub s...

## Tavern Talk — Dakla Bohr (`rumor_mill_dakla_bohr`)

Trigger: event_fired; conditions: locationTypes=town; minLocationId=55; root `rumor_db_01`; repeatable true; displayName Tavern Talk; canSteal false; tags dialogue, town, rumor

- **`rumor_db_01`** [Narrator]: An old soldier sits alone with a untouched meal, tracing a map scratched into the tabletop with a calloused finger. T...
  - (curious) `rumor_db_listen` "Ask what he's marking." -> `rumor_db_told` {moraleDelta=1}
  - (pragmatic) `rumor_db_ignore` "You don't have time for gossip." -> `end`
- **`rumor_db_told`** [Old Soldier] autoAdvance -> `end`: "Dakla Bohr." He taps the scratched mark. "Every dispatch rider this week says the same — armies converging on the fo...

## News from a Troupe Member (`traveler_news_performers`)

Trigger: event_fired; conditions: locationTypes=wilderness; root `tnp_01`; repeatable true; displayName Fellow Traveler; canSteal true; tags npc_encounter, flavor

- **`tnp_01`** [Narrator]: A young performer hurries toward you from the opposite direction — face still dusted with stage powder, a rolled bedr...
  - (curious) `tnp_news` "Ask for news from the road ahead." -> `tnp_news_node`
  - (heroic) `tnp_meal` "Share a meal and trade stories." -> `tnp_meal_node` {resourceDelta=food=-1; gold=2; moraleDelta=4}
  - (pragmatic) `tnp_pass` "Nod and continue on without stopping." -> `end`
- **`tnp_news_node`** [Performer] autoAdvance -> `end`: "The Crimson Circuit camped two days east — best crowds we've had all season. Townsfolk forgot the war for one night,...
- **`tnp_meal_node`** [Performer] autoAdvance -> `end`: They accept your food with theatrical gratitude, flip a coin into your palm, and bow like you're an audience of one. ...

## News from a Toll Clerk (`traveler_news_road_taxes`)

Trigger: event_fired; conditions: locationTypes=wilderness; root `tnt_01`; repeatable true; displayName Fellow Traveler; canSteal true; tags npc_encounter, flavor

- **`tnt_01`** [Narrator]: A harried clerk sits on a roadside stone, boots muddy, a leather satchel of sealed tax notices hugged to their chest ...
  - (curious) `tnt_news` "Ask for news from the road ahead." -> `tnt_news_node`
  - (heroic) `tnt_meal` "Share a meal and trade stories." -> `tnt_meal_node` {resourceDelta=food=-1; gold=3; moraleDelta=3}
  - (pragmatic) `tnt_pass` "Nod and continue on without stopping." -> `end`
- **`tnt_news_node`** [Clerk] autoAdvance -> `end`: "New levy on every wagon wheel crossing the valley — war tax, officially. Unofficially, three checkposts east are bac...
- **`tnt_meal_node`** [Clerk] autoAdvance -> `end`: Grateful for the food, they press a few coins into your hand — petty cash, they explain, for the trouble of listening...

## News from a Burned-Out Farm (`traveler_news_barn_fire`)

Trigger: event_fired; conditions: locationTypes=wilderness; root `tnf_01`; repeatable true; displayName Fellow Traveler; canSteal true; tags npc_encounter, flavor

- **`tnf_01`** [Narrator]: A farmer trudges toward you with a soot-blackened cloak and empty hands — the look of someone who lost a argument wit...
  - (curious) `tnf_news` "Ask for news from the road ahead." -> `tnf_news_node`
  - (heroic) `tnf_meal` "Share a meal and trade stories." -> `tnf_meal_node` {resourceDelta=food=-2; reputationDelta=3; moraleDelta=2}
  - (pragmatic) `tnf_pass` "Nod and continue on without stopping." -> `end`
- **`tnf_news_node`** [Farmer] autoAdvance -> `end`: "My cousin's barn at Harrow's Rest — three days east — burned to the ground. Six head of cattle, all the hay, gone." ...
- **`tnf_meal_node`** [Farmer] autoAdvance -> `end`: They eat slowly, like they've forgotten how. "You're kind. Don't meet many of those lately." They shuffle on without ...

## News from a Dispatch Rider (`traveler_news_dakla_bohr`)

Trigger: event_fired; conditions: locationTypes=wilderness; minLocationId=60; root `tnd_01`; repeatable true; displayName Fellow Traveler; canSteal true; tags npc_encounter, flavor

- **`tnd_01`** [Narrator]: A dispatch rider pulls up short when they see you — mud to the knee, horse lathered, a leather tube of sealed orders ...
  - (curious) `tnd_news` "Ask for news from the road ahead." -> `tnd_news_node`
  - (heroic) `tnd_meal` "Offer water and a bite while they rest the horse." -> `tnd_meal_node` {resourceDelta=food=-1; reputationDelta=2; moraleDelta=2}
  - (pragmatic) `tnd_pass` "Wave them on without stopping." -> `end`
- **`tnd_news_node`** [Rider] autoAdvance -> `end`: "Orders through every garrison I've passed — all able bodies to march on Dakla Bohr before the month turns." They gla...
- **`tnd_meal_node`** [Rider] autoAdvance -> `end`: They accept gratefully, pat the horse's neck, and salute you with a tired half-smile before spurring on west. You wat...

## Levies and Audiences (`merchant_road_04`)

Trigger: event_fired; conditions: ; root `mr4_01`; repeatable true; displayName Traveling Merchant; canSteal true; tags npc_encounter, flavor, merchant

- **`mr4_01`** [Merchant]: "You look like someone who listens." The merchant wipes road dust from his brow. "I've got news worth more than the s...
  - (curious) `mr4_news` ""What news do you have?"" -> `mr4_news_node` {moraleDelta=1}
  - (pragmatic) `mr4_buy` "Buy a sack of salt and keep moving." -> `mr4_buy_node` {resourceDelta=gold=-4; food=2}
  - (pragmatic) `mr4_decline` ""Not today."" -> `end`
- **`mr4_news_node`** [Merchant] autoAdvance -> `end`: "Performers came through last week — the Crimson Circuit. Lovely show, terrible for business. Every customer spent th...
- **`mr4_buy_node`** [Merchant] autoAdvance -> `end`: "Smart choice. Salt keeps longer than gossip." He hands over the sack and rattles off down the road.

## Smoke and Dispatches (`merchant_road_05`)

Trigger: event_fired; conditions: minLocationId=55; root `mr5_01`; repeatable true; displayName Traveling Merchant; canSteal true; tags npc_encounter, flavor, merchant

- **`mr5_01`** [Merchant]: A merchant woman has unhitched her cart beside the road, staring at a column of smoke far to the east. She doesn't lo...
  - (curious) `mr5_news` ""Bad day for trade?"" -> `mr5_news_node` {moraleDelta=1}
  - (pragmatic) `mr5_sell` "Sell her some of your own surplus food." -> `mr5_sell_node` {resourceDelta=food=-3; gold=6}
  - (pragmatic) `mr5_decline` "Leave her to her thoughts." -> `end`
- **`mr5_news_node`** [Merchant] autoAdvance -> `end`: "Barn fire at Harrow's Rest took a supplier of mine — half a harvest gone, prices already climbing." She nods at the ...
- **`mr5_sell_node`** [Merchant] autoAdvance -> `end`: "Bless you — I've been living on hardtack for three days." She counts out coin without haggling. "If you're still hea...

## Ballads and Bulletins (`bard_road_04`)

Trigger: event_fired; conditions: ; root `br4_01`; repeatable true; displayName Road Bard; canSteal true; tags npc_encounter, flavor, bard

- **`br4_01`** [Bard]: The bard finishes a verse about a doomed romance and immediately launches into something faster — a marching rhythm w...
  - (curious) `br4_short` "The short version, please." -> `br4_short_node`
  - (heroic) `br4_tip` "Pay for the version with harmonies." -> `br4_tip_node` {resourceDelta=gold=-2; moraleDelta=3}
  - (pragmatic) `br4_move` "You haven't time for concerts." -> `end`
- **`br4_short_node`** [Bard] autoAdvance -> `end`: "Performers east, taxes up, barn burned at Harrow's Rest, armies at Dakla Bohr." They strum once, flatly. "There — fo...
- **`br4_tip_node`** [Bard] autoAdvance -> `end`: They launch into a wicked little song — the Crimson Circuit's pickpockets, the toll clerk who takes bribes, the grana...

## Coron Returns (`coron_priest_2`)

Trigger: event_fired; conditions: requiredFlag=coron_priest_stage_1_done; root `coron2_01`; repeatable false; displayName Coron; canSteal false; tags story, priest

- **`coron2_01`** [Coron / portrait_coron]: Coron finds you again at the roadside, robes darker with road-dust. "Traveler — I have walked far since we last spoke...
  - (heroic) `coron2_help` ""We will find it together."" -> `coron2_done` {moraleDelta=8; flagsSet=coron_priest_stage_2_done, coron_arc_complete}
  - (pragmatic) `coron2_refuse` ""I cannot spare the time."" -> `end` {flagsSet=coron_priest_stage_2_done}
- **`coron2_done`** [Coron] autoAdvance -> `end`: "Then let us pray we are not too late." He presses a small charm into your palm. "For the road ahead."

## Refugee Trail (`detour_refugee_trail`)

Trigger: event_fired; conditions: ; root `dt_ref_01`; repeatable false; displayName Refugee Elder; canSteal false; tags detour, story

- **`dt_ref_01`** [Refugee Elder]: The side path leads through a camp of displaced families. An elder blocks the way gently. "Share what you can, and we...
  - (heroic) `dt_ref_help` "Share rations and pass through." -> `end` {foodDelta=-1; moraleDelta=5; flagsSet=detour_refugee_trail}
  - (pragmatic) `dt_ref_pass` "Slip through without stopping." -> `end` {moraleDelta=-3; flagsSet=detour_refugee_trail}

## Abbey Ruins (`detour_marsh_abbey`)

Trigger: event_fired; conditions: ; root `dt_abbey_01`; repeatable false; displayName Abbey Ruins; canSteal false; tags detour, story

- **`dt_abbey_01`** [Narrator]: Abbey stones rise from the marsh like broken teeth. Among the ruins you find a pilgrim's journal — pages still dry. T...
  - (curious) `dt_abbey_take` "Read the journal and move on." -> `end` {moraleDelta=8; flagsSet=detour_marsh_abbey}

## Smuggler's Cut (`detour_smuggler_debt`)

Trigger: event_fired; conditions: ; root `dt_smug_01`; repeatable false; displayName Smuggler; canSteal false; tags detour, story

- **`dt_smug_01`** [Smuggler]: A smuggler materializes from the brush. "Toll for the cut — food or blood. Your choice, traveler."
  - (pragmatic) `dt_smug_pay` "Pay with rations." -> `end` {foodDelta=-2; flagsSet=detour_smuggler_debt}
  - (heroic) `dt_smug_fight` "Refuse and push through." -> `end` {healthDelta=-8; moraleDelta=3; flagsSet=detour_smuggler_debt}

## Haunted Ford (`detour_haunted_ford`)

Trigger: event_fired; conditions: ; root `dt_ford_01`; repeatable false; displayName Haunted Ford; canSteal false; tags detour, story

- **`dt_ford_01`** [Narrator]: Mist clings to the ford. Something moves beneath the water — or perhaps it is only your reflection, distorted. You cr...
  - (pragmatic) `dt_ford_cross` "Cross the ford." -> `end` {moraleDelta=-5; flagsSet=detour_haunted_ford}

## The Deserter's Trail (`dain_quest_deserter_1`)

Trigger: player_initiated; conditions: requiredCompanionId=dain; root `dq_d1_01`; repeatable false; displayName Dain; canSteal false; tags companion_quest, dain

- **`dq_d1_01`** [Dain / portrait_dain]: Dain crouches over muddy tracks. "He passed through here two days ago — deserter from my company. I need your help be...
  - (heroic) `dq_d1_agree` ""We'll find him."" -> `end` {flagsSet=dain_quest_step_0}

## Confrontation (`dain_quest_deserter_2`)

Trigger: player_initiated; conditions: requiredCompanionId=dain; root `dq_d2_01`; repeatable false; displayName Dain; canSteal false; tags companion_quest, dain

- **`dq_d2_01`** [Dain / portrait_dain]: You corner the deserter at a ruined waystation. Dain speaks quietly; the man drops his blade. "Justice can wait for R...
  - (heroic) `dq_d2_done` "Continue east." -> `end` {flagsSet=dain_quest_complete}

## Heirloom Found (`dain_quest_heirloom_found`)

Trigger: player_initiated; conditions: requiredCompanionId=dain; root `dq_h_01`; repeatable false; displayName Dain; canSteal false; tags companion_quest, dain

- **`dq_h_01`** [Dain]: Beneath a collapsed wagon wheel, Dain finds his father's blade — nicked but intact. He does not speak for a long moment.
  - (pragmatic) `dq_h_done` "Move on." -> `end`

## Heirloom Not Found (`dain_quest_heirloom_fail`)

Trigger: player_initiated; conditions: requiredCompanionId=dain; root `dq_hf_01`; repeatable false; displayName Dain; canSteal false; tags companion_quest, dain

- **`dq_hf_01`** [Dain]: The camps yield nothing but ash and broken buckles. Dain stares at the road without speaking.
  - (pragmatic) `dq_hf_done` "Move on." -> `end`

## Marsh Herb (`emmy_quest_herb_found`)

Trigger: player_initiated; conditions: requiredCompanionId=emmy; root `eq_h_01`; repeatable false; displayName Emmy; canSteal false; tags companion_quest, emmy

- **`eq_h_01`** [Emmy]: Emmy harvests the pale marsh-root with practiced hands. "This will keep fevers down for a week. Thank you for stopping."
  - (pragmatic) `eq_h_done` "Move on." -> `end`

## An Old Debt (`lefty_quest_partner_1`)

Trigger: player_initiated; conditions: requiredCompanionId=lefty_the_crook; root `lq_p1_01`; repeatable false; displayName Lefty; canSteal false; tags companion_quest, lefty

- **`lq_p1_01`** [Lefty]: Lefty's jaw tightens. "Old partner. Owes me more than gold — owes me the truth about who burned our crew. He's close."
  - (cunning) `lq_p1_go` ""Let's finish this."" -> `end`

## Settled Debt (`lefty_quest_partner_2`)

Trigger: player_initiated; conditions: requiredCompanionId=lefty_the_crook; root `lq_p2_01`; repeatable false; displayName Lefty; canSteal false; tags companion_quest, lefty

- **`lq_p2_01`** [Lefty]: Words are exchanged. Coin changes hands — or blood, depending on the telling. Lefty spits and grins without warmth. "...
  - (pragmatic) `lq_p2_done` "Move on." -> `end`

## The Missing Courier (`saga_courier_1`)

Trigger: event_fired; conditions: ; root `sg_c1_01`; repeatable false; displayName Merchant; canSteal false; tags saga, story

- **`sg_c1_01`** [Merchant]: A merchant wrings his hands. "My courier never arrived — satchel full of sealed letters for Vorishy. If you find anyt...
  - (curious) `sg_c1_note` "Note the description." -> `end` {flagsSet=saga_courier_1_done}

## Courier Found (`saga_courier_2`)

Trigger: event_fired; conditions: requiredFlag=saga_courier_1_done; root `sg_c2_01`; repeatable false; displayName Courier Satchel; canSteal false; tags saga, story

- **`sg_c2_01`** [Narrator]: You find the courier's satchel wedged in a ditch — letters intact, rider nowhere to be seen. You carry it to the next...
  - (heroic) `sg_c2_done` "Continue east." -> `end` {moraleDelta=5; flagsSet=saga_courier_complete}

## Strange Lights (`saga_lights_1`)

Trigger: event_fired; conditions: ; root `sg_l1_01`; repeatable false; displayName Marsh Lights; canSteal false; tags saga, story

- **`sg_l1_01`** [Companion]: Pale lights drift above the marsh tonight — too steady for will-o-wisps, too low for stars. The party watches in unea...
  - (pragmatic) `sg_l1_note` "Keep watch and move on." -> `end` {flagsSet=saga_lights_1_done}

## Lights Again (`saga_lights_2`)

Trigger: event_fired; conditions: requiredFlag=saga_lights_1_done; root `sg_l2_01`; repeatable false; displayName Marsh Lights; canSteal false; tags saga, story

- **`sg_l2_01`** [Narrator]: The lights return — closer this time. They fade when you speak the name of the road-god Coron taught you. Superstitio...
  - (pragmatic) `sg_l2_done` "Move on." -> `end` {moraleDelta=3; flagsSet=saga_lights_complete}

## Broken Bell (`saga_bell_1`)

Trigger: event_fired; conditions: ; root `sg_b1_01`; repeatable false; displayName Broken Bell; canSteal false; tags saga, story

- **`sg_b1_01`** [Narrator]: A cracked bell hangs from a dead tree, rung by wind alone. You note the crest etched into the metal.
  - (curious) `sg_b1_note` "Remember the crest." -> `end` {flagsSet=saga_bell_1_done}

## Bell's Origin (`saga_bell_2`)

Trigger: event_fired; conditions: requiredFlag=saga_bell_1_done; root `sg_b2_01`; repeatable false; displayName Old Soldier; canSteal false; tags saga, story

- **`sg_b2_01`** [Old Soldier]: "That crest — Vorishy garrison, pre-war. Someone carried that bell a long way." He spits. "Bad luck, that."
  - (pragmatic) `sg_b2_done` "Move on." -> `end` {flagsSet=saga_bell_complete}

## Finn Returns (`finn_pickpocket_2`)

Trigger: event_fired; conditions: requiredFlag=finn_pickpocket_stage_1_done; root `finn2_01`; repeatable false; displayName Finn; canSteal true; tags story, pickpocket

- **`finn2_01`** [Finn / portrait_finn]: The same quick-fingered kid blocks your path — bolder this time. "Remember me? I know who robbed the granary near Lah...
  - (pragmatic) `finn2_food` "Share rations for the story." -> `end` {resourceDelta=food=-1; moraleDelta=3; flagsSet=finn_pickpocket_stage_2_done, finn_granary_tip}
  - (intimidating) `finn2_refuse` "Walk past him." -> `end` {flagsSet=finn_pickpocket_stage_2_done}

## Sylas's Proposition (`sylas_collector_2`)

Trigger: event_fired; conditions: requiredFlag=sylas_collector_stage_1_done; root `sylas2_01`; repeatable false; displayName Sylas; canSteal true; tags story, collector

- **`sylas2_01`** [Sylas / portrait_sylas]: Sylas greets you like an old partner. "I have buyers for relics from the eastern garrison. Split the profit — or I se...
  - (cunning) `sylas2_deal` "Agree to the partnership." -> `end` {reputationDelta=-5; resourceDelta=gold=10; flagsSet=sylas_collector_stage_2_done, sylas_partner}
  - (heroic) `sylas2_refuse` "Refuse." -> `end` {flagsSet=sylas_collector_stage_2_done}

## Griselda's Warning (`griselda_herbalist_2`)

Trigger: event_fired; conditions: requiredFlag=griselda_herbalist_stage_1_done; root `gris2_01`; repeatable false; displayName Griselda; canSteal true; tags story, herbalist

- **`gris2_01`** [Griselda / portrait_griselda]: Griselda presses a wilted leaf into your hand. "Poison in the wells ahead — deliberate, not sickness. Boil your water...
  - (heroic) `gris2_thanks` "Thank her and heed the warning." -> `end` {moraleDelta=5; flagsSet=griselda_herbalist_stage_2_done, griselda_well_warning}
  - (pragmatic) `gris2_doubt` "Dismiss it as superstition." -> `end` {flagsSet=griselda_herbalist_stage_2_done}

## The Stranger's Message (`wounded_stranger_2`)

Trigger: event_fired; conditions: requiredFlag=wounded_stranger_stage_1_done; root `ws2_01`; repeatable false; displayName Merchant; canSteal true; tags story, reputation

- **`ws2_01`** [Merchant / portrait_merchant_wounded]: The merchant you met on the road catches up at a crossroads — walking now, pack mended. "I owe you. Word reached the ...
  - (heroic) `ws2_gift` "Accept his gift." -> `end` {resourceDelta=gold=8; moraleDelta=4; flagsSet=wounded_stranger_stage_2_done, stranger_ridge_tip}
  - (pragmatic) `ws2_refuse` ""Keep your coin. Travel safe."" -> `end` {flagsSet=wounded_stranger_stage_2_done}

## Echo at the Ridge (`wounded_stranger_3`)

Trigger: event_fired; conditions: requiredFlag=helped_wounded_stranger; root `ws3_01`; repeatable false; displayName Cairn; canSteal false; tags story, reputation

- **`ws3_01`** [Narrator]: At the ridge the stranger mentioned, you find supplies left under a cairn — and a note: "For the one who stopped. — M."
  - (pragmatic) `ws3_take` "Take the supplies." -> `end` {resourceDelta=food=2; flagsSet=wounded_stranger_stage_3_done, wounded_stranger_arc_complete}

## Rex on the Scent (`rex_the_dog_2`)

Trigger: event_fired; conditions: requiredFlag=rex_the_dog_stage_1_done; root `rex2_01`; repeatable false; displayName Rex; canSteal false; tags story

- **`rex2_01`** [Narrator]: The same brown dog — or one very like him — appears at a ford, barking at something in the reeds. Bandits' camp, by t...
  - (heroic) `rex2_follow` "Investigate with Rex." -> `end` {moraleDelta=3; flagsSet=rex_the_dog_stage_2_done, rex_bandit_tip}
  - (pragmatic) `rex2_pass` "Leave the dog to his business." -> `end` {flagsSet=rex_the_dog_stage_2_done}

## The Deserter Escapes (`dain_quest_deserter_defeat`)

Trigger: event_fired; conditions: requiredCompanionId=dain; root `dq_des_def`; repeatable false; displayName Dain; canSteal false; tags companion_quest, dain

- **`dq_des_def`** [Dain]: Dain sheathes a bloody blade. "He got away. This isn't finished — and neither is my trust in this march."
  - (pragmatic) `dq_des_def_ok` "..." -> `end`

## The Fever Child (`emmy_quest_child_1`)

Trigger: event_fired; conditions: requiredCompanionId=emmy; root `eq_ch_01`; repeatable false; displayName Emmy; canSteal false; tags companion_quest, emmy

- **`eq_ch_01`** [Emmy]: Emmy kneels beside a burning forehead. "Feverroot grows near the marsh edge. I need a day to search — will you wait?"
  - (heroic) `eq_ch_yes` "Help her search." -> `end`

## Fever Broken (`emmy_quest_child_found`)

Trigger: event_fired; conditions: requiredCompanionId=emmy; root `eq_ch_f`; repeatable false; displayName Emmy; canSteal false; tags companion_quest, emmy

- **`eq_ch_f`** [Emmy]: The child's fever breaks by morning. Emmy exhales. "Small lives matter as much as big wars. Thank you for stopping."
  - (heroic) `eq_ch_f_ok` "..." -> `end` {moraleDelta=4}

## Map Recovered (`lefty_quest_map_found`)

Trigger: event_fired; conditions: requiredCompanionId=lefty_the_crook; root `lq_map_f`; repeatable false; displayName Lefty; canSteal false; tags companion_quest, lefty_the_crook

- **`lq_map_f`** [Lefty]: Lefty unfolds the creased map with a grin. "Knew you'd find it. This ridge path saves two days — if Roachak's clock a...
  - (cunning) `lq_map_f_ok` "..." -> `end`

## Empty Camp (`lefty_quest_map_fail`)

Trigger: event_fired; conditions: requiredCompanionId=lefty_the_crook; root `lq_map_x`; repeatable false; displayName Lefty; canSteal false; tags companion_quest, lefty_the_crook

- **`lq_map_x`** [Lefty]: The camp is cold. Whoever had the map is long gone. Lefty's smile doesn't reach his eyes.
  - (pragmatic) `lq_map_x_ok` "..." -> `end`
