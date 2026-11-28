import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../engine/models.dart';
import '../theme.dart';

/// Reveals text character by character. Changing [text] restarts it; setting
/// [instant] completes it.
class TypewriterText extends StatefulWidget {
  const TypewriterText(
    this.text, {
    super.key,
    required this.style,
    this.msPerChar = 22,
    this.instant = false,
    this.onDone,
    this.textAlign,
  });

  final String text;
  final TextStyle style;
  final int msPerChar;
  final bool instant;
  final VoidCallback? onDone;
  final TextAlign? textAlign;

  @override
  State<TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<TypewriterText> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(vsync: this);
  bool _reported = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addStatusListener((s) {
      if (s == AnimationStatus.completed) _report();
    });
    _start();
  }

  @override
  void didUpdateWidget(TypewriterText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) {
      _reported = false;
      _start();
    } else if (widget.instant && !old.instant) {
      _complete();
    }
  }

  void _start() {
    if (widget.instant || widget.msPerChar == 0 || widget.text.isEmpty) {
      _complete();
      return;
    }
    _ctrl
      ..duration = Duration(milliseconds: widget.msPerChar * widget.text.length)
      ..forward(from: 0);
  }

  void _complete() {
    _ctrl.stop();
    _ctrl.value = 1;
    _report();
  }

  void _report() {
    if (_reported) return;
    _reported = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onDone?.call();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.text,
    excludeSemantics: true,
    child: AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) {
        final n = (widget.text.length * _ctrl.value).floor();
        // Untyped text is laid out transparently so nothing reflows.
        return Text.rich(
          TextSpan(
            children: [
              TextSpan(text: widget.text.substring(0, n)),
              TextSpan(
                text: widget.text.substring(n),
                style: const TextStyle(color: Colors.transparent),
              ),
            ],
          ),
          style: widget.style,
          textAlign: widget.textAlign,
        );
      },
    ),
  );
}

/// Shakes its child whenever [trigger] changes.
class ShakeOnChange extends StatefulWidget {
  const ShakeOnChange({
    super.key,
    required this.trigger,
    required this.child,
    this.onStart = false,
  });
  final Object trigger;
  final Widget child;
  final bool onStart;

  @override
  State<ShakeOnChange> createState() => _ShakeOnChangeState();
}

class _ShakeOnChangeState extends State<ShakeOnChange> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  static final _offset = TweenSequence<double>([
    for (final (a, b) in const [(0.0, -7.0), (-7.0, 7.0), (7.0, -5.0), (-5.0, 4.0), (4.0, 0.0)])
      TweenSequenceItem(
        tween: Tween(begin: a, end: b),
        weight: 1,
      ),
  ]);

  @override
  void initState() {
    super.initState();
    if (widget.onStart) _c.forward();
  }

  @override
  void didUpdateWidget(ShakeOnChange old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, child) =>
        Transform.translate(offset: Offset(_offset.evaluate(_c), 0), child: child),
    child: widget.child,
  );
}

/// Thin progress bar.
class Meter extends StatelessWidget {
  const Meter(this.value, {super.key, required this.color, this.height = 5, this.track});
  final double value;
  final Color color;
  final Color? track;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height / 2),
    child: LinearProgressIndicator(
      value: value.clamp(0.0, 1.0).toDouble(),
      minHeight: height,
      color: color,
      backgroundColor: track ?? AppColors.line,
    ),
  );
}

class StatMeter extends StatelessWidget {
  const StatMeter(this.label, this.value, {super.key, this.max = 100});
  final String label;
  final double value, max;

  @override
  Widget build(BuildContext context) {
    final pct = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0).toDouble();
    final color = AppColors.meter(pct);
    return Row(
      children: [
        Text(label.toUpperCase(), style: AppText.display(10, color: AppColors.mist, spacing: 1)),
        const SizedBox(width: 8),
        Expanded(child: Meter(pct, color: color, height: 4)),
        const SizedBox(width: 8),
        SizedBox(
          width: 28,
          child: Text(
            '${value.round()}',
            textAlign: TextAlign.right,
            style: AppText.display(12, color: color, bold: true),
          ),
        ),
      ],
    );
  }
}

/// Rectangular two-line button used on the road and in combat.
class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.label,
    this.sub,
    this.icon,
    required this.onTap,
    this.background = AppColors.ink,
    this.border = AppColors.inkBorder,
    this.foreground = AppColors.parchment,
    this.enabled = true,
    this.haptic = false,
  });

  final String label;
  final String? sub;
  final IconData? icon;
  final VoidCallback onTap;
  final Color background, border, foreground;
  final bool enabled, haptic;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: enabled ? 1 : 0.4,
    child: Material(
      color: background,
      elevation: enabled ? 3 : 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: border, width: 1.5),
        borderRadius: BorderRadius.circular(3),
      ),
      child: InkWell(
        onTap: enabled
            ? () {
                if (haptic) HapticFeedback.lightImpact();
                onTap();
              }
            : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) Icon(icon, size: 17, color: foreground),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppText.display(12, color: foreground, bold: true, spacing: 0.8),
                ),
                if (sub != null)
                  Text(
                    sub!,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      11,
                      color: foreground.withValues(alpha: 0.8),
                      italic: true,
                      height: 1.2,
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

/// Lays tiles out [columns] per row with equal widths.
class TileGrid extends StatelessWidget {
  const TileGrid(this.tiles, {super.key, this.columns = 3});
  final List<Widget> tiles;
  final int columns;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < tiles.length; i += columns)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = i; j < i + columns; j++) ...[
                  if (j > i) const SizedBox(width: 8),
                  Expanded(child: j < tiles.length ? tiles[j] : const SizedBox()),
                ],
              ],
            ),
          ),
        ),
    ],
  );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.label, {super.key, this.sub, this.labelColor = AppColors.mist});
  final String label;
  final String? sub;
  final Color labelColor;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.only(bottom: 8),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.line)),
    ),
    child: Column(
      children: [
        Text(label.toUpperCase(), style: AppText.display(11, color: labelColor, spacing: 2)),
        if (sub != null) Text(sub!, style: AppText.body(12, italic: true, height: 1.3)),
      ],
    ),
  );
}

class ParchmentCard extends StatelessWidget {
  const ParchmentCard({super.key, required this.child, this.padding = 14});
  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Material(
      color: AppColors.parchDark,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.parchDeep),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Padding(padding: EdgeInsets.all(padding), child: child),
    ),
  );
}

class TagChip extends StatelessWidget {
  const TagChip(this.label, {super.key, required this.color, this.background, this.border});
  final String label;
  final Color color;
  final Color? background, border;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: background ?? color.withValues(alpha: 0.15),
      border: Border.all(color: border ?? color.withValues(alpha: 0.6)),
      borderRadius: BorderRadius.circular(2),
    ),
    child: Text(label, style: AppText.display(9, color: color, spacing: 0.5)),
  );
}

/// Dark title bar for full-screen sheets.
class SheetHeader extends StatelessWidget {
  const SheetHeader(this.title, {super.key, this.kicker});
  final String title;
  final String? kicker;

  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.ink,
    child: SafeArea(
      bottom: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 8, 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.gold, width: 2)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (kicker != null)
                    Text(kicker!, style: AppText.display(10, color: AppColors.gold, spacing: 1.5)),
                  Text(
                    title.toUpperCase(),
                    style: AppText.display(
                      16,
                      color: AppColors.parchment,
                      bold: true,
                      spacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'CLOSE',
                style: AppText.display(12, color: AppColors.mistLight, spacing: 1),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Pushes a full-screen parchment page.
Future<void> openSheet(BuildContext context, Widget page) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => page));

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirm = 'Confirm',
  bool destructive = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.parchment,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: AppColors.gold, width: 2),
          borderRadius: BorderRadius.circular(3),
        ),
        title: Text(title, style: AppText.display(16, bold: true)),
        content: Text(message, style: AppText.body(15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: AppText.display(12, color: AppColors.mist)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              confirm,
              style: AppText.display(
                12,
                bold: true,
                color: destructive ? AppColors.blood : AppColors.gold,
              ),
            ),
          ),
        ],
      ),
    ) ??
    false;

/// "+3 FOOD"-style change chips.
class DeltaChips extends StatelessWidget {
  const DeltaChips(this.record, {super.key});
  final TurnRecord record;

  @override
  Widget build(BuildContext context) {
    Widget? chip(num v, String label) {
      if (v.abs() < 0.1) return null;
      final good = v > 0;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: good ? const Color(0xFFE6F4EA) : const Color(0xFFFCE8E6),
          border: Border.all(color: good ? const Color(0xFFA3D7B1) : const Color(0xFFF1B2AC)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          '${good ? '+' : ''}${fmtNum(double.parse(v.toStringAsFixed(1)))} ${label.toUpperCase()}',
          style: AppText.display(
            10,
            bold: true,
            color: good ? const Color(0xFF2A5A3A) : AppColors.blood,
          ),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        ?chip(record.netFood, 'food'),
        ?chip(record.netGold, 'gold'),
        ?chip(record.netHealth, 'health'),
        ?chip(record.netMorale, 'morale'),
      ],
    );
  }
}
