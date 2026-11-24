import 'dart:math' as math;

import '../data/game_data.dart';
import 'balance.dart';
import 'models.dart';

/// Inventory rules. Functions mutate [GameState] directly and return null on
/// success or a player-facing reason on failure.
abstract final class Inventory {
  static ItemDefinition? _def(String id) => GameData.instance.item(id);

  static int count(GameState g, String itemId) =>
      g.items.where((i) => i.definitionId == itemId).fold(0, (sum, i) => sum + i.quantity);

  static bool isEquipped(GameState g, String itemId) => g.equipped.containsValue(itemId);

  static String? add(GameState g, String itemId) {
    final def = _def(itemId);
    if (def == null) return 'Unknown item';
    for (final item in g.items) {
      if (item.definitionId == itemId && item.quantity < def.maxStack) {
        item.quantity++;
        return null;
      }
    }
    if (g.items.length >= g.maxSlots) return 'Inventory is full';
    g.items.add(InventoryItem(itemId));
    _refreshSlots(g);
    return null;
  }

  static String? remove(GameState g, String itemId, [int qty = 1]) {
    if (count(g, itemId) < qty) return 'Item not in inventory';
    var left = qty;
    // Unequipped copies go first.
    for (final equippedPass in [false, true]) {
      for (final item in g.items) {
        if (left == 0) break;
        if (item.definitionId != itemId || item.isEquipped != equippedPass) continue;
        final take = math.min(item.quantity, left);
        item.quantity -= take;
        left -= take;
      }
    }
    g.items.removeWhere((i) => i.quantity <= 0);
    g.equipped.removeWhere(
      (_, id) => id == itemId && !g.items.any((i) => i.definitionId == itemId && i.isEquipped),
    );
    _refreshSlots(g);
    return null;
  }

  static void _refreshSlots(GameState g) {
    g.maxSlots = count(g, 'travelers_pack') > 0
        ? GameBalance.packInventorySlots
        : GameBalance.baseInventorySlots;
  }

  static String? equip(GameState g, String itemId) {
    final def = _def(itemId);
    if (def == null || !def.isEquippable) return 'Item cannot be equipped';
    final idx = g.items.indexWhere((i) => i.definitionId == itemId);
    if (idx < 0) return 'Item not in inventory';
    final current = g.equipped[def.slot];
    for (final item in g.items) {
      if (item.definitionId == current || item.definitionId == itemId) item.isEquipped = false;
    }
    g.items[idx].isEquipped = true;
    g.equipped[def.slot] = itemId;
    return null;
  }

  static String? unequip(GameState g, String itemId) {
    for (final item in g.items) {
      if (item.definitionId == itemId) item.isEquipped = false;
    }
    g.equipped.removeWhere((_, id) => id == itemId);
    return null;
  }

  static ItemPassiveEffect bonuses(GameState g) => ItemPassiveEffect.sum([
    for (final id in g.equipped.values)
      if (_def(id)?.passiveEffect case final ItemPassiveEffect fx) fx,
  ]);

  /// Why an item can't be used outside combat, or null when it can.
  static String? roadUseBlocked(ItemDefinition def) {
    if (!def.isConsumable) return 'Item must be equipped, not used';
    if (!def.usableOnRoad) return 'Can only be used in combat.';
    return null;
  }

  static String? useOnRoad(GameState g, String itemId) {
    final def = _def(itemId);
    if (def == null) return 'Unknown item';
    final blocked = roadUseBlocked(def);
    if (blocked != null) return blocked;
    final reason = remove(g, itemId);
    if (reason != null) return reason;
    final fx = def.activeEffect;
    if (fx == null) return null;
    g.changeFood(fx.foodRestore);
    g.changeHealth(fx.healthRestore);
    if (fx.moraleRestore != 0) g.changeMorale(fx.moraleRestore);
    if (fx.clearsStatusEffect != null) {
      g.statusEffects.removeWhere((e) => e.id == fx.clearsStatusEffect);
    }
    if (fx.grantsStatusEffect != null) {
      g.addStatus(fx.grantsStatusEffect!, fx.statusDurationTurns);
    }
    return null;
  }

  static String? sell(GameState g, String itemId) {
    final def = _def(itemId);
    if (def == null || !def.isSellable) return 'Item cannot be sold';
    final reason = remove(g, itemId);
    if (reason != null) return reason;
    g.gold += def.salePrice;
    return null;
  }
}

class Merchant {
  Merchant(this.name, this.locationId, this.stock, {required this.isRoaming});
  final String name;
  final int locationId;
  final List<ShopStockEntry> stock;
  final bool isRoaming;
}

class ShopOffer {
  ShopOffer(this.def, this.price, this.remaining);
  final ItemDefinition def;
  final int price, remaining;
}

/// Shop rules: permanent shops first, then this run's roaming merchants.
abstract final class Shops {
  static Merchant? at(GameState g, [int? locationId]) {
    final loc = locationId ?? g.locationId;
    final shop = GameData.instance.shopAt(loc);
    if (shop != null) return Merchant(shop.merchantName, loc, shop.stock, isRoaming: false);
    final roaming = g.runLayout.merchantAt(loc);
    if (roaming == null) return null;
    return Merchant(roaming.merchantName, loc, roaming.stock, isRoaming: true);
  }

  static bool hasDiscount(GameState g) => Inventory.isEquipped(g, 'merchants_ring');

  static int price(GameState g, ItemDefinition def) =>
      ((def.shopPrice ?? 0) *
              GameData.instance.difficulty(g.difficulty).shopPrice *
              (hasDiscount(g) ? GameBalance.merchantRingDiscount : 1.0))
          .floor();

  static String _key(int loc, String itemId) => '$loc:$itemId';

  static List<ShopOffer> offers(GameState g) {
    final m = at(g);
    if (m == null) return const [];
    return [
      for (final s in m.stock)
        if (GameData.instance.item(s.itemId) case final ItemDefinition def)
          if ((def.shopPrice ?? 0) > 0)
            ShopOffer(
              def,
              price(g, def),
              math.max(0, s.maxQuantity - (g.shopPurchases[_key(m.locationId, s.itemId)] ?? 0)),
            ),
    ];
  }

  static String? buy(
    GameState g,
    String itemId, {
    void Function(int goldSpent, bool autoEquipped)? onBought,
  }) {
    final m = at(g);
    if (m == null) return 'No merchant is trading here.';
    ShopOffer? offer;
    for (final o in offers(g)) {
      if (o.def.id == itemId) offer = o;
    }
    if (offer == null) return '${m.name} is not selling that item.';
    if (offer.remaining <= 0) return 'Sold out.';
    if (g.gold < offer.price) return 'Need ${offer.price} gold';
    final reason = Inventory.add(g, itemId);
    if (reason != null) return reason;
    g.gold -= offer.price;
    final key = _key(m.locationId, itemId);
    g.shopPurchases[key] = (g.shopPurchases[key] ?? 0) + 1;
    var autoEquipped = false;
    if (offer.def.isEquippable && !g.equipped.containsKey(offer.def.slot)) {
      autoEquipped = Inventory.equip(g, itemId) == null;
    }
    onBought?.call(offer.price, autoEquipped);
    return null;
  }
}
