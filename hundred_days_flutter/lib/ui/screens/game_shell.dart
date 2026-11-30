import 'package:flutter/material.dart';

import '../../data/game_data.dart';
import '../../engine/balance.dart';
import '../../engine/combat_engine.dart';
import '../../engine/models.dart';
import '../../engine/narrative.dart';
import '../../engine/rules.dart';
import '../../state/game_controller.dart';
import '../scope.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'combat_screen.dart';
import 'dialogue_screen.dart';
import 'inventory_screen.dart';
import 'map_screen.dart';
import 'road_screen.dart';
import 'sheets.dart';
import 'town_screens.dart';

/// Fixed top chrome, scrolling content, bottom navigation, and overlays.
class GameShell extends StatelessWidget {
  const GameShell({super.key, required this.onExit});
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final c = GameScope.of(context);
    if (!c.hasGame) return const ColoredBox(color: AppColors.ink);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || c.isBlocking) return;
        if (c.interaction is DialogueInteraction) {
          c.leaveDialogue();
        } else {
          c.backToRoad();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.ink,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Stack(
                children: [
                  Column(
                    children: [
                      const _StatusBar(),
                      _JourneyBar(c.game),
                      Expanded(child: _content(c)),
                      _NavBar(controller: c, onExit: onExit),
                    ],
                  ),
                  if (c.pendingFight != null) _FightAlert(controller: c),
                  if (c.levelUp != null) _LevelUpOverlay(controller: c),
                  if (c.game.isComplete) _EndOverlay(controller: c, onExit: onExit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(GameController c) => switch (c.interaction) {
    CombatInteraction i => CombatScreen(key: ObjectKey(i.engine), controller: c, fight: i),
    DialogueInteraction i => DialogueScreen(key: ObjectKey(i.session), controller: c, scene: i),
    MerchantInteraction() => MerchantScreen(controller: c),
    InnInteraction() => InnScreen(controller: c),
    NoInteraction() => switch (c.tab) {
      HubTab.road => RoadScreen(key: const PageStorageKey('road'), controller: c),
      HubTab.gear => InventoryScreen(controller: c),
      HubTab.map => MapScreen(controller: c),
    },
  };
}

class _StatusBar extends StatelessWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context) {
    final g = GameScope.of(context).game;
    Widget pill(String label, String value, {String? sub, Color color = AppColors.parchment}) =>
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: AppText.display(9, color: AppColors.mistLight, spacing: 1)),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: value),
                  if (sub != null)
                    TextSpan(
                      text: sub,
                      style: AppText.display(10, color: AppColors.mistLight),
                    ),
                ],
              ),
              style: AppText.display(16, color: color, bold: true),
            ),
          ],
        );
    return ColoredBox(
      color: AppColors.ink,
      child: Row(
        children: [
          Expanded(child: pill('DAY', '${g.dayNumber}', sub: '/100')),
          Expanded(child: pill('LOC', '${g.locationId}', sub: '/125')),
          Expanded(
            child: pill(
              'FOOD',
              g.food.toStringAsFixed(1),
              color: g.food < 3
                  ? AppColors.danger
                  : g.food < 5
                  ? const Color(0xFFFFCC44)
                  : AppColors.parchment,
            ),
          ),
          Expanded(child: pill('GOLD', '${g.gold}')),
          Expanded(
            child: InkWell(
              onTap: () => openSheet(context, const CharacterSheet()),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: pill('LEVEL', '${g.level}', sub: '/10'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _JourneyBar extends StatelessWidget {
  const _JourneyBar(this.g);
  final GameState g;

  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
    value: (g.locationId / GameBalance.roadTotalLocations).clamp(0.0, 1.0),
    minHeight: 4,
    backgroundColor: AppColors.inkLight,
    color: g.dreadActive ? AppColors.bloodLight : AppColors.gold,
    semanticsLabel: 'Journey progress',
  );
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.controller, required this.onExit});
  final GameController controller;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    Widget item(
      IconData icon,
      String label,
      VoidCallback onTap, {
      bool active = false,
      bool enabled = true,
    }) {
      final color = active ? AppColors.goldLight : AppColors.mistLight;
      return Expanded(
        child: Opacity(
          opacity: enabled ? 1 : 0.4,
          child: InkWell(
            onTap: enabled ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 20, color: color),
                  Text(label.toUpperCase(), style: AppText.display(10, color: color, spacing: 0.8)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget tab(IconData icon, String label, HubTab t) => item(
      icon,
      label,
      () => c.openTab(t),
      active: c.interaction is NoInteraction && c.tab == t,
      enabled: !c.isBlocking,
    );

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.ink,
        border: Border(top: BorderSide(color: AppColors.gold, width: 2)),
      ),
      child: Row(
        children: [
          tab(Icons.route, 'Road', HubTab.road),
          tab(Icons.backpack, 'Gear', HubTab.gear),
          tab(Icons.map, 'Map', HubTab.map),
          item(Icons.menu_book, 'Journal', () => openSheet(context, const JournalSheet())),
          item(
            Icons.settings,
            'Settings',
            () => openSheet(
              context,
              SettingsSheet(
                onQuit: () {
                  Navigator.of(context).pop();
                  onExit();
                },
                onRestart: () async {
                  Navigator.of(context).pop();
                  await c.saves.clearRun();
                  onExit();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Overlay extends StatelessWidget {
  const _Overlay({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: ColoredBox(
      color: const Color(0xE61A1208),
      child: Center(
        child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: child),
      ),
    ),
  );
}

class _FightAlert extends StatelessWidget {
  const _FightAlert({required this.controller});
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final event = c.pendingFight!.event;
    final boss = event?.isBoss ?? (c.game.isComplete ? false : _bossHere(c));
    final ambush = event != null && event.tags.any((t) => t.endsWith('ambush'));
    final (title, button) = boss
        ? ('Boss Fight', 'CHALLENGE FOE')
        : ambush
        ? ('Ambushed!', 'DEFEND YOURSELF')
        : event != null
        ? ('To Arms!', 'ENTER COMBAT')
        : ('Engage Enemy', 'ENTER COMBAT');
    final place = GameData.instance.location(Rules.here(c.game)).name;
    final foes = event == null && !boss
        ? Encounters.odds(c.game)
        : const <({EnemyDefinition enemy, double chance})>[];
    final edges = boss
        ? Rules.advantagesAgainst(c.game, c.game.locationId)
        : const <BossAdvantage>[];
    return _Overlay(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.85, end: 1),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        builder: (_, v, child) => Transform.scale(scale: v, child: child),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF2A1A0A),
            border: Border.all(color: boss ? AppColors.bloodLight : AppColors.gold, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(boss ? Icons.dangerous : Icons.gavel, size: 40, color: AppColors.goldLight),
              Text(
                title.toUpperCase(),
                style: AppText.display(
                  22,
                  bold: true,
                  spacing: 2,
                  color: boss ? AppColors.danger : AppColors.goldLight,
                ),
              ),
              const Divider(color: AppColors.gold, height: 24),
              Text(
                (event?.name ?? place).toUpperCase(),
                textAlign: TextAlign.center,
                style: AppText.display(12, color: AppColors.parchDark, spacing: 1),
              ),
              const SizedBox(height: 8),
              Text(
                event?.description ??
                    (boss
                        ? 'There is no retreat from this fight.'
                        : 'You choose to confront the dangers lurking in this place.'),
                textAlign: TextAlign.center,
                style: AppText.body(15, color: AppColors.parchment, italic: true),
              ),
              if (edges.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  'IN YOUR FAVOUR',
                  style: AppText.display(10, color: AppColors.goldLight, spacing: 1.5),
                ),
                for (final a in edges)
                  Text(
                    a.label,
                    textAlign: TextAlign.center,
                    style: AppText.body(15, color: const Color(0xFF8CE995)),
                  ),
              ] else if (boss) ...[
                const SizedBox(height: 14),
                Text(
                  'Nothing you have done has prepared you for this one.',
                  textAlign: TextAlign.center,
                  style: AppText.body(14, color: AppColors.danger, italic: true),
                ),
              ],
              if (foes.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  'WHAT MAY BE WAITING',
                  style: AppText.display(10, color: AppColors.goldLight, spacing: 1.5),
                ),
                const SizedBox(height: 6),
                for (final f in foes)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            f.enemy.name,
                            style: AppText.body(15, color: AppColors.parchment),
                          ),
                        ),
                        Text(
                          '${(f.chance * 100).round()}%',
                          style: AppText.display(13, color: AppColors.goldLight, bold: true),
                        ),
                      ],
                    ),
                  ),
                if (foes.length > 1 && foes.fold(0.0, (s, f) => s + f.chance) > 1.001)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Two kinds may come at once.',
                      textAlign: TextAlign.center,
                      style: AppText.body(13, color: AppColors.mistLight, italic: true),
                    ),
                  ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.blood,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
                  ),
                  onPressed: c.beginFight,
                  child: Text(
                    button,
                    style: AppText.display(
                      13,
                      color: AppColors.parchment,
                      bold: true,
                      spacing: 1.5,
                    ),
                  ),
                ),
              ),
              if (event == null)
                TextButton(
                  onPressed: c.declineFight,
                  child: Text('Not yet', style: AppText.display(12, color: AppColors.mistLight)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static bool _bossHere(GameController c) =>
      const {32, 65, 93, 125}.contains(c.game.locationId) &&
      !c.game.clearedLocations.contains(c.game.locationId);
}

class _LevelUpOverlay extends StatelessWidget {
  const _LevelUpOverlay({required this.controller});
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final g = controller.game;
    return _Overlay(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 380),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.parchment,
          border: Border.all(color: AppColors.gold, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Level ${g.level}',
              style: AppText.display(22, color: AppColors.gold, bold: true, spacing: 2),
            ),
            Text(
              'The road has made you stronger. Choose a path.',
              textAlign: TextAlign.center,
              style: AppText.body(15, italic: true),
            ),
            const SizedBox(height: 14),
            for (final choice in controller.levelUp!)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: AppColors.parchDark,
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(color: AppColors.parchDeep),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: ListTile(
                    onTap: () => controller.chooseLevelUp(choice),
                    title: Text(choice.label, style: AppText.display(14, bold: true)),
                    subtitle: Text(
                      choice.preview(g.stats),
                      style: AppText.display(11, color: AppColors.gold),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EndOverlay extends StatelessWidget {
  const _EndOverlay({required this.controller, required this.onExit});
  final GameController controller;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final g = controller.game;
    final won = g.outcome == RunOutcome.victory;
    return _Overlay(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.parchment,
          border: Border.all(color: won ? AppColors.gold : AppColors.blood, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              switch (g.outcome) {
                RunOutcome.victory => 'VICTORY',
                RunOutcome.timeout => 'TIME HAS RUN OUT',
                _ => 'THE JOURNEY ENDS',
              },
              textAlign: TextAlign.center,
              style: AppText.display(
                22,
                bold: true,
                spacing: 2,
                color: won ? AppColors.gold : AppColors.blood,
              ),
            ),
            const Divider(color: AppColors.line, height: 24),
            if (g.endNarrative != null)
              Text(
                g.endNarrative!,
                textAlign: TextAlign.center,
                style: AppText.body(17, bold: true),
              ),
            const SizedBox(height: 10),
            Text(
              Narrative.epilogue(g),
              textAlign: TextAlign.center,
              style: AppText.body(16, italic: true),
            ),
            const SizedBox(height: 14),
            Text(
              'Level ${g.level}  ·  Location ${g.locationId}  ·  ${g.turnHistory.length} entries',
              style: AppText.display(11, color: AppColors.mist),
            ),
            if (won && g.difficulty < GameData.instance.difficultyTiers.length - 1) ...[
              const SizedBox(height: 12),
              Text(
                'New Game + unlocked: ${GameData.instance.difficulty(g.difficulty + 1).name}',
                textAlign: TextAlign.center,
                style: AppText.display(13, color: AppColors.gold, bold: true),
              ),
            ],
            const SizedBox(height: 18),
            TextButton(
              onPressed: () => openSheet(context, const JournalSheet()),
              child: Text('Read the chronicle', style: AppText.display(12, color: AppColors.gold)),
            ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.ink,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
                ),
                onPressed: onExit,
                child: Text(
                  'RETURN TO TITLE',
                  style: AppText.display(13, color: AppColors.parchment, bold: true, spacing: 1.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
