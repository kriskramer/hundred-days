import 'package:flutter/material.dart';

import '../../data/game_data.dart';
import '../../engine/balance.dart';
import '../../engine/bosses.dart';
import '../../engine/inventory.dart';
import '../../engine/models.dart';
import '../../engine/rules.dart';
import '../../state/game_controller.dart';
import '../theme.dart';
import '../widgets/common.dart';

const _bg = Color(0xFF1A0F05);
const _card = Color(0xFF2E1E08);
const _green = Color(0xFF8FCC70);
const _blue = Color(0xFF70A8CC);
const _purple = Color(0xFFCC88CC);

/// Which locations the map shows for the player's position.
List<int> visibleMapLocations(GameState g, {required bool showAll}) {
  final cur = g.locationId;
  return [
    for (final l in GameData.instance.locations)
      if (showAll
          ? g.visitedLocationIds.contains(l.id) || (l.id > cur && l.id <= cur + 4)
          : l.id >= cur - 3 && l.id <= cur + 4)
        l.id,
  ];
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.controller});
  final GameController controller;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  bool _all = false;
  final _hereKey = GlobalKey();

  GameState get g => widget.controller.game;

  void _toggle() {
    setState(() => _all = !_all);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _hereKey.currentContext;
      if (ctx != null) Scrollable.ensureVisible(ctx, alignment: 0.4);
    });
  }

  @override
  Widget build(BuildContext context) {
    final locPct = (g.locationId / GameBalance.roadTotalLocations * 100).round();
    final dayPct = (g.dayNumber / GameBalance.totalDays * 100).round();
    final onPace = locPct >= dayPct;
    final paceColor = onPace ? _green : AppColors.danger;

    final rows = <Widget>[];
    String? region;
    for (final id in visibleMapLocations(g, showAll: _all)) {
      final r = GameData.instance.region(id);
      if (r.name != region) {
        region = r.name;
        rows.add(_regionBanner(r));
      }
      rows.add(_row(GameData.instance.location(id)));
    }

    return ColoredBox(
      color: _bg,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFF0D0702),
              border: Border(bottom: BorderSide(color: AppColors.gold, width: 2)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'The East Senin Road',
                        style: AppText.display(14, color: AppColors.goldLight, bold: true),
                      ),
                      Text(
                        'Loc ${g.locationId} / 125  ·  Day ${g.dayNumber} / 100',
                        style: AppText.body(12, color: AppColors.parchDark, italic: true),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text('$locPct%', style: AppText.display(16, color: paceColor, bold: true)),
                    Text(
                      onPace ? 'ON PACE' : 'BEHIND',
                      style: AppText.display(9, color: paceColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
          InkWell(
            onTap: _toggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Center(
                child: Text(
                  _all ? 'NEARBY ONLY' : 'SHOW ALL DISCOVERED',
                  style: AppText.display(10, color: AppColors.gold, spacing: 1.5),
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                children: [
                  ...rows,
                  const SizedBox(height: 24),
                  const Icon(Icons.flag, size: 28, color: AppColors.bloodLight),
                  Text(
                    'THE BLASTED LANDS',
                    style: AppText.display(
                      13,
                      color: AppColors.bloodLight,
                      bold: true,
                      spacing: 2.5,
                    ),
                  ),
                  Text(
                    'Where Roachak waits',
                    style: AppText.body(13, color: const Color(0x99C8AE8A), italic: true),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _regionBanner(Region r) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Row(
      children: [
        const Expanded(child: Divider(color: Color(0x59B8860B))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            r.name.toUpperCase(),
            style: AppText.display(10, color: AppColors.gold, spacing: 2),
          ),
        ),
        const Expanded(child: Divider(color: Color(0x59B8860B))),
      ],
    ),
  );

  Iterable<Widget> _badges(Location l) sync* {
    if (Shops.at(g, l.id) case final Merchant m
        when !m.isRoaming || g.visitedLocationIds.contains(l.id)) {
      yield TagChip(m.isRoaming ? 'Merchant' : 'Shop', color: _blue);
    }
    if (l.isTown) yield const TagChip('Town', color: _green);
    if (Bosses.isBossLocation(l.id)) {
      yield TagChip(
        g.clearedLocations.contains(l.id) ? 'Boss defeated' : 'Boss',
        color: AppColors.danger,
      );
    }
    for (final s in g.runLayout.activeShortcuts) {
      if (s.from == l.id && Rules.knowsShortcut(g, s)) {
        yield const TagChip('Path', color: AppColors.goldLight);
      }
    }
    if (g.runLayout.detourAt(l.id) != null) yield const TagChip('Fork', color: _purple);
    for (final comp in GameData.instance.companions) {
      if (comp.recruitLocationId == l.id &&
          !g.hasCompanion(comp.id) &&
          g.revealedRumorIds.contains(comp.rumorId)) {
        yield const TagChip('Rumor', color: AppColors.mistLight);
      }
    }
    for (final q in g.quests) {
      if (q.isActive && q.step?.locationId == l.id) {
        yield const TagChip('Quest', color: AppColors.parchment);
      }
    }
  }

  List<MobEncounter> _threats(Location l) =>
      l.hostileMobs.toList()..sort((a, b) => b.aggroPct.compareTo(a.aggroPct));

  String _enemyName(String id) => GameData.instance.enemy(id)?.name ?? titleCase(id);

  Widget _row(Location l) {
    final here = l.id == g.locationId;
    final visited = g.visitedLocationIds.contains(l.id);
    final card = Opacity(
      opacity: here ? 1 : (visited ? 0.65 : 0.55),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Material(
          color: _card,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: here ? AppColors.goldLight : const Color(0x40B8860B)),
            borderRadius: BorderRadius.circular(3),
          ),
          child: InkWell(
            onTap: () => _open(l),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '#${l.id}${here ? '  · YOU ARE HERE' : ''}',
                    style: AppText.display(9, color: AppColors.gold),
                  ),
                  Text(
                    l.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.display(11, color: AppColors.parchment, bold: true),
                  ),
                  Wrap(spacing: 4, runSpacing: 3, children: _badges(l).toList()),
                  if (l.hostileMobs.isNotEmpty)
                    Text(
                      _threats(l).take(2).map((m) => _enemyName(m.enemyId)).join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(11, color: const Color(0x8CD4A017), italic: true),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final left = l.id.isOdd;
    return IntrinsicHeight(
      key: here ? _hereKey : null,
      child: Row(
        children: [
          Expanded(child: left ? card : const SizedBox()),
          SizedBox(
            width: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(width: 2, color: const Color(0x38B8860B)),
                Container(
                  width: here ? 18 : 14,
                  height: here ? 18 : 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: here ? AppColors.goldLight : _card,
                    border: Border.all(color: const Color(0x8CD4A017), width: 2),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: left ? const SizedBox() : card),
        ],
      ),
    );
  }

  void _open(Location l) {
    final data = GameData.instance;
    final nextShop = data.locations.where((x) => x.hasShop && x.id > g.locationId).firstOrNull;
    final ahead = nextShop == null ? 99 : nextShop.id - g.locationId;
    Widget label(String t) => Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(t, style: AppText.display(9, color: AppColors.gold, spacing: 1.5)),
    );
    Widget line(String t) => Text(t, style: AppText.body(13, color: AppColors.parchDark));
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0D0702),
      shape: const RoundedRectangleBorder(),
      isScrollControlled: true,
      builder: (context) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.62),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('#${l.id}', style: AppText.display(10, color: AppColors.gold)),
              Text(l.name, style: AppText.display(20, color: AppColors.parchment, bold: true)),
              Text(
                data.region(l.id).name,
                style: AppText.body(13, color: AppColors.mistLight, italic: true),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (l.id == g.locationId)
                    const TagChip('You are here', color: AppColors.goldLight),
                  if (l.id != g.locationId && g.visitedLocationIds.contains(l.id))
                    const TagChip('Visited', color: AppColors.mistLight),
                  ..._badges(l),
                ],
              ),
              const Divider(color: Color(0x40B8860B), height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        label('ACTIONS'),
                        if (l.isTown) line('Inn') else line('Camp'),
                        if (!l.isTown && l.huntYield != null)
                          line('Forage ×${fmtNum(l.huntYield!)}'),
                        if (l.hasShop) line('Trade'),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        label('THREATS'),
                        if (l.hostileMobs.isEmpty) line('Safe passage'),
                        for (final m in _threats(l).take(3))
                          line('${_enemyName(m.enemyId)}  ${m.aggroPct.round()}%'),
                      ],
                    ),
                  ),
                ],
              ),
              if (l.locationText.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  l.locationText,
                  style: AppText.body(14, color: const Color(0xFFC8AE8A), italic: true),
                ),
              ],
              if (nextShop != null && ahead <= 15) ...[
                const SizedBox(height: 12),
                Text(
                  'Next shop: ${nextShop.name}  ($ahead ahead)',
                  style: AppText.display(11, color: AppColors.gold),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
