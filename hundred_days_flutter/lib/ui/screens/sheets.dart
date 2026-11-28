import 'package:flutter/material.dart';

import '../../data/game_data.dart';
import '../../engine/balance.dart';
import '../../engine/inventory.dart';
import '../../engine/models.dart';
import '../../engine/rules.dart';
import '../scope.dart';
import '../theme.dart';
import '../widgets/common.dart';

class _Sheet extends StatelessWidget {
  const _Sheet({required this.title, this.kicker, required this.children});
  final String title;
  final String? kicker;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        SheetHeader(title, kicker: kicker),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                children: children,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _label(String text) => Padding(
  padding: const EdgeInsets.only(top: 18, bottom: 8),
  child: Text(
    text.toUpperCase(),
    style: AppText.display(13, color: AppColors.gold, bold: true, spacing: 1),
  ),
);

Widget _pair(String label, String value, {Color color = AppColors.ink}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 4),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Flexible(child: Text(label, style: AppText.display(13))),
      Text(value, style: AppText.display(13, bold: true, color: color)),
    ],
  ),
);

// ───────────────────── Journal ─────────────────────

class JournalSheet extends StatelessWidget {
  const JournalSheet({super.key});

  static String _eventName(String id) => titleCase(id.replaceAll(RegExp(r'_(loc|day)\d+'), ''));

  @override
  Widget build(BuildContext context) {
    final g = GameScope.of(context).game;
    final entries = g.turnHistory.reversed.toList();
    return _Sheet(
      title: 'Chronicles',
      children: [
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 80),
            child: Text(
              'The road stretches ahead, unwritten.\nYour story has yet to begin.',
              textAlign: TextAlign.center,
              style: AppText.body(16, color: AppColors.mist, italic: true),
            ),
          ),
        for (final r in entries)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.parchDark)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'DAY ${r.dayNumber}',
                      style: AppText.display(11, color: AppColors.gold, bold: true),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${r.action.label}${r.moved ? ' to ${r.locationAfter}' : ''}'
                        '${r.levelUpOccurred ? '  · LEVELLED UP' : ''}',
                        style: AppText.display(10, color: AppColors.mist),
                      ),
                    ),
                  ],
                ),
                if (r.narrative.isNotEmpty)
                  Text(
                    r.narrative,
                    style: AppText.body(14, color: AppColors.inkLight, italic: true),
                  ),
                if (r.eventsTriggered.isNotEmpty)
                  Text(
                    r.eventsTriggered.map(_eventName).join('  ·  '),
                    style: AppText.display(10, color: AppColors.mist),
                  ),
                if (r.hasDelta)
                  Padding(padding: const EdgeInsets.only(top: 6), child: DeltaChips(r)),
              ],
            ),
          ),
      ],
    );
  }
}

// ───────────────────── Settings ─────────────────────

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key, this.onQuit, this.onRestart});

  /// Present only while a run is active.
  final VoidCallback? onQuit, onRestart;

  @override
  Widget build(BuildContext context) {
    final c = GameScope.of(context);
    final s = c.settings;
    Widget toggle(String label, bool value, void Function(AppSettings s, bool v) set) =>
        SwitchListTile(
          title: Text(label, style: AppText.display(13)),
          value: value,
          activeTrackColor: AppColors.gold,
          onChanged: (v) => c.updateSettings((s) => set(s, v)),
        );
    return _Sheet(
      title: 'Settings',
      children: [
        _label('Gameplay'),
        ParchmentCard(
          padding: 0,
          child: Column(
            children: [
              toggle('Confirm item actions', s.confirmActions, (s, v) => s.confirmActions = v),
              toggle('Show damage numbers', s.showDamageNumbers, (s, v) => s.showDamageNumbers = v),
            ],
          ),
        ),
        _label('Text speed'),
        Wrap(
          spacing: 8,
          children: [
            for (final speed in TextSpeed.values)
              ChoiceChip(
                label: Text(
                  speed.name.toUpperCase(),
                  style: AppText.display(
                    11,
                    color: s.textSpeed == speed ? AppColors.parchment : AppColors.mist,
                  ),
                ),
                selected: s.textSpeed == speed,
                selectedColor: AppColors.ink,
                backgroundColor: AppColors.parchment,
                checkmarkColor: AppColors.gold,
                onSelected: (_) => c.updateSettings((s) => s.textSpeed = speed),
              ),
          ],
        ),
        if (onQuit != null) ...[
          _label('Game'),
          ParchmentCard(
            padding: 4,
            child: Column(
              children: [
                ListTile(
                  title: Text('Save and return to title', style: AppText.display(13)),
                  onTap: onQuit,
                ),
                ListTile(
                  title: Text(
                    'Abandon this run',
                    style: AppText.display(13, color: AppColors.blood),
                  ),
                  onTap: () async {
                    final ok = await confirmDialog(
                      context,
                      title: 'Abandon this run?',
                      message: 'All current progress will be lost.',
                      confirm: 'Abandon',
                      destructive: true,
                    );
                    if (ok) onRestart?.call();
                  },
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ───────────────────── Character ─────────────────────

class CharacterSheet extends StatelessWidget {
  const CharacterSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final g = GameScope.of(context).game;
    final s = g.stats;
    final b = Inventory.bonuses(g);
    final next = Rules.xpForNextLevel(g.level);
    final prev = g.level <= 1 ? 0 : GameData.instance.xpThresholds[g.level - 1];
    String plus(int base, double bonus) =>
        bonus == 0 ? '$base' : '${fmtNum(base + bonus)}  (${bonus > 0 ? '+' : ''}${fmtNum(bonus)})';
    return _Sheet(
      title: g.playerName,
      children: [
        ParchmentCard(
          child: Column(
            children: [
              _pair('Level ${g.level}', next == null ? 'MAX' : 'XP ${g.xp} / $next'),
              Meter(
                next == null ? 1 : (g.xp - prev) / (next - prev),
                color: AppColors.gold,
                height: 10,
              ),
              const SizedBox(height: 10),
              _pair('Health', '${g.health} / ${s.maxHealth}', color: AppColors.blood),
              Meter(g.health / s.maxHealth, color: AppColors.blood, height: 10),
            ],
          ),
        ),
        _label('Standing'),
        ParchmentCard(
          child: Column(
            children: [
              _pair('Morale', '${g.morale.round()} · ${titleCase(g.moraleTier.name)}'),
              _pair(
                'Reputation',
                '${g.reputation.round()} · '
                    '${g.reputationTier == ReputationTier.legendaryHero ? 'Legendary Hero' : titleCase(g.reputationTier.name)}',
              ),
              _pair('Road', Rules.tier(g).name),
              _pair('Luck on the march', '${(Rules.luckThreshold(g) * 100).round()}%'),
            ],
          ),
        ),
        _label('Attributes'),
        ParchmentCard(
          child: Column(
            children: [
              _pair('Attack', plus(s.attack, b.attackBonus)),
              _pair('Defense', plus(s.defense, b.defenseBonus)),
              _pair('Speed', plus(s.speed, b.speedBonus)),
              _pair(
                'Perception',
                plus(s.perception, (Rules.effectivePerception(g) - s.perception).toDouble()),
              ),
              _pair('Leadership', '${s.leadership}'),
              _pair('Luck', '${s.luck}'),
              _pair('Stealing', '${s.stealing}'),
            ],
          ),
        ),
        _label('Conditions'),
        ParchmentCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (g.fatigue > 0)
                _pair(
                  Rules.fatigueLabel(g),
                  'fatigue ${g.fatigue}/${GameBalance.maxFatigue}'
                  '${Rules.fatigueTier(g) > 0 ? ' · −${Rules.fatigueAttackPenalty(g)} atk, −${Rules.fatigueSpeedPenalty(g)} spd' : ''}',
                ),
              if (g.statusEffects.isEmpty && g.fatigue == 0)
                Text(
                  'No active conditions.',
                  style: AppText.body(14, color: AppColors.mist, italic: true),
                ),
              for (final e in g.statusEffects)
                _pair(
                  titleCase(e.id),
                  '${e.durationTurns} ${e.durationTurns == 1 ? 'day' : 'days'} left',
                ),
            ],
          ),
        ),
        _label('Equipment perks'),
        ParchmentCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (b.describe().isEmpty)
                Text('None.', style: AppText.body(14, color: AppColors.mist, italic: true)),
              for (final l in b.describe()) Text('• $l', style: AppText.body(14)),
            ],
          ),
        ),
        _label('Companion support'),
        ParchmentCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (g.companions.isEmpty)
                Text(
                  'You travel alone.',
                  style: AppText.body(14, color: AppColors.mist, italic: true),
                ),
              for (final c in g.companions) ...[
                Text(c.name, style: AppText.display(12, color: AppColors.gold)),
                Text(
                  c.def.passive.describe().isEmpty
                      ? 'No passive effects'
                      : c.def.passive.describe().join(', '),
                  style: AppText.body(14),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ───────────────────── Companion ─────────────────────

class CompanionSheet extends StatelessWidget {
  const CompanionSheet({super.key, required this.companionId});
  final String companionId;

  @override
  Widget build(BuildContext context) {
    final g = GameScope.of(context).game;
    final c = g.companionById(companionId);
    if (c == null) {
      return const _Sheet(title: 'Companion', children: [Text('No longer in the party.')]);
    }
    final d = c.def;
    final (tier, color) = switch (c.loyalty) {
      >= 75 => ('Devoted', AppColors.green),
      >= 50 => ('Steady', AppColors.gold),
      >= 30 => ('Wavering', const Color(0xFFC8A020)),
      _ => ('Disloyal', AppColors.blood),
    };
    final aligned = d.reputationInRange(g.reputation);
    final prefers = !d.hasReputationPreference
        ? 'No preference'
        : d.preferredRepMin != null && d.preferredRepMax != null
        ? '${fmtNum(d.preferredRepMin!)}–${fmtNum(d.preferredRepMax!)}'
        : d.preferredRepMin != null
        ? '${fmtNum(d.preferredRepMin!)}+'
        : 'under ${fmtNum(d.preferredRepMax!)}';
    final quests = g.quests.where((q) => q.companionId == companionId).toList();
    return _Sheet(
      title: c.name,
      kicker: 'PARTY COMPANION',
      children: [
        Text(
          'Level ${c.level} · ${titleCase(d.archetype.name)}',
          style: AppText.display(13, color: AppColors.mist),
        ),
        const SizedBox(height: 8),
        ParchmentCard(child: Text(d.description, style: AppText.body(15, italic: true))),
        _label('Loyalty'),
        ParchmentCard(
          child: Column(
            children: [
              _pair('$tier (${c.loyalty.round()}/100)', '', color: color),
              Meter(c.loyalty / 100, color: color, height: 8),
              const SizedBox(height: 6),
              _pair('Deserts at', fmtNum(d.desertsBelow)),
              _pair('Complains below', fmtNum(d.complainsBelow)),
              if (c.loyalty < d.complainsBelow)
                Text(
                  'Wavering devotion. Rally the party or lift morale before they leave.',
                  style: AppText.body(14, color: AppColors.blood),
                ),
            ],
          ),
        ),
        _label('Reputation'),
        ParchmentCard(
          child: Column(
            children: [
              _pair('Prefers', prefers),
              _pair(
                'Yours',
                '${g.reputation.round()}',
                color: aligned ? AppColors.green : AppColors.blood,
              ),
            ],
          ),
        ),
        _label('Upkeep & support'),
        ParchmentCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _pair('Food', '${d.foodCostPerTurn.toStringAsFixed(1)} / day'),
              for (final l in d.passive.describe()) Text('• $l', style: AppText.body(14)),
            ],
          ),
        ),
        if (quests.isNotEmpty) _label('Personal quest'),
        for (final q in quests)
          ParchmentCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _pair(q.variant.title, titleCase(q.status.name)),
                if (q.variant.recruitHint != null)
                  Text(q.variant.recruitHint!, style: AppText.body(14, italic: true)),
                if (q.isActive && q.step != null)
                  Text(
                    '${q.step!.label ?? 'Next'}: locations ${q.step!.locationId}–${q.step!.maxLocationId ?? q.step!.locationId}',
                    style: AppText.display(11, color: AppColors.gold),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

// ───────────────────── Past runs ─────────────────────

class HistorySheet extends StatelessWidget {
  const HistorySheet({super.key});

  @override
  Widget build(BuildContext context) {
    final runs = GameScope.of(context).saves.history;
    return _Sheet(
      title: 'Past journeys',
      children: [
        if (runs.isEmpty)
          Text(
            'No journeys recorded yet.',
            textAlign: TextAlign.center,
            style: AppText.body(16, color: AppColors.mist, italic: true),
          ),
        for (final r in runs)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ParchmentCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.outcome.name.toUpperCase(),
                    style: AppText.display(
                      13,
                      bold: true,
                      color: r.outcome == RunOutcome.victory ? AppColors.green : AppColors.blood,
                    ),
                  ),
                  Text(
                    '${GameData.instance.difficulty(r.difficulty).name} · Day ${r.finalDay} of ${GameBalance.totalDays} · '
                    'Location ${r.finalLocation} · Level ${r.finalLevel}',
                    style: AppText.display(10, color: AppColors.mist),
                  ),
                  Text(r.summary, style: AppText.body(14, italic: true)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
