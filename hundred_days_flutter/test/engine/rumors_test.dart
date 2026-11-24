import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/balance.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/narrative.dart';
import 'package:hundred_days/engine/turn_engine.dart';

import '../helpers/test_game.dart';

void main() {
  late GameData d;
  setUpAll(() async => d = await loadData());

  /// A game with no shortcut or detour rumours to muddy the pool.
  GameState at(int loc) {
    final g = newGame(1);
    clearLayout(g);
    g.runLayout.activeDetours.clear();
    placeAt(g, loc);
    return g;
  }

  /// Every rumour the innkeeper could pick, found by sweeping the roll.
  Map<String, String> pool(GameState g) {
    final out = <String, String>{};
    for (var i = 0; i <= 200; i++) {
      final r = Narrative.pickTownRumor(g, i / 200);
      if (r != null) out[r.id] = r.text;
    }
    return out;
  }

  test('companions and boss hints appear alongside, within rumorRange ahead', () {
    final g = at(5);
    final ids = pool(g).keys.toSet();
    // Emmy 9, Dain 19, Joe 35, Mira 42 are within 40 of location 5; the Warchief at 32 too.
    expect(
      ids,
      containsAll([
        'rumor_companion_emmy',
        'rumor_companion_dain',
        'rumor_companion_joe',
        'rumor_companion_mira_thorn',
        'rumor_boss_32',
      ]),
    );
    // Beyond the range: Scarface 56, the Lich 65, Velma 64...
    expect(ids, isNot(contains('rumor_companion_scarface')));
    expect(ids, isNot(contains('rumor_boss_65')));
    expect(ids, isNot(contains('rumor_companion_velma')));
  });

  test('rumour texts are the companion recruitRumor and the boss hint verbatim', () {
    final p = pool(at(5));
    expect(p['rumor_companion_emmy'], d.companion('emmy')!.recruitRumor);
    expect(p['rumor_boss_32'], d.bossAdvantagesAt(32)!.hint);
  });

  test('companions without a recruitRumor are never gossiped about', () {
    final noRumor = d.companions.where((c) => c.recruitRumor == null).map((c) => c.rumorId);
    for (var loc = 1; loc < 125; loc += 4) {
      expect(pool(at(loc)).keys.toSet().intersection(noRumor.toSet()), isEmpty, reason: 'loc $loc');
    }
  });

  test('the range boundary is exactly GameBalance.rumorRange', () {
    final lichAt = 65;
    final inside = at(lichAt - GameBalance.rumorRange);
    final outside = at(lichAt - GameBalance.rumorRange - 1);
    expect(pool(inside).keys, contains('rumor_boss_65'));
    expect(pool(outside).keys, isNot(contains('rumor_boss_65')));
  });

  test('only what lies ahead: not here, not behind', () {
    final atDain = at(19); // Dain stands here
    expect(pool(atDain).keys, isNot(contains('rumor_companion_dain')));
    expect(pool(atDain).keys, isNot(contains('rumor_companion_emmy')));
    expect(pool(atDain).keys, contains('rumor_companion_joe'));
    final pastBoss = at(33);
    expect(pool(pastBoss).keys, isNot(contains('rumor_boss_32')));
  });

  test('not what the player has already heard', () {
    final g = at(5);
    g.revealedRumorIds.addAll(['rumor_companion_emmy', 'rumor_boss_32']);
    final ids = pool(g).keys;
    expect(ids, isNot(contains('rumor_companion_emmy')));
    expect(ids, isNot(contains('rumor_boss_32')));
    expect(ids, contains('rumor_companion_dain'));
  });

  test('not people who already travel with the player', () {
    final g = at(5);
    addCompanion(g, 'dain');
    expect(pool(g).keys, isNot(contains('rumor_companion_dain')));
    expect(pool(g).keys, contains('rumor_companion_emmy'));
  });

  test('nothing left to say means null, not a repeat', () {
    final g = at(120);
    g.revealedRumorIds.add('rumor_boss_125');
    expect(Narrative.pickTownRumor(g, 0.3), isNull);
  });

  test('the roll indexes the pool and never overruns it', () {
    final g = at(5);
    final first = Narrative.pickTownRumor(g, 0.0)!;
    final last = Narrative.pickTownRumor(g, 0.999999)!;
    expect(first.id, isNot(last.id));
    expect(Narrative.pickTownRumor(g, 1.0), isNotNull);
  });

  test('resting at an inn tells the rumour, remembers it, and does not repeat it', () {
    final g = at(5)..gold = 100;
    final h = EngineHarness(g, rng: scripted([0.0]));
    h.engine.submit(TurnAction.rest(atInn: true));
    final heard = g.revealedRumorIds.where((id) => id.startsWith('rumor_companion_')).toList();
    expect(heard, ['rumor_companion_emmy']);
    expect(g.turnHistory.last.narrative, contains(d.companion('emmy')!.recruitRumor!));

    // The next night it is somebody else.
    final h2 = EngineHarness(g, rng: scripted([0.0]));
    h2.engine.submit(TurnAction.rest(atInn: true));
    expect(g.revealedRumorIds, contains('rumor_companion_dain'));
    expect(g.revealedRumorIds, hasLength(2));
  });

  test('a boss hint can be heard at the inn and unlocks nothing it should not', () {
    final g = at(5)..gold = 100;
    // Drain companion rumours so only the boss hint remains.
    for (final c in d.companions) {
      g.revealedRumorIds.add(c.rumorId);
    }
    EngineHarness(g, rng: scripted([0.0])).engine.submit(TurnAction.rest(atInn: true));
    expect(g.revealedRumorIds, contains('rumor_boss_32'));
    expect(g.turnHistory.last.narrative, contains(d.bossAdvantagesAt(32)!.hint));
  });
}
