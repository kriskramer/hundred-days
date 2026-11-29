import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/game_data.dart';
import '../../engine/balance.dart';
import '../../engine/inventory.dart';
import '../../engine/models.dart';
import '../../engine/turn_engine.dart';
import '../../state/game_controller.dart';
import '../scope.dart';
import '../theme.dart';
import '../widgets/common.dart';

// Flavour only, so it stays outside the seeded game RNG.
final _flavour = math.Random();
String _pick(List<String> list) => list[_flavour.nextInt(list.length)];

/// A faint interior sketch (`assets/images/backgrounds/<name>_interior.jpg`)
/// drawn behind [child], like the road screen's location backdrops.
Widget _interior(String name, double opacity, Widget child) => Stack(
  children: [
    Positioned.fill(
      key: ValueKey('interior-$name'),
      child: IgnorePointer(
        child: Opacity(
          opacity: opacity,
          child: Image.asset('assets/images/backgrounds/${name}_interior.jpg', fit: BoxFit.cover),
        ),
      ),
    ),
    child,
  ],
);

const _greetings = [
  'nods as you enter, hands folded on the counter',
  "looks up from their ledger with a merchant's eye",
  'greets you with a practiced smile',
  'sizes you up with a glance and waits',
  'is arranging stock but turns to face you',
];
const _buyLines = [
  '“A fine choice.”',
  "“You won't regret it.”",
  '“Excellent taste.”',
  '“A wise investment.”',
  '“Good eye, that one.”',
];
const _sellLines = [
  '“Fair enough.”',
  '“I can use this.”',
  '“That will do nicely.”',
  '“Always happy to buy.”',
];

class MerchantScreen extends StatefulWidget {
  const MerchantScreen({super.key, required this.controller});
  final GameController controller;

  @override
  State<MerchantScreen> createState() => _MerchantScreenState();
}

class _MerchantScreenState extends State<MerchantScreen> {
  bool _selling = false;
  final _lines = <String>[];
  final _scroll = ScrollController();

  GameController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    final m = Shops.at(c.game);
    if (m != null) {
      _lines.add(
        'You enter ${m.name}. The merchant ${_pick(_greetings)}. “What can I do for you?”',
      );
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _say(String line, List<String> reactions) {
    setState(() => _lines.addAll([line, 'The merchant: ${_pick(reactions)}']));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  void _buy(String id) {
    final reason = c.buy(id, (line) => _say(line, _buyLines));
    if (reason != null) showToast(context, reason);
  }

  Future<void> _sell(ItemDefinition def) async {
    final equipped = Inventory.isEquipped(c.game, def.id) && Inventory.count(c.game, def.id) == 1;
    if (equipped && c.settings.confirmActions) {
      final ok = await confirmDialog(
        context,
        title: 'Sell ${def.name}?',
        message: 'You are wearing this. Sell it for ${def.salePrice} gold?',
        confirm: 'Sell',
      );
      if (!ok || !mounted) return;
    }
    final reason = c.sell(def.id, (line) => _say(line, _sellLines));
    if (reason != null) showToast(context, reason);
  }

  @override
  Widget build(BuildContext context) {
    final g = c.game;
    final m = Shops.at(g);
    final talk = c.shopDialogue;
    final sellable = [
      for (final item in g.items)
        if (GameData.instance.item(item.definitionId) case final ItemDefinition def)
          if (def.isSellable) (item, def),
    ];
    return ColoredBox(
      color: AppColors.ink,
      child: _interior(
        'shop',
        0.2,
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m?.isRoaming == true ? 'ROAMING MERCHANT' : 'MERCHANT',
                          style: AppText.display(10, color: AppColors.gold, bold: true, spacing: 2),
                        ),
                        Text(
                          m?.name ?? 'Merchant',
                          style: AppText.display(20, color: AppColors.parchment),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('GOLD', style: AppText.display(9, color: AppColors.mistLight, spacing: 1)),
                      Text(
                        '${g.gold}',
                        style: AppText.display(20, color: AppColors.goldLight, bold: true),
                      ),
                    ],
                  ),
                  IconButton(
                    tooltip: 'Leave shop',
                    onPressed: c.backToRoad,
                    icon: const Icon(Icons.close, color: AppColors.parchment),
                  ),
                ],
              ),
            ),
            if (Shops.hasDiscount(g))
              Container(
                width: double.infinity,
                color: AppColors.inkLight,
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  "Merchant's Ring — prices reduced 20%",
                  textAlign: TextAlign.center,
                  style: AppText.body(13, color: AppColors.gold, italic: true),
                ),
              ),
            Container(
              width: double.infinity,
              height: 92,
              color: const Color(0x12F5EAD6),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: ListView(
                controller: _scroll,
                children: [
                  for (final l in _lines)
                    Text(l, style: AppText.body(14, color: const Color(0xFFD4C5A0), italic: true)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  _tab('BUY', !_selling, () => setState(() => _selling = false)),
                  const SizedBox(width: 8),
                  _tab('SELL', _selling, () => setState(() => _selling = true)),
                  if (talk != null) ...[
                    const SizedBox(width: 8),
                    _tab('TALK', false, () => c.openSceneDialogue(talk)),
                  ],
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                children: _selling
                    ? [
                        if (sellable.isEmpty) _empty('You have nothing worth selling.'),
                        for (final (item, def) in sellable)
                          _row(
                            def,
                            '${def.salePrice} gold',
                            'SELL',
                            () => _sell(def),
                            suffix: [
                              if (item.quantity > 1) '×${item.quantity}',
                              if (item.isEquipped) 'equipped',
                            ].join(' · '),
                          ),
                      ]
                    : [
                        for (final o in Shops.offers(g))
                          _row(
                            o.def,
                            '${o.price} gold',
                            o.remaining == 0
                                ? 'SOLD OUT'
                                : g.gold < o.price
                                ? 'NO GOLD'
                                : 'BUY',
                            o.remaining > 0 && g.gold >= o.price ? () => _buy(o.def.id) : null,
                            suffix: '${o.remaining} left',
                          ),
                      ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _empty(String text) => Padding(
    padding: const EdgeInsets.only(top: 56),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: AppText.body(15, color: AppColors.mistLight, italic: true),
    ),
  );

  Widget _tab(String label, bool active, VoidCallback onTap) => Expanded(
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: active ? AppColors.gold : null,
        side: BorderSide(color: active ? AppColors.gold : AppColors.parchDeep),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      ),
      onPressed: onTap,
      child: Text(
        label,
        style: AppText.display(12, color: active ? AppColors.ink : AppColors.mistLight, spacing: 1),
      ),
    ),
  );

  Widget _row(
    ItemDefinition def,
    String price,
    String action,
    VoidCallback? onTap, {
    String suffix = '',
  }) {
    final rarity = Color(def.rarity.color);
    final effects = [...?def.passiveEffect?.describe(), ...?def.activeEffect?.describe()];
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        // Slightly see-through so the shop sketch shows behind the stock.
        color: AppColors.inkLight.withValues(alpha: 0.85),
        border: Border.all(color: AppColors.parchDeep),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: rarity, width: 4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(AppColors.category(def.category), size: 16, color: AppColors.parchDeep),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(def.name, style: AppText.display(14, color: AppColors.parchment)),
                ),
                Text(
                  def.rarity.name.toUpperCase(),
                  style: AppText.display(9, color: Color.lerp(rarity, Colors.white, 0.35)!),
                ),
              ],
            ),
            Text(def.description, style: AppText.body(13, color: AppColors.mistLight)),
            if (effects.isNotEmpty)
              Text(effects.join(' · '), style: AppText.body(13, color: AppColors.parchDeep)),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(price, style: AppText.display(13, color: AppColors.goldLight, bold: true)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(suffix, style: AppText.display(10, color: AppColors.mistLight)),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.blood,
                    disabledBackgroundColor: const Color(0x33D4B880),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
                  ),
                  onPressed: onTap,
                  child: Text(
                    action,
                    style: AppText.display(
                      11,
                      spacing: 1,
                      color: onTap == null ? AppColors.mistLight : AppColors.parchment,
                    ),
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

class InnScreen extends StatelessWidget {
  const InnScreen({super.key, required this.controller});
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final canRest = c.game.gold >= GameBalance.innGoldCost;
    final talk = c.innDialogue;
    Widget card(String title, String sub, VoidCallback? onTap, {String? hint}) => Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: Card(
        color: AppColors.parchDark,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: AppColors.parchDeep),
          borderRadius: BorderRadius.circular(3),
        ),
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          title: Text(title, style: AppText.display(15, bold: true, spacing: 1)),
          subtitle: Text(
            hint == null ? sub : '$sub\n$hint',
            style: AppText.body(14, color: AppColors.mist, italic: true),
          ),
        ),
      ),
    );
    return ColoredBox(
      color: AppColors.parchment,
      child: _interior(
        'inn',
        0.22,
        ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'THE INN',
                        style: AppText.display(10, color: AppColors.mistDark, spacing: 1.5),
                      ),
                      Text(
                        GameData.instance.location(c.game.locationId).name,
                        style: AppText.display(18, bold: true),
                      ),
                      Text(
                        'Warm beds and cold ale await weary travelers.',
                        style: AppText.body(14, color: AppColors.mistDark, italic: true),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Back to the road',
                  onPressed: c.backToRoad,
                  icon: const Icon(Icons.close, color: AppColors.ink),
                ),
              ],
            ),
            const SizedBox(height: 16),
            card(
              'REST',
              '+25 HP · +15 morale · ${GameBalance.innGoldCost} gold · ½ food · one day. You may hear a rumor.',
              canRest ? () => c.submit(const TurnAction.rest(atInn: true)) : null,
              hint: canRest ? null : 'You need at least ${GameBalance.innGoldCost} gold.',
            ),
            if (talk != null)
              card(
                'TAVERN TALK',
                'Listen to talk from the common room',
                () => c.openSceneDialogue(talk),
              ),
          ],
        ),
      ),
    );
  }
}
