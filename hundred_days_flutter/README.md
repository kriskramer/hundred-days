# 100 Days to Save the World (Flutter)

Flutter port of the 100-day road RPG. The legacy Expo app in `../src` and `../app` is unchanged; this app fixes its defects and is the playable build going forward.

## Run

```
flutter pub get
flutter run
flutter run -d chrome
flutter test
flutter analyze
flutter build web --release
```

## Architecture

- `lib/engine/`: pure game rules (turn, combat, dialogue, quests, events, saves).
- `lib/data/game_data.dart`: loader for the JSON content in `assets/data/`.
- `lib/state/game_controller.dart`: `ChangeNotifier` and the single source of truth for UI state.
- `lib/ui/`: screens (`lib/ui/screens/`), widgets, theme. Screens read from the controller and call its methods.

## Data

`assets/data/` is the live content source. `../src/data/` is the legacy Expo copy. Compared byte for byte on 2026-11-24:

- Differ from `../src/data/` (7): `companions.json`, `companionQuests.json`, `config.json`, `dialogues.json`, `enemies.json`, `items.json`, `shops.json`.
- Flutter only (2): `bossAdvantages.json`, `difficulty.json`.
- Identical (6): `events.json`, `locations.json`, `npc_encounters.json`, `questPremises.json`, `shortcutScenarios.json`, `travelDialogues.json`.

Intentional changes include the repaired `finn_pickpocket` choice in `dialogues.json` (id, text, tone added; "Let him go.") and the "Insight" level-up in `config.json` (+2 perception).

## Targets

Android, iOS and web. The only runtime dependency is `shared_preferences`, used for saves.

## Docs

- [GAME_DESIGN.md](../docs/game/GAME_DESIGN.md): rules and numbers.
- [FLOWS.md](../docs/game/FLOWS.md): app and turn flows.
- [GAPS.md](../docs/game/GAPS.md): fixed defects and open proposals.
- [docs/game/catalog/](../docs/game/catalog/README.md): generated content catalogs.
