import 'package:flutter/painting.dart';

/// Enemy illustrations for the combat screen: enemy definition id → image
/// file in assets/images/enemies/. Enemies without an entry fight with the
/// plain text layout.
const _enemyArt = {
  'small_rats': 'small_rats',
  'giant_spiders': 'giant_spiders',
  'wild_dogs': 'wild_dogs',
  'wolves': 'wolves',
  'goblins': 'goblins',
  'bandits': 'bandits',
  'highwaymen': 'highwaymen',
  'orcs': 'orcs',
  'ogres': 'ogres',
  'wraiths': 'wraiths',
  'zombies': 'zombies',
  'thralls': 'thralls',
  'wild_boars': 'wild_boars',
  'cutpurses': 'cutpurses',
  'cave_bears': 'cave_bears',
  'harpies': 'harpies',
  'trolls': 'trolls',
  'ghouls': 'ghouls',
  'cultists': 'cultists',
  'skeleton_warriors': 'skeleton_warriors',
  'shadow_hounds': 'shadow_hounds',
  'ash_horrors': 'ash_horrors',
  'orc_warchief': 'orc_warchief',
  'lich_of_vorishy': 'lich_of_vorishy',
  'white_horseman': 'white_horseman',
  'dread_sovereign': 'dread_sovereign',
};

/// Where to crop each picture when it doesn't fit its box. Most keep the
/// default (a little above centre); the thralls sit lower so the caption
/// painted into the top of their sketch stays out of the banner.
const _focus = {'thralls': Alignment(0, 0.3)};

/// Asset path of the art for [enemyId], or null when it has none yet.
String? enemyArtPath(String enemyId) => switch (_enemyArt[enemyId]) {
  final file? => 'assets/images/enemies/$file.jpg',
  null => null,
};

/// The crop alignment for [enemyId]'s art.
Alignment enemyArtFocus(String enemyId) => _focus[enemyId] ?? const Alignment(0, -0.25);
