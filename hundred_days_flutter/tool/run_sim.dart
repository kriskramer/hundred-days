// Balance tool: plays whole runs with a steady simulated player and reports
// what they carry on reaching each boss and how those fights go.
// Run with `dart run tool/run_sim.dart [runs] [difficultyTier] [maxParty]`.
import 'dart:io';

import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/bosses.dart';
import 'package:hundred_days/engine/models.dart';

import 'sim_player.dart';

Future<void> main(List<String> args) async {
  await GameData.load((p) => File(p).readAsString());
  final runs = args.isEmpty ? 300 : int.parse(args.first);
  final tier = args.length < 2 ? 0 : int.parse(args[1]);
  final maxParty = args.length < 3 ? 5 : int.parse(args[2]);
  for (final route in Route.values) {
    final players = [
      for (var s = 1; s <= runs; s++)
        Player(s * 7919, Plan(route)..maxParty = maxParty, tier)..play(),
    ];
    double avg(Iterable<num> v) => v.isEmpty ? 0 : v.reduce((a, b) => a + b) / v.length;
    int count(RunOutcome o) => players.where((p) => p.g.outcome == o).length;
    stdout.writeln(
      '\n${route.name}: $runs runs — victory ${count(RunOutcome.victory)}, '
      'defeat ${count(RunOutcome.defeat)}, timeout ${count(RunOutcome.timeout)}, '
      'unfinished ${players.where((p) => !p.g.isComplete).length}; '
      'avg end day ${avg(players.map((p) => p.g.dayNumber)).round()} '
      'loc ${avg(players.map((p) => p.g.locationId)).round()}, '
      'rep ${avg(players.map((p) => p.g.reputation)).round()}',
    );
    for (final b in Bosses.eventByLocation.keys) {
      final a = players.map((p) => p.arrivals[b]).nonNulls.toList();
      if (a.isEmpty) continue;
      final party = <String, int>{};
      for (final x in a) {
        for (final id in x.party) {
          party[id] = (party[id] ?? 0) + 1;
        }
      }
      final top = party.entries.toList()..sort((x, y) => y.value.compareTo(x.value));
      stdout.writeln(
        '  boss $b: reached ${a.length}, won ${a.where((x) => x.won).length} '
        '(${(avg(a.map((x) => x.won ? 100 : 0))).round()}%) | '
        'day ${avg(a.map((x) => x.day)).round()} lvl ${avg(a.map((x) => x.level)).toStringAsFixed(1)} '
        'hp ${avg(a.map((x) => x.hp)).round()} gold ${avg(a.map((x) => x.gold)).round()} '
        'food ${avg(a.map((x) => x.food)).toStringAsFixed(1)} rep ${avg(a.map((x) => x.rep)).round()} '
        'edges ${avg(a.map((x) => x.edges)).toStringAsFixed(1)} | '
        '${top.take(6).map((x) => '${x.key} ${(x.value / a.length * 100).round()}%').join(', ')}',
      );
    }
    final elsewhere = players.where(
      (p) => p.g.outcome == RunOutcome.defeat && !Bosses.isBossLocation(p.g.locationId),
    );
    final starving = elsewhere.where((p) => p.g.starvationTurns > 0).length;
    stdout.writeln(
      '  died on the road: ${elsewhere.length} (starving: $starving) | '
      'hungry days ${avg(players.map((p) => p.hungryDays)).toStringAsFixed(1)} '
      'fights ${avg(players.map((p) => p.fights)).toStringAsFixed(1)} | '
      '${PlayerAction.values.map((a) => '${a.name} ${avg(players.map((p) => p.actions[a] ?? 0)).toStringAsFixed(1)}').where((t) => !t.endsWith(' 0.0')).join(', ')}',
    );
  }
}
