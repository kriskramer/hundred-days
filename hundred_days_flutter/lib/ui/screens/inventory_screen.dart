import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/game_data.dart';
import '../../engine/inventory.dart';
import '../../engine/models.dart';
import '../../state/game_controller.dart';
import '../scope.dart';
import '../theme.dart';
import '../widgets/common.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key, required this.controller});
  final GameController controller;

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  int _tab = 0;
  String? _selected;

  GameController get c => widget.controller;
  GameState get g => c.game;
  ItemDefinition? _def(String id) => GameData.instance.item(id);

  void _do(String? Function(GameState g) change, String success, {bool clear = false}) {
    final reason = c.mutate(change);
    if (reason == null) {
      HapticFeedback.lightImpact();
      if (clear && _selected != null && Inventory.count(g, _selected!) == 0) {
        setState(() => _selected = null);
      }
    }
    showToast(context, reason ?? success);
  }

  Future<void> _confirmed(
    String title,
    String message,
    String confirm,
    VoidCallback action, {
    bool destructive = false,
    bool always = false,
  }) async {
    if (c.settings.confirmActions || always) {
      final ok = await confirmDialog(
        context,
        title: title,
        message: message,
        confirm: confirm,
        destructive: destructive,
      );
      if (!ok || !mounted) return;
    }
    action();
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected == null ? null : _def(_selected!);
    return ColoredBox(
      color: AppColors.parchment,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(child: Text('Pack', style: AppText.display(18, bold: true, spacing: 1))),
                Text(
                  '${g.items.length} / ${g.maxSlots} slots',
                  style: AppText.body(13, color: AppColors.mist, italic: true),
                ),
              ],
            ),
          ),
          Row(
            children: [
              for (final (i, label) in const ['All Items', 'Equipped', 'Bonuses'].indexed)
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _tab = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: _tab == i ? AppColors.gold : AppColors.parchDeep,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: AppText.display(
                          11,
                          color: _tab == i ? AppColors.ink : AppColors.mist,
                          spacing: 0.8,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Expanded(
            child: switch (_tab) {
              0 => _grid(),
              1 => _equipped(),
              _ => _bonuses(),
            },
          ),
          if (selected != null && _tab != 2 && Inventory.count(g, selected.id) > 0)
            _detail(selected),
        ],
      ),
    );
  }

  Widget _grid() => GridView.count(
    crossAxisCount: 4,
    padding: const EdgeInsets.all(14),
    mainAxisSpacing: 7,
    crossAxisSpacing: 7,
    children: [
      for (final item in g.items)
        if (_def(item.definitionId) case final ItemDefinition def) _slot(item, def),
      for (var i = g.items.length; i < g.maxSlots; i++)
        Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.parchDeep.withValues(alpha: 0.5)),
            borderRadius: BorderRadius.circular(3),
          ),
          child: const Text('+', style: TextStyle(color: AppColors.parchDeep, fontSize: 20)),
        ),
    ],
  );

  Widget _slot(InventoryItem item, ItemDefinition def) {
    final rarity = Color(def.rarity.color);
    final active = _selected == def.id;
    return InkWell(
      onTap: () => setState(() => _selected = active ? null : def.id),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFF5E8C0) : AppColors.parchDark,
          border: Border.all(
            color: active
                ? rarity
                : item.isEquipped
                ? AppColors.gold
                : AppColors.parchDeep,
            width: active ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(AppColors.category(def.category), size: 22, color: rarity),
                  Text(
                    def.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppText.display(9, spacing: 0, height: 1.2),
                  ),
                ],
              ),
            ),
            if (item.quantity > 1)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  color: AppColors.ink,
                  child: Text(
                    '×${item.quantity}',
                    style: AppText.display(9, color: AppColors.parchment),
                  ),
                ),
              ),
            if (item.isEquipped)
              const Positioned(
                left: 1,
                bottom: 1,
                child: CircleAvatar(radius: 3.5, backgroundColor: AppColors.gold),
              ),
          ],
        ),
      ),
    );
  }

  Widget _equipped() => ListView(
    padding: const EdgeInsets.all(14),
    children: [
      for (final slot in ItemSlot.values.where((s) => s != ItemSlot.none))
        _equippedRow(slot, _def(g.equipped[slot] ?? '')),
    ],
  );

  Widget _equippedRow(ItemSlot slot, ItemDefinition? def) => Opacity(
    opacity: def == null ? 0.5 : 1,
    child: Card(
      color: def != null && _selected == def.id ? const Color(0xFFF5E8C0) : AppColors.parchDark,
      margin: const EdgeInsets.only(bottom: 6),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.parchDeep),
        borderRadius: BorderRadius.circular(2),
      ),
      child: ListTile(
        onTap: def == null ? null : () => setState(() => _selected = def.id),
        leading: SizedBox(
          width: 56,
          child: Text(slot.label, style: AppText.display(11, color: AppColors.mist)),
        ),
        title: Text(
          def == null ? '— empty —' : def.name,
          style: def == null
              ? AppText.body(13, color: AppColors.mist, italic: true)
              : AppText.display(13, color: Color(def.rarity.color)),
        ),
      ),
    ),
  );

  Widget _bonuses() {
    final lines = Inventory.bonuses(g).describe();
    final s = g.stats;
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        ParchmentCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('EQUIPMENT BONUSES', style: AppText.display(10, color: AppColors.mist)),
              const Divider(color: AppColors.parchDeep),
              if (lines.isEmpty)
                Text(
                  'No bonuses active. Equip items to see their effects.',
                  style: AppText.body(14, color: AppColors.mist, italic: true),
                ),
              for (final l in lines) Text('• $l', style: AppText.body(15)),
              const SizedBox(height: 12),
              Text('BASE STATS', style: AppText.display(10, color: AppColors.mist)),
              const Divider(color: AppColors.parchDeep),
              for (final (label, v) in [
                ('Attack', s.attack),
                ('Defense', s.defense),
                ('Speed', s.speed),
                ('Perception', s.perception),
                ('Leadership', s.leadership),
                ('Luck', s.luck),
                ('Stealing', s.stealing),
              ])
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(label, style: AppText.display(12)),
                    Text('$v', style: AppText.display(12, bold: true)),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detail(ItemDefinition def) {
    final equipped = Inventory.isEquipped(g, def.id);
    final rarity = Color(def.rarity.color);
    final blocked = def.isConsumable ? Inventory.roadUseBlocked(def) : null;
    final effects = [
      ...?def.passiveEffect?.describe(),
      for (final l in def.activeEffect?.describe() ?? const <String>[]) 'On use: $l',
    ];
    Widget button(String label, Color bg, VoidCallback onTap) => FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      ),
      onPressed: onTap,
      child: Text(
        label,
        style: AppText.display(
          11,
          color: bg == AppColors.gold ? AppColors.ink : AppColors.parchment,
          spacing: 1,
        ),
      ),
    );
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.42),
      decoration: const BoxDecoration(
        color: AppColors.parchDark,
        border: Border(top: BorderSide(color: AppColors.gold, width: 2)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(def.name, style: AppText.display(16, bold: true))),
                TagChip(
                  def.rarity.name.toUpperCase(),
                  color: rarity,
                  background: Color(def.rarity.background),
                  border: rarity,
                ),
              ],
            ),
            Text(
              titleCase(def.category.id) +
                  (def.slot == ItemSlot.none ? '' : ' · ${def.slot.label}'),
              style: AppText.body(12, color: AppColors.mist, italic: true),
            ),
            const SizedBox(height: 4),
            Text(def.description, style: AppText.body(14)),
            for (final l in effects) Text('• $l', style: AppText.body(14, bold: true)),
            if (blocked != null)
              Text(blocked, style: AppText.body(13, color: AppColors.blood, italic: true)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                if (def.isEquippable && !equipped)
                  button(
                    'EQUIP',
                    AppColors.gold,
                    () => _do((g) => Inventory.equip(g, def.id), '${def.name} equipped.'),
                  ),
                if (def.isEquippable && equipped)
                  button(
                    'UNEQUIP',
                    AppColors.inkLight,
                    () => _do((g) => Inventory.unequip(g, def.id), '${def.name} unequipped.'),
                  ),
                if (def.isConsumable && blocked == null)
                  button(
                    'USE',
                    AppColors.blood,
                    () => _confirmed(
                      'Use ${def.name}?',
                      def.activeEffect?.describe().join('\n') ?? def.description,
                      'Use',
                      () => _do(
                        (g) => Inventory.useOnRoad(g, def.id),
                        '${def.name} used.',
                        clear: true,
                      ),
                    ),
                  ),
                if (def.isSellable)
                  button(
                    'SELL +${def.salePrice}',
                    AppColors.inkLight,
                    () => _confirmed(
                      'Sell ${def.name}?',
                      'Sell for ${def.salePrice} gold?',
                      'Sell',
                      () => _do(
                        (g) => Inventory.sell(g, def.id),
                        'Sold for ${def.salePrice} gold.',
                        clear: true,
                      ),
                    ),
                  )
                else
                  button(
                    'DROP',
                    AppColors.inkLight,
                    () => _confirmed(
                      'Drop ${def.name}?',
                      'This cannot be undone.',
                      'Drop',
                      () => _do((g) => Inventory.remove(g, def.id), 'Item dropped.', clear: true),
                      destructive: true,
                      always: true,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
