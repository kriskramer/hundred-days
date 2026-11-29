import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/engine/save_engine.dart';
import 'package:hundred_days/state/game_controller.dart';
import 'package:hundred_days/ui/screens/combat_screen.dart';
import 'package:hundred_days/ui/scope.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_game.dart';

void main() {
  setUpAll(loadData);

  Future<void> pumpFight(WidgetTester t, List<String> ids) async {
    t.view.physicalSize = const Size(390, 844) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({});
    final c = GameController(SaveEngine(await SharedPreferences.getInstance()));
    final g = newGame();
    final engine = combatOf(g, [for (final id in ids) enemyOf(id)]);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GameScope(
            controller: c,
            child: CombatScreen(
              controller: c,
              fight: CombatInteraction(engine, 'Something stirs.', null),
            ),
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
  }

  const banner = ValueKey('enemy-banner');

  testWidgets('single wolf: banner present, name shown once', (t) async {
    await pumpFight(t, ['wolves']);
    expect(find.byKey(banner), findsOneWidget);
    // The enemy card is drawn inside the banner, and only once.
    expect(find.descendant(of: find.byKey(banner), matching: find.text('Wolves')), findsOneWidget);
  });

  testWidgets('several wolves: banner with count title', (t) async {
    await pumpFight(t, ['wolves', 'wolves', 'wolves']);
    expect(find.byKey(banner), findsOneWidget);
    expect(find.text('Wolves ×3'), findsOneWidget);
  });

  testWidgets('wolves + qanisi_warrior: no banner, wolves portrait opens a dialog', (t) async {
    await pumpFight(t, ['wolves', 'qanisi_warrior']);
    expect(find.byKey(banner), findsNothing);
    expect(find.byKey(const ValueKey('portrait-wolves')), findsOneWidget);
    expect(find.byKey(const ValueKey('portrait-qanisi_warrior')), findsNothing);
    expect(find.byType(Dialog), findsNothing);
    await t.tap(find.byKey(const ValueKey('portrait-wolves')));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(Dialog), findsOneWidget);
    await t.tap(find.byType(Dialog));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('qanisi_warrior only: no banner and no portrait', (t) async {
    await pumpFight(t, ['qanisi_warrior']);
    expect(find.byKey(banner), findsNothing);
    expect(find.byKey(const ValueKey('portrait-qanisi_warrior')), findsNothing);
    expect(find.byKey(const ValueKey('portrait-wolves')), findsNothing);
  });
}
