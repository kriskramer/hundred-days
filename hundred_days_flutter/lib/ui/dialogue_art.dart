import 'package:flutter/painting.dart';

/// Illustrations for dialogue scenes: dialogue id → image file in
/// assets/images/companions/. Scenes without an entry show no picture.
const _dialogueArt = {
  // Rex the Dog: the recruit scene, then a pose to suit each later scene.
  'rex_the_dog': 'rex_recruit', // sitting by the road, waiting to be asked
  'rex_the_dog_2': 'rex_alert', // barking at the reeds by the ford
  'rex_quest_scent_1': 'rex_alert', // stops dead, nose off the road
  'rex_quest_scent_2': 'rex_curious', // the grey coat under the thorn bank
  'rex_quest_pack_1': 'rex_alert', // between you and the pack
  'rex_quest_pack_2': 'rex_stick', // the pack follows him out of the grass
  'rex_quest_pack_lost': 'rex_sleeping', // carried the last half mile
  'cd_rex_checkin': 'rex_stick', // a found treasure
  'cd_rex_battle': 'rex_stick', // still wound up after a fight
  'cd_rex_storm': 'rex_sleeping', // drying out after the storm
  'cd_rex_doubt': 'rex_curious', // sits apart, watching you
  'cd_rex_region': 'rex_alert', // old scents near Okuna
};

/// Asset path of the picture for [dialogueId], or null when it has none.
String? dialogueArtPath(String dialogueId) => switch (_dialogueArt[dialogueId]) {
  final file? => 'assets/images/companions/$file.jpg',
  null => null,
};

/// Crop focus for dialogue pictures: a little above centre, where the
/// subject's head usually is.
const dialogueArtFocus = Alignment(0, -0.2);
