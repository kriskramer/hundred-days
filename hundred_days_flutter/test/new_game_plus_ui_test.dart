import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/rules.dart';
import 'package:hundred_days/engine/save_engine.dart';
import 'package:hundred_days/main.dart';
import 'package:hundred_days/state/game_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _sizes = [Size(390, 844), Size(320, 568)];

/// Pumps the real app over [prefs]. Returns the controller driving it.
Future<GameController> _launch(
  WidgetTester t,
  Size size, [
  Map<String, Object> prefs = const {},
]) async {
  t.view.physicalSize = size * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final c = GameController(SaveEngine(await SharedPreferences.getInstance()));
  await t.pumpWidget(HundredDaysApp(controller: c));
  await _settle(t);
  return c;
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(seconds: 2));
  }
}

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  await _settle(t);
}

String _meta(int unlocked) =>
    jsonEncode(MetaProgress(victoriesCount: unlocked, ngPlusLevel: unlocked).toJson());

void main() {
  setUpAll(() => GameData.load((p) => File(p).readAsString()));

  final picker = find.text('CHOOSE YOUR ROAD');

  for (final size in _sizes) {
    group('title tier picker at ${size.width}x${size.height}', () {
      testWidgets('is absent on a fresh install and the journey starts on the first road', (
        t,
      ) async {
        final c = await _launch(t, size);
        await _tap(t, find.text('BEGIN THE JOURNEY'));
        expect(picker, findsNothing);
        expect(find.textContaining('New Game +'), findsNothing);
        await _tap(t, find.text('BEGIN'));
        expect(c.hasGame, isTrue);
        expect(c.game.difficulty, 0);
      });

      testWidgets('is absent when the player has only ever lost', (t) async {
        final lost = RunHistoryEntry(
          runId: 'r1',
          endedAt: '2026-01-01',
          outcome: RunOutcome.defeat,
          finalDay: 40,
          finalLocation: 50,
          finalLevel: 5,
          summary: 'x',
          metaProgress: MetaProgress(),
        );
        await _launch(t, size, {
          'run_history': jsonEncode([lost.toJson()]),
        });
        await _tap(t, find.text('BEGIN THE JOURNEY'));
        expect(picker, findsNothing);
      });

      testWidgets('appears after a victory and lists only unlocked roads', (t) async {
        await _launch(t, size, {'meta_progress': _meta(1)});
        await _tap(t, find.text('BEGIN THE JOURNEY'));
        expect(picker, findsOneWidget);
        expect(find.text('The East Road'), findsOneWidget);
        expect(find.text('The Hard Road  ·  New Game +1'), findsOneWidget);
        expect(find.textContaining('The Broken Road'), findsNothing);
        expect(find.textContaining('Finish The Hard Road to unlock the next.'), findsOneWidget);
      });

      testWidgets('the newest road is preselected and BEGIN starts it', (t) async {
        final c = await _launch(t, size, {'meta_progress': _meta(2)});
        await _tap(t, find.text('BEGIN THE JOURNEY'));
        await _tap(t, find.text('BEGIN'));
        expect(c.game.difficulty, 2);
      });

      testWidgets('an older road can be picked instead', (t) async {
        final c = await _launch(t, size, {'meta_progress': _meta(3)});
        await _tap(t, find.text('BEGIN THE JOURNEY'));
        await _tap(t, find.text('The East Road'));
        await _tap(t, find.text('BEGIN'));
        expect(c.game.difficulty, 0);
      });

      testWidgets('selecting a road shows what changes on it', (t) async {
        await _launch(t, size, {'meta_progress': _meta(2)});
        await _tap(t, find.text('BEGIN THE JOURNEY'));
        final hard = GameData.instance.difficulty(1).describe().join('  ·  ');
        final broken = GameData.instance.difficulty(2).describe().join('  ·  ');
        expect(find.text(broken), findsOneWidget, reason: 'newest road starts selected');
        await _tap(t, find.text('The Hard Road  ·  New Game +1'));
        expect(find.text(hard), findsOneWidget);
        expect(find.text(broken), findsNothing);
      });

      testWidgets('at the top tier every road is listed and nothing is left to unlock', (t) async {
        final top = GameData.instance.difficultyTiers.length - 1;
        final c = await _launch(t, size, {'meta_progress': _meta(top)});
        await _tap(t, find.text('BEGIN THE JOURNEY'));
        for (final tier in GameData.instance.difficultyTiers) {
          expect(
            find.text(tier.tier == 0 ? tier.name : '${tier.name}  ·  New Game +${tier.tier}'),
            findsOneWidget,
            reason: tier.name,
          );
        }
        expect(find.textContaining('to unlock the next'), findsNothing);
        await _tap(t, find.text('BEGIN'));
        expect(c.game.difficulty, top);
      });

      testWidgets('falls back to the unlocked tier remembered in run history', (t) async {
        final won = RunHistoryEntry(
          runId: 'r1',
          endedAt: '2026-01-01',
          outcome: RunOutcome.victory,
          finalDay: 90,
          finalLocation: 125,
          finalLevel: 9,
          summary: 'x',
          metaProgress: MetaProgress(victoriesCount: 1, ngPlusLevel: 2),
        );
        await _launch(t, size, {
          'run_history': jsonEncode([won.toJson()]),
        });
        await _tap(t, find.text('BEGIN THE JOURNEY'));
        expect(picker, findsOneWidget);
        expect(find.text('The Broken Road  ·  New Game +2'), findsOneWidget);
        expect(find.textContaining('The Black Road  ·'), findsNothing);
      });

      testWidgets('winning in the app makes the picker appear on the next visit', (t) async {
        final c = await _launch(t, size);
        await _tap(t, find.text('BEGIN THE JOURNEY'));
        await _tap(t, find.text('BEGIN'));
        await _winFinalBoss(t, c);
        expect(c.game.outcome, RunOutcome.victory);
        expect(find.text('RETURN TO TITLE'), findsOneWidget);
        await _tap(t, find.text('RETURN TO TITLE'));
        expect(find.text('BEGIN THE JOURNEY'), findsOneWidget);
        await _tap(t, find.text('BEGIN THE JOURNEY'));
        expect(picker, findsOneWidget);
        expect(find.text('The Hard Road  ·  New Game +1'), findsOneWidget);
        await _tap(t, find.text('BEGIN'));
        expect(c.game.difficulty, 1);
      });

      testWidgets('the end screen announces the unlock', (t) async {
        final c = await _launch(t, size);
        await _tap(t, find.text('BEGIN THE JOURNEY'));
        await _tap(t, find.text('BEGIN'));
        await _winFinalBoss(t, c);
        expect(find.textContaining('New Game + unlocked'), findsOneWidget);
        expect(find.textContaining(GameData.instance.difficulty(1).name), findsWidgets);
      });
    });
  }

  for (final size in _sizes) {
    group('boss alert at ${size.width}x${size.height}', () {
      Future<GameController> atBoss(
        WidgetTester t,
        int loc,
        void Function(GameState g) prep,
      ) async {
        final c = await _launch(t, size);
        await _tap(t, find.text('BEGIN THE JOURNEY'));
        await _tap(t, find.text('BEGIN'));
        c.game.locationId = loc;
        c.game.visitedLocationIds.add(loc);
        c.game.reputation = 50;
        prep(c.game);
        c.engageHere();
        await _settle(t);
        return c;
      }

      Companion recruit(String id) => Companion.recruit(GameData.instance.companion(id)!);

      testWidgets('lists every advantage the player has earned, by label', (t) async {
        await atBoss(t, 32, (g) {
          g.companions.add(recruit('dain'));
          g.storyFlags.add('rex_bandit_tip');
        });
        expect(find.text('CHALLENGE FOE'), findsOneWidget);
        expect(find.text('IN YOUR FAVOUR'), findsOneWidget);
        expect(find.text('Dain knows the bridge signals'), findsOneWidget);
        expect(find.text('The camp Rex found'), findsOneWidget);
        expect(find.text('Your name arrives first'), findsNothing, reason: 'reputation is 50');
        expect(find.textContaining('Nothing you have done'), findsNothing);
      });

      testWidgets('shows only what applies at this boss', (t) async {
        await atBoss(t, 65, (g) {
          g.companions.addAll([recruit('velma'), recruit('dain')]);
        });
        expect(find.text('Velma reads the binding'), findsOneWidget);
        expect(
          find.text('Dain knows the bridge signals'),
          findsNothing,
          reason: 'Dain helps at 32',
        );
      });

      testWidgets('reputation advantages appear and vanish with reputation', (t) async {
        await atBoss(t, 32, (g) => g.reputation = 75);
        expect(find.text('Bowmen from Sdrakam'), findsOneWidget);
        expect(find.text('Your name arrives first'), findsNothing);
      });

      testWidgets('an unprepared player is told so', (t) async {
        await atBoss(t, 32, (_) {});
        expect(find.text('IN YOUR FAVOUR'), findsNothing);
        expect(find.text('Nothing you have done has prepared you for this one.'), findsOneWidget);
      });

      testWidgets('dialogue-gated advantages need the scene to have been met', (t) async {
        final c = await atBoss(t, 125, (g) => g.reputation = 70);
        expect(find.text('He is not afraid'), findsNothing);
        await t.tap(find.text('Not yet'));
        await _settle(t);
        c.game.firedEventIds.add('branniks_tent');
        c.engageHere();
        await _settle(t);
        expect(find.text('He is not afraid'), findsOneWidget);
      });
      testWidgets('the whole stack fits the screen at its tallest (Roachak)', (t) async {
        final c = await atBoss(t, 125, (g) {
          g.reputation = 85;
          g.firedEventIds.add('branniks_tent');
          g.storyFlags.add('sylas_partner');
          g.storyFlags.add('dain_quest_complete');
          g.companions.addAll([
            recruit('ick_the_rat'),
            recruit('glubglub_the_goblin'),
            recruit('velma'),
            recruit('dain'),
          ]);
        });
        final earned = Rules.advantagesAgainst(c.game, 125);
        expect(earned.length, greaterThanOrEqualTo(7));
        for (final a in earned) {
          expect(find.text(a.label), findsOneWidget, reason: a.id);
        }
        expect(t.takeException(), isNull);
        expect(find.text('CHALLENGE FOE'), findsOneWidget);
      });

      testWidgets('ordinary fights do not show advantages', (t) async {
        final c = await atBoss(t, 12, (g) {
          g.companions.add(recruit('dain'));
          g.storyFlags.add('rex_bandit_tip');
        });
        // Tile 12 holds no boss: engagement is only offered where danger lurks.
        expect(c.game.locationId, 12);
        expect(find.text('IN YOUR FAVOUR'), findsNothing);
        expect(find.text('CHALLENGE FOE'), findsNothing);
      });

      testWidgets('the advantages listed are the ones the fight then uses', (t) async {
        final c = await atBoss(t, 32, (g) => g.companions.add(recruit('dain')));
        await _tap(t, find.text('CHALLENGE FOE'));
        final fight = c.interaction as CombatInteraction;
        final boss = fight.engine.enemies.single;
        expect(boss.effect('stunned'), isNotNull, reason: "Dain's edge is applied");
        expect(
          fight.engine.log.any((e) => e.text.contains('Dain gives the old Qanisi bridge-call')),
          isTrue,
        );
      });
    });
  }
}

/// Walks to Roachak and beats him through the real alert and combat screens.
Future<void> _winFinalBoss(WidgetTester t, GameController c) async {
  c.game.locationId = 125;
  c.game.visitedLocationIds.add(125);
  c.engageHere();
  await _settle(t);
  await _tap(t, find.text('CHALLENGE FOE'));
  for (final e in (c.interaction as CombatInteraction).engine.enemies) {
    e.hp = 1;
  }
  await _tap(t, find.text('Attack'));
  expect(find.text('VICTORY'), findsOneWidget);
  await _tap(t, find.text('BACK TO THE ROAD'));
  expect(c.game.outcome, RunOutcome.victory);
}
