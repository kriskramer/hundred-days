# Companions

12 companions, 6 companion quests. Generated from `companions.json`, `companionQuests.json`, `dialogues.json`.

## Overview

| id | name | archetype | start loyalty | deserts < | complains < | food/turn | combat power | preferred rep | recruit reqs | passive bonus |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `rex_the_dog` | Rex the Dog | animal | 80 | 10 | 30 | 0.5 | 8 | — | — | Luck Modifier +0.03; Foraging Bonus +1; Morale Per Turn +1 |
| `emmy` | Emmy | healer | 60 | 20 | 40 | 1 | 12 | 20..* | minReputation=20 | Health Regen Per Turn +2; Food Cost Modifier +0.95; Morale Per Turn +1 |
| `dain` | Dain | warrior | 65 | 22 | 42 | 1.2 | 18 | 40..* | minReputation=0 | Luck Modifier +0.03; Morale Per Turn +1; Event Mitigation: bandit_ambush |
| `joe` | Joe | scout | 55 | 18 | 35 | 0.9 | 10 | 25..75 | — | Luck Modifier +0.04; Foraging Bonus +1; Movement Bonus +0.08 |
| `jenn` | Jenn | bard | 55 | 18 | 35 | 0.9 | 6 | 25..75 | — | Morale Per Turn +2; Luck Modifier +0.02 |
| `scarface` | Scarface | rogue | 58 | 15 | 30 | 1.1 | 16 | *..40 | maxReputation=35 | Gold Find Bonus +0.04; Luck Modifier +0.06; Event Mitigation: pickpocket, toll_road |
| `lefty_the_crook` | Lefty the Crook | rogue | 60 | 20 | 35 | 0.8 | 14 | *..40 | maxReputation=25 | Gold Find Bonus +0.03; Event Mitigation: pickpocket; Luck Modifier +0.08 |
| `velma` | Velma | sage | 62 | 22 | 42 | 1 | 8 | 55..* | minReputation=55 | Luck Modifier +0.05; Reveal Hidden Locations; Morale Per Turn +1 |
| `ivan` | Ivan | mercenary | 70 | 15 | 30 | 1.5 | 22 | — | — | Luck Modifier +0.04; Event Mitigation: bandit_ambush, wolf_attack |
| `ick_the_rat` | Ick the Rat | animal | 75 | 10 | 20 | 0.3 | 4 | — | — | Luck Modifier +0.06; Reveal Hidden Locations |
| `glubglub_the_goblin` | Glubglub the Goblin | rogue | 55 | 12 | 28 | 0.7 | 12 | *..40 | maxReputation=15 | Gold Find Bonus +0.05; Luck Modifier +0.05; Foraging Bonus +2 |
| `mira_thorn` | Mira Thorn | scout | 55 | 15 | 35 | 1 | 14 | *..50 | maxReputation=50 | Luck Modifier +0.06 |

## Detail

### Rex the Dog (`rex_the_dog`) — animal

> A scrappy brown dog who has decided you are going somewhere interesting.

- Portrait: `portrait_rex`; level 1 (xp 0, next 20)
- Loyalty: starts 80; complains below 30; deserts below 10
- Food cost/turn 0.5; combat power 8
- Passive bonus: Luck Modifier +0.03; Foraging Bonus +1; Morale Per Turn +1
- Loyalty gains: onMoraleHigh=2; onReputationMatch=0; onRally=1; onCombatVictory=3
- Loyalty losses: onStarvation=8; onMoraleLow=1; onReputationMismatch=0; onBrokenPromise=5
- Preferred reputation: none
- Recruit requirements: none
- Recruit narrative: Rex leaps forward and falls into step. He immediately finds something dead to sniff.
- Departure narrative: Rex stops. He sits down in the road and watches you go, tail still.
- Recruit source dialogues:
  - `rex_the_dog` "Rex Wants to Come" — trigger location_enter; #2 Okuna Outskirts, #3 Osiran Fields, #4 Village of Amrik; other conds: notAlreadyMet=true; forbiddenCompanionId=rex_the_dog
- Other dialogues involving Rex the Dog: `cd_rex_battle`, `cd_rex_storm`, `cd_rex_doubt`, `cd_rex_region`

### Emmy (`emmy`) — healer

> A travelling herbalist from Lahonis with a practical mind and steady hands.

- Portrait: `portrait_emmy`; level 1 (xp 0, next 20)
- Loyalty: starts 60; complains below 40; deserts below 20
- Food cost/turn 1; combat power 12
- Passive bonus: Health Regen Per Turn +2; Food Cost Modifier +0.95; Morale Per Turn +1
- Loyalty gains: onMoraleHigh=2; onReputationMatch=1; onRally=3; onCombatVictory=2
- Loyalty losses: onStarvation=6; onMoraleLow=2; onReputationMismatch=2; onBrokenPromise=10
- Preferred reputation: min=20
- Recruit requirements: minReputation=20
- Recruit narrative: "You're heading east," Emmy says. "So am I. We may as well be useful to each other."
- Departure narrative: "I came to help people. I'm not sure that's what we're doing anymore."
- Recruit source dialogues: NONE FOUND (no dialogue choice with companionEffect recruit)
- Other dialogues involving Emmy: `cd_emmy_battle`, `cd_emmy_storm`, `cd_emmy_doubt`, `cd_emmy_region`, `emmy_quest_herb_found`, `emmy_quest_child_1`, `emmy_quest_child_found`
- Quest `emmy_rare_herb` "The Marsh Herb" (stakes low)
  - Hint: Emmy needs a rare herb from the wetlands. A small favour, she says.
  - Completion flags: emmy_quest_complete
  - On complete: loyalty=8; morale=3; flags=emmy_quest_complete; on step fail: loyalty=3; on quest fail: type=loyalty_loss; amount=8; narrative=Emmy pockets her empty satchel without comment. The herb will have to wait.
  - Steps:
    1. search @ locations 42-52 (Wegum's Hideout .. Yvalf Lake); label=Search the marsh edge, successDialogueId=emmy_quest_herb_found
- Quest `emmy_sick_child` "The Sick Child" (stakes medium)
  - Hint: Emmy heard of a child dying of fever in the next town. She asks you to make time for it.
  - Completion flags: emmy_child_quest_complete
  - On complete: loyalty=10; morale=4; flags=emmy_child_quest_complete; on step fail: loyalty=5; on quest fail: type=loyalty_crash; amount=15; narrative=Emmy stops sharing her remedies. The child will have to wait for another healer.
  - Steps:
    1. visit @ locations 44-54 (Jiamhn .. Krulh Plateau); dialogueId=emmy_quest_child_1
    2. search @ locations 46-54 (? .. Krulh Plateau); label=Search for feverroot, successDialogueId=emmy_quest_child_found

### Dain (`dain`) — warrior

> A Qanisi warrior who has walked the eastern road further than most and offers to walk it again.

- Portrait: `portrait_dain`; level 1 (xp 0, next 20)
- Loyalty: starts 65; complains below 42; deserts below 22
- Food cost/turn 1.2; combat power 18
- Passive bonus: Luck Modifier +0.03; Morale Per Turn +1; Event Mitigation: bandit_ambush
- Loyalty gains: onMoraleHigh=1; onReputationMatch=2; onRally=4; onCombatVictory=6
- Loyalty losses: onStarvation=5; onMoraleLow=2; onReputationMismatch=3; onBrokenPromise=12
- Preferred reputation: min=40
- Recruit requirements: minReputation=0
- Recruit narrative: "Then I walk with you." He falls into step, movements practiced and quiet.
- Departure narrative: "The road is yours to walk as you choose." He returns to his post without looking back.
- Recruit source dialogues:
  - `dain_recruitment` "The Qanisi Warrior" — trigger location_enter; #19 Zilam; other conds: notAlreadyMet=true; minReputation=0
- Other dialogues involving Dain: `cd_dain_battle`, `cd_dain_storm`, `cd_dain_doubt`, `cd_dain_region`, `dain_quest_deserter_1`, `dain_quest_deserter_2`, `dain_quest_heirloom_found`, `dain_quest_heirloom_fail`, `dain_quest_deserter_defeat`
- Quest `dain_hunt_deserter` "The Deserter's Trail" (stakes high)
  - Hint: Dain asks for your help hunting a deserter from his unit. Refusing may cost you his trust.
  - Completion flags: dain_quest_complete
  - On complete: loyalty=15; morale=5; flags=dain_quest_complete; on step fail: loyalty=10; on quest fail: type=companion_departure; departureNarrative=Dain stops in the road. "You had your road. I have mine. That deserter won't wait for Roachak's deadline." He turns east without looking back.; epilogueFlag=dain_quest_failed_departed
  - Steps:
    1. dialogue @ locations 35-45 (Kita .. Jangas Field); dialogueId=dain_quest_deserter_1
    2. miniboss @ locations 40-45 (Highforge .. Jangas Field); enemyId=deserter_soldier, eventId=quest_dain_deserter_fight, victoryDialogueId=dain_quest_deserter_2, defeatDialogueId=dain_quest_deserter_defeat
- Quest `dain_heirloom` "The Missing Heirloom" (stakes medium)
  - Hint: Dain seeks a family heirloom lost on the road. He will remember whether you help.
  - Completion flags: dain_heirloom_complete
  - On complete: loyalty=10; flags=dain_heirloom_complete; on step fail: loyalty=5; on quest fail: type=loyalty_crash; amount=20; narrative=Dain stops speaking to you for days. The heirloom is gone — and so, it seems, is his faith in you.
  - Steps:
    1. search @ locations 38-48 (Tolraxian Ruins .. Korarawan); label=Search the roadside camps, successDialogueId=dain_quest_heirloom_found, failDialogueId=dain_quest_heirloom_fail

### Joe (`joe`) — scout

> An amiable traveller at Kita with a good eye for the road ahead. Appears on odd days.

- Portrait: `portrait_joe`; level 1 (xp 0, next 20)
- Loyalty: starts 55; complains below 35; deserts below 18
- Food cost/turn 0.9; combat power 10
- Passive bonus: Luck Modifier +0.04; Foraging Bonus +1; Movement Bonus +0.08
- Loyalty gains: onMoraleHigh=1; onReputationMatch=1; onRally=2; onCombatVictory=3
- Loyalty losses: onStarvation=5; onMoraleLow=1; onReputationMismatch=1; onBrokenPromise=8
- Preferred reputation: min=25; max=75
- Recruit requirements: none
- Recruit narrative: "Sure, I'll tag along for a bit. Always wanted to see what's east of Kita."
- Departure narrative: "This is about as far east as I go. Good luck with the rest."
- Recruit source dialogues: NONE FOUND (no dialogue choice with companionEffect recruit)
- Other dialogues involving Joe: `cd_joe_battle`, `cd_joe_doubt`, `cd_joe_region`

### Jenn (`jenn`) — bard

> Joe's counterpart at Kita. A storyteller who lifts morale through the hardest stretches. Appears on even days.

- Portrait: `portrait_jenn`; level 1 (xp 0, next 20)
- Loyalty: starts 55; complains below 35; deserts below 18
- Food cost/turn 0.9; combat power 6
- Passive bonus: Morale Per Turn +2; Luck Modifier +0.02
- Loyalty gains: onMoraleHigh=2; onReputationMatch=1; onRally=3; onCombatVictory=1
- Loyalty losses: onStarvation=4; onMoraleLow=1; onReputationMismatch=1; onBrokenPromise=7
- Preferred reputation: min=25; max=75
- Recruit requirements: none
- Recruit narrative: "Every great quest deserves someone to remember it. I'll come."
- Departure narrative: "I'll write a song about this. The ending's still unclear." She smiles and leaves.
- Recruit source dialogues: NONE FOUND (no dialogue choice with companionEffect recruit)
- Other dialogues involving Jenn: `cd_jenn_battle`, `cd_jenn_storm`, `cd_jenn_doubt`, `cd_jenn_region`

### Scarface (`scarface`) — rogue

> A dangerous-looking individual at Ualla who favours travelling with people of bad reputation.

- Portrait: `portrait_scarface`; level 1 (xp 0, next 20)
- Loyalty: starts 58; complains below 30; deserts below 15
- Food cost/turn 1.1; combat power 16
- Passive bonus: Gold Find Bonus +0.04; Luck Modifier +0.06; Event Mitigation: pickpocket, toll_road
- Loyalty gains: onMoraleHigh=0; onReputationMatch=2; onRally=1; onCombatVictory=5
- Loyalty losses: onStarvation=7; onMoraleLow=0; onReputationMismatch=4; onBrokenPromise=15
- Preferred reputation: max=40
- Recruit requirements: maxReputation=35
- Recruit narrative: Scarface looks you over slowly. "You'll do," he says, and stands up.
- Departure narrative: "Business elsewhere." He's gone before you finish blinking.
- Recruit source dialogues: NONE FOUND (no dialogue choice with companionEffect recruit)
- Other dialogues involving Scarface: `cd_scarface_checkin`, `cd_scarface_battle`, `cd_scarface_doubt`, `cd_scarface_region`

### Lefty the Crook (`lefty_the_crook`) — rogue

> A thief with a grudge against the powerful and a talent for finding things that are not his.

- Portrait: `portrait_lefty`; level 1 (xp 0, next 20)
- Loyalty: starts 60; complains below 35; deserts below 20
- Food cost/turn 0.8; combat power 14
- Passive bonus: Gold Find Bonus +0.03; Event Mitigation: pickpocket; Luck Modifier +0.08
- Loyalty gains: onMoraleHigh=1; onReputationMatch=2; onRally=2; onCombatVictory=5
- Loyalty losses: onStarvation=8; onMoraleLow=1; onReputationMismatch=3; onBrokenPromise=10
- Preferred reputation: max=40
- Recruit requirements: maxReputation=25
- Recruit narrative: "You've got that look. Like someone who does what needs doing. Fine. I'm in — for now."
- Departure narrative: You wake and Mira is gone. A note: "Nothing personal. Good luck." Your gold is accounted for. Barely.
- Recruit source dialogues:
  - `lefty_recruitment` "Lefty Has a Proposition" — trigger location_enter; #64 Yichesny; other conds: maxReputation=45; notAlreadyMet=true
- Other dialogues involving Lefty the Crook: `cd_lefty_battle`, `cd_lefty_doubt`, `cd_lefty_region`, `lefty_quest_partner_1`, `lefty_quest_partner_2`, `lefty_quest_map_found`, `lefty_quest_map_fail`
- Quest `lefty_old_partner` "An Old Debt" (stakes high)
  - Hint: Lefty owes someone on the road a conversation. It may turn ugly.
  - Completion flags: lefty_quest_complete
  - On complete: loyalty=12; flags=lefty_quest_complete; on step fail: loyalty=8; on quest fail: type=companion_departure; departureNarrative=Lefty spits in the dust. "I can't leave this unfinished. Don't wait for me." He vanishes into the treeline.; epilogueFlag=lefty_quest_failed_departed
  - Steps:
    1. dialogue @ locations 50-58 (Ackem's Axe .. Chesubel's House); dialogueId=lefty_quest_partner_1
    2. visit @ locations 54-58 (Krulh Plateau .. Chesubel's House); dialogueId=lefty_quest_partner_2
- Quest `lefty_stolen_map` "The Stolen Map" (stakes medium)
  - Hint: Lefty lost a map that could shortcut the ridge. Recovering it matters to him.
  - Completion flags: lefty_map_quest_complete
  - On complete: loyalty=10; flags=lefty_map_quest_complete; on step fail: loyalty=4; on quest fail: type=loyalty_loss; amount=12; narrative=Lefty shrugs when you ask about the map. "Some things stay lost. So do some people."
  - Steps:
    1. search @ locations 52-60 (Yvalf Lake .. Ormwor's Peak); label=Search the thieves' camp, successDialogueId=lefty_quest_map_found, failDialogueId=lefty_quest_map_fail

### Velma (`velma`) — sage

> A scholar passing through Yichesny who favours those with good reputations.

- Portrait: `portrait_velma`; level 1 (xp 0, next 20)
- Loyalty: starts 62; complains below 42; deserts below 22
- Food cost/turn 1; combat power 8
- Passive bonus: Luck Modifier +0.05; Reveal Hidden Locations; Morale Per Turn +1
- Loyalty gains: onMoraleHigh=2; onReputationMatch=2; onRally=3; onCombatVictory=1
- Loyalty losses: onStarvation=5; onMoraleLow=3; onReputationMismatch=4; onBrokenPromise=12
- Preferred reputation: min=55
- Recruit requirements: minReputation=55
- Recruit narrative: "I've been waiting for someone worth travelling with. Let's see if you qualify."
- Departure narrative: "The evidence suggests you're not who I thought. I need to reconsider my position."
- Recruit source dialogues: NONE FOUND (no dialogue choice with companionEffect recruit)
- Other dialogues involving Velma: `cd_velma_checkin`, `cd_velma_battle`, `cd_velma_storm`, `cd_velma_doubt`, `cd_velma_region`

### Ivan (`ivan`) — mercenary

> A professional who asks no questions and works for coin. Found at Shishy's Tavern.

- Portrait: `portrait_ivan`; level 1 (xp 0, next 20)
- Loyalty: starts 70; complains below 30; deserts below 15
- Food cost/turn 1.5; combat power 22
- Passive bonus: Luck Modifier +0.04; Event Mitigation: bandit_ambush, wolf_attack
- Loyalty gains: onMoraleHigh=0; onReputationMatch=0; onRally=1; onCombatVictory=6
- Loyalty losses: onStarvation=10; onMoraleLow=0; onReputationMismatch=0; onBrokenPromise=20
- Preferred reputation: none
- Recruit requirements: none
- Recruit narrative: Ivan counts the gold without looking up. "You've bought reliable. Don't waste it."
- Departure narrative: "Contract's done." He heads south. That's all.
- Recruit source dialogues: NONE FOUND (no dialogue choice with companionEffect recruit)
- Other dialogues involving Ivan: `cd_ivan_battle`, `cd_ivan_doubt`, `cd_ivan_region`

### Ick the Rat (`ick_the_rat`) — animal

> A large, unnervingly intelligent rat found near the Glittering Gate. Possibly magical.

- Portrait: `portrait_ick`; level 1 (xp 0, next 20)
- Loyalty: starts 75; complains below 20; deserts below 10
- Food cost/turn 0.3; combat power 4
- Passive bonus: Luck Modifier +0.06; Reveal Hidden Locations
- Loyalty gains: onMoraleHigh=1; onReputationMatch=0; onRally=0; onCombatVictory=2
- Loyalty losses: onStarvation=3; onMoraleLow=0; onReputationMismatch=0; onBrokenPromise=3
- Preferred reputation: none
- Recruit requirements: none
- Recruit narrative: Ick the Rat appears at your feet and regards you with unsettling intelligence. He follows.
- Departure narrative: Ick is simply not there one morning. No explanation. Just gone.
- Recruit source dialogues: NONE FOUND (no dialogue choice with companionEffect recruit)
- Other dialogues involving Ick the Rat: `cd_ick_battle`, `cd_ick_storm`, `cd_ick_doubt`, `cd_ick_region`

### Glubglub the Goblin (`glubglub_the_goblin`) — rogue

> A goblin of unusual ambition found at the base of Colrandrir. Only travels with the truly infamous.

- Portrait: `portrait_glubglub`; level 1 (xp 0, next 20)
- Loyalty: starts 55; complains below 28; deserts below 12
- Food cost/turn 0.7; combat power 12
- Passive bonus: Gold Find Bonus +0.05; Luck Modifier +0.05; Foraging Bonus +2
- Loyalty gains: onMoraleHigh=0; onReputationMatch=3; onRally=1; onCombatVictory=4
- Loyalty losses: onStarvation=4; onMoraleLow=0; onReputationMismatch=5; onBrokenPromise=8
- Preferred reputation: max=40
- Recruit requirements: maxReputation=15
- Recruit narrative: "Glubglub comes! Glubglub is VERY useful. You will see." He is already rifling through your pack.
- Departure narrative: "Glubglub finds better opportunity. No hard feelings yes?" He is gone with your spare rations.
- Recruit source dialogues: NONE FOUND (no dialogue choice with companionEffect recruit)
- Other dialogues involving Glubglub the Goblin: `cd_glubglub_checkin`, `cd_glubglub_battle`, `cd_glubglub_storm`, `cd_glubglub_doubt`, `cd_glubglub_region`

### Mira Thorn (`mira_thorn`) — scout

> A shadow in the dark.

- Portrait: `portrait_mira`; level 1 (xp 0, next 30)
- Loyalty: starts 55; complains below 35; deserts below 15
- Food cost/turn 1; combat power 14; guaranteedFleeAtLevel 5
- Passive bonus: Luck Modifier +0.06
- Loyalty gains: onMoraleHigh=2; onReputationMatch=2; onRally=1; onCombatVictory=2
- Loyalty losses: onStarvation=6; onMoraleLow=2; onReputationMismatch=3; onBrokenPromise=8
- Preferred reputation: max=50
- Recruit requirements: maxReputation=50
- Recruit narrative: "I walk in shadows. If you can keep up, I'll clear the path."
- Departure narrative: "Our paths diverge here. Try not to leave too much of a trail."
- Recruit source dialogues: NONE FOUND (no dialogue choice with companionEffect recruit)
- Other dialogues involving Mira Thorn: `cd_mira_checkin`, `cd_mira_battle`, `cd_mira_storm`, `cd_mira_doubt`, `cd_mira_region`

## Quest variants (companionQuests.json)

### The Deserter's Trail (`dain_hunt_deserter`) — dain

- Companion exists: yes
- Recruit hint: Dain asks for your help hunting a deserter from his unit. Refusing may cost you his trust.
- Stakes: level=high; onComplete=loyalty=15; morale=5; flags=dain_quest_complete; onStepFail=loyalty=10; onQuestFail=type=companion_departure; departureNarrative=Dain stops in the road. "You had your road. I have mine. That deserter won't wait for Roachak's deadline." He turns east without looking back.; epilogueFlag=dain_quest_failed_departed
- Completion flags: dain_quest_complete
- Steps:
  1. `dialogue` locations 35-45; dialogueId=dain_quest_deserter_1
  2. `miniboss` locations 40-45; enemyId=deserter_soldier; eventId=quest_dain_deserter_fight; victoryDialogueId=dain_quest_deserter_2; defeatDialogueId=dain_quest_deserter_defeat
- Epilogue (complete): Dain finally caught his deserter — and chose to stand with you at the end.
- Epilogue (failed, departed): You later heard Dain caught the deserter near Vorishy, but he never rejoined your march.

### The Missing Heirloom (`dain_heirloom`) — dain

- Companion exists: yes
- Recruit hint: Dain seeks a family heirloom lost on the road. He will remember whether you help.
- Stakes: level=medium; onComplete=loyalty=10; flags=dain_heirloom_complete; onStepFail=loyalty=5; onQuestFail=type=loyalty_crash; amount=20; narrative=Dain stops speaking to you for days. The heirloom is gone — and so, it seems, is his faith in you.
- Completion flags: dain_heirloom_complete
- Steps:
  1. `search` locations 38-48; label=Search the roadside camps; successDialogueId=dain_quest_heirloom_found; failDialogueId=dain_quest_heirloom_fail
- Epilogue (complete): Dain recovered his heirloom — a blade his father carried east.

### The Marsh Herb (`emmy_rare_herb`) — emmy

- Companion exists: yes
- Recruit hint: Emmy needs a rare herb from the wetlands. A small favour, she says.
- Stakes: level=low; onComplete=loyalty=8; morale=3; flags=emmy_quest_complete; onStepFail=loyalty=3; onQuestFail=type=loyalty_loss; amount=8; narrative=Emmy pockets her empty satchel without comment. The herb will have to wait.
- Completion flags: emmy_quest_complete
- Steps:
  1. `search` locations 42-52; label=Search the marsh edge; successDialogueId=emmy_quest_herb_found
- Epilogue (complete): Emmy's marsh herb saved three lives at a roadside camp.

### An Old Debt (`lefty_old_partner`) — lefty_the_crook

- Companion exists: yes
- Recruit hint: Lefty owes someone on the road a conversation. It may turn ugly.
- Stakes: level=high; onComplete=loyalty=12; flags=lefty_quest_complete; onStepFail=loyalty=8; onQuestFail=type=companion_departure; departureNarrative=Lefty spits in the dust. "I can't leave this unfinished. Don't wait for me." He vanishes into the treeline.; epilogueFlag=lefty_quest_failed_departed
- Completion flags: lefty_quest_complete
- Steps:
  1. `dialogue` locations 50-58; dialogueId=lefty_quest_partner_1
  2. `visit` locations 54-58; dialogueId=lefty_quest_partner_2
- Epilogue (complete): Lefty settled his debt — and stayed with you through Roachak's gate.

### The Sick Child (`emmy_sick_child`) — emmy

- Companion exists: yes
- Recruit hint: Emmy heard of a child dying of fever in the next town. She asks you to make time for it.
- Stakes: level=medium; onComplete=loyalty=10; morale=4; flags=emmy_child_quest_complete; onStepFail=loyalty=5; onQuestFail=type=loyalty_crash; amount=15; narrative=Emmy stops sharing her remedies. The child will have to wait for another healer.
- Completion flags: emmy_child_quest_complete
- Steps:
  1. `visit` locations 44-54; dialogueId=emmy_quest_child_1
  2. `search` locations 46-54; label=Search for feverroot; successDialogueId=emmy_quest_child_found
- Epilogue (complete): The child Emmy saved sent a letter of thanks that reached you after the war.

### The Stolen Map (`lefty_stolen_map`) — lefty_the_crook

- Companion exists: yes
- Recruit hint: Lefty lost a map that could shortcut the ridge. Recovering it matters to him.
- Stakes: level=medium; onComplete=loyalty=10; flags=lefty_map_quest_complete; onStepFail=loyalty=4; onQuestFail=type=loyalty_loss; amount=12; narrative=Lefty shrugs when you ask about the map. "Some things stay lost. So do some people."
- Completion flags: lefty_map_quest_complete
- Steps:
  1. `search` locations 52-60; label=Search the thieves' camp; successDialogueId=lefty_quest_map_found; failDialogueId=lefty_quest_map_fail
- Epilogue (complete): Lefty's map led you through a ravine the soldiers never watched.
