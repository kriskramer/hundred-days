// Balance tool: a player who learns. Plans are tuned over many attempts, then
// the best plan of each route is measured on fresh seeds.
// Run with `dart run tool/learn_sim.dart [generations] [difficultyTier] [seedsPerPlan] [route] [luck]`.
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/bosses.dart';
import 'package:hundred_days/engine/models.dart';

import 'sim_player.dart';

/// Sensible range of each tunable decision.
const _base = <String, (double, double)>{
  'marchSlack': (-10, 60),
  'marchFood': (0, 4),
  'marchMorale': (20, 70),
  'marchStreak': (1, 9),
  'forageAt': (0.5, 6),
  'forageTo': (1, 12),
  'forageYield': (0, 1.5),
  'hunt': (0, 1),
  'huntFatigue': (0, 6),
  'campHp': (0.1, 0.7),
  'bossHp': (0.4, 1),
  'restHp': (0.2, 0.9),
  'rallyAt': (10, 60),
  'fleeAt': (0, 0.5),
  'grindHp': (0.4, 1.3),
  'grindTo': (0, 125),
  'foodStock': (0, 36),
  'reserve': (0, 120),
  'wantBlade': (0, 1),
  'wantMail': (0, 1),
  'eatMargin': (-3, 3),
  'potions': (0, 5),
  'holy': (0, 3),
  'flash': (0, 3),
  'greater': (0, 3),
  'wAttack': (0, 6),
  'wDefense': (0, 6),
  'wHealth': (0, 6),
  'wPerception': (0, 6),
  'wantAmulet': (0, 1),
  'quests': (0, 1),
  'shortcuts': (0, 1),
  'daysWeight': (0, 6),
  'repTarget': (30, 75),
  'stealTo': (0, 50),
  'stealOften': (0, 1),
};

/// Decisions a player makes afresh for each stretch of road.
const _perLeg = {
  'marchSlack',
  'marchFood',
  'marchMorale',
  'marchStreak',
  'forageAt',
  'forageTo',
  'forageYield',
  'hunt',
  'huntFatigue',
  'campHp',
  'rallyAt',
  'grindHp',
  'foodStock',
  'fleeAt',
  'quests',
  'stealTo',
  'stealOften',
  'reserve',
  'eatMargin',
};
final ranges = <String, (double, double)>{
  for (final MapEntry(:key, :value) in _base.entries)
    if (_perLeg.contains(key))
      for (var leg = 1; leg <= 4; leg++) '$key@$leg': value
    else
      key: value,
};

typedef Genes = ({int route, int maxParty, List<String> wish, List<double> values});

Plan plan(Genes x) => Plan(Route.values[x.route])
  ..maxParty = x.maxParty
  ..wish = x.wish.toSet()
  ..settings.addAll(Map.fromIterables(ranges.keys, x.values));

List<String> get _ids => [for (final c in GameData.instance.companions) c.id];

Genes random(math.Random r, int route) => (
  route: route,
  maxParty: 1 + r.nextInt(5),
  wish: _ids.where((_) => r.nextBool()).toList(),
  values: [for (final (lo, hi) in ranges.values) lo + r.nextDouble() * (hi - lo)],
);

Genes breed(math.Random r, Genes a, Genes b) {
  Genes pick() => r.nextDouble() < 0.7 ? a : b;
  final bounds = ranges.values.toList();
  return (
    route: a.route,
    maxParty: (a.maxParty + (r.nextDouble() < 0.25 ? r.nextInt(3) - 1 : 0)).clamp(0, 6),
    wish: _ids.where((id) => (r.nextDouble() < 0.08) != pick().wish.contains(id)).toList(),
    values: [
      for (final (i, (lo, hi)) in bounds.indexed)
        (pick().values[i] + (r.nextDouble() < 0.25 ? (r.nextDouble() - 0.5) * 0.5 * (hi - lo) : 0))
            .clamp(lo, hi),
    ],
  );
}

class Score {
  double fitness = 0;
  int runs = 0, wins = 0, quests = 0;
  final reached = <int, int>{}, won = <int, int>{}, day = <int, int>{}, level = <int, int>{};
  final party = <String, int>{}, ends = <String, int>{};
  final gold = <int, int>{}, food = <int, double>{}, rep = <int, double>{};
  final actions = <String, int>{};
}

Score measure(Genes x, int tier, List<int> seeds) {
  final s = Score();
  for (final seed in seeds) {
    final p = Player(seed, plan(x), tier)..play();
    final win = p.g.outcome == RunOutcome.victory;
    s.runs++;
    if (win) s.wins++;
    s.quests += p.g.quests.where((q) => q.status == QuestStatus.completed).length;
    s.fitness += p.g.locationId / 125 + (win ? 4 : 0);
    final how = win
        ? 'victory'
        : p.g.outcome == RunOutcome.timeout
        ? 'out of days'
        : Bosses.isBossLocation(p.g.locationId) && !p.g.clearedLocations.contains(p.g.locationId)
        ? 'boss ${p.g.locationId}'
        : '${p.g.starvationTurns > 0 ? 'starved' : 'died'} ${p.g.locationId ~/ 10 * 10}s';
    s.ends[how] = (s.ends[how] ?? 0) + 1;
    p.actions.forEach((a, n) => s.actions[a.name] = (s.actions[a.name] ?? 0) + n);
    p.arrivals.forEach((b, a) {
      s.reached[b] = (s.reached[b] ?? 0) + 1;
      s.day[b] = (s.day[b] ?? 0) + a.day;
      s.level[b] = (s.level[b] ?? 0) + a.level;
      s.gold[b] = (s.gold[b] ?? 0) + a.gold;
      s.rep[b] = (s.rep[b] ?? 0) + a.rep;
      s.food[b] = (s.food[b] ?? 0) + a.food;
      if (a.won) {
        s.won[b] = (s.won[b] ?? 0) + 1;
        s.fitness += 0.4;
      }
      for (final c in a.party) {
        if (b == 65) s.party[c] = (s.party[c] ?? 0) + 1;
      }
    });
  }
  s.fitness /= s.runs;
  return s;
}

/// Set HD_DATA to try throwaway copies of the content.
Future<void> load() => GameData.load(
  (p) => File(
    p.replaceFirst('assets/data', Platform.environment['HD_DATA'] ?? 'assets/data'),
  ).readAsString(),
);

Future<List<(int, Score)>> _lane(List<(int, Genes)> jobs, int tier, List<int> seeds) =>
    Isolate.run(() async {
      await load();
      return [for (final (i, x) in jobs) (i, measure(x, tier, seeds))];
    });

Future<List<Score>> measureAll(List<Genes> pop, int tier, List<int> seeds) async {
  final lanes = math.max(1, Platform.numberOfProcessors - 4);
  final rows = await Future.wait([
    for (var l = 0; l < lanes; l++)
      _lane([for (var i = l; i < pop.length; i += lanes) (i, pop[i])], tier, seeds),
  ]);
  final all = rows.expand((x) => x).toList()..sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final (_, s) in all) s];
}

Future<void> main(List<String> args) async {
  await load();
  int arg(int i, int or) => args.length > i ? int.parse(args[i]) : or;
  final generations = arg(0, 20), tier = arg(1, 0), seedCount = arg(2, 40);
  // HD_NOHUNT=1 takes hunting off the table, to compare against foraging only.
  if (Platform.environment['HD_NOHUNT'] != null) {
    for (var leg = 1; leg <= 4; leg++) {
      ranges['hunt@$leg'] = (0, 0);
    }
  }
  final r = math.Random(arg(4, 5));
  for (final route in args.length > 3 ? [Route.values.byName(args[3])] : Route.values) {
    var pop = [for (var i = 0; i < 64; i++) random(r, route.index)];
    final history = <String>[];
    for (var n = 0; n < generations; n++) {
      final s = await measureAll(pop, tier, [
        for (var i = 0; i < seedCount; i++) r.nextInt(1 << 30),
      ]);
      final order = [for (var i = 0; i < pop.length; i++) i]
        ..sort((a, b) => s[b].fitness.compareTo(s[a].fitness));
      final wins = s.fold(0, (t, x) => t + x.wins) / s.fold(0, (t, x) => t + x.runs);
      history.add('${(wins * 100).toStringAsFixed(1)}%');
      final elite = [for (final i in order.take(12)) pop[i]];
      pop = [
        ...elite,
        for (var i = 12; i < 60; i++)
          breed(r, elite[r.nextInt(elite.length)], elite[r.nextInt(elite.length)]),
        for (var i = 60; i < 64; i++) random(r, route.index),
      ];
    }
    final top = pop.take(8).toList();
    final s = await measureAll(top, tier, [for (var i = 0; i < 500; i++) r.nextInt(1 << 30)]);
    final i = [
      for (var k = 0; k < top.length; k++) k,
    ].reduce((a, b) => s[a].fitness >= s[b].fitness ? a : b);
    final x = s[i], best = top[i];
    final party = x.party.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    stdout.writeln(
      '\n${route.name}: wins while learning ${history.join(' ')}\n'
      '  best plan: ${(x.wins / x.runs * 100).toStringAsFixed(1)}% wins, '
      '${(x.quests / x.runs).toStringAsFixed(2)} quests a run, party up to ${best.maxParty} '
      '(${party.take(5).map((e) => e.key).join(', ')})',
    );
    stdout.writeln(
      '    days spent: ${x.actions.entries.map((e) => '${e.key} ${(e.value / x.runs).toStringAsFixed(1)}').join(', ')}',
    );
    final ends = x.ends.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    stdout.writeln(
      '    ends: ${ends.take(8).map((e) => '${e.key} ${(e.value / x.runs * 100).round()}%').join(', ')}',
    );
    for (final b in Bosses.eventByLocation.keys) {
      final n = x.reached[b] ?? 0;
      if (n == 0) continue;
      stdout.writeln(
        '    boss $b: reached ${(n / x.runs * 100).round()}%, '
        'beaten ${((x.won[b] ?? 0) / n * 100).round()}% of those | '
        'day ${(x.day[b]! / n).round()} level ${(x.level[b]! / n).toStringAsFixed(1)} '
        'gold ${(x.gold[b]! / n).round()} rep ${(x.rep[b]! / n).round()} food ${(x.food[b]! / n).toStringAsFixed(1)}',
      );
    }
    stdout.writeln(
      '    ${[for (final (k, f) in ranges.keys.indexed) '$f ${best.values[k].toStringAsFixed(1)}'].join(', ')}',
    );
  }
}
