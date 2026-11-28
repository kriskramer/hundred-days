import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/inventory.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/save_engine.dart';
import 'package:hundred_days/engine/turn_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_game.dart';

String _snap(GameState g) => jsonEncode(g.toJson());

/// Plays a handful of turns with real RNG, auto-resolving combat and level-ups.
void _play(GameState g, int turns) {
  final h = EngineHarness(g, useGameRng: true);
  for (var i = 0; i < turns && !g.isComplete; i++) {
    if (h.engine.levelUpChoices != null) {
      h.engine.submitLevelUpChoice(h.engine.levelUpChoices!.last);
    } else if (h.awaitingCombat) {
      h.engine.resolveCombat(victory(xp: 6, gold: 3, items: i.isEven ? ['dried_rations'] : []));
    } else {
      h.engine.submit(i % 4 == 3 ? TurnAction.forage() : const TurnAction.move());
    }
  }
}

void main() {
  late GameData d;
  setUpAll(() async => d = await loadData());

  Future<SaveEngine> engine([Map<String, Object> initial = const {}]) async {
    SharedPreferences.setMockInitialValues(initial);
    return SaveEngine(await SharedPreferences.getInstance());
  }

  group('GameState JSON', () {
    test('a fresh game round-trips exactly', () {
      final g = newGame(77);
      final back = GameState.fromJson(
        jsonDecode(jsonEncode(g.toJson())) as Map<String, dynamic>,
        d,
      );
      expect(_snap(back), _snap(g));
    });

    test('a rich state round-trips: items, equipment, companions, quests, flags, shops', () {
      final g = newGame(5);
      giveItem(g, 'silver_blade');
      giveItem(g, 'dried_rations', 3);
      giveItem(g, 'travelers_pack');
      Inventory.equip(g, 'silver_blade');
      final c = addCompanion(g, 'dain', loyalty: 61.5);
      c.conversationsHad.add('chat_a');
      c.witnessedEvents.add('combat_victory');
      g.quests.add(ActiveQuest(d.questVariantsFor('dain').first)..stepIndex = 1);
      g.storyFlags.addAll(['a', 'b']);
      g.clearedLocations.add(32);
      g.usedShortcutKeys.add('12_16');
      g.revealedRumorIds.add('rumor_shortcut_12_16');
      g.shopPurchases['1:healing_potion'] = 2;
      g.statusEffects.add(StatusEffect('in_storm', 2));
      g.weather = WeatherType.severe;
      g.morale = 41.5;
      g.metaProgress = MetaProgress(victoriesCount: 2, ngPlusLevel: 1);
      g.startFoodFix();
      final back = GameState.fromJson(
        jsonDecode(jsonEncode(g.toJson())) as Map<String, dynamic>,
        d,
      );
      expect(_snap(back), _snap(g));
      expect(back.companionById('dain')!.loyalty, 61.5);
      expect(back.equipped[ItemSlot.hand], 'silver_blade');
      expect(back.maxSlots, 10);
      expect(back.quests.single.stepIndex, 1);
    });

    test('round-trips after several turns of real play, over many seeds', () {
      for (final seed in [1, 2, 3, 11, 42, 777, 4096]) {
        final g = newGame(seed);
        _play(g, 25);
        final back = GameState.fromJson(
          jsonDecode(jsonEncode(g.toJson())) as Map<String, dynamic>,
          d,
        );
        expect(_snap(back), _snap(g), reason: 'seed $seed');
        expect(back.dayNumber, g.dayNumber);
        expect(back.locationId, g.locationId);
        expect(back.turnHistory.length, g.turnHistory.length);
      }
    });

    test('a restored game keeps playing identically to the original', () {
      final a = newGame(31);
      _play(a, 12);
      final b = GameState.fromJson(jsonDecode(jsonEncode(a.toJson())) as Map<String, dynamic>, d);
      _play(a, 12);
      _play(b, 12);
      expect(_snap(b), _snap(a), reason: 'rngState must be persisted');
    });

    test('missing optional fields fall back to sane defaults', () {
      final g = newGame(9);
      final j = g.toJson()
        ..remove('quests')
        ..remove('shopPurchases')
        ..remove('usedShortcutKeys')
        ..remove('revealedRumorIds')
        ..remove('turnHistory');
      final back = GameState.fromJson(j, d);
      expect(back.quests, isEmpty);
      expect(back.shopPurchases, isEmpty);
      expect(back.turnHistory, isEmpty);
    });

    test('unknown companions or quests in a save are dropped rather than crashing', () {
      final g = newGame(9);
      addCompanion(g, 'dain');
      final j = jsonDecode(jsonEncode(g.toJson())) as Map<String, dynamic>;
      (j['companions'] as List).add({'id': 'removed_in_patch', 'loyalty': 50});
      (j['quests'] as List).add({'variantId': 'nope', 'stepIndex': 0, 'status': 'active'});
      final back = GameState.fromJson(j, d);
      expect(back.companions.map((c) => c.id), ['dain']);
      expect(back.quests, isEmpty);
    });
  });

  group('SaveEngine', () {
    test('nothing saved: loadRun is empty, history is empty', () async {
      final s = await engine();
      expect(s.loadRun().state, isNull);
      expect(s.saveInfo, isNull);
      expect(s.history, isEmpty);
    });

    test('save then load returns the same game', () async {
      final s = await engine();
      final g = newGame(5);
      _play(g, 10);
      await s.saveRun(g);
      final r = s.loadRun();
      expect(r.restoredFromBackup, isFalse);
      expect(_snap(r.state!), _snap(g));
      expect(s.saveInfo!.day, g.dayNumber);
      expect(s.saveInfo!.location, g.locationId);
      expect(s.saveInfo!.level, g.level);
    });

    test('each save rolls the previous one into the backup slot', () async {
      final prefs = (await engine());
      final g = newGame(5);
      await prefs.saveRun(g);
      final first = _snap(g);
      _play(g, 3);
      await prefs.saveRun(g);
      final p = await SharedPreferences.getInstance();
      final backup = (jsonDecode(p.getString('active_run_backup')!) as Map)['gameState'];
      expect(jsonEncode(backup), first);
    });

    test('a corrupt active save falls back to the backup', () async {
      final s = await engine();
      final g = newGame(5);
      await s.saveRun(g); // active = A
      final stateA = _snap(g);
      _play(g, 4);
      await s.saveRun(g); // active = B, backup = A
      final p = await SharedPreferences.getInstance();
      await p.setString('active_run', '{{{ not json');
      final r = s.loadRun();
      expect(r.restoredFromBackup, isTrue);
      expect(_snap(r.state!), stateA);
    });

    test('a structurally valid but nonsensical save is rejected', () async {
      final s = await engine();
      final g = newGame(5);
      await s.saveRun(g);
      await s.saveRun(g); // populate backup with a good copy
      final p = await SharedPreferences.getInstance();
      final bad = jsonDecode(p.getString('active_run')!) as Map<String, dynamic>;
      (bad['gameState'] as Map<String, dynamic>)['locationId'] = 999;
      await p.setString('active_run', jsonEncode(bad));
      final r = s.loadRun();
      expect(r.restoredFromBackup, isTrue);
      expect(r.state!.locationId, g.locationId);
    });

    test('corrupt active and corrupt backup yield no game (never a crash)', () async {
      final s = await engine({'active_run': 'garbage', 'active_run_backup': '[]'});
      final r = s.loadRun();
      expect(r.state, isNull);
      expect(r.restoredFromBackup, isFalse);
    });

    test('a save from a newer app version is not loaded', () async {
      final s = await engine();
      final g = newGame(5);
      await s.saveRun(g);
      final p = await SharedPreferences.getInstance();
      final j = jsonDecode(p.getString('active_run')!) as Map<String, dynamic>;
      j['schemaVersion'] = SaveEngine.schemaVersion + 1;
      await p.setString('active_run', jsonEncode(j));
      expect(s.loadRun().state, isNull);
    });

    test('a completed run is archived to history and the active slot is cleared', () async {
      final s = await engine();
      final g = newGame(5);
      _play(g, 6);
      await s.saveRun(g);
      await s.saveRun(g); // fill the backup too
      g
        ..isComplete = true
        ..outcome = RunOutcome.victory;
      await s.saveRun(g);
      final p = await SharedPreferences.getInstance();
      expect(p.getString('active_run'), isNull);
      expect(p.getString('active_run_backup'), isNull);
      expect(s.loadRun().state, isNull);
      final h = s.history;
      expect(h, hasLength(1));
      expect(h.single.runId, g.runId);
      expect(h.single.outcome, RunOutcome.victory);
      expect(h.single.finalDay, g.dayNumber);
      expect(h.single.finalLocation, g.locationId);
      expect(h.single.finalLevel, g.level);
      expect(h.single.summary, isNotEmpty);
    });

    test('saving the same finished run twice does not duplicate its history entry', () async {
      final s = await engine();
      final g = newGame(5)
        ..isComplete = true
        ..outcome = RunOutcome.defeat;
      await s.saveRun(g);
      await s.saveRun(g);
      expect(s.history, hasLength(1));
    });

    test('history is newest-first and capped', () async {
      final s = await engine();
      for (var i = 0; i < SaveEngine.maxHistory + 5; i++) {
        // Distinct ids: games created in the same millisecond share a timestamp id.
        final g = GameState.fromJson({...newGame(i + 1).toJson(), 'runId': 'run_$i'}, d)
          ..isComplete = true
          ..outcome = RunOutcome.timeout;
        await s.saveRun(g);
      }
      expect(s.history.length, SaveEngine.maxHistory);
      expect(s.history.first.runId, 'run_${SaveEngine.maxHistory + 4}');
      expect(s.history.map((h) => h.runId), isNot(contains('run_0')));
    });

    test('abandoning an unfinished run archives it as abandoned and clears the slots', () async {
      final s = await engine();
      final g = newGame(5);
      await s.saveRun(g);
      await s.abandonRun(g);
      expect(s.loadRun().state, isNull);
      expect(s.history.single.outcome, RunOutcome.abandoned);
    });

    test('clearRun wipes both slots but keeps history', () async {
      final s = await engine();
      final done = newGame(1)
        ..isComplete = true
        ..outcome = RunOutcome.victory;
      await s.saveRun(done);
      final g = newGame(2);
      await s.saveRun(g);
      await s.saveRun(g);
      await s.clearRun();
      expect(s.loadRun().state, isNull);
      expect(s.history, hasLength(1));
    });

    test('overlapping saves are written in order (last write wins)', () async {
      final s = await engine();
      final g = newGame(5);
      final futures = <Future<void>>[];
      for (var i = 0; i < 5; i++) {
        _play(g, 1);
        futures.add(s.saveRun(g));
      }
      await Future.wait(futures);
      expect(_snap(s.loadRun().state!), _snap(g));
    });

    test('a written save carries schema version 2', () async {
      final s = await engine();
      await s.saveRun(newGame(5));
      final p = await SharedPreferences.getInstance();
      final j = jsonDecode(p.getString('active_run')!) as Map<String, dynamic>;
      expect(SaveEngine.schemaVersion, 2);
      expect(j['schemaVersion'], 2);
    });

    group('v1 migration', () {
      Future<GameState?> loadV1(int loc) async {
        final s = await engine();
        final g = newGame(5)..locationId = loc;
        await s.saveRun(g);
        final p = await SharedPreferences.getInstance();
        final j = jsonDecode(p.getString('active_run')!) as Map<String, dynamic>;
        j['schemaVersion'] = 1;
        final st = j['gameState'] as Map<String, dynamic>
          ..remove('branchId')
          ..remove('branchStep');
        (st['runLayout'] as Map<String, dynamic>).remove('activeBranchIds');
        await p.setString('active_run', jsonEncode(j));
        return s.loadRun().state;
      }

      test('a v1 save past the late fork gets the High Road flag', () async {
        final g = await loadV1(100);
        expect(g, isNotNull);
        expect(g!.storyFlags, contains('route_high_road'));
        expect(g.branchId, isNull);
        expect(g.branchStep, 0);
        expect(g.locationId, 100);
      });

      test('a v1 save earlier in the road gets no route flag', () async {
        final g = await loadV1(50);
        expect(g, isNotNull);
        expect(g!.storyFlags, isNot(contains('route_high_road')));
        expect(g.branchId, isNull);
        expect(g.branchStep, 0);
      });

      test('a v1 save exactly at the fork gets no route flag', () async {
        final g = await loadV1(94);
        expect(g!.storyFlags, isNot(contains('route_high_road')));
      });
    });

    test('settings round-trip and tolerate corruption', () async {
      final s = await engine();
      expect(s.settings, isA<AppSettings>());
      final custom = AppSettings.fromJson({...AppSettings().toJson(), 'textSpeed': 'fast'});
      await s.saveSettings(custom);
      expect(jsonEncode(s.settings.toJson()), jsonEncode(custom.toJson()));
      final p = await SharedPreferences.getInstance();
      await p.setString('app_settings', 'nope');
      expect(s.settings, isA<AppSettings>());
    });
  });
}

extension on GameState {
  /// Keep the helper tiny: a fractional food value exercises double encoding.
  void startFoodFix() => food = 3.5;
}
