import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/dialogue_engine.dart';
import 'package:hundred_days/engine/models.dart';
import 'package:hundred_days/engine/quests.dart';

import '../helpers/test_game.dart';

/// Where each companion is meant to be met (CompanionDefinition.recruitLocationId).
const _recruitLocation = {
  'rex_the_dog': 2,
  'emmy': 9,
  'dain': 19,
  'joe': 35,
  'jenn': 35,
  'mira_thorn': 42,
  'scarface': 56,
  'velma': 64,
  'lefty_the_crook': 64,
  'ivan': 92,
  'ick_the_rat': 95,
  'glubglub_the_goblin': 103,
};

/// The day parity a companion needs (Conditions.dayParity); others take any.
const _parity = {'joe': 1, 'jenn': 2};

/// Every distinct finished outcome reachable by some sequence of *enabled*
/// choices (and advances through dead-end nodes) in [d] for the state [g].
List<DialogueOutcome> explore(Dialogue d, GameState g) {
  const maxDepth = 30, maxPaths = 50000;
  final done = <DialogueOutcome>[];
  final stack = <List<int>>[[]];
  var visited = 0;
  while (stack.isNotEmpty) {
    final path = stack.removeLast();
    if (++visited > maxPaths) fail('dialogue ${d.id} explodes past $maxPaths paths');
    final s = DialogueSession(d, g);
    for (final step in path) {
      if (step < 0) {
        s.advance();
      } else {
        s.choose(s.choices.where((c) => c.enabled).toList()[step].choice);
      }
    }
    if (s.isComplete) {
      done.add(s.outcome);
      continue;
    }
    if (path.length >= maxDepth) continue;
    final enabled = s.choices.where((c) => c.enabled).toList();
    if (enabled.isEmpty) {
      stack.add([...path, -1]);
    } else {
      for (var i = 0; i < enabled.length; i++) {
        stack.add([...path, i]);
      }
    }
  }
  return done;
}

bool recruits(DialogueOutcome o, String companionId) => o.companionEffects.any(
  (e) => e.type == CompanionEffectType.recruit && e.companionId == companionId,
);

bool _anyRecruits(List<DialogueOutcome> os, String id) => os.any((o) => recruits(o, id));

void main() {
  late GameData d;
  setUpAll(() async => d = await loadData());

  /// A legal state to meet [id]: right tile, right day parity, rich and fed.
  GameState stateFor(String id, {required double rep, int? parity, int gold = 100}) {
    final g = newGame(7);
    clearLayout(g);
    placeAt(g, _recruitLocation[id]!);
    g.reputation = rep;
    g.gold = gold;
    g.food = 20;
    g.dayNumber = parity ?? _parity[id] ?? 1;
    return g;
  }

  /// Reputations the companion's recruitRequirements allow, edges included.
  List<double> legalReps(CompanionDefinition c) {
    final lo = c.recruitRepMin ?? 0, hi = c.recruitRepMax ?? 100;
    return {lo, hi, ((lo + hi) / 2).roundToDouble()}.toList();
  }

  group('content', () {
    test('all 12 companions have a recruit location matching the design', () {
      expect(d.companions.map((c) => c.id).toSet(), _recruitLocation.keys.toSet());
      for (final c in d.companions) {
        expect(c.recruitLocationId, _recruitLocation[c.id], reason: c.id);
      }
    });

    test('recruitRequirements are well formed', () {
      for (final c in d.companions) {
        if (c.recruitRepMin != null && c.recruitRepMax != null) {
          expect(c.recruitRepMin, lessThanOrEqualTo(c.recruitRepMax!), reason: c.id);
        }
        for (final v in [c.recruitRepMin, c.recruitRepMax]) {
          if (v != null) expect(v, inInclusiveRange(0, 100), reason: c.id);
        }
      }
    });

    test('each companion has a recruiting dialogue triggered on location_enter at their tile', () {
      for (final c in d.companions) {
        final carriers = d.dialogues.where(
          (dlg) => dlg.nodes.values.any(
            (n) => n.choices.any(
              (ch) =>
                  ch.outcome.companionEffect?.type == CompanionEffectType.recruit &&
                  ch.outcome.companionEffect!.companionId == c.id,
            ),
          ),
        );
        expect(carriers, isNotEmpty, reason: '${c.id} cannot be recruited by any dialogue');
        expect(
          carriers.any(
            (dlg) =>
                dlg.triggerType == DialogueTrigger.locationEnter &&
                (dlg.triggerConditions.locationId == c.recruitLocationId ||
                    (dlg.triggerConditions.locationIds?.contains(c.recruitLocationId) ?? false)),
          ),
          isTrue,
          reason: '${c.id}: no location_enter dialogue at ${c.recruitLocationId}',
        );
      }
    });

    test('rebuff scenes exist, recruit nobody, and cost nothing', () {
      final rebuffs = d.dialogues.where((x) => x.id.contains('rebuff')).toList();
      expect(rebuffs.length, greaterThanOrEqualTo(10));
      for (final r in rebuffs) {
        expect(r.triggerType, DialogueTrigger.locationEnter, reason: r.id);
        expect(r.tags, contains('companion_rebuff'), reason: r.id);
        final g = newGame(1)..gold = 50;
        for (final o in explore(r, g)) {
          expect(o.companionEffects, isEmpty, reason: r.id);
          expect(o.gold, 0, reason: r.id);
        }
      }
    });
  });

  group('recruitBlocked', () {
    test('minimum and maximum reputation are inclusive on the permitted side', () {
      final emmy = d.companion('emmy')!; // min 20
      expect(emmy.recruitBlocked(19.9), isNotNull);
      expect(emmy.recruitBlocked(20), isNull);
      expect(emmy.recruitBlocked(100), isNull);
      final scarface = d.companion('scarface')!; // max 35
      expect(scarface.recruitBlocked(35), isNull);
      expect(scarface.recruitBlocked(36), isNotNull);
      expect(scarface.recruitBlocked(0), isNull);
      final joe = d.companion('joe')!; // 25..75
      expect(joe.recruitBlocked(24), isNotNull);
      expect(joe.recruitBlocked(25), isNull);
      expect(joe.recruitBlocked(75), isNull);
      expect(joe.recruitBlocked(76), isNotNull);
    });

    test('the reason names the threshold', () {
      expect(d.companion('emmy')!.recruitBlocked(0), contains('20'));
      expect(d.companion('scarface')!.recruitBlocked(90), contains('35'));
    });

    test('companions without requirements are never blocked', () {
      for (final id in ['rex_the_dog', 'ivan', 'ick_the_rat']) {
        for (final rep in [0.0, 50.0, 100.0]) {
          expect(d.companion(id)!.recruitBlocked(rep), isNull, reason: '$id @ $rep');
        }
      }
    });
  });

  group('DialogueSession enforces recruitRequirements', () {
    Dialogue offer(String companionId) => dialogueFrom('offer_$companionId', {
      'a': {
        'choices': [
          choice('join', {
            'companionEffect': {'type': 'recruit', 'companionId': companionId},
          }),
          choice('leave', {}),
        ],
      },
    }, 'a');

    test('a recruit choice is disabled with a reason when reputation is out of range', () {
      final g = newGame(1)..reputation = 10;
      final s = DialogueSession(offer('emmy'), g);
      final join = s.choices.firstWhere((c) => c.choice.id == 'join');
      expect(join.enabled, isFalse);
      expect(join.blockedReason, d.companion('emmy')!.recruitBlocked(10));
      expect(s.choices.firstWhere((c) => c.choice.id == 'leave').enabled, isTrue);
    });

    test('and enabled again once reputation qualifies', () {
      final g = newGame(1)..reputation = 20;
      final join = DialogueSession(
        offer('emmy'),
        g,
      ).choices.firstWhere((c) => c.choice.id == 'join');
      expect(join.enabled, isTrue);
    });

    test('upper bounds block too (Scarface will not follow a hero)', () {
      final g = newGame(1)..reputation = 80;
      expect(DialogueSession(offer('scarface'), g).choices.first.enabled, isFalse);
      g.reputation = 20;
      expect(DialogueSession(offer('scarface'), g).choices.first.enabled, isTrue);
    });

    test('real recruit dialogues cannot recruit out of range, even bypassing the trigger', () {
      for (final c in d.companions) {
        if (c.recruitRepMin == null && c.recruitRepMax == null) continue;
        final dialogues = d.dialogues.where(
          (dlg) => dlg.nodes.values.any(
            (n) => n.choices.any((ch) => ch.outcome.companionEffect?.companionId == c.id),
          ),
        );
        for (final dlg in dialogues) {
          final bad = <double>[
            if (c.recruitRepMin != null && c.recruitRepMin! > 0) c.recruitRepMin! - 1,
            if (c.recruitRepMax != null && c.recruitRepMax! < 100) c.recruitRepMax! + 1,
          ];
          for (final rep in bad) {
            final g = stateFor(c.id, rep: rep);
            expect(_anyRecruits(explore(dlg, g), c.id), isFalse, reason: '${dlg.id} @ rep $rep');
          }
        }
      }
    });
  });

  group('reachability: a legal state recruits every companion', () {
    for (final id in _recruitLocation.keys) {
      test('$id is recruited by a path through ${_recruitLocation[id]}', () {
        final c = d.companion(id)!;
        final parities = _parity[id] != null ? [_parity[id]!] : [1, 2];
        for (final rep in legalReps(c)) {
          for (final parity in parities) {
            final g = stateFor(id, rep: rep, parity: parity);
            final tag = '$id rep $rep parity $parity';
            final dlg = Dialogues.forLocation(g);
            expect(dlg, isNotNull, reason: 'nothing happens on arrival: $tag');
            expect(dlg!.id, isNot(contains('rebuff')), reason: tag);
            final paths = explore(dlg, g).where((o) => recruits(o, id)).toList();
            expect(paths, isNotEmpty, reason: 'no path recruits: $tag (${dlg.id})');

            // Committing the outcome really adds the companion.
            final h = EngineHarness(g);
            h.engine.applyDialogue(paths.first);
            expect(g.hasCompanion(id), isTrue, reason: tag);
            expect(g.companions.where((x) => x.id == id), hasLength(1), reason: tag);
            expect(g.gold, greaterThanOrEqualTo(0), reason: tag);
          }
        }
      });
    }

    test('recruiting twice never duplicates, and the scene does not replay', () {
      final g = stateFor('emmy', rep: 50);
      final dlg = Dialogues.forLocation(g)!;
      final o = explore(dlg, g).firstWhere((o) => recruits(o, 'emmy'));
      final h = EngineHarness(g);
      h.engine.applyDialogue(o);
      h.engine.applyDialogue(o);
      expect(g.companions.where((c) => c.id == 'emmy'), hasLength(1));
      expect(Dialogues.forLocation(g), isNull, reason: 'already met and already in the party');
    });

    test('Lefty at 64 is recruited and is handed a quest (his windows open at 67-78)', () {
      final g = stateFor('lefty_the_crook', rep: 10);
      final dlg = Dialogues.forLocation(g)!;
      final o = explore(dlg, g).firstWhere((o) => recruits(o, 'lefty_the_crook'));
      EngineHarness(g).engine.applyDialogue(o);
      expect(g.hasCompanion('lefty_the_crook'), isTrue);
      expect(Quests.activeFor(g, 'lefty_the_crook'), isNotNull);
    });

    test('Joe and Jenn share a tile but day parity picks exactly one of them', () {
      for (final parity in [1, 3, 41, 2, 4, 42]) {
        final g = stateFor('joe', rep: 50, parity: parity);
        final dlg = Dialogues.forLocation(g)!;
        final os = explore(dlg, g);
        final joe = _anyRecruits(os, 'joe'), jenn = _anyRecruits(os, 'jenn');
        expect(joe != jenn, isTrue, reason: 'day $parity: joe=$joe jenn=$jenn');
        expect(joe, parity.isOdd, reason: 'day $parity');
      }
    });

    test('Ivan is for sale: cheapest honest price is 40, with reputation discounts', () {
      bool canHire(double rep, int gold) {
        final g = stateFor('ivan', rep: rep, gold: gold);
        return _anyRecruits(explore(Dialogues.forLocation(g)!, g), 'ivan');
      }

      expect(canHire(50, 40), isTrue);
      expect(canHire(50, 39), isFalse, reason: 'no reputation, no discount');
      expect(canHire(50, 0), isFalse);
      expect(canHire(80, 25), isTrue, reason: 'a famous name pays 25');
      expect(canHire(80, 24), isFalse);
      expect(canHire(10, 20), isTrue, reason: 'a feared name pays 20');
      expect(canHire(10, 19), isFalse);
    });

    test('paying Ivan takes the gold and he joins', () {
      final g = stateFor('ivan', rep: 50, gold: 45);
      final o = explore(
        Dialogues.forLocation(g)!,
        g,
      ).firstWhere((o) => recruits(o, 'ivan') && o.gold == -40);
      EngineHarness(g).engine.applyDialogue(o);
      expect(g.gold, 5);
      expect(g.hasCompanion('ivan'), isTrue);
    });
  });

  group('illegal reputation: no path recruits, a rebuff shows instead', () {
    for (final id in _recruitLocation.keys) {
      test(id, () {
        final c = d.companion(id)!;
        final bad = <double>[
          if (c.recruitRepMin != null && c.recruitRepMin! >= 1) c.recruitRepMin! - 1,
          if (c.recruitRepMin != null && c.recruitRepMin! >= 1) 0,
          if (c.recruitRepMax != null && c.recruitRepMax! <= 99) c.recruitRepMax! + 1,
          if (c.recruitRepMax != null && c.recruitRepMax! <= 99) 100,
        ];
        if (bad.isEmpty) {
          expect(
            c.recruitBlocked(0) ?? c.recruitBlocked(100),
            isNull,
            reason: '$id has no reputation requirement (only Rex, Ivan, Ick)',
          );
          return;
        }
        for (final rep in bad) {
          final g = stateFor(id, rep: rep);
          final tag = '$id rep $rep';
          expect(c.recruitBlocked(rep), isNotNull, reason: 'precondition: $tag is illegal');
          final dlg = Dialogues.forLocation(g);
          if (dlg != null) {
            expect(_anyRecruits(explore(dlg, g), id), isFalse, reason: 'recruited illegally: $tag');
          }
          // Every other offer on this tile also fails to recruit them.
          for (final other in d.dialogues.where(
            (x) =>
                x.triggerType == DialogueTrigger.locationEnter &&
                x.triggerConditions.locationId == c.recruitLocationId,
          )) {
            expect(
              _anyRecruits(explore(other, g), id),
              isFalse,
              reason: '${other.id} recruits $id illegally @ $rep',
            );
          }
          if (id != 'lefty_the_crook' && id != 'velma') {
            expect(dlg, isNotNull, reason: 'a rebuff scene should greet them: $tag');
            expect(dlg!.id, contains('rebuff'), reason: tag);
            expect(dlg.tags, contains('companion_rebuff'), reason: tag);
          }
        }
      });
    }

    test('Velma at 64: out-of-range reputation gets the rebuff, in-range gets Velma', () {
      for (final rep in [41.0, 50.0, 54.0]) {
        final dlg = Dialogues.forLocation(stateFor('velma', rep: rep))!;
        expect(dlg.id, 'velma_rebuff', reason: 'rep $rep');
      }
      expect(Dialogues.forLocation(stateFor('velma', rep: 55))!.id, 'velma_recruitment');
    });

    test('Lefty is lost to a hero: with Velma in the party he rebuffs on the next look', () {
      final g = stateFor('velma', rep: 70);
      final first = Dialogues.forLocation(g)!;
      expect(first.id, 'velma_recruitment');
      EngineHarness(
        g,
      ).engine.applyDialogue(explore(first, g).firstWhere((o) => recruits(o, 'velma')));
      final second = Dialogues.forLocation(g);
      expect(second?.id, 'lefty_rebuff');
      for (final o in explore(second!, g)) {
        expect(o.companionEffects, isEmpty);
      }
      expect(g.hasCompanion('lefty_the_crook'), isFalse);
    });

    test('the gold gate holds even for the rep-agnostic: Ivan with no gold gets no recruit', () {
      final g = stateFor('ivan', rep: 50, gold: 0);
      expect(_anyRecruits(explore(Dialogues.forLocation(g)!, g), 'ivan'), isFalse);
    });
  });

  group('the companions cannot all be had at once', () {
    test('no single reputation value satisfies every companion', () {
      var best = 0;
      for (var rep = 0.0; rep <= 100; rep += 0.5) {
        final ok = d.companions.where((c) => c.recruitBlocked(rep) == null).length;
        if (ok > best) best = ok;
        expect(ok, lessThan(d.companions.length), reason: 'rep $rep admits all of them');
      }
      expect(best, greaterThan(0));
    });

    test('nor does one reputation satisfy every preferred range', () {
      for (var rep = 0.0; rep <= 100; rep += 0.5) {
        final happy = d.companions.where((c) => c.reputationInRange(rep)).length;
        expect(happy, lessThan(d.companions.length), reason: 'rep $rep pleases all');
      }
    });

    test('opposed pairs really are disjoint', () {
      bool overlap(String a, String b) {
        for (var rep = 0.0; rep <= 100; rep += 0.5) {
          if (d.companion(a)!.recruitBlocked(rep) == null &&
              d.companion(b)!.recruitBlocked(rep) == null) {
            return true;
          }
        }
        return false;
      }

      expect(overlap('scarface', 'dain'), isFalse, reason: 'thief vs honest warrior');
      expect(overlap('velma', 'lefty_the_crook'), isFalse);
      expect(overlap('glubglub_the_goblin', 'velma'), isFalse);
      expect(overlap('mira_thorn', 'velma'), isFalse);
    });

    test('Lefty and Velma stand on one tile but no reputation recruits both', () {
      for (var rep = 0.0; rep <= 100; rep += 1) {
        final g = stateFor('velma', rep: rep);
        final dlg = Dialogues.forLocation(g);
        if (dlg == null) continue;
        final os = explore(dlg, g);
        expect(
          _anyRecruits(os, 'velma') && _anyRecruits(os, 'lefty_the_crook'),
          isFalse,
          reason: 'rep $rep',
        );
      }
    });

    test('the complete roster is reachable across reputation extremes, never in one run', () {
      // Every companion is reachable for some legal state (proved above); the
      // best single-reputation roster still leaves several of them behind.
      var most = 0;
      for (var rep = 0.0; rep <= 100; rep += 1) {
        var got = 0;
        for (final id in _recruitLocation.keys) {
          final g = stateFor(id, rep: rep);
          final dlg = Dialogues.forLocation(g);
          if (dlg != null && _anyRecruits(explore(dlg, g), id)) got++;
        }
        if (got > most) most = got;
      }
      expect(most, lessThan(_recruitLocation.length));
      expect(most, greaterThanOrEqualTo(7));
    });
  });
}
