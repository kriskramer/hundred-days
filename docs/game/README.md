# Game docs

- [GAME_DESIGN.md](GAME_DESIGN.md): rules, numbers and open questions.
- [FLOWS.md](FLOWS.md): app flow, turn lifecycle, actions, combat, dialogue, quests, saves.
- [GAPS.md](GAPS.md): gaps fixed in the Flutter port, and proposals that need the owner's decision.
- [PLAN_BRANCH_ROUTES.md](PLAN_BRANCH_ROUTES.md): plan for branch routes and caves (late split, side routes, caves), proposal P-29.
- [catalog/](catalog/README.md): generated content catalogs (items, enemies, companions, dialogues, events, locations, shops, world).

## Flutter build differences

`hundred_days_flutter/assets/data/` is the live content source. The catalogs are generated from `src/data/` (the legacy TypeScript data), so they do not match the Flutter build for the files below. Compared byte for byte on 2026-11-25:

- Differ (8): `companions.json`, `companionQuests.json`, `config.json`, `dialogues.json`, `enemies.json`, `items.json`, `locations.json`, `shops.json`.
- Flutter only (2): `bossAdvantages.json`, `difficulty.json`.
- Identical (5): `events.json`, `npc_encounters.json`, `questPremises.json`, `shortcutScenarios.json`, `travelDialogues.json`.

Intentional changes include the repaired `finn_pickpocket` choice in `dialogues.json` (id, text and tone added; "Let him go.") and the "Insight" level-up in `config.json` (+2 perception). Counts in the catalogs may not match the Flutter build for any differing file.
