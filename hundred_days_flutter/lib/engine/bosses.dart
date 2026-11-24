abstract final class Bosses {
  static const eventByLocation = <int, String>{
    32: 'boss_orc_warchief',
    65: 'boss_lich_of_vorishy',
    93: 'boss_white_horseman',
    125: 'boss_dread_sovereign',
  };

  static const enemyByLocation = <int, String>{
    32: 'orc_warchief',
    65: 'lich_of_vorishy',
    93: 'white_horseman',
    125: 'dread_sovereign',
  };

  static const defeatText = <int, String>{
    32: 'The Orc Warchief holds the bridge. The road ends here.',
    65: 'The Lich of Vorishy claims another soul. The world grows darker.',
    93: "The White Horseman's chill finds every weakness. You will not rise.",
    125: 'Roachak was too powerful. The world falls into shadow.',
  };

  static bool isBossLocation(int loc) => eventByLocation.containsKey(loc);

  static bool isBlocked(int loc, Set<int> cleared) => isBossLocation(loc) && !cleared.contains(loc);

  /// First uncleared boss strictly after [from] and up to [to].
  static int? checkpoint(int from, int to, Set<int> cleared) {
    for (final b in eventByLocation.keys) {
      if (b > from && b <= to && !cleared.contains(b)) return b;
    }
    return null;
  }
}
