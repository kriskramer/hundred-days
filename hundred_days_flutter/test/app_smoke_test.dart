import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/inventory.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/save_engine.dart';
import 'package:hundred_days/engine/turn_engine.dart';
import 'package:hundred_days/main.dart';
import 'package:hundred_days/state/game_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Drives the real app through every screen. Layout overflows fail the test.
void main() {
  setUpAll(() => GameData.load((p) => File(p).readAsString()));

  for (final size in const [Size(390, 844), Size(320, 568)]) {
    testWidgets('walks every screen at ${size.width}x${size.height}', (t) async {
      t.view.physicalSize = size * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({});
      final c = GameController(SaveEngine(await SharedPreferences.getInstance()));
      await t.pumpWidget(HundredDaysApp(controller: c));

      Future<void> settle() async {
        for (var i = 0; i < 12; i++) {
          await t.pump(const Duration(seconds: 4));
        }
      }

      await settle();
      await t.tap(find.text('BEGIN THE JOURNEY'));
      await settle();
      await t.ensureVisible(find.text('BEGIN'));
      await t.pump();
      await t.tap(find.text('BEGIN'));
      await settle();
      expect(c.hasGame, isTrue);
      expect(find.text('Move'), findsOneWidget);

      c.openMerchant();
      await settle();
      expect(find.text('BUY'), findsWidgets);
      c.backToRoad();
      c.openInn();
      await settle();
      expect(find.text('REST'), findsOneWidget);
      c.backToRoad();

      c.mutate((g) {
        for (final id in ['healing_potion', 'travelers_blade', 'warm_cloak', 'smoke_bomb']) {
          Inventory.add(g, id);
        }
        Inventory.equip(g, 'travelers_blade');
        g.companions.addAll([
          for (final id in ['rex_the_dog', 'dain', 'emmy', 'velma'])
            Companion.recruit(GameData.instance.companion(id)!),
        ]);
        return null;
      });
      c.openTab(HubTab.gear);
      await settle();
      await t.tap(find.text('Healing Potion').first);
      await settle();
      expect(find.text('USE'), findsOneWidget);
      c.openTab(HubTab.map);
      await settle();
      expect(find.text('The East Senin Road'), findsOneWidget);

      c.openTab(HubTab.road);
      await settle();
      expect(c.talkToCompanion('rex_the_dog'), isTrue);
      await settle();
      expect(find.text('LEAVE'), findsOneWidget);
      c.leaveDialogue();
      await settle();

      c.submit(const TurnAction.move());
      await settle();
      expect(c.game.dayNumber, 2);

      // Boss fight from alert to result.
      c.game.locationId = 32;
      c.engageHere();
      await settle();
      expect(find.text('CHALLENGE FOE'), findsOneWidget);
      await t.tap(find.text('CHALLENGE FOE'));
      await settle();
      final fight = c.interaction as CombatInteraction;
      expect(fight.engine.canFlee, isFalse);
      for (final e in fight.engine.enemies) {
        e.hp = 1;
      }
      await t.tap(find.text('Attack'));
      await settle();
      expect(find.text('VICTORY'), findsOneWidget);
      await t.ensureVisible(find.text('BACK TO THE ROAD'));
      await t.tap(find.text('BACK TO THE ROAD'));
      await settle();
      expect(c.game.clearedLocations, contains(32));
      while (c.levelUp != null) {
        c.chooseLevelUp(c.levelUp!.first);
        await settle();
      }

      for (final button in ['LEVEL', 'JOURNAL', 'SETTINGS']) {
        await t.tap(find.text(button));
        await settle();
        await t.tap(find.text('CLOSE'));
        await settle();
      }

      c.game.health = 0;
      c.submit(TurnAction.camp);
      await settle();
      expect(find.text('THE JOURNEY ENDS'), findsOneWidget);
      await t.ensureVisible(find.text('RETURN TO TITLE'));
      await t.tap(find.text('RETURN TO TITLE'));
      await settle();
      expect(find.text('BEGIN THE JOURNEY'), findsOneWidget);
      expect(find.text('PAST JOURNEYS'), findsOneWidget);
    });
  }
}
