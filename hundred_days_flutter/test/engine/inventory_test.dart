import 'package:flutter_test/flutter_test.dart';
import 'package:hundred_days/data/game_data.dart';
import 'package:hundred_days/engine/balance.dart';
import 'package:hundred_days/engine/inventory.dart';
import 'package:hundred_days/engine/models.dart';

import '../helpers/test_game.dart';

void main() {
  late GameData d;
  setUpAll(() async => d = await loadData());

  group('Inventory basics', () {
    test('new game starts with an empty pack and 8 slots', () {
      final g = newGame(1);
      expect(g.items, isEmpty);
      expect(g.maxSlots, GameBalance.baseInventorySlots);
      expect(g.gold, d.startGold);
      expect(g.food, d.startFood);
    });

    test('stackable items stack up to maxStack then spill into a new slot', () {
      final g = newGame(1);
      final max = d.item('dried_rations')!.maxStack;
      giveItem(g, 'dried_rations', max + 1);
      expect(g.items.length, 2);
      expect(g.items[0].quantity, max);
      expect(g.items[1].quantity, 1);
      expect(Inventory.count(g, 'dried_rations'), max + 1);
    });

    test('unknown item is rejected without side effects', () {
      final g = newGame(1);
      expect(Inventory.add(g, 'no_such_item'), 'Unknown item');
      expect(g.items, isEmpty);
    });

    test('a full pack refuses a new slot but still accepts stack top-ups', () {
      final g = newGame(1);
      giveItem(g, 'dried_rations'); // 1 slot, room to stack
      for (final id in [
        'travelers_blade',
        'hunters_bow',
        'silver_blade',
        'leather_armor',
        'chainmail',
        'warm_cloak',
        'scout_kit',
      ]) {
        giveItem(g, id);
      }
      expect(g.items.length, GameBalance.baseInventorySlots);
      expect(Inventory.add(g, 'lucky_coin'), 'Inventory is full');
      expect(Inventory.add(g, 'dried_rations'), isNull);
      expect(Inventory.count(g, 'dried_rations'), 2);
    });

    test('remove takes unequipped copies first and reports missing items', () {
      final g = newGame(1);
      giveItem(g, 'travelers_blade', 2);
      expect(Inventory.equip(g, 'travelers_blade'), isNull);
      expect(g.items.where((i) => i.isEquipped).length, 1);
      expect(Inventory.remove(g, 'travelers_blade'), isNull);
      // The equipped copy survives, and the slot is still equipped.
      expect(g.items.length, 1);
      expect(g.items.single.isEquipped, isTrue);
      expect(g.equipped[ItemSlot.hand], 'travelers_blade');
      expect(Inventory.remove(g, 'travelers_blade', 2), 'Item not in inventory');
      expect(g.items.length, 1, reason: 'failed removal must not change anything');
    });

    test('removing the last equipped copy clears the equipment slot', () {
      final g = newGame(1);
      giveItem(g, 'leather_armor');
      Inventory.equip(g, 'leather_armor');
      expect(Inventory.isEquipped(g, 'leather_armor'), isTrue);
      Inventory.remove(g, 'leather_armor');
      expect(g.equipped, isEmpty);
      expect(Inventory.bonuses(g).defenseBonus, 0);
    });
  });

  group('Equipment', () {
    test('equip swaps within a slot and sums bonuses across slots', () {
      final g = newGame(1);
      giveItem(g, 'travelers_blade');
      giveItem(g, 'hunters_bow');
      giveItem(g, 'leather_armor');
      Inventory.equip(g, 'travelers_blade');
      Inventory.equip(g, 'leather_armor');
      expect(Inventory.bonuses(g).attackBonus, 4);
      expect(Inventory.bonuses(g).defenseBonus, 4);
      Inventory.equip(g, 'hunters_bow');
      expect(g.equipped[ItemSlot.hand], 'hunters_bow');
      expect(g.items.firstWhere((i) => i.definitionId == 'travelers_blade').isEquipped, isFalse);
      expect(Inventory.bonuses(g).attackBonus, 3);
      expect(Inventory.bonuses(g).foragingBonus, 2);
      expect(Inventory.bonuses(g).defenseBonus, 4);
    });

    test('unequip removes the bonus but keeps the item', () {
      final g = newGame(1);
      giveItem(g, 'silver_blade');
      Inventory.equip(g, 'silver_blade');
      Inventory.unequip(g, 'silver_blade');
      expect(Inventory.count(g, 'silver_blade'), 1);
      expect(Inventory.bonuses(g).attackBonus, 0);
    });

    test('consumables and unowned items cannot be equipped', () {
      final g = newGame(1);
      giveItem(g, 'healing_potion');
      expect(Inventory.equip(g, 'healing_potion'), 'Item cannot be equipped');
      expect(Inventory.equip(g, 'silver_blade'), 'Item not in inventory');
      expect(g.equipped, isEmpty);
    });

    test('boolean passives are OR-ed (weather protection, reveal)', () {
      final g = newGame(1);
      giveItem(g, 'warm_cloak');
      Inventory.equip(g, 'warm_cloak');
      expect(Inventory.bonuses(g).weatherProtection, isTrue);
      expect(Inventory.bonuses(g).revealHiddenLocations, isFalse);
      giveItem(g, 'scout_kit');
      Inventory.equip(g, 'scout_kit'); // same slot (back): replaces cloak
      expect(Inventory.bonuses(g).weatherProtection, isFalse);
      expect(Inventory.bonuses(g).revealHiddenLocations, isTrue);
    });
  });

  group("Traveler's Pack slots", () {
    test('adding the pack grants 10 slots; removing it reverts to 8', () {
      final g = newGame(1);
      giveItem(g, 'travelers_pack');
      expect(g.maxSlots, GameBalance.packInventorySlots);
      Inventory.remove(g, 'travelers_pack');
      expect(g.maxSlots, GameBalance.baseInventorySlots);
    });

    test('selling the pack reverts the slots too', () {
      final g = newGame(1);
      giveItem(g, 'travelers_pack');
      expect(Inventory.sell(g, 'travelers_pack'), isNull);
      expect(g.maxSlots, GameBalance.baseInventorySlots);
    });

    test('extra slots are really usable while the pack is carried', () {
      final g = newGame(1);
      giveItem(g, 'travelers_pack');
      for (final id in [
        'travelers_blade',
        'hunters_bow',
        'silver_blade',
        'leather_armor',
        'chainmail',
        'warm_cloak',
        'scout_kit',
        'lucky_coin',
        'merchants_ring',
      ]) {
        expect(Inventory.add(g, id), isNull, reason: id);
      }
      expect(g.items.length, 10);
      expect(Inventory.add(g, 'stone_of_comfort'), 'Inventory is full');
    });
  });

  group('Using and selling', () {
    test('rations restore food and are consumed', () {
      final g = newGame(1)..food = 2;
      giveItem(g, 'dried_rations');
      expect(Inventory.useOnRoad(g, 'dried_rations'), isNull);
      expect(g.food, 5);
      expect(Inventory.count(g, 'dried_rations'), 0);
    });

    test('healing potion heals but never past max health', () {
      final g = newGame(1)..health = 90;
      giveItem(g, 'healing_potion');
      Inventory.useOnRoad(g, 'healing_potion');
      expect(g.health, g.stats.maxHealth);
    });

    test('hearty meal grants well_fed; spirit tonic restores morale', () {
      final g = newGame(1)..morale = 30;
      giveItem(g, 'hearty_meal');
      giveItem(g, 'spirit_tonic');
      Inventory.useOnRoad(g, 'hearty_meal');
      expect(g.hasStatus('well_fed'), isTrue);
      Inventory.useOnRoad(g, 'spirit_tonic');
      expect(g.morale, 50);
    });

    test('greater healing potion clears the wounded status', () {
      final g = newGame(1)..health = 20;
      g.addStatus('wounded', 3);
      giveItem(g, 'greater_healing_potion');
      Inventory.useOnRoad(g, 'greater_healing_potion');
      expect(g.hasStatus('wounded'), isFalse);
      expect(g.health, 70);
    });

    test('combat-only and equipment items cannot be used on the road, and are kept', () {
      final g = newGame(1);
      giveItem(g, 'battle_draught');
      giveItem(g, 'travelers_blade');
      expect(Inventory.useOnRoad(g, 'battle_draught'), 'Can only be used in combat.');
      expect(Inventory.useOnRoad(g, 'travelers_blade'), 'Item must be equipped, not used');
      expect(Inventory.count(g, 'battle_draught'), 1);
      expect(Inventory.count(g, 'travelers_blade'), 1);
    });

    test('using something you do not own fails', () {
      final g = newGame(1);
      expect(Inventory.useOnRoad(g, 'dried_rations'), 'Item not in inventory');
    });

    test('selling pays half the shop price (rounded down) and removes the item', () {
      final g = newGame(1);
      giveItem(g, 'chainmail');
      final gold = g.gold;
      expect(Inventory.sell(g, 'chainmail'), isNull);
      expect(g.gold, gold + d.item('chainmail')!.salePrice);
      expect(d.item('chainmail')!.salePrice, (d.item('chainmail')!.shopPrice! * 0.5).floor());
      expect(Inventory.count(g, 'chainmail'), 0);
    });

    test('quest items and unpriced items cannot be sold', () {
      final g = newGame(1);
      giveItem(g, 'letter_of_passage');
      giveItem(g, 'relic_blade');
      expect(Inventory.sell(g, 'letter_of_passage'), 'Item cannot be sold');
      expect(Inventory.sell(g, 'relic_blade'), 'Item cannot be sold');
      expect(g.items.length, 2);
    });

    test('selling an equipped item unequips it', () {
      final g = newGame(1);
      giveItem(g, 'silver_blade');
      Inventory.equip(g, 'silver_blade');
      Inventory.sell(g, 'silver_blade');
      expect(g.equipped, isEmpty);
    });
  });

  group('Shops', () {
    test('permanent shop at location 1; none at an unshopped location', () {
      final g = newGame(1)..locationId = 1;
      expect(Shops.at(g)?.name, d.shopAt(1)!.merchantName);
      expect(Shops.at(g)!.isRoaming, isFalse);
      clearLayout(g, merchants: true);
      placeAt(g, 2);
      expect(Shops.at(g), isNull);
      expect(Shops.offers(g), isEmpty);
      expect(Shops.buy(g, 'dried_rations'), 'No merchant is trading here.');
    });

    test('roaming merchants from the run layout trade at their location', () {
      final g = newGame(5);
      final m = g.runLayout.roamingMerchants.first;
      placeAt(g, m.locationId);
      final at = Shops.at(g)!;
      expect(at.isRoaming, isTrue);
      expect(at.name, m.merchantName);
      expect(Shops.offers(g).map((o) => o.def.id).toSet(), m.stock.map((s) => s.itemId).toSet());
    });

    test('buying costs gold, adds the item, and stock is finite per run', () {
      final g = newGame(1)
        ..gold = 1000
        ..locationId = 1;
      final entry = d.shopAt(1)!.stock.firstWhere((s) => s.itemId == 'healing_potion');
      final price = d.item('healing_potion')!.shopPrice!;
      var spent = 0;
      for (var i = 0; i < entry.maxQuantity; i++) {
        expect(Shops.buy(g, 'healing_potion', onBought: (gold, _) => spent += gold), isNull);
      }
      expect(spent, price * entry.maxQuantity);
      expect(g.gold, 1000 - price * entry.maxQuantity);
      expect(Inventory.count(g, 'healing_potion'), entry.maxQuantity);
      expect(Shops.buy(g, 'healing_potion'), 'Sold out.');
      expect(Inventory.count(g, 'healing_potion'), entry.maxQuantity);
      final offer = Shops.offers(g).firstWhere((o) => o.def.id == 'healing_potion');
      expect(offer.remaining, 0);
      // A different run starts with full stock.
      final g2 = newGame(2)
        ..gold = 1000
        ..locationId = 1;
      expect(Shops.buy(g2, 'healing_potion'), isNull);
    });

    test('stock is tracked per location, not globally', () {
      final g = newGame(1)..gold = 1000;
      placeAt(g, 1);
      final first = d.shopAt(1)!.stock.firstWhere((s) => s.itemId == 'dried_rations');
      for (var i = 0; i < first.maxQuantity; i++) {
        // Free the stack space as we go so slots are never the limiting factor.
        Shops.buy(g, 'dried_rations');
        Inventory.remove(g, 'dried_rations');
      }
      expect(Shops.buy(g, 'dried_rations'), 'Sold out.');
      placeAt(g, 4); // amrik_trader also stocks dried rations
      expect(Shops.buy(g, 'dried_rations'), isNull);
    });

    test('cannot buy without enough gold or an item the merchant does not sell', () {
      final g = newGame(1)
        ..gold = 3
        ..locationId = 1;
      expect(Shops.buy(g, 'healing_potion'), startsWith('Need '));
      expect(g.gold, 3);
      expect(Shops.buy(g, 'silver_blade'), contains('not selling'));
      expect(g.items, isEmpty);
    });

    test('a full pack blocks the purchase without charging', () {
      final g = newGame(1)
        ..gold = 500
        ..locationId = 1;
      for (final id in [
        'hunters_bow',
        'silver_blade',
        'chainmail',
        'warm_cloak',
        'scout_kit',
        'lucky_coin',
        'merchants_ring',
        'amulet_of_resolve',
      ]) {
        giveItem(g, id);
      }
      expect(Shops.buy(g, 'healing_potion'), 'Inventory is full');
      expect(g.gold, 500);
      expect(g.shopPurchases, isEmpty, reason: 'failed purchase must not consume stock');
    });

    test("Merchant's Ring gives a 20% discount (rounded down)", () {
      final g = newGame(1)
        ..gold = 1000
        ..locationId = 1;
      final base = Shops.price(g, d.item('healing_potion')!);
      giveItem(g, 'merchants_ring');
      Inventory.equip(g, 'merchants_ring');
      expect(Shops.hasDiscount(g), isTrue);
      expect(Shops.price(g, d.item('healing_potion')!), (base * 0.8).floor());
      expect(Shops.price(g, d.item('healing_potion')!), lessThan(base));
    });

    test('buying equipment auto-equips it into an empty slot only', () {
      final g = newGame(1)
        ..gold = 1000
        ..locationId = 1;
      bool? auto;
      Shops.buy(g, 'leather_armor', onBought: (_, a) => auto = a);
      expect(auto, isTrue);
      expect(g.equipped[ItemSlot.body], 'leather_armor');
    });
  });
}
