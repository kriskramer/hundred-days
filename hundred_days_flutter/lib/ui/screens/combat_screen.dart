import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/game_data.dart';
import '../../engine/combat_engine.dart';
import '../../engine/models.dart';
import '../../state/game_controller.dart';
import '../enemy_art.dart';
import '../scope.dart';
import '../theme.dart';
import '../widgets/common.dart';

const _enemyRed = Color(0xFFFF9999);

class CombatScreen extends StatefulWidget {
  const CombatScreen({super.key, required this.controller, required this.fight});
  final GameController controller;
  final CombatInteraction fight;

  @override
  State<CombatScreen> createState() => _CombatScreenState();
}

class _CombatScreenState extends State<CombatScreen> {
  final _logScroll = ScrollController();
  final _pageScroll = ScrollController();
  EnemyCombatant? _selected;
  int _shown = 0;
  bool _showResult = false;

  CombatEngine get e => widget.fight.engine;
  AppSettings get _settings => widget.controller.settings;

  @override
  void dispose() {
    _logScroll.dispose();
    _pageScroll.dispose();
    super.dispose();
  }

  EnemyCombatant? get _target {
    final s = _selected;
    if (s != null && !s.isOut) return s;
    return e.activeEnemies.firstOrNull;
  }

  bool get _ready => !e.isFinished && _shown >= e.log.length;

  void _act(void Function() action) {
    if (e.isFinished) return;
    final hpBefore = e.player.hp;
    _shown = e.log.length;
    action();
    if (e.player.hp < hpBefore) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.lightImpact();
    }
    if (_settings.textSpeed == TextSpeed.instant) _shown = e.log.length;
    _afterLine();
  }

  void _afterLine() {
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Keep the log in view on short screens once the fight is under way.
      if (_pageScroll.hasClients && e.round > 1) {
        _pageScroll.jumpTo(_pageScroll.position.maxScrollExtent);
      }
      if (_logScroll.hasClients) {
        _logScroll.jumpTo(_logScroll.position.maxScrollExtent);
      }
      if (e.isFinished && _shown >= e.log.length && !_showResult) {
        Future<void>.delayed(const Duration(milliseconds: 450), () {
          if (mounted) setState(() => _showResult = true);
        });
      }
    });
  }

  void _skipLog() {
    if (_shown >= e.log.length) return;
    _shown = e.log.length;
    _afterLine();
  }

  @override
  void initState() {
    super.initState();
    // Ambush rounds may already have produced log lines or even a result.
    WidgetsBinding.instance.addPostFrameCallback((_) => _afterLine());
  }

  @override
  Widget build(BuildContext context) {
    final target = _target;
    // One kind of enemy: its art runs as a banner across the top. A mix of
    // kinds: each enemy card carries its own portrait instead.
    final kinds = {for (final x in e.enemies) x.def.id};
    final banner = kinds.length == 1 ? enemyArtPath(kinds.single) : null;
    Widget enemyBlock(EnemyCombatant enemy, {bool flat = false}) => _EnemyBlock(
      enemy: enemy,
      isTarget: identical(enemy, target),
      showDamage: _settings.showDamageNumbers,
      flat: flat,
      portrait: kinds.length > 1 ? enemyArtPath(enemy.def.id) : null,
      onTap: _ready && !enemy.isOut ? () => setState(() => _selected = enemy) : null,
    );
    return ColoredBox(
      color: AppColors.ink,
      child: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: _skipLog,
                  child: SingleChildScrollView(
                    controller: _pageScroll,
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      children: [
                        if (banner != null)
                          _ArtBanner(
                            path: banner,
                            focus: enemyArtFocus(kinds.single),
                            title: e.enemies.length == 1
                                ? null
                                : '${e.enemies.first.def.name} ×${e.enemies.length}',
                            child: e.enemies.length == 1 ? enemyBlock(e.enemies.single, flat: true) : null,
                          ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(12, banner == null ? 10 : 8, 12, 0),
                          child: Column(
                            children: [
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF3A0A0A),
                                  border: Border(left: BorderSide(color: AppColors.blood, width: 3)),
                                ),
                                child: TypewriterText(
                                  widget.fight.encounterText,
                                  style: AppText.body(14, color: AppColors.parchDark, italic: true),
                                  msPerChar: _settings.textSpeed.msPerChar,
                                ),
                              ),
                              const SizedBox(height: 10),
                              if (banner == null || e.enemies.length > 1)
                                for (final enemy in e.enemies)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 5),
                                    child: enemyBlock(enemy),
                                  ),
                              _roundDivider(),
                              _party(),
                              const SizedBox(height: 8),
                              _log(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _actions(context, target),
            ],
          ),
          if (_showResult && e.result != null) _result(e.result!),
        ],
      ),
    );
  }

  Widget _roundDivider() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        const Expanded(child: Divider(color: AppColors.inkLight)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'Round ${e.round}',
            style: AppText.display(11, color: AppColors.gold, spacing: 1.5),
          ),
        ),
        if (e.isPlayerStunned) const TagChip('STUNNED', color: AppColors.danger),
        const Expanded(child: Divider(color: AppColors.inkLight)),
      ],
    ),
  );

  Widget _party() {
    final cards = <Widget>[
      _PartyCard(
        combatant: e.player,
        border: AppColors.green,
        background: const Color(0xFF0A180A),
        nameColor: const Color(0xFFAAFFAA),
        role: '',
        showDamage: _settings.showDamageNumbers,
      ),
      for (final c in e.companions)
        _PartyCard(
          combatant: c,
          border: AppColors.gold,
          background: const Color(0xFF180D00),
          nameColor: AppColors.goldLight,
          role: c.archetype.name,
          showDamage: _settings.showDamageNumbers,
        ),
    ];
    return TileGrid(cards, columns: cards.length < 3 ? cards.length : 3);
  }

  Widget _log() => Container(
    width: double.infinity,
    height: 190,
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: const Color(0xFF0D0805),
      border: Border.all(color: const Color(0xFF2A1A0A)),
      borderRadius: BorderRadius.circular(2),
    ),
    child: ListView(
      controller: _logScroll,
      children: [
        if (e.log.isEmpty)
          Text(
            'The air grows heavy. Choose your action.',
            style: AppText.body(13, color: AppColors.mist, italic: true),
          ),
        for (var i = 0; i < e.log.length && i <= _shown; i++)
          if (i < _shown)
            Text(e.log[i].line, style: _logStyle(e.log[i]))
          else
            TypewriterText(
              e.log[i].line,
              key: ValueKey('log-$i'),
              style: _logStyle(e.log[i]),
              msPerChar: (_settings.textSpeed.msPerChar * 0.6).round(),
              onDone: () {
                if (_shown == i) {
                  _shown++;
                  _afterLine();
                }
              },
            ),
      ],
    ),
  );

  TextStyle _logStyle(CombatLogEntry l) => AppText.body(
    13,
    italic: true,
    bold: l.isCritical || l.kind == LogKind.effect,
    height: 1.35,
    color: switch (l.actorKind) {
      ActorKind.player => const Color(0xFF64B5F6),
      ActorKind.companion => const Color(0xFF8CE995),
      ActorKind.enemy => AppColors.danger,
      ActorKind.system => AppColors.goldLight,
    },
  );

  Widget _actions(BuildContext context, EnemyCombatant? target) {
    final items = e.usableItems;
    Widget tile(
      String label,
      String sub,
      IconData icon,
      VoidCallback onTap, {
      bool enabled = true,
      Color bg = AppColors.inkLight,
      required Color border,
    }) => ActionTile(
      label: label,
      sub: sub,
      icon: icon,
      background: bg,
      border: border,
      enabled: _ready && enabled,
      onTap: onTap,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: TileGrid([
        tile(
          'Attack',
          target?.name ?? '—',
          Icons.gavel,
          () => _act(() => e.attack(target!)),
          enabled: target != null,
          bg: AppColors.blood,
          border: AppColors.bloodLight,
        ),
        tile(
          'Defend',
          '−40% damage taken',
          Icons.shield,
          () => _act(e.defend),
          border: AppColors.green,
        ),
        tile(
          'Item',
          items.isEmpty ? 'No items' : 'Use consumable',
          Icons.science,
          () => _pickItem(context),
          enabled: items.isNotEmpty,
          border: AppColors.goldLight,
        ),
        tile(
          'Flee',
          e.canFlee ? '~${(e.fleeChance * 100).round()}% chance' : 'No escape',
          Icons.directions_run,
          () => _act(e.flee),
          enabled: e.canFlee,
          border: AppColors.mist,
        ),
        if (e.canNegotiate)
          tile(
            'Negotiate',
            'Talk your way out',
            Icons.handshake,
            () => _act(e.negotiate),
            border: AppColors.gold,
          ),
      ], columns: e.canNegotiate ? 3 : 4),
    );
  }

  Future<void> _pickItem(BuildContext context) async {
    final item = await _choose<ItemDefinition>(context, 'Use item', [
      for (final def in e.usableItems)
        (
          def,
          '${def.name} ×${e.itemsLeft(def.id)}',
          e.itemBlockedReason(def) ?? def.description,
          e.itemBlockedReason(def) == null,
        ),
    ]);
    if (item == null || !context.mounted) return;
    HealTarget target = const HealSelf();
    final heals = item.activeEffect?.healthRestore ?? 0;
    if (heals > 0 && e.companions.isNotEmpty) {
      final picked = await _choose<HealTarget>(context, 'Heal who?', [
        (const HealSelf(), 'Yourself', '${e.player.hp} / ${e.player.maxHp} HP', true),
        for (final c in e.companions)
          (
            HealCompanion(c.companionId),
            c.name,
            c.isDown ? 'Knocked out' : '${c.hp} / ${c.maxHp} HP',
            !c.isDown,
          ),
        (const HealParty(), 'Whole party', 'Everyone recovers $heals HP', true),
      ]);
      if (picked == null) return;
      target = picked;
    }
    if (mounted) _act(() => e.useItem(item, target));
  }

  Future<T?> _choose<T>(
    BuildContext context,
    String title,
    List<(T, String, String, bool)> options,
  ) => showModalBottomSheet<T>(
    context: context,
    backgroundColor: AppColors.ink,
    shape: const RoundedRectangleBorder(side: BorderSide(color: AppColors.gold)),
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            title.toUpperCase(),
            textAlign: TextAlign.center,
            style: AppText.display(18, color: AppColors.gold, bold: true, spacing: 2),
          ),
          const SizedBox(height: 12),
          for (final (value, name, sub, enabled) in options)
            Opacity(
              opacity: enabled ? 1 : 0.4,
              child: Card(
                color: const Color(0xFF22140A),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: Color(0xFF4E3629)),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: ListTile(
                  enabled: enabled,
                  onTap: () => Navigator.pop(context, value),
                  title: Text(
                    name,
                    style: AppText.display(14, color: AppColors.parchment, bold: true),
                  ),
                  subtitle: Text(
                    sub,
                    style: AppText.body(13, color: AppColors.parchDark, italic: true),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _result(CombatResult r) {
    final good = r.outcome == CombatOutcome.victory || r.outcome == CombatOutcome.negotiated;
    final (title, button) = switch (r.outcome) {
      CombatOutcome.victory => ('VICTORY', 'BACK TO THE ROAD'),
      CombatOutcome.negotiated => ('NEGOTIATED', 'MOVE ON'),
      CombatOutcome.fled => ('ESCAPED', 'REGROUP'),
      CombatOutcome.defeat => ('DEFEATED', 'CONTINUE'),
    };
    String signed(num v) => '${v > 0 ? '+' : '−'}${fmtNum(v.abs())}';
    final lines = [
      if (r.xpGained > 0) '+${r.xpGained} XP',
      if (r.goldGained != 0) '${signed(r.goldGained)} gold',
      if (r.foodGained != 0) '${signed(r.foodGained)} food',
      if (r.moraleDelta != 0) '${signed(r.moraleDelta)} morale',
      if (r.reputationDelta != 0) '${signed(r.reputationDelta)} reputation',
      if (r.healthDelta != 0) '${signed(r.healthDelta)} HP',
      for (final id in r.lootedItems) 'Found: ${GameData.instance.itemName(id)}',
      if (r.injuries.isNotEmpty) 'Injured: ${r.injuries.map(titleCase).join(', ')}',
    ];
    return Positioned.fill(
      child: ColoredBox(
        color: const Color(0xEE1A1208),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 360),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF2A1A0A),
                border: Border.all(color: AppColors.gold, width: 2),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(height: 3, color: good ? AppColors.gold : AppColors.blood),
                  const SizedBox(height: 14),
                  Text(
                    title,
                    style: AppText.display(
                      26,
                      bold: true,
                      spacing: 3,
                      color: good ? AppColors.goldLight : AppColors.danger,
                    ),
                  ),
                  const Divider(color: Color(0xFF3A2A0A), height: 24),
                  for (final l in lines)
                    Text(l, style: AppText.display(14, color: AppColors.parchment, height: 1.6)),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: good ? AppColors.gold : AppColors.blood,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: widget.controller.finishCombat,
                      child: Text(
                        button,
                        style: AppText.display(
                          12,
                          bold: true,
                          spacing: 1.5,
                          color: good ? AppColors.ink : AppColors.parchment,
                        ),
                      ),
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
}

/// Briefly shows "-12" / "+25" when hit points change.
class _HpChange extends StatefulWidget {
  const _HpChange({required this.hp, required this.enabled, required this.child});
  final int hp;
  final bool enabled;
  final Widget child;

  @override
  State<_HpChange> createState() => _HpChangeState();
}

class _HpChangeState extends State<_HpChange> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late int _last = widget.hp;
  int _delta = 0;

  @override
  void didUpdateWidget(_HpChange old) {
    super.didUpdateWidget(old);
    if (widget.hp != _last) {
      _delta = widget.hp - _last;
      _last = widget.hp;
      _a.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ShakeOnChange(
    trigger: _delta < 0 ? widget.hp : 'steady',
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        widget.child,
        if (widget.enabled && _delta != 0)
          Positioned(
            right: 10,
            top: 2,
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _a,
                builder: (_, child) => Opacity(
                  opacity: _a.isAnimating ? 1 - _a.value : 0,
                  child: Transform.translate(offset: Offset(0, -14 * _a.value), child: child),
                ),
                child: Text(
                  _delta > 0 ? '+$_delta' : '−${-_delta}',
                  style: AppText.display(
                    18,
                    bold: true,
                    color: _delta > 0 ? const Color(0xFF99FF99) : const Color(0xFFFF6060),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _EnemyBlock extends StatelessWidget {
  const _EnemyBlock({
    required this.enemy,
    required this.isTarget,
    required this.showDamage,
    required this.onTap,
    this.flat = false,
    this.portrait,
  });
  final EnemyCombatant enemy;
  final bool isTarget, showDamage;
  final VoidCallback? onTap;

  /// Drawn without its card, over the banner art (the fight's only enemy).
  final bool flat;

  /// Art shown beside the card in a mixed fight; tap it to see it whole.
  final String? portrait;

  @override
  Widget build(BuildContext context) {
    final suffix = enemy.isDown ? '  (defeated)' : (enemy.isFleeing ? '  (fled)' : '');
    final art = portrait;
    return _HpChange(
      hp: enemy.hp,
      enabled: showDamage,
      child: Opacity(
        opacity: enemy.isOut ? 0.4 : 1,
        child: Material(
          color: flat ? Colors.transparent : const Color(0xFF220D05),
          shape: flat
              ? null
              : RoundedRectangleBorder(
                  side: BorderSide(
                    color: isTarget ? AppColors.bloodLight : const Color(0xFF5A1A1A),
                    width: isTarget ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(flat ? 0 : 9),
              child: Row(
                children: [
                  if (art != null) ...[
                    GestureDetector(
                      key: ValueKey('portrait-${enemy.def.id}'),
                      onTap: () => _showArt(context, art, enemy.def.name),
                      child: Container(
                        decoration: BoxDecoration(border: Border.all(color: const Color(0xFF5A1A1A))),
                        child: Image.asset(
                          art,
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          alignment: enemyArtFocus(enemy.def.id),
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                  ],
                  Expanded(child: _details(context, suffix)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _details(BuildContext context, String suffix) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        children: [
          if (isTarget)
            const Padding(
              padding: EdgeInsets.only(right: 4),
              child: Icon(Icons.my_location, size: 14, color: AppColors.bloodLight),
            ),
          Expanded(
            child: Text(
              '${enemy.name}$suffix',
              style: AppText.display(14, color: _enemyRed, bold: true),
            ),
          ),
          for (final fx in enemy.effects)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: TagChip(titleCase(fx.id), color: AppColors.goldLight),
            ),
          GestureDetector(
            onTap: () => showToast(context, enemy.def.behavior.description),
            child: TagChip(enemy.def.behavior.label, color: AppColors.mistLight),
          ),
        ],
      ),
      const SizedBox(height: 6),
      Meter(
        enemy.hpRatio,
        color: AppColors.blood,
        height: 6,
        track: const Color(0xFF1A1A1A),
      ),
      const SizedBox(height: 3),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${enemy.hp} / ${enemy.maxHp}',
            style: AppText.display(10, color: AppColors.parchDeep),
          ),
          if (enemy.resistance > 0)
            Text(
              '${(enemy.resistance * 100).round()}% resist',
              style: AppText.display(9, color: const Color(0xFFAAAAFF)),
            ),
        ],
      ),
    ],
  );
}

/// The enemy art across the top of a one-kind fight, fading into the ink at
/// its lower edge, where [child] (the enemy's card) or [title] sits.
class _ArtBanner extends StatelessWidget {
  const _ArtBanner({required this.path, required this.focus, this.title, this.child});
  final String path;
  final Alignment focus;
  final String? title;
  final Widget? child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    key: const ValueKey('enemy-banner'),
    constraints: const BoxConstraints(maxHeight: 280),
    child: AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(path, fit: BoxFit.cover, alignment: focus),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 28, 12, 8),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x001A1208), Color(0xEB1A1208)],
                  stops: [0, 0.55],
                ),
              ),
              child:
                  child ??
                  Text(title ?? '', style: AppText.display(15, color: _enemyRed, bold: true)),
            ),
          ),
        ],
      ),
    ),
  );
}

/// The whole picture, for a portrait tapped in a mixed fight.
void _showArt(BuildContext context, String path, String name) => showDialog<void>(
  context: context,
  builder: (ctx) => Dialog(
    backgroundColor: AppColors.ink,
    insetPadding: const EdgeInsets.all(16),
    shape: const RoundedRectangleBorder(side: BorderSide(color: AppColors.blood)),
    child: GestureDetector(
      onTap: () => Navigator.of(ctx).pop(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(path, fit: BoxFit.contain),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text(name, style: AppText.display(15, color: _enemyRed, bold: true)),
          ),
        ],
      ),
    ),
  ),
);

class _PartyCard extends StatelessWidget {
  const _PartyCard({
    required this.combatant,
    required this.border,
    required this.background,
    required this.nameColor,
    required this.role,
    required this.showDamage,
  });
  final Combatant combatant;
  final Color border, background, nameColor;
  final String role;
  final bool showDamage;

  @override
  Widget build(BuildContext context) => _HpChange(
    hp: combatant.hp,
    enabled: showDamage,
    child: Opacity(
      opacity: combatant.isDown ? 0.4 : 1,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              combatant.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.display(12, color: nameColor, bold: true),
            ),
            if (role.isNotEmpty)
              Text(role, style: AppText.body(11, color: AppColors.mistLight, italic: true)),
            const SizedBox(height: 4),
            Meter(combatant.hpRatio, color: border, height: 6, track: const Color(0xFF1A1A1A)),
            const SizedBox(height: 3),
            Text(
              '${combatant.hp} / ${combatant.maxHp}',
              style: AppText.display(10, color: AppColors.parchDeep),
            ),
            if (combatant.effects.isNotEmpty)
              Wrap(
                spacing: 3,
                children: [
                  for (final fx in combatant.effects.take(3))
                    TagChip(titleCase(fx.id), color: AppColors.goldLight),
                ],
              ),
          ],
        ),
      ),
    ),
  );
}
