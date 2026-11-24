/// Mulberry32 PRNG, bit-compatible with the original TypeScript `Random.ts`.
///
/// State is always kept as an unsigned 32-bit integer. Multiplication is split
/// into 16-bit halves so results are identical on native (64-bit ints) and on
/// the web (where ints are doubles).
library;

const int _mask32 = 0xFFFFFFFF;

/// Equivalent of JavaScript's `Math.imul(a, b) >>> 0`.
int imul32(int a, int b) {
  final ua = a & _mask32;
  final ub = b & _mask32;
  final ah = (ua >> 16) & 0xFFFF;
  final al = ua & 0xFFFF;
  final bh = (ub >> 16) & 0xFFFF;
  final bl = ub & 0xFFFF;
  final high = ((ah * bl + al * bh) & 0xFFFF) << 16;
  return ((al * bl) + (high & _mask32)) & _mask32;
}

int normalizeRngState(int seed) => seed & _mask32;

({double value, int state}) nextMulberry32(int state) {
  final nextState = ((state & _mask32) + 0x6D2B79F5) & _mask32;
  var t = imul32(nextState ^ (nextState >> 15), 1 | nextState);
  t = ((t + imul32(t ^ (t >> 7), 61 | t)) & _mask32) ^ t;
  t &= _mask32;
  return (value: ((t ^ (t >> 14)) & _mask32) / 4294967296, state: nextState);
}

/// Convenience stateful wrapper.
class SeededRng {
  SeededRng(int seed) : state = normalizeRngState(seed);
  int state;

  double next() {
    final r = nextMulberry32(state);
    state = r.state;
    return r.value;
  }

  /// Fisher-Yates, matching the loop used throughout the original run layout.
  void shuffle<T>(List<T> list) {
    for (var i = list.length - 1; i > 0; i--) {
      final j = (next() * (i + 1)).floor();
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
  }
}
