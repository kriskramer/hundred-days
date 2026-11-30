import 'package:flutter/material.dart';

import '../../data/game_data.dart';
import '../../engine/balance.dart';
import '../../engine/dialogue_engine.dart';
import '../../engine/inventory.dart';
import '../../engine/models.dart';
import '../../engine/quests.dart';
import '../../engine/rules.dart';
import '../../engine/turn_engine.dart';
import '../../state/game_controller.dart';
import '../scope.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'sheets.dart';

/// Faded scenery behind the road text, keyed by location id. Each entry picks
/// which part of the (wide) image shows, so neighbouring stops reuse one image
/// without looking identical.
const _locationBackdrops = <int, (String, Alignment)>{
  1: ('assets/images/backgrounds/market_street.jpg', Alignment.centerRight),
  2: ('assets/images/backgrounds/market_street.jpg', Alignment.center),
  3: ('assets/images/backgrounds/oak_hills_camp.jpg', Alignment.center),
  4: ('assets/images/backgrounds/farm_village.jpg', Alignment.center),
  5: ('assets/images/backgrounds/pasture_tavern.jpg', Alignment.centerLeft),
  6: ('assets/images/backgrounds/pasture_tavern.jpg', Alignment.centerRight),
  7: ('assets/images/backgrounds/cornfield_milemarker.jpg', Alignment.centerRight),
  8: ('assets/images/backgrounds/cornfield_milemarker.jpg', Alignment.centerLeft),
  9: ('assets/images/backgrounds/hilltop_city.jpg', Alignment.centerRight),
  10: ('assets/images/backgrounds/hilltop_city.jpg', Alignment.centerLeft),
};

enum _Seg { previous, arrival, details, text, random, travel, cue, acted }

class _Segment {
  _Segment(this.kind, this.text, {this.record, this.instant = false});
  final _Seg kind;
  final String text;
  final TurnRecord? record;
  final bool instant;
}

const _dialogueCues = {
  'rex_the_dog': 'A dog runs up to you and barks, looking for attention.',
  'dain_recruitment': 'A Qanisi warrior stands near the road, observing you with a steady gaze.',
  'lefty_recruitment':
      'A lean man with a missing finger leans against the wall nearby, sizing you up.',
  'emmy_recruitment': 'A woman is splinting a drover\'s wrist on the market steps.',
  'joe_recruitment': 'A lanky man is explaining the road to a mule.',
  'jenn_recruitment': 'A woman with a lute is playing to a mule.',
  'mira_recruitment': 'The tunnels are too quiet, and the lamps are still warm.',
  'scarface_recruitment': 'One bench in the tavern is empty but for a scarred man.',
  'velma_recruitment': 'An old scholar has three books open in the dust.',
  'ivan_recruitment': 'A heavy man in good mail sits with a slate in front of him.',
  'ick_recruitment': 'Something small is stacking pebbles in the coloured light.',
  'glubglub_recruitment': 'Something falls off a ledge in its hurry to meet you.',
  'branniks_tent': 'An old man sits quietly by a campfire nearby, gesturing for you to sit.',
};

/// The main loop: today's journal and everything the player can do.
class RoadScreen extends StatefulWidget {
  const RoadScreen({super.key, required this.controller});
  final GameController controller;

  @override
  State<RoadScreen> createState() => _RoadScreenState();
}

class _RoadScreenState extends State<RoadScreen> {
  final _scroll = ScrollController();
  List<_Segment> _segments = [];
  int _revealed = 0;
  int _seenRecords = -1;
  String? _runId;

  GameController get c => widget.controller;
  GameState get g => c.game;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(RoadScreen old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// A day passing rewrites the page; free actions append to it.
  static bool _turnsPage(TurnRecord r) =>
      r.moved ||
      r.action == PlayerAction.camp ||
      r.action == PlayerAction.rally ||
      r.action == PlayerAction.hunt ||
      r.action == PlayerAction.rest ||
      r.action == PlayerAction.steal;

  void _sync() {
    final history = g.turnHistory;
    if (_runId != g.runId || _seenRecords < 0 || history.length < _seenRecords) {
      _runId = g.runId;
      _seenRecords = history.length;
      _rewrite(animate: false);
      return;
    }
    if (history.length == _seenRecords) return;
    final fresh = history.sublist(_seenRecords);
    _seenRecords = history.length;
    if (fresh.any(_turnsPage)) {
      _rewrite(animate: true);
      // Anything after the page turn (e.g. a fight on arrival) still shows.
      final tail = fresh.sublist(fresh.lastIndexWhere(_turnsPage) + 1);
      tail.forEach(_append);
    } else {
      fresh.forEach(_append);
    }
  }

  void _append(TurnRecord r) {
    if (r.narrative.trim().isEmpty) return;
    _segments.add(_Segment(_Seg.acted, r.narrative.trim(), record: r));
    _scrollToEnd();
  }

  void _rewrite({required bool animate}) {
    final loc = GameData.instance.location(g.locationId);
    final last = g.turnHistory.where(_turnsPage).lastOrNull;
    final details = [
      if (loc.isTown && Shops.at(g) != null)
        'There is a TOWN here, and a SHOP.'
      else if (loc.isTown)
        'There is a TOWN here.'
      else if (Shops.at(g) != null)
        'There is a MERCHANT here.',
      'The weather is ${g.weather.label.toUpperCase()}.',
      if (Rules.forageWord(loc.huntYield) case final String w) 'Foraging appears to be $w.',
    ].join(' ');
    final cue = Dialogues.forLocation(g);
    _segments = [
      if (last != null)
        _Segment(
          _Seg.previous,
          last.narrative.isEmpty ? 'The day passed without incident.' : last.narrative,
          record: last,
          instant: true,
        ),
      _Segment(_Seg.arrival, 'You have arrived at ${loc.name}.'),
      _Segment(_Seg.details, details),
      if (loc.locationText.isNotEmpty) _Segment(_Seg.text, loc.locationText),
      if (Rules.locationRandomText(g) case final String t) _Segment(_Seg.random, t),
      if (last != null && last.moved && last.travelDialogue != null)
        _Segment(
          _Seg.travel,
          '${last.travelDialogue!.speakerName}: “${last.travelDialogue!.text}”',
        ),
      if (cue != null)
        _Segment(
          _Seg.cue,
          _dialogueCues[cue.id] ?? 'Someone is nearby, looking to speak with you.',
        ),
    ];
    _revealed = animate ? 0 : _segments.length;
    if (animate && _scroll.hasClients) _scroll.jumpTo(0);
  }

  void _scrollToEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients) {
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  });

  bool get _typing => _revealed < _segments.length;
  void _skip() => setState(() => _revealed = _segments.length);

  @override
  Widget build(BuildContext context) {
    final danger = Rules.dangerNearby(g);
    final boss = Rules.bossNearby(g);
    final npcs = c.npcsHere;
    return ColoredBox(
      color: AppColors.parchment,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.line)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: StatMeter(
                    'Health',
                    g.health.toDouble(),
                    max: g.stats.maxHealth.toDouble(),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: StatMeter('Morale', g.morale)),
              ],
            ),
          ),
          if (Rules.fatigueTier(g) > 0)
            Container(
              key: const ValueKey('fatigue-banner'),
              width: double.infinity,
              color: Rules.isExhausted(g) ? AppColors.blood : const Color(0xFF6B4E1E),
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              child: Text(
                '${Rules.fatigueLabel(g).toUpperCase()}: '
                '−${Rules.fatigueAttackPenalty(g)} attack, −${Rules.fatigueSpeedPenalty(g)} speed, '
                '−${fmtNum(Rules.fatigueTier(g) * GameBalance.fatigueMoralePerTier)} morale a day'
                '${Rules.isExhausted(g) ? ' · no hunting or forced marches' : ''}. Rest to recover.',
                textAlign: TextAlign.center,
                style: AppText.display(11, color: AppColors.parchment, spacing: 1),
              ),
            ),
          if (g.dreadActive)
            Container(
              width: double.infinity,
              color: AppColors.blood,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              child: Text(
                'The days are running short. Dread settles in.',
                textAlign: TextAlign.center,
                style: AppText.display(11, color: AppColors.parchment, spacing: 1),
              ),
            ),
          Expanded(
            child: Stack(
              children: [
                if (_locationBackdrops[g.locationId] case (final path, final align))
                  Positioned.fill(
                    key: ValueKey('backdrop-${g.locationId}'),
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: 0.22,
                        child: Image.asset(path, fit: BoxFit.cover, alignment: align),
                      ),
                    ),
                  ),
                GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: _typing ? _skip : null,
                  child: SingleChildScrollView(
                    controller: _scroll,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < _segments.length && i <= _revealed; i++)
                          _segmentView(_segments[i], i),
                        if (boss || danger || npcs.isNotEmpty)
                          _badges(boss, danger, npcs.isNotEmpty),
                        const SizedBox(height: 16),
                        if (npcs.isNotEmpty && !boss) ...[
                          const SectionHeader(
                            'Travelers',
                            sub: 'Talk, or take your chances',
                            labelColor: AppColors.mistDark,
                          ),
                          TileGrid([
                            for (final n in npcs)
                              ActionTile(
                                label: n.name,
                                sub: n.canSteal ? 'Talk · Steal' : 'Talk',
                                background: const Color(0xFFD8EEF9),
                                border: const Color(0xFF7BAFCC),
                                foreground: AppColors.ink,
                                enabled: !c.actionsLocked,
                                onTap: () => c.talkTo(n),
                              ),
                          ]),
                          const SizedBox(height: 8),
                        ],
                        const SectionHeader(
                          'Actions',
                          sub: 'Choose wisely',
                          labelColor: AppColors.mistDark,
                        ),
                        TileGrid(_actions(context, danger, boss)),
                        if (g.companions.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          const SectionHeader(
                            'Companions',
                            sub: 'Tap to talk · hold for details',
                            labelColor: AppColors.mistDark,
                          ),
                          SizedBox(
                            height: 96,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: g.companions.length,
                              separatorBuilder: (_, _) => const SizedBox(width: 12),
                              itemBuilder: (_, i) => _companion(context, g.companions[i]),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _segmentView(_Segment s, int index) {
    final header = switch (s.kind) {
      _Seg.previous => 'PREVIOUS DAY',
      _Seg.travel => 'ON THE ROAD',
      _Seg.acted => s.record?.action.label.toUpperCase(),
      _ => null,
    };
    final style = switch (s.kind) {
      _Seg.arrival => AppText.display(17, bold: true, height: 1.35),
      _Seg.details => AppText.body(14, color: AppColors.mistDark),
      _Seg.previous => AppText.body(14, color: AppColors.mistDark, italic: true),
      _Seg.travel => AppText.body(15),
      _ => AppText.body(15, color: AppColors.inkLight, italic: true),
    };
    final done = s.instant || index < _revealed;
    if (s.instant && index == _revealed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _revealed == index) setState(() => _revealed++);
      });
    }
    return Padding(
      key: ValueKey('${g.runId}-${g.dayNumber}-${g.locationId}-$index-${s.text.hashCode}'),
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (index > 0 && s.kind != _Seg.details)
            const Divider(color: Color(0x66C8A060), height: 12),
          if (header != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                header,
                style: AppText.display(
                  10,
                  bold: true,
                  color: s.kind == _Seg.previous ? AppColors.mistDark : AppColors.blood,
                ),
              ),
            ),
          if (done)
            Text(s.text, style: style)
          else
            TypewriterText(
              s.text,
              style: style,
              msPerChar: c.settings.textSpeed.msPerChar,
              onDone: () {
                if (_revealed == index) setState(() => _revealed++);
              },
            ),
          if (s.record != null && s.record!.hasDelta) ...[
            const SizedBox(height: 6),
            DeltaChips(s.record!),
          ],
        ],
      ),
    );
  }

  Widget _badges(bool boss, bool danger, bool people) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        if (boss)
          const TagChip(
            'BOSS FIGHT',
            color: AppColors.parchment,
            background: AppColors.blood,
            border: AppColors.goldLight,
          )
        else if (danger)
          ShakeOnChange(
            key: ValueKey('danger-${g.locationId}'),
            trigger: g.locationId,
            onStart: true,
            child: TagChip(
              Rules.eliteHere(g) != null ? 'ELITE FOE' : 'DANGER',
              color: const Color(0xFF5A0C0C),
              background: const Color(0xFFF5C2C2),
              border: AppColors.bloodLight,
            ),
          ),
        if (people)
          const TagChip(
            'STRANGER NEARBY',
            color: Color(0xFF403004),
            background: Color(0xFFF2E6C2),
            border: Color(0xFFC8A020),
          ),
      ],
    ),
  );

  List<Widget> _actions(BuildContext context, bool danger, bool boss) {
    final open = !c.actionsLocked;
    Widget tile(
      String label,
      String sub,
      VoidCallback onTap, {
      Color bg = AppColors.ink,
      Color border = AppColors.inkBorder,
      Color fg = AppColors.parchment,
      bool enabled = true,
    }) => ActionTile(
      label: label,
      sub: sub,
      background: bg,
      border: border,
      foreground: fg,
      enabled: open && enabled,
      haptic: true,
      onTap: onTap,
    );
    Widget primary(String label, String sub, VoidCallback onTap) =>
        tile(label, sub, onTap, bg: AppColors.blood, border: AppColors.bloodLight);

    if (boss) return [primary('Fight Boss', 'No retreat', c.engageHere)];

    String food(double v) => '${fmtNum(double.parse(v.toStringAsFixed(1)))} food';
    final loc = GameData.instance.location(g.locationId);
    final atEnd = g.locationId >= 125;
    final detour = g.runLayout.detourAt(g.locationId);
    final lucky = Rules.luckThreshold(g) > 0.25;
    final campFood = food(1 + Rules.companionFoodPerTurn(g));

    void go(TurnAction action, double cost) {
      if (g.food < cost) {
        showToast(context, 'Marching hungry — health and morale will suffer until you find food.');
      }
      c.submit(action);
    }

    return [
      if (danger) primary('Combat', 'Face nearby danger', c.engageHere),
      if (!atEnd) ...[
        tile(
          'Move',
          '1 loc · ${food(Rules.moveFoodCost(g))}',
          () => go(const TurnAction.move(), Rules.moveFoodCost(g)),
          bg: AppColors.greenDeep,
          border: const Color(0xFF5E8A69),
        ),
        tile(
          lucky ? 'Lucky March' : 'Force March',
          '2+ locs · ${food(Rules.moveFoodCost(g, forcedMarch: true))}',
          () => go(
            const TurnAction.move(forcedMarch: true),
            Rules.moveFoodCost(g, forcedMarch: true),
          ),
          bg: const Color(0xFF1E4E2C),
          border: lucky ? AppColors.gold : const Color(0xFF2F6A41),
        ),
        for (final s in Rules.shortcutsHere(g))
          primary(
            s.label,
            'To loc ${s.to} · ${food(Rules.moveFoodCost(g, shortcut: true))}',
            () => go(TurnAction.move(shortcutTo: s.to), Rules.moveFoodCost(g, shortcut: true)),
          ),
        if (detour != null)
          primary(
            detour.label,
            'Side path to loc ${detour.rejoinAt}',
            () => go(TurnAction.move(detourThreadId: detour.threadId), Rules.moveFoodCost(g)),
          ),
      ],
      for (final quest in Quests.allHere(g))
        if (quest.step case final QuestStep step
            when step.type == QuestStepType.search || step.type == QuestStepType.miniboss)
          primary(
            Quests.actionLabel(quest),
            step.maxLocationId != null ? 'Until loc ${step.maxLocationId}' : quest.variant.title,
            () => c.submit(TurnAction.forage(quest: quest)),
          ),
      if (Shops.at(g) != null)
        tile(
          'Trade',
          'Buy · sell',
          c.openMerchant,
          bg: AppColors.gold,
          border: AppColors.goldLight,
          fg: AppColors.ink,
        ),
      if (loc.isTown) tile('Visit Inn', 'Rest · rumors', c.openInn),
      if (!loc.isTown) ...[
        tile('Forage', 'Gain food', () => c.submit(const TurnAction.forage())),
        tile(
          'Hunt',
          Rules.canHunt(g) ? 'More food · tiring, risky' : 'Too exhausted',
          () => c.submit(const TurnAction.forage(hunt: true)),
          enabled: Rules.canHunt(g),
        ),
        tile('Make Camp', '+10 HP · $campFood', () => c.submit(TurnAction.camp)),
      ],
      tile('Rally', 'Morale · $campFood', () => c.submit(const TurnAction.rally())),
    ];
  }

  Widget _companion(BuildContext context, Companion comp) {
    final color = AppColors.archetype(comp.def.archetype);
    final hasNews = Dialogues.forCompanion(comp.id, g) != null;
    void details() => openSheet(context, CompanionSheet(companionId: comp.id));
    return Semantics(
      button: true,
      label: '${comp.name}, loyalty ${comp.loyalty.round()}',
      child: InkWell(
        onTap: () {
          if (!c.talkToCompanion(comp.id)) details();
        },
        onLongPress: details,
        child: SizedBox(
          width: 64,
          child: Column(
            children: [
              Badge(
                isLabelVisible: hasNews,
                backgroundColor: AppColors.goldLight,
                smallSize: 10,
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: color,
                  child: Text(
                    comp.name.split(' ').map((w) => w[0]).take(2).join().toUpperCase(),
                    style: AppText.display(14, color: AppColors.parchment, bold: true),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                comp.name,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppText.display(9),
              ),
              const SizedBox(height: 3),
              SizedBox(width: 40, child: Meter(comp.loyalty / 100, color: color, height: 3)),
            ],
          ),
        ),
      ),
    );
  }
}
