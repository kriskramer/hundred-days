import 'package:flutter/material.dart';

import '../../data/game_data.dart';
import '../../engine/rules.dart';
import '../scope.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'sheets.dart';

class TitleScreen extends StatefulWidget {
  const TitleScreen({super.key, required this.onPlay});
  final VoidCallback onPlay;

  @override
  State<TitleScreen> createState() => _TitleScreenState();
}

class _TitleScreenState extends State<TitleScreen> {
  bool _prologue = false;
  bool _starting = false;
  int? _tier;

  Future<void> _begin() async {
    if (_starting) return;
    _starting = true;
    final c = GameScope.read(context);
    await c.startNewRun(difficulty: _tier ?? c.saves.meta.ngPlusLevel);
    if (mounted) widget.onPlay();
  }

  void _continue() {
    if (GameScope.read(context).continueRun()) {
      widget.onPlay();
    } else {
      showToast(context, 'That save could not be read.');
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = GameScope.of(context);
    final save = c.saves.saveInfo;
    final history = c.saves.history;
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        child: _prologue
            ? _prologueView()
            : Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 340),
                    child: Column(
                      children: [
                        // The emblem carries the title ("100 Days to Save the World").
                        Semantics(
                          label: '100 Days to Save the World',
                          image: true,
                          child: Image.asset(
                            'assets/branding/title_emblem.webp',
                            key: const ValueKey('title-emblem'),
                            width: 220,
                            height: 220,
                            excludeFromSemantics: true,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'A Fantasy Journey',
                          style: AppText.body(16, color: AppColors.line, italic: true),
                        ),
                        Container(
                          width: 80,
                          height: 1,
                          margin: const EdgeInsets.only(top: 20, bottom: 40),
                          color: AppColors.gold,
                        ),
                        if (save != null) ...[
                          _button(
                            'CONTINUE',
                            'Day ${save.day} · Loc ${save.location} · Lv ${save.level}',
                            _continue,
                            primary: true,
                          ),
                          const SizedBox(height: 12),
                        ],
                        _button(
                          save == null ? 'BEGIN THE JOURNEY' : 'NEW GAME',
                          save == null ? null : 'Current run will be abandoned',
                          () => setState(() => _prologue = true),
                          primary: save == null,
                        ),
                        if (history.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _button(
                            'PAST JOURNEYS',
                            '${history.length} recorded',
                            () => openSheet(context, const HistorySheet()),
                          ),
                        ],
                        const SizedBox(height: 40),
                        Text(
                          '“The road to the Blasted Lands is long.\nNo one who has walked it has found it short.”',
                          textAlign: TextAlign.center,
                          style: AppText.body(14, color: AppColors.mistLight, italic: true),
                        ),
                        const SizedBox(height: 24),
                        TextButton(
                          onPressed: () => openSheet(context, const SettingsSheet()),
                          child: Text(
                            'SETTINGS',
                            style: AppText.display(11, color: AppColors.mistLight, spacing: 1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _button(String label, String? sub, VoidCallback onTap, {bool primary = false}) => SizedBox(
    width: double.infinity,
    child: ActionTile(
      label: label,
      sub: sub,
      background: primary ? AppColors.blood : AppColors.ink,
      border: primary ? AppColors.bloodLight : AppColors.inkBorder,
      onTap: onTap,
    ),
  );

  /// Shown once a victory has unlocked a harder road.
  Widget _tierPicker() {
    final unlocked = GameScope.of(context).saves.meta.ngPlusLevel;
    if (unlocked == 0) return const SizedBox.shrink();
    final selected = _tier ?? unlocked;
    final tiers = GameData.instance.difficultyTiers;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          Text(
            'CHOOSE YOUR ROAD',
            style: AppText.display(12, color: AppColors.goldLight, spacing: 2),
          ),
          const SizedBox(height: 10),
          for (final t in tiers.where((t) => t.tier <= unlocked))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                width: double.infinity,
                child: ActionTile(
                  label: t.tier == 0 ? t.name : '${t.name}  ·  New Game +${t.tier}',
                  sub: t.description,
                  background: t.tier == selected ? AppColors.blood : AppColors.ink,
                  border: t.tier == selected ? AppColors.goldLight : AppColors.inkBorder,
                  onTap: () => setState(() => _tier = t.tier),
                ),
              ),
            ),
          if (tiers[selected].describe().isNotEmpty)
            Text(
              tiers[selected].describe().join('  ·  '),
              textAlign: TextAlign.center,
              style: AppText.body(13, color: AppColors.mistLight, italic: true),
            ),
          if (unlocked < tiers.length - 1)
            Text(
              'Finish ${tiers[unlocked].name} to unlock the next.',
              textAlign: TextAlign.center,
              style: AppText.body(13, color: AppColors.mistLight),
            ),
          if (Rules.legacyText(GameScope.of(context).saves.meta) case final String legacy)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                legacy,
                textAlign: TextAlign.center,
                style: AppText.body(13, color: AppColors.goldLight),
              ),
            ),
        ],
      ),
    );
  }

  Widget _prologueView() {
    Widget para(String t, {bool strong = false}) => Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Text(
        t,
        textAlign: TextAlign.center,
        style: AppText.body(
          17,
          color: strong ? AppColors.parchment : AppColors.line,
          italic: !strong,
          bold: strong,
          height: 1.6,
        ),
      ),
    );
    Widget rule() => Container(width: 60, height: 1, color: AppColors.blood);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            children: [
              rule(),
              const SizedBox(height: 28),
              para(
                'High Priest Roachak has retreated to the Blasted Lands with knowledge that should '
                'not exist. In one hundred days, what he is building there will be finished — and '
                'the world with it.',
              ),
              para(
                'The East Senin Road runs from Okuna to his gates. One hundred and twenty-five '
                'locations of wilderness, ruin, and danger. You will need companions, supplies, and '
                'the strength to face whatever waits at the end.',
              ),
              para('Nobody asked if you were ready.', strong: true),
              para('The road is east. The clock is running.', strong: true),
              rule(),
              const SizedBox(height: 28),
              _tierPicker(),
              SizedBox(
                width: 200,
                child: ActionTile(
                  label: 'BEGIN',
                  background: AppColors.blood,
                  border: AppColors.bloodLight,
                  onTap: _begin,
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _prologue = false),
                child: Text('Back', style: AppText.display(12, color: AppColors.mistLight)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
