# Locations

125 locations in 9 regions. Types: town 7, settlement 3, wilderness 110, dungeon 5. Generated from `locations.json`.

Note: locations.json has no "inn" field; rest availability is `actions.restQuality` (null = cannot rest). Boss flag = `actions.hasBossFight` / `bossLevel`; BOSS_EVENT_MAP marks engine boss checkpoints.

Columns: rest = restQuality, hunt = huntYield, travel = travelDifficulty, steal = canSteal.

## Senin Valley (#1-9, danger 1)

The familiar territory around the port city of Okuna. Relatively safe, with towns and farmland.

| id | name | type | town | shop | boss | steal | hunt | rest | travel | bossLvl | mobs (aggro%) | extra |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Okuna | town | Y | Y | — | Y | 0.2 | 1 | 1 | — | small_rats 0, giant_spiders 0 | shop `okuna_general`; dialogues: `sk_okuna_region` `sk_okuna_reputation` `sk_okuna_greeting` |
| 2 | Okuna Outskirts | settlement | Y | — | — | Y | 0.6 | 0.8 | 1 | — | small_rats 10 (isCompanion) | dialogues: `rex_the_dog` |
| 3 | Osiran Fields | wilderness | — | — | — | — | 1.5 | 0.6 | 0.8 | — | wild_dogs 20 | dialogues: `rex_the_dog` |
| 4 | Village of Amrik | town | Y | Y | — | Y | 0.3 | 1 | 1 | — | small_rats 0, giant_spiders 0 | shop `amrik_trader`; dialogues: `rex_the_dog` `sk_amrik_region` `sk_amrik_reputation` `sk_amrik_greeting` |
| 5 | Rogan's Field | wilderness | — | — | — | — | 1.8 | 0.6 | 0.8 | — | small_rats 30 | — |
| 6 | Kanlin's House Way Station | wilderness | — | Y | — | Y | 0.5 | 1 | 1 | — | bandits 10 | shop `kanlin_waystation`; dialogues: `sk_kanlin_region` `sk_kanlin_reputation` `sk_kanlin_greeting` |
| 7 | The Road to Saba | wilderness | — | — | — | — | 0.8 | — | 1 | — | bandits 20 | — |
| 8 | Arren's Farm | wilderness | — | — | — | Y | 2 | — | 1 | — | wild_dogs 15 | — |
| 9 | Lahonis | town | Y | Y | — | — | 0.3 | — | 1 | — | small_rats 0, giant_spiders 0 | shop `lahonis_market`; dialogues: `sk_lahonis_region` `sk_lahonis_reputation` `sk_lahonis_greeting` |

<details><summary>Location text</summary>

- **#1 Okuna**: You stand in the main square of Okuna, the Johloran port city that provides entrance into the rugged Senin Valley. The East Senin Road begins here, as does your glorious journey, which ends at the Blasted Lands, where Roachak schemes to destroy to world. A scheme that will fail once you get your hands on him.
  - random: An old shopkeeper with one eye named Crazy Letty looks at you with a scowl and a squint and says "Yer crazy if you think you'll make it more than two days out there!"
  - random: A city guard walks by and looks at you and your pack. He shakes his head and walks away, laughing.
  - random: A drunk, extremely hairy old man named Larry the Lush cheers you on as you face the city gates. Then he hiccups and asks you to remind him where you're going, again.
  - random: A group of school-aged kids point and laugh at you. One asks if they can have your stuff after you die.
  - random: Before you can leave the city, a black cat walks in front of you.
- **#2 Okuna Outskirts**: You've reached the outskirts of Okuna, where the bustle of the big port city turns into sprawling villages and the beginnings of the East Senin Road. Not much going on here, but plenty of people around to trade with.
  - random: A villager loading a cart squints at your pack and says, "You heading east? Ha. Well, it was nice knowing you, I suppose."
  - random: An old woman sweeping her stoop pauses to look you over. "I've seen that look before," she says. "Someone's off to do something foolish."
  - random: A young boy runs up and tries to sell you a rock. He says it's lucky. It is, in fact, just a rock.
- **#3 Osiran Fields**: You're greeted by the Osiran Hills, which run to the ____ mountains in the north. Oak trees are scattered across the land, providing plenty of cover to camp for the night, or for bandits to hide in...
- **#4 Village of Amrik**: The village of Amrik appears to the south from this spot on the East Senin Road. Johloran people wander about, working the fields and gathering water from the nearby streams. This seems like a good place to find food or work.
  - random: A farmer leaning on a fence post watches you pass. "Road's been rough lately," he says. "Seen three travelers go east this month. Haven't seen any come back."
  - random: A cheerful woman selling bread from a basket offers you a loaf. "You look like you need feeding up," she says. "Heroes always do."
  - random: Two men arguing near a well stop and stare at you. One says to the other, "That's the one they say is going to save the world." The other one snorts.
  - random: A child tugs your sleeve and whispers, "My dad says you're going to die. But I think you look very brave." She pats your hand and runs off.
- **#5 Rogan's Field**: The East Senin Road ambles through Rogan's Field, a vast grassy field at the north end of Rogan's Farm.
- **#6 Kanlin's House Way Station**: You've reached the way station of Kanlin's House, a raucous pub and inn where travelers come and go from all over the Senin Valley. You're halfway to Disoga now, the last city on the East Senin Road before Qimdarra country.
  - random: A large man at the bar raises his mug in your direction. "Another fool headed east!" he bellows. The whole tavern laughs. He winks at you.
  - random: A bard in the corner is playing a song called "The Ballad of the Last Hero." It ends badly for the hero. He nods at you when it's over.
  - random: A weathered traveler heading west grabs your arm as you pass. "Whatever you're going toward," he says quietly, "turn around." He won't say more.
  - random: The innkeeper slides you a drink without being asked. "On the house," she says. "For the road." She doesn't make eye contact.
- **#7 The Road to Saba**: A mile marker here points the way to Saba, the former capital of the Johloran Kingdom before the Trohmans took over and installed their own governors. You've never been to Saba. Maybe after you save the world you can find some time to drop by.
- **#8 Arren's Farm**: A large swath of corn covers the field south of the road, the northernmost part of Arren's Farm. Arren grows enough corn to feed half the Senin Valley, which makes him one of the wealthiest men in Johlora.
  - random: A farmhand pauses his work and calls out, "Hey! You're not supposed to cut through here!" Then he looks at your weapons and goes back to work.
- **#9 Lahonis**: The city of Lahonis sits on a hilltop to the north, overlooking the East Senin Road as it passes by. Lahonis marks the eastern edge of the Johloran Kingdom. After this stretch of road, you're in Qanisi territory.
  - random: A border merchant packing up his stall says, "I don't cross into Qanisi territory anymore. Not since last spring. Things have gotten... weird out there."
  - random: A city watchman eyes you suspiciously. "You're headed east?" he asks. "What business you got in Qanisi lands?" He lets you pass but doesn't look happy about it.
  - random: An old soldier sitting outside a tavern sees your gear and gives a slow nod. "Fought in the eastern campaigns," he says. "Know what's out there. Good luck to you."
  - random: A woman with a map spread across a table flags you down. "Tell me — have you seen the road past Rocqurk Pass? I've heard it's changed." You haven't been there yet. She looks disappointed.

</details>

## Qanisi Borderlands (#10-18, danger 3)

The edge of Johloran control. Bandits and wild animals grow bolder here.

| id | name | type | town | shop | boss | steal | hunt | rest | travel | bossLvl | mobs (aggro%) | extra |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 10 | Versyg's Hill | wilderness | — | — | — | — | 0.8 | — | 0.5 | — | wild_dogs 20, bandits 15 | — |
| 11 | Bunt Back Hill | wilderness | — | — | — | — | 0.8 | — | — | — | wild_dogs 20, bandits 20 | — |
| 12 | Archer's Bend | wilderness | — | — | — | — | 1 | — | — | — | bandits 30 | shortcut 12->16 candidate |
| 13 | The Badlands | wilderness | — | — | — | — | 0.3 | 0.3 | — | — | bandits 35, qanisi_warrior 20 | — |
| 14 | The Badlands | wilderness | — | — | — | — | 0.3 | 0.3 | — | — | bandits 35, qanisi_warrior 25 | — |
| 15 | The Badlands | dungeon | — | — | Y | — | 0.1 | 0.3 | — | 10 | bandits 30, qanisi_warrior 30 | — |
| 16 | Sapphire Lake | wilderness | — | — | — | — | 1.5 | 0.6 | — | — | wild_dogs 20, wolves 15 | shortcut 12->16 candidate |
| 17 | Sapphire Lake | wilderness | — | — | — | — | 1.5 | 0.6 | — | — | wild_dogs 20, wolves 20 | — |
| 18 | Rocqurk Pass | wilderness | — | — | — | — | 0.5 | 0.4 | — | — | qanisi_warrior 30, bandits 20 | shortcut 18->24 candidate |

<details><summary>Location text</summary>

- **#10 Versyg's Hill**: Versyg's Hill rises gently to the north, offering a sweeping view of the road ahead — and a reminder of how far you still have to go. The wind up here is cold and constant.
- **#11 Bunt Back Hill**: Bunt Back Hill is an unremarkable lump of rock and scrub that travelers only remember because the road narrows uncomfortably around it. Keep your eyes open.
- **#12 Archer's Bend**: You've reached Archer's Bend, where the road veers sharply around a ridge before heading south to Koari lands. It's called Archer's pass because anyone with a bow can pick off unsuspecting travelers...
- **#13 The Badlands**: The Badlands await, a long stretch of secluded road where unwary, or just plain unlucky, travelers have met their doom at the hands of Qimdarra raiders or bandits.
- **#14 The Badlands**: The East Senin Road continues through a treacherous stretch rife with potential danger.
- **#15 The Badlands**: The road finally begins to open up, but not before passing through more nooks and crannies in the nearby ridges than you can count, each one a potential hiding spot for unsavory types...
- **#16 Sapphire Lake**: The hilly terrain opens up to flat plains, especially to the southwest where Sapphire Lake gleams.
- **#17 Sapphire Lake**: The road hugs the southern edge of Sapphire Lake. The water is still and clear enough to see the bottom. It would be peaceful, if you weren't being followed.
- **#18 Rocqurk Pass**: The East Senin Road ventures through higher ground, and the hills and ridges begin to close in around you once more. This particular area is known as Rocqurk Pass, so named after the vaunted Qimdarra warrior who once defended it against a hundred men.

</details>

## Qanisi Territory (#19-27, danger 4)

Foreign lands with their own customs. Qanisi warriors patrol and the road grows dangerous.

| id | name | type | town | shop | boss | steal | hunt | rest | travel | bossLvl | mobs (aggro%) | extra |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 19 | Zilam | town | Y | Y | — | Y | 0.3 | 1 | — | — | qanisi_warrior 10 | shop `zilam_outfitters`; dialogues: `dain_recruitment` `sk_zilam_region` `sk_zilam_reputation` `sk_zilam_greeting` |
| 20 | Red Pine Garden | wilderness | — | — | — | — | 1.5 | — | — | — | wolves 20, bandits 15 | — |
| 21 | Greltin Grove | wilderness | — | — | — | — | 1.5 | — | — | — | wolves 25, goblins 20 | — |
| 22 | Marblerock | wilderness | — | — | — | — | 0.5 | — | — | — | bandits 30, goblins 20 | detour `refugee_trail` fork |
| 23 | Shadelore | wilderness | — | — | — | — | 1 | — | — | — | goblins 25, bandits 20 | — |
| 24 | Ivarna | wilderness | — | — | — | — | 1 | — | — | — | bandits 35, goblins 25 | shortcut 18->24 candidate |
| 25 | Athni's House | wilderness | — | — | — | — | 0.6 | — | — | — | wolves 20, goblins 15 | detour `refugee_trail` rejoin |
| 26 | Ilpe's Grave | wilderness | — | — | — | — | 0.3 | — | — | — | wolves 25, goblins 20 | — |
| 27 | Sdrakam | town | Y | Y | — | — | 0.3 | — | — | — | qanisi_warrior 15, bandits 10 | shop `sdrakam_armory`; dialogues: `sk_sdrakam_region` `sk_sdrakam_reputation` `sk_sdrakam_greeting` |

<details><summary>Location text</summary>

- **#19 Zilam**: Zilam is a small Qanisi town
  - random: A Qanisi elder sitting outside his home watches you with calm, unreadable eyes. He says nothing. After a moment, he nods slightly, as if confirming something to himself.
  - random: A young Qanisi woman at the market looks you over curiously. "Johloran?" she asks. "We don't see many of you this far east. Most are too afraid." She doesn't seem to mean it as a compliment.
  - random: A Qanisi man sharpening a blade near the road looks up and says, "You move like someone who doesn't know where they're going." He's not wrong.
  - random: A group of Qanisi children follow you at a distance, whispering and giggling. When you turn around, they scatter. When you turn back, they're there again.
- **#20 Red Pine Garden**: The Red Pine Garden is an oddity out here — a grove of deep crimson pines arranged too deliberately to be natural. No one seems to know who planted them, or why.
- **#21 Greltin Grove**: Greltin Grove closes in around the road, the trees older and broader than anything you've seen since leaving the Senin Valley. Something lives in there. Several somethings, probably.
- **#22 Marblerock**: Marblerock is a cluster of pale limestone outcroppings that jut from the hillside like broken teeth. Travelers use it as a landmark. Bandits use it as a blind.
- **#23 Shadelore**: Shadelore is what's left of a small Qanisi village — mostly foundations and a single standing wall. Whatever happened here, the locals don't talk about it.
- **#24 Ivarna**: Ivarna is a stretch of sunken road flanked by steep embankments on either side. It's a fine place for an ambush, and someone seems to have had the same thought recently — you spot fresh boot prints in the mud.
- **#25 Athni's House**: Athni's House is a lone dwelling set back from the road behind a rusted iron fence. Smoke rises from the chimney. The door is shut. No one comes to greet you.
- **#26 Ilpe's Grave**: Ilpe's Grave is marked by a simple stone cairn on the north side of the road. The inscription has worn away. Wildflowers grow around it, which seems like the most anyone could ask for.
- **#27 Sdrakam**: The last Qanisi settlement on the East Senin Road.
  - random: A Qanisi shopkeeper counts out your change slowly, then looks at you and says, "This is where the road gets serious. You've been warned." He turns back to his work.
  - random: An old woman sitting in a doorway calls out to you in broken Johloran: "No one comes back from where you're going. But someone has to go, yes?" She smiles toothlessly.
  - random: Two Qanisi guards exchange a glance as you pass. One says to the other, in a language you mostly understand: "That one's headed to the Blasted Lands." A long pause. "Poor thing."

</details>

## Eastern Wilds (#28-45, danger 5)

Lawless country where goblins, orcs, and outlaws hold sway. Civilization is a memory.

| id | name | type | town | shop | boss | steal | hunt | rest | travel | bossLvl | mobs (aggro%) | extra |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 28 | Ninka Outpost | dungeon | — | — | Y | — | 0.2 | — | — | 20 | qanisi_warrior 35, bandits 25 | shortcut 28->34 candidate |
| 29 | Brownback Wilds | wilderness | — | — | — | — | 1 | — | — | — | wolves 30, goblins 25, bandits 20 | — |
| 30 | Hantoh Tavern | wilderness | Y | — | — | — | 0.4 | — | — | — | bandits 15 | — |
| 31 | Emrilee | wilderness | — | — | — | — | 1 | — | — | — | goblins 30, wolves 25 | — |
| 32 | Samson's Bridge | wilderness | — | — | Y | — | 1.2 | — | — | 3 | goblins 25, orcs 15 | boss event `boss_orc_warchief` |
| 33 | Ioline Forest | wilderness | — | — | — | — | 1.8 | — | — | — | goblins 30, orcs 20, wolves 20 | — |
| 34 | Efren's Fall | wilderness | — | — | — | — | 1.2 | — | — | — | goblins 25, orcs 20 | shortcut 28->34 candidate |
| 35 | Kita | town | Y | Y | — | — | 0.3 | — | — | — | goblins 10, bandits 10 | shop `kita_emporium`; dialogues: `sk_kita_region` `sk_kita_reputation` `sk_kita_greeting` |
| 36 | Umranen River | wilderness | — | — | — | — | 1.5 | — | — | — | goblins 30, orcs 20 | — |
| 37 | Kumin Bog | wilderness | — | — | — | — | 0.7 | — | — | — | goblins 35, orcs 25 | — |
| 38 | Tolraxian Ruins | dungeon | — | — | Y | — | 0.2 | — | — | 25 | orcs 35, goblins 25, bandits 20 | — |
| 39 | Mirror Creek | wilderness | — | — | — | — | 1.3 | — | — | — | orcs 30, goblins 25 | — |
| 40 | Highforge | wilderness | — | — | — | — | 0.4 | — | — | — | orcs 30, bandits 25 | shortcut 40->46 candidate |
| 41 | Strusha | wilderness | — | — | — | — | 1 | — | — | — | orcs 35, goblins 25 | — |
| 42 | Wegum's Hideout | dungeon | — | — | Y | — | 0.2 | — | — | 28 | orcs 40, bandits 30 | — |
| 43 | Ginz Slope | wilderness | — | — | — | — | 0.7 | — | — | — | orcs 35, wolves 25 | — |
| 44 | Jiamhn | wilderness | — | — | — | — | 1 | — | — | — | orcs 30, wolves 30 | — |
| 45 | Jangas Field | wilderness | — | — | — | — | 1.5 | — | — | — | orcs 35, wolves 25, bandits 20 | detour `marsh_abbey` fork |

<details><summary>Location text</summary>

- **#28 Ninka Outpost**: The Ninka Outpost is a fortified waypoint that was once manned by Qanisi soldiers. Now it's a ruin held together by habit and a few stubborn souls who haven't gotten the message to leave.
- **#29 Brownback Wilds**: The Brownback Wilds earn their name from the dried, rust-colored grasses that cover the rolling hills in every direction. It is very large, very empty, and very much watched.
- **#30 Hantoh Tavern**: Hantoh Tavern sits alone on a rise in the middle of nowhere, the kind of place that only exists because people need somewhere to stop. It smells like old ale and bad decisions.
  - random: A man face-down on a table lifts his head as you walk in. "Don't," he says simply. Then he puts his head back down.
  - random: A group of mercenaries in the corner go quiet when you enter. One of them leans over and whispers something. They all look at you. Then they go back to their drinks.
  - random: The barmaid here has seen it all. She refills your cup without a word, then says, "You've got a long road ahead. Drink slow." It's the kindest thing anyone has said to you in days.
- **#31 Emrilee**: Emrilee is a ghost of a settlement — a few collapsed buildings and a well that still works. Someone has scratched a name into the well's rim: 'Don't drink it.' The water looks fine. Probably.
- **#32 Samson's Bridge**: Samson's Bridge spans a fast-moving river that would otherwise be impassable. The Orc Warchief, a formidable boss, controls the crossing, and you must defeat him to pass.
- **#33 Ioline Forest**: Ioline Forest swallows the road whole. Light filters through the canopy in pale shafts, and the sounds of the open road give way to rustling, creaking, and things you'd rather not identify.
- **#34 Efren's Fall**: Efren's Fall is a dramatic waterfall that crashes down the eastern cliff face into a narrow gorge below. Beautiful, loud, and impossible to hear anything approaching over.
- **#35 Kita**: Kita is a frontier town clinging to the edge of civilized territory. The people here are hard-edged and practical. They trade, they survive, and they don't ask too many questions about where you're headed.
  - random: A gruff trader loading supplies onto a mule looks you over. "You're not from around here," he says. "People who live out here don't have that look in their eyes. Not yet, anyway."
  - random: A woman stitching leather outside her home glances up. "Road ahead's no place for someone traveling light," she says, nodding at your pack. "Hope you know what you're doing."
  - random: An old man whittling on a porch calls out, "Heard a rumor Roachak's stirring up something fierce in the Blasted Lands." He pauses. "You headed that way?" He whistles low and goes back to whittling.
  - random: A girl offers to sell you directions for a copper. You already know the way, but she draws the map with such confidence that you start to wonder.
- **#36 Umranen River**: The Umranen River runs wide and shallow here, the ford marked by a line of flat stones that someone placed decades ago. The current is stronger than it looks.
- **#37 Kumin Bog**: Kumin Bog is a miserable stretch of waterlogged ground on either side of a raised causeway. The mud smells of rot and something worse. Things move in the reeds.
- **#38 Tolraxian Ruins**: The Tolraxian Ruins spread out across a low valley — the remains of something that was once enormous and important. Stone arches and shattered columns jut from the overgrowth. It's eerily quiet.
- **#39 Mirror Creek**: Mirror Creek reflects the sky so perfectly that stepping stones seem to float in midair. You'd appreciate the effect more if this weren't exactly the sort of place something waits in ambush.
- **#40 Highforge**: Highforge sits cold and still, a settlement built around a smithy that once supplied tools and weapons to the eastern road. The forge is cold now. It's been cold for a while.
  - random: A blacksmith hammering near a cold forge looks up. "Haven't had coal in three weeks," he says. "Shipments stopped coming from the east." He spits. "Not a good sign."
- **#41 Strusha**: Strusha is a series of natural rock formations that the road winds between, each one taller than the last. The shadows between them are long even at midday.
- **#42 Wegum's Hideout**: Wegum's Hideout is carved into the base of a ridge — a network of tunnels and alcoves that the outlaw Wegum supposedly used as a base of operations. Supposedly. You notice fresh firelight in the entrance.
- **#43 Ginz Slope**: Ginz Slope is a long, exhausting climb that rewards you with nothing at the top except more road. The switchbacks are punishing and the footing is loose.
- **#44 Jiamhn**: Jiamhn is a forgotten waypoint — a name on older maps that doesn't match much on the ground. A collapsed shelter, a firepit, a view of distant mountains. That's about it.
  - random: A lone shepherd moving goats off the road tips his hat at you. "Rough country ahead," he says pleasantly, as if commenting on the weather.
- **#45 Jangas Field**: Jangas Field stretches wide to the south, a flat expanse of yellowed grass and old furrows that haven't been worked in years. The wind moves through it in long, sighing waves.

</details>

## The Midlands (#46-65, danger 6)

Wraiths begin to appear. The influence of Roachak is felt here for the first time.

| id | name | type | town | shop | boss | steal | hunt | rest | travel | bossLvl | mobs (aggro%) | extra |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 46 | ? | dungeon | — | — | Y | — | 0.1 | — | — | 35 | orcs 40, wraiths 20 | shortcut 40->46 candidate |
| 47 | Andak Ridge | wilderness | — | — | — | — | 0.6 | — | — | — | orcs 35, wraiths 25 | — |
| 48 | Korarawan | wilderness | — | — | — | — | 1 | — | — | — | wraiths 25, orcs 30 | shortcut 48->54 candidate; detour `marsh_abbey` rejoin |
| 49 | Forsite Trek | wilderness | — | — | — | — | 0.8 | — | — | — | wraiths 30, orcs 25, wolves 20 | — |
| 50 | Ackem's Axe | wilderness | — | — | — | — | 0.8 | — | — | — | wraiths 30, orcs 35 | — |
| 51 | Henler Pass | wilderness | — | — | — | — | 0.5 | — | — | — | wraiths 35, orcs 30 | — |
| 52 | Yvalf Lake | wilderness | — | — | — | — | 1.5 | — | — | — | wraiths 30, wolves 25 | — |
| 53 | Yvalf Lake | wilderness | — | — | — | — | 1.5 | — | — | — | wraiths 35, wolves 25, orcs 20 | — |
| 54 | Krulh Plateau | wilderness | — | — | — | — | 0.7 | — | — | — | wraiths 30, orcs 35 | shortcut 48->54 candidate |
| 55 | Hant Farm | wilderness | — | — | — | — | 2 | — | — | — | wild_dogs 20, goblins 15 | — |
| 56 | Ualla | settlement | Y | — | — | — | 0.5 | — | — | — | bandits 20, orcs 15 | — |
| 57 | Sirough's Skull | wilderness | — | — | — | — | 0.3 | — | — | — | wraiths 30, orcs 35 | — |
| 58 | Chesubel's House | wilderness | — | — | — | — | 0.6 | — | — | — | wraiths 25, orcs 30 | — |
| 59 | Rakrannisath Trail | wilderness | — | — | — | — | 0.8 | — | — | — | orcs 35, wraiths 30 | — |
| 60 | Ormwor's Peak | wilderness | — | — | — | — | 0.4 | — | — | — | orcs 40, wraiths 30 | shortcut 60->64 candidate |
| 61 | Orusk's Hand | wilderness | — | — | — | — | 0.4 | — | — | — | wraiths 35, orcs 35 | — |
| 62 | Stramont Bluff | wilderness | — | — | — | — | 0.7 | — | — | — | wraiths 35, orcs 30, ogres 15 | — |
| 63 | Path to Innis Andrak | wilderness | — | — | — | — | 0.8 | — | — | — | wraiths 30, ogres 20, orcs 25 | — |
| 64 | Yichesny | settlement | Y | — | — | — | 0.5 | — | — | — | bandits 15, wraiths 20 | shortcut 60->64 candidate; dialogues: `lefty_recruitment` |
| 65 | Vorishy's Bane | wilderness | — | — | Y | — | 0.3 | — | — | 6 | wraiths 40, ogres 25 | boss event `boss_lich_of_vorishy` |

<details><summary>Location text</summary>

- **#46 ?**: The road passes through a stretch with no name on any map you've seen — just a question mark scrawled in the margin of the one you're carrying. You understand why. This place feels like it exists outside of things.
- **#47 Andak Ridge**: Andak Ridge runs along the northern horizon like a spine. The road cuts through a low saddle here, exposed and windswept, with nowhere to shelter if something comes at you from the high ground.
- **#48 Korarawan**: Korarawan is a name whispered by travelers — not a town, exactly, but a crossroads where old roads meet. There's a signpost. Most of the signs have been broken off.
  - random: A traveler going the other direction stops and stares at you. "You're going the wrong way," he says. You explain you're going east. He stares at you longer. "I know," he says, and walks on.
- **#49 Forsite Trek**: The Forsite Trek is a grueling stretch of rocky highland road that tests your boots, your knees, and your will to continue. The views, at least, are extraordinary.
- **#50 Ackem's Axe**: Ackem's Axe is a dramatic rock formation split down the middle by some ancient force — natural or otherwise. The road passes directly through the cleft, and the walls close in uncomfortably tight.
- **#51 Henler Pass**: Henler Pass is narrow, cold, and frequently foggy. Travelers who make it through often say they heard things in the fog. Most of them are reluctant to describe what.
- **#52 Yvalf Lake**: Yvalf Lake spreads out to the north, its surface dark and flat as slate. No birds land on it. Nothing moves in it, as far as you can tell. The road keeps close to the eastern shore.
- **#53 Yvalf Lake**: The road continues along Yvalf Lake's southern bank. The water grows darker as you move west, and the air colder. You don't look at your reflection.
- **#54 Krulh Plateau**: The Krulh Plateau is a vast, wind-scoured tableland that offers no cover and no shelter. It is extremely large and extremely unpleasant. You cross it as fast as you can.
- **#55 Hant Farm**: Hant Farm is a failing operation — thin crops, a leaning barn, and soil that looks like it gave up years ago. Someone still works it, though. You can see the smoke from the chimney.
  - random: A farmer tending a scraggly field watches you pass without a word. He looks like he's been watching the road for bad news for years. He's used to it.
- **#56 Ualla**: Ualla clings to the hillside like it's afraid of sliding off. A rough-edged settlement at the edge of the known world, it is the last place for a long while where you can call yourself among the living without irony.
  - random: A rough-looking man outside a tavern sizes you up and apparently decides it's not worth it. He goes back inside.
  - random: A woman with a scar along her jaw leans against a wall and says, "You've got that look. Someone sent you to save something." She pauses. "They always do."
  - random: Two old veterans play cards in the shade. One of them says, without looking up, "We've seen what's ahead of you. Buy us a drink and we'll tell you something useful." They drink your ale and tell you a joke. It is, admittedly, very funny.
- **#57 Sirough's Skull**: Sirough's Skull is a blasted hilltop, bare of all vegetation, its exposed rock worn smooth by centuries of wind. The locals named it for an ancient warlord. You can see why.
- **#58 Chesubel's House**: Chesubel's House sits alone on a hillside above the road. It looks inhabited. You knock. No one answers. The door is unlocked, but you keep moving.
  - random: A figure watches you from a window as you pass a solitary house on the road. By the time you look directly at it, the curtain is closed.
- **#59 Rakrannisath Trail**: The Rakrannisath Trail splits off from the main road and winds upward into the high ridges. The name belongs to an old Koari scouting route — long since abandoned by everyone except those with nowhere else to go.
- **#60 Ormwor's Peak**: Ormwor's Peak looms above the road, its summit perpetually shrouded in cloud. Climbing it is not on your agenda. You still feel like it's watching you as you pass.
- **#61 Orusk's Hand**: Orusk's Hand is five fingers of rock jutting from a hillside — a natural formation that looks disturbingly intentional. The road dips close to the base, where the shadows pool.
- **#62 Stramont Bluff**: Stramont Bluff overlooks a sweeping valley below, the kind of view that would be stunning under any other circumstances. Right now it mostly tells you how far you still have to go.
- **#63 Path to Innis Andrak**: The path to Innis Andrak branches off here — a faint trail that disappears into high country. You've heard the name but never the details. You file it away and press on.
- **#64 Yichesny**: Yichesny is a settlement of hard people in hard country, a place that survives through stubbornness alone. The streets are quiet, the doors closed, and the few faces you see tell you nothing.
  - random: The few people here don't make eye contact with strangers. One man, however, looks you dead in the face and says, "Whatever you're here for, make it quick and move on." You get the feeling he means it kindly.
  - random: A woman selling dried meat from a cart lowers her voice when you approach. "Roachak's people have been through here twice this month," she says. "Asking questions. Collecting things." She won't say what things.
  - random: An elderly man sits alone on a bench, staring east. He doesn't acknowledge you at first. Then he says, "I used to pray the road would close itself. Seems like it won't." He says nothing else.
- **#65 Vorishy's Bane**: Vorishy's Bane. You know the name now. The sorcerer who gave it that name never left. Neither did his ambitions.

</details>

## The Dark Reaches (#66-85, danger 8)

Ogres, zombies, and thralls roam freely. Few living souls remain in this blasted territory.

| id | name | type | town | shop | boss | steal | hunt | rest | travel | bossLvl | mobs (aggro%) | extra |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 66 | Kulomei Pass | wilderness | — | — | — | — | 0.5 | — | — | — | ogres 30, wraiths 35 | — |
| 67 | Field of the Fallen | wilderness | — | — | — | — | 0.4 | — | — | — | wraiths 45, ogres 25, zombies 20 | — |
| 68 | Kaduvar Pass | wilderness | — | — | — | — | 0.5 | — | — | — | ogres 35, wraiths 35 | shortcut 68->74 candidate |
| 69 | Thayroth Cove | wilderness | — | — | — | — | 1.3 | — | — | — | ogres 30, wraiths 40 | — |
| 70 | Gud's Stable | wilderness | — | — | — | — | 0.5 | — | — | — | bandits 20, ogres 15 | — |
| 71 | Adenu | wilderness | — | — | — | — | 1 | — | — | — | ogres 35, wraiths 35, zombies 25 | — |
| 72 | Path to Innis Koag | wilderness | — | — | — | — | 0.8 | — | — | — | ogres 40, wraiths 35 | detour `smuggler_debt` fork |
| 73 | The Broken Wall | wilderness | — | — | Y | — | 0.4 | — | — | — | ogres 40, wraiths 40, zombies 25 | — |
| 74 | Innis Koag | wilderness | — | — | Y | — | 0.5 | — | — | — | ogres 45, wraiths 40, zombies 30 | shortcut 68->74 candidate |
| 75 | City of the Dead | wilderness | — | — | Y | — | 0.1 | — | — | — | zombies 45, wraiths 45, ogres 30 | detour `smuggler_debt` rejoin |
| 76 | Ashga's Crypt | wilderness | — | — | — | — | 0.1 | — | — | — | zombies 50, wraiths 45 | shortcut 76->82 candidate |
| 77 | Cobalt Ruins | wilderness | — | — | — | — | 0.3 | — | — | — | wraiths 50, zombies 40, ogres 25 | — |
| 78 | Ang Eng | wilderness | — | — | — | — | 0.7 | — | — | — | wraiths 50, ogres 35, zombies 30 | — |
| 79 | The Fallows | wilderness | — | — | — | — | 0.6 | — | — | — | wraiths 45, thralls 30, zombies 35 | — |
| 80 | Deserter's Bane | wilderness | — | — | — | — | 0.4 | — | — | — | thralls 35, wraiths 45, zombies 30 | shortcut 80->86 candidate |
| 81 | The Infernal Spire | wilderness | — | — | — | — | 0.1 | — | — | — | thralls 40, wraiths 50, ogres 30 | — |
| 82 | Olden's Forge | wilderness | — | — | — | — | 0.3 | — | — | — | thralls 35, ogres 30 | shortcut 76->82 candidate |
| 83 | Field of Whispers | wilderness | — | — | — | — | 0.5 | — | — | — | thralls 40, wraiths 50 | — |
| 84 | Fog Hill | wilderness | — | — | — | — | 0.8 | — | — | — | thralls 40, wraiths 50, ogres 25 | — |
| 85 | Chaile Garden | wilderness | — | — | — | — | 1.5 | — | — | — | thralls 35, wraiths 45, zombies 30 | — |

<details><summary>Location text</summary>

- **#66 Kulomei Pass**: Kulomei Pass cuts through the rock at a savage angle, the result of some ancient upheaval. The walls are close, the sky is a thin strip above you, and sound echoes strangely.
- **#67 Field of the Fallen**: The Field of the Fallen is exactly what it sounds like. Old bones and rusted weapons half-buried in the grass mark the site of a battle no one seems to teach anymore. You walk carefully.
- **#68 Kaduvar Pass**: Kaduvar Pass narrows to a single-file width at its tightest point, the rock walls pressing in on either side. Whoever designed this road had a dark sense of humor.
- **#69 Thayroth Cove**: Thayroth Cove is a sheltered hollow in the hills, the kind of natural alcove that should feel safe. The remains of several old campsites suggest others thought the same thing. They were wrong.
- **#70 Gud's Stable**: Gud's Stable is a one-man operation at the side of the road — rough-built, smelling of hay and horses, and a welcome sign of something living and mundane in an increasingly grim stretch of country.
  - random: A stable hand mucking out a stall glances up. "You walking the whole way?" he asks. "Brave or broke, one of the two." He goes back to shoveling.
- **#71 Adenu**: Adenu is a broken settlement — walls standing, roofs caved in, streets empty. Whatever drove the people out, it did so in a hurry. Furniture is still inside the houses.
- **#72 Path to Innis Koag**: The path to Innis Koag angles off to the northeast here, marked only by a worn stone post that someone has attempted to deface. The scratches look fresh.
- **#73 The Broken Wall**: The Broken Wall spans the road like an ancient gateway — massive blocks of stone tumbled and split, but still recognizable as something that was once meant to keep things out. Or in.
- **#74 Innis Koag**: Innis Koag is a ruined fortress that guards nothing anymore. Its gates are gone, its walls breached in a dozen places, and something has been nesting in the keep. You hear it from outside.
- **#75 City of the Dead**: The City of the Dead is what travelers call this stretch — a long passage through crumbled ruins populated by nothing living. The name is descriptive, not metaphorical, and you'd do well to remember that.
- **#76 Ashga's Crypt**: Ashga's Crypt is a burial mound that has been broken open from the inside. Whatever was interred here left in a hurry and left things behind — things that still shuffle in the dark.
- **#77 Cobalt Ruins**: The Cobalt Ruins glow faintly blue in the low light — stone infused with minerals, or something stranger. The ruins stretch for half a mile and feel deeply, profoundly wrong.
- **#78 Ang Eng**: Ang Eng is a name in an old language that no one living speaks anymore. Whatever it meant, the place it describes is a wide sinkhole that the road carefully skirts, dipping close enough that you can hear something echoing from below.
- **#79 The Fallows**: The Fallows are flat, dead fields that stretch in every direction — soil so exhausted it grows nothing, not even weeds. The sky here always seems lower than it should.
- **#80 Deserter's Bane**: Deserter's Bane is a stretch of road where soldiers who turned back from the east were reportedly hunted down. Whether the haunting is literal or metaphorical depends on how fast you're walking.
- **#81 The Infernal Spire**: The Infernal Spire is a column of black rock that rises from the plain to a height that strains the eye. It should not be here. No natural process explains it. It is warm to the touch.
- **#82 Olden's Forge**: Olden's Forge is a blacksmith's workshop left mid-task — tools on the bench, metal in the cold furnace. Whoever Olden was, they didn't plan to leave. The note says as much.
  - random: The forge is cold, but someone has been here recently. A note on the anvil reads: "Gone east. Don't follow." No name. The handwriting is shaky.
- **#83 Field of Whispers**: The Field of Whispers is named for the sound the wind makes through the dry grass — a low, constant murmur that sounds just enough like words to be maddening. You keep telling yourself it's just the wind.
- **#84 Fog Hill**: Fog Hill lives up to its name at every hour of the day, a persistent mist that clings to the slope and makes every shape at distance ambiguous and threatening.
- **#85 Chaile Garden**: The Chaile Garden is a stand of ancient, twisted trees that someone once tried to cultivate into something beautiful. The attempt failed spectacularly, but there's still a grim symmetry to it.

</details>

## Edge of the Known World (#86-100, danger 8)

The last scraps of civilization before the Blasted Lands. The White Horseman haunts these roads.

| id | name | type | town | shop | boss | steal | hunt | rest | travel | bossLvl | mobs (aggro%) | extra |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 86 | Dirid's Vines | wilderness | — | — | — | — | 1.5 | — | — | — | thralls 40, wraiths 45 | shortcut 80->86 candidate |
| 87 | Ruey's Tree | wilderness | — | — | — | — | 1 | — | — | — | thralls 35, wraiths 40, ogres 25 | — |
| 88 | Chasaya Creek | wilderness | — | — | — | — | 1.3 | — | — | — | thralls 35, wraiths 40 | shortcut 88->92 candidate; detour `haunted_ford` fork |
| 89 | Quada | wilderness | — | — | — | — | 0.8 | — | — | — | thralls 40, wraiths 50, ogres 30 | — |
| 90 | Road to Dakla Bohr | wilderness | — | — | — | — | 0.7 | — | — | — | thralls 40, wraiths 45, ogres 30 | — |
| 91 | Kayler's Hideaway | wilderness | — | — | — | — | 0.8 | — | — | — | thralls 45, wraiths 45 | detour `haunted_ford` rejoin |
| 92 | Shishy's Tavern | wilderness | — | — | — | — | 0.4 | — | — | — | bandits 20, thralls 20 | shortcut 88->92 candidate |
| 93 | Black Honor Haunt | wilderness | — | — | Y | — | 0.3 | — | — | 8 | thralls 50, wraiths 50, white_horseman 20 | boss event `boss_white_horseman` |
| 94 | Tai Emult | wilderness | — | — | — | — | 0.7 | — | — | — | thralls 50, white_horseman 25, wraiths 45 | — |
| 95 | Glittering Gate | wilderness | — | — | — | — | 0.5 | — | — | — | white_horseman 30, thralls 50 | — |
| 96 | Vesbelo Greens | wilderness | — | — | — | — | 1.5 | — | — | — | white_horseman 30, thralls 50, wraiths 40 | shortcut 96->102 candidate |
| 97 | Ruined Farm | wilderness | — | — | — | — | 0.7 | — | — | — | thralls 50, white_horseman 25, zombies 30 | — |
| 98 | Divys Els | wilderness | — | — | — | — | 0.7 | — | — | — | white_horseman 35, thralls 50 | — |
| 99 | Ushtny | wilderness | — | — | — | — | 0.6 | — | — | — | white_horseman 40, thralls 50, wraiths 40 | — |
| 100 | Nabis | town | Y | Y | — | — | 0.3 | — | — | — | bandits 10, thralls 15 | shop `nabis_vaults`; dialogues: `sk_nabis_region` `sk_nabis_reputation` `sk_nabis_greeting` |

<details><summary>Location text</summary>

- **#86 Dirid's Vines**: Dirid's Vines have consumed whatever structure they originally grew on. The road passes through a tunnel of dense, thorned growth that clutches at your pack and your patience equally.
- **#87 Ruey's Tree**: Ruey's Tree is a single massive oak standing alone at a crossroads, its branches spread wide enough to shade an army. A dozen old carvings in the bark suggest it has meant something to a lot of people over a very long time.
- **#88 Chasaya Creek**: Chasaya Creek runs quick and cold over pale stones. The water here is clean, which is more than can be said for most things in this part of the world.
  - random: A figure crouched by the creek filling a canteen looks up as you pass. "Water's still clean here," they say. "Further east, not so much." They don't elaborate.
- **#89 Quada**: Quada is a name for nothing more than a bend in the road and a stone marker. But something about this spot feels significant, like a door you can't see but can feel the draft from.
- **#90 Road to Dakla Bohr**: The road to Dakla Bohr branches south here. You're not going to Dakla Bohr. But looking at the fork, you briefly, almost powerfully, wish you were.
- **#91 Kayler's Hideaway**: Kayler's Hideaway is a sheltered hollow just off the road, screened by boulders and overgrowth. It has the feel of a place people come to when they need to disappear for a while.
  - random: Someone's been here recently. A fire pit is still warm. Whoever it was left in a hurry — there's a half-eaten meal on a flat rock and boot prints heading east.
- **#92 Shishy's Tavern**: Shishy's Tavern is the last real drinking establishment before the Blasted Lands, which explains both its clientele and the look in Shishy's eyes. Still: a drink is a drink.
  - random: A hollow-eyed man in the corner nurses a drink and stares at nothing. When you sit down, he says, without looking at you, "I went east once. Made it back. Sometimes I wish I hadn't." He won't say more.
  - random: Shishy herself — a stout woman with an impressive collection of scars — slides you a drink and says, "You've still got hope in your eyes. Enjoy that while it lasts."
  - random: A pair of deserters at the bar are trying very hard not to look like deserters. They nearly succeed. One of them buys you a drink, probably out of guilt.
- **#93 Black Honor Haunt**: Black Honor Haunt. The White Horseman makes its home here. You've felt it behind you for days. Now you'll face it.
- **#94 Tai Emult**: Tai Emult is a plateau of black basalt, wind-polished and featureless. The road crosses it in a straight line. There is nowhere to hide and no reason to linger.
- **#95 Glittering Gate**: The Glittering Gate is a pair of crystalline rock formations flanking the road — once perhaps an actual gate, now just geology with pretensions. The light through them scatters in all directions. It should be beautiful. It isn't.
- **#96 Vesbelo Greens**: The Vesbelo Greens are deceptively named — nothing here is green. It's a wasteland of cracked earth and stunted, colorless vegetation that stretches to the horizon.
- **#97 Ruined Farm**: The Ruined Farm looks like it was prosperous once — stone walls still stand, the outline of fields is still visible. Whatever ended it here ended quickly. The scarecrow is still standing. You wish it wouldn't look at you like that.
- **#98 Divys Els**: Divys Els is an ancient term for 'where the road ends' in a language older than Johloran. The road obviously continues. But the name starts to make a grim kind of sense the further you go.
- **#99 Ushtny**: Ushtny is a place the wind has been arguing with for centuries. The landscape is scoured and raw, the stones smoothed into shapes that suggest faces if you look at them long enough. You try not to look.
- **#100 Nabis**: Nabis is the last town before the Blasted Lands — the end of the map for most people, and the beginning of it for you. Half the buildings are boarded up. The other half should be.
  - random: A merchant boarding up his shop windows pauses. "Leaving tomorrow," he says. "Everyone's leaving. You're the only one going the other direction." He shakes his head. "Good luck. I mean that."
  - random: A soldier leaning against a wall with his helmet off looks up at you. "We got orders to hold this town," he says. "Don't know what from, exactly. But I think it's whatever's behind you... or ahead of you." He puts his helmet back on.
  - random: A priest on a corner is blessing anyone who walks by. He blesses you twice. You don't ask why.
  - random: A child grabs your hand and presses something into it — a small carved stone figure. "For luck," she says, and runs back to her mother. Her mother is crying.

</details>

## Colrandrir Mountains (#101-106, danger 9)

A brutal mountain crossing before the final descent into darkness.

| id | name | type | town | shop | boss | steal | hunt | rest | travel | bossLvl | mobs (aggro%) | extra |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 101 | Aerinoth Hills | wilderness | — | — | — | — | 0.9 | — | — | — | white_horseman 35, thralls 50, wraiths 45 | — |
| 102 | Aerinoth Hills | wilderness | — | — | — | — | 0.9 | — | — | — | white_horseman 40, thralls 50, wraiths 45 | shortcut 96->102 candidate |
| 103 | Base of Colrandrir | wilderness | — | — | — | — | 0.7 | — | — | — | white_horseman 35, thralls 45, ogres 30 | — |
| 104 | Colrandrir Cliffs | wilderness | — | — | — | — | 0.4 | — | — | — | white_horseman 40, thralls 50, wraiths 45 | shortcut 104->110 candidate |
| 105 | Colrandrir Peak | wilderness | — | — | — | — | 0.2 | — | — | — | white_horseman 45, thralls 50 | — |
| 106 | Colrandrir Ridge | wilderness | — | — | — | — | 0.3 | — | — | — | white_horseman 50, thralls 50, wraiths 50 | — |

<details><summary>Location text</summary>

- **#101 Aerinoth Hills**: The Aerinoth Hills rise and fall in long, exhausting waves. The road is barely a road anymore, more a suggestion of a path in the right general direction.
- **#102 Aerinoth Hills**: The Aerinoth Hills continue, relentlessly. The air here is thin and tastes of ash. You pull your scarf up and keep moving.
- **#103 Base of Colrandrir**: The base of Colrandrir looms above you, its cliffs vertical and enormous. The path up looks like something a goat would refuse. You start climbing.
  - random: A lone figure at the base of the cliffs shouts down to you: "Don't bother! Whatever you're climbing for, it's not up there!" They are clearly not coming down to elaborate.
- **#104 Colrandrir Cliffs**: The Colrandrir Cliffs are brutal — handholds worn smooth by weather, ledges barely wide enough for a single foot, and a drop that becomes more impressive the higher you go.
- **#105 Colrandrir Peak**: The peak of Colrandrir offers a view that stretches to both horizons — behind you, the world you've traveled; ahead, the Blasted Lands, a dark smear at the edge of sight. The wind tries to push you off. You hold on.
- **#106 Colrandrir Ridge**: The ridge descends on the far side of Colrandrir, steep and loose-footed. Below, the Blasted Lands begin. There is no mistaking the boundary — it is the line where the world stops looking like itself.

</details>

## The Blasted Lands (#107-125, danger 10)

Roachak's domain. Every step is contested. The final confrontation awaits.

| id | name | type | town | shop | boss | steal | hunt | rest | travel | bossLvl | mobs (aggro%) | extra |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 107 | Obsidian Fields | wilderness | — | — | — | — | 0.2 | — | — | — | white_horseman 50, thralls 50, wraiths 50 | — |
| 108 | The Black Lake | wilderness | — | — | — | — | 0.4 | — | — | — | white_horseman 45, wraiths 55, thralls 50 | — |
| 109 | Ikansi | wilderness | — | — | — | — | 0.5 | — | — | — | white_horseman 50, thralls 55, wraiths 50 | — |
| 110 | Fields of Woe | wilderness | — | — | — | — | 0.2 | — | — | — | thralls 60, wraiths 55, white_horseman 50 | shortcut 104->110 candidate |
| 111 | Gloomy Grove | wilderness | — | — | — | — | 0.8 | — | — | — | wraiths 60, thralls 55, white_horseman 45 | — |
| 112 | The Dark Cave | wilderness | — | — | Y | — | 0.1 | — | — | — | wraiths 65, thralls 60, white_horseman 50 | — |
| 113 | Qual's Cliff | wilderness | — | — | — | — | 0.3 | — | — | — | white_horseman 55, wraiths 60 | — |
| 114 | Criddik's Pass | wilderness | — | — | — | — | 0.4 | — | — | — | white_horseman 55, thralls 60, wraiths 55 | — |
| 115 | The Empty Plain | wilderness | — | — | — | — | 0.3 | — | — | — | white_horseman 60, thralls 60 | — |
| 116 | Haval's Labyrinth | wilderness | — | — | — | — | 0.2 | — | — | — | wraiths 65, thralls 65, white_horseman 55 | — |
| 117 | Haval's Labyrinth | wilderness | — | — | Y | — | 0.2 | — | — | — | wraiths 70, thralls 70, white_horseman 60 | — |
| 118 | Brannik's Tent | wilderness | — | — | — | — | 0.5 | — | — | — | — | dialogues: `branniks_tent` |
| 119 | The Long Road | wilderness | — | — | — | — | 0.6 | — | — | — | white_horseman 65, thralls 65, wraiths 60 | — |
| 120 | The Long Road | wilderness | — | — | — | — | 0.6 | — | — | — | white_horseman 70, thralls 70, wraiths 65 | — |
| 121 | Dagger Ridge | wilderness | — | — | — | — | 0.3 | — | — | — | white_horseman 70, thralls 70, wraiths 70 | — |
| 122 | Demon's Pass | wilderness | — | — | Y | — | 0.1 | — | — | — | white_horseman 75, thralls 75, wraiths 75 | — |
| 123 | Blasted Lands | wilderness | — | — | — | — | 0.1 | — | — | — | white_horseman 80, thralls 80, wraiths 75 | — |
| 124 | Outer Gates | wilderness | — | — | Y | — | 0.1 | — | — | — | white_horseman 85, thralls 85, wraiths 80 | — |
| 125 | Inner Castle | wilderness | — | — | Y | — | 0 | — | — | 10 | white_horseman 90, thralls 90 | boss event `boss_dread_sovereign` |

<details><summary>Location text</summary>

- **#107 Obsidian Fields**: The Obsidian Fields are exactly what the name promises — a vast plain of black volcanic glass that crunches under every step and reflects a sky that doesn't look quite right from down here.
- **#108 The Black Lake**: The Black Lake has no reflections. None. You look at it, and it looks back with nothing — just a flat, lightless surface that seems to absorb everything directed at it.
- **#109 Ikansi**: Ikansi is a word in the old tongue for 'final threshold.' You don't know this, but you feel it. The air here is different. Something has changed, and there's no changing it back.
- **#110 Fields of Woe**: The Fields of Woe are a graveyard without headstones — just open ground where too many terrible things have happened to count. The soil is dark and the grass won't grow.
- **#111 Gloomy Grove**: Gloomy Grove is a stand of dead trees, their branches reaching at right angles, their bark pale as bone. Nothing moves between them. Nothing needs to — you feel surrounded anyway.
- **#112 The Dark Cave**: The Dark Cave yawns in the cliff face like a wound. The road goes through it — there's no way around. The darkness inside is total, and something breathes in it.
- **#113 Qual's Cliff**: Qual's Cliff drops off the eastern edge of the path with no warning and no railing. The fall is long. The wind at this height is erratic and unwelcome. You stay close to the rock face.
- **#114 Criddik's Pass**: Criddik's Pass is the narrowest point on the entire route — walls of stone pressing in, the path barely a yard wide for a hundred feet of twisting approach. Whoever Criddik was, they were not a large person.
- **#115 The Empty Plain**: The Empty Plain is exactly that: vast, flat, featureless, and silent. No wind, no sound, no movement in any direction. You find yourself walking faster without meaning to.
- **#116 Haval's Labyrinth**: Haval's Labyrinth is a maze of stone walls — some natural, some clearly constructed — that makes the road all but impossible to follow on instinct. Wrong turns here feel costly in ways you can't quite articulate.
- **#117 Haval's Labyrinth**: The labyrinth continues, deeper and more disorienting. The walls are higher here, and the sounds from beyond them are close. Whatever is in here with you has the advantage of knowing the layout.
- **#118 Brannik's Tent**: Brannik's Tent is a single aged canvas shelter at the edge of the road — improbably, impossibly here this close to the end. Brannik himself sits outside, calm as a stone.
  - random: An old hermit named Brannik sits outside his tent, feeding birds. He looks at you for a long moment and says, "You're the one, aren't you." It is not a question. He nods and goes back to the birds.
  - random: Brannik doesn't look up from his fire when you pass, but says quietly, "The Blasted Lands break most people before they even see the gates. Walk fast. Don't look at the shadows." A pause. "And don't look at the shadows."
- **#119 The Long Road**: The Long Road earns its name. The path ahead is straight and featureless, and the destination is visible on the horizon, which is somehow worse — you can see exactly how far you still have to walk.
- **#120 The Long Road**: The Long Road continues. Your boots hurt. Your pack is heavy. The horizon has barely changed. You keep walking because there is nothing else to do.
- **#121 Dagger Ridge**: Dagger Ridge cuts across the path at a sharp angle, a spine of rock that you have to climb and then descend in quick succession. At the top, the wind is ferocious and the view is terrifying.
- **#122 Demon's Pass**: Demon's Pass is the last named place before the gates. The name is not metaphorical. The pass is narrow, dark, and occupied. You knew this. You go in anyway.
- **#123 Blasted Lands**: The Blasted Lands stretch before you — a scorched, broken landscape of dead earth and corrupted sky. This is where Roachak has made his power felt most completely. It is worse than you imagined, and you imagined it badly.
- **#124 Outer Gates**: The Outer Gates of Roachak's fortress rise against the sky — massive, black, and wrong in proportions that suggest they were not built for human beings. They are open. That is not a comfort.
- **#125 Inner Castle**: The Inner Castle closes around you. The corridors are vast and dim and seem to shift when you look away. At the far end, something waits. You've come 100 days for this. You walk forward.

</details>
