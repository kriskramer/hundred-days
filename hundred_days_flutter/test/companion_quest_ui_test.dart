import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/quests.dart';
import 'package:hundred_days/engine/save_engine.dart';
import 'package:hundred_days/main.dart';
import 'package:hundred_days/state/game_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_game.dart';

void main() {
  late GameData d;
  setUpAll(() async => d = await GameData.load((p) => File(p).readAsString()));

  ActiveQuest quest(String id, {int step = 0}) =>
      ActiveQuest(d.questVariants.firstWhere((v) => v.id == id))..stepIndex = step;

  Future<GameController> controller() async {
    SharedPreferences.setMockInitialValues({});
    final c = GameController(SaveEngine(await SharedPreferences.getInstance()));
    await c.startNewRun(seed: 4);
    return c;
  }

  test('npcsHere offers the scene of EVERY dialogue/visit quest at this location', () async {
    final c = await controller();
    final g = c.game;
    g.runLayout.npcSlots.clear();
    addCompanion(g, 'emmy');
    addCompanion(g, 'joe');
    g.quests
      ..add(quest('emmy_sick_child')) // visit 44..54
      ..add(quest('joe_bad_map')); // dialogue 44..52
    placeAt(g, 46);
    final ids = c.npcsHere.map((n) => n.dialogueId).toList();
    expect(ids, containsAll(['emmy_quest_child_1', 'joe_quest_map_1']));
    expect(ids.toSet().length, ids.length, reason: 'no duplicates');

    placeAt(g, 53);
    final late = c.npcsHere.map((n) => n.dialogueId);
    expect(late, contains('emmy_quest_child_1'));
    expect(late, isNot(contains('joe_quest_map_1')), reason: 'joe window ended at 52');
  });

  test('search and duel quests are not listed as people to talk to', () async {
    final c = await controller();
    final g = c.game;
    g.runLayout.npcSlots.clear();
    addCompanion(g, 'emmy');
    g.quests.add(quest('emmy_rare_herb')); // search 42..52
    placeAt(g, 45);
    expect(c.npcsHere.map((n) => n.dialogueId), isNot(contains('emmy_quest_herb_found')));
  });

  testWidgets('the road shows one action tile per search / duel quest at this tile', (t) async {
    t.view.physicalSize = const Size(390, 844) * 2;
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

    final g = c.game;
    g.runLayout.activeShortcuts.clear();
    g.runLayout.eliteSpawns.clear();
    addCompanion(g, 'emmy');
    addCompanion(g, 'mira_thorn');
    final search = quest('emmy_rare_herb'); // search 42..52
    final duel = quest('mira_list', step: 1); // miniboss 45..58
    g.quests.addAll([search, duel]);
    placeAt(g, 47);
    expect(Quests.allHere(g), [search, duel]);

    c.openInn();
    await settle();
    c.backToRoad();
    await settle();

    final searchLabel = Quests.actionLabel(search);
    final duelLabel = Quests.actionLabel(duel);
    expect(searchLabel, 'Search with Emmy');
    expect(duelLabel, startsWith('Confront: '));
    final scroll = find.byType(Scrollable).first;
    Future<void> reveal(String text) async {
      final f = find.text(text);
      if (f.evaluate().isEmpty) {
        await t.scrollUntilVisible(f, 200, scrollable: scroll);
      }
      expect(f, findsOneWidget, reason: text);
    }

    await reveal(searchLabel);
    await reveal(duelLabel);
  });
}
