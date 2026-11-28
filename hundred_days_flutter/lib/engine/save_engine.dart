import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/game_data.dart';
import 'models.dart';
import 'narrative.dart';

class SaveInfo {
  SaveInfo(this.day, this.location, this.level);
  final int day, location, level;
}

class LoadResult {
  LoadResult(this.state, {this.restoredFromBackup = false});
  final GameState? state;
  final bool restoredFromBackup;
}

/// Local persistence: one active run with a rolling backup, run history and
/// settings. Bump [schemaVersion] and extend [_migrate] when the save shape
/// changes in a way `GameState.fromJson` defaults cannot absorb.
class SaveEngine {
  SaveEngine(this._prefs);
  final SharedPreferences _prefs;

  static const schemaVersion = 2;
  static const _active = 'active_run';
  static const _backup = 'active_run_backup';
  static const _history = 'run_history';
  static const _settings = 'app_settings';
  static const _meta = 'meta_progress';
  static const maxHistory = 20;

  // Writes are chained so overlapping saves cannot interleave.
  Future<void> _queue = Future.value();

  Future<void> _enqueue(Future<void> Function() job) =>
      _queue = _queue.then((_) => job()).catchError((Object e, StackTrace st) {
        debugPrint('[SaveEngine] write failed: $e\n$st');
      });

  Future<void> saveRun(GameState g) {
    if (g.isComplete) {
      final entry = _historyEntry(g);
      return _enqueue(() async {
        await _recordMeta(entry.metaProgress);
        await _archive(entry);
        await _prefs.remove(_active);
        await _prefs.remove(_backup);
      });
    }
    // Serialise now; the state may change before the write runs.
    final json = jsonEncode({
      'schemaVersion': schemaVersion,
      'savedAt': DateTime.now().toIso8601String(),
      'gameState': g.toJson(),
    });
    return _enqueue(() async {
      final previous = _prefs.getString(_active);
      if (previous != null) await _prefs.setString(_backup, previous);
      await _prefs.setString(_active, json);
    });
  }

  LoadResult loadRun() {
    final current = _tryParse(_prefs.getString(_active));
    if (current != null) return LoadResult(current);
    final backup = _tryParse(_prefs.getString(_backup));
    return LoadResult(backup, restoredFromBackup: backup != null);
  }

  SaveInfo? get saveInfo {
    final g = loadRun().state;
    return g == null ? null : SaveInfo(g.dayNumber, g.locationId, g.level);
  }

  GameState? _tryParse(String? raw) {
    if (raw == null) return null;
    try {
      final file = (jsonDecode(raw) as Map).cast<String, dynamic>();
      final state = _migrate(
        (file['schemaVersion'] as num).toInt(),
        (file['gameState'] as Map).cast<String, dynamic>(),
      );
      if (state == null) return null;
      final g = GameState.fromJson(state, GameData.instance);
      if (g.dayNumber < 1 || g.locationId < 1 || g.locationId > 125) return null;
      _checkBranch(g);
      return g;
    } catch (e) {
      debugPrint('[SaveEngine] unreadable save: $e');
      return null;
    }
  }

  Json? _migrate(int version, Json state) {
    if (version > schemaVersion) return null; // Saved by a newer app.
    if (version < 2) {
      // v2 adds branch routes. A run already past the late split took the
      // High Road, the only road there was.
      state['branchId'] = null;
      state['branchStep'] = 0;
      final loc = (state['locationId'] as num?)?.toInt() ?? 1;
      if (loc > lateSplitFork) {
        state['storyFlags'] = [...(state['storyFlags'] as List? ?? const []), 'route_high_road'];
      }
    }
    return state;
  }

  /// The late split's fork (PLAN_BRANCH_ROUTES section 3).
  static const lateSplitFork = 94;

  /// A save on a branch this version doesn't know goes back to the fork.
  static void _checkBranch(GameState g) {
    final id = g.branchId;
    if (id == null) {
      g.branchStep = 0;
      return;
    }
    final b = GameData.instance.branch(id);
    if (b == null || b.forkAt != g.locationId || g.branchStep < 1 || g.branchStep > b.length) {
      g
        ..branchId = null
        ..branchStep = 0;
    }
  }

  Future<void> clearRun() => _enqueue(() async {
    await _prefs.remove(_active);
    await _prefs.remove(_backup);
  });

  // ── History ──

  RunHistoryEntry _historyEntry(GameState g) => RunHistoryEntry(
    runId: g.runId,
    endedAt: DateTime.now().toIso8601String(),
    outcome: g.outcome ?? RunOutcome.abandoned,
    finalDay: g.dayNumber,
    finalLocation: g.locationId,
    finalLevel: g.level,
    difficulty: g.difficulty,
    summary: Narrative.epilogue(g),
    metaProgress: g.metaProgress,
  );

  Future<void> _archive(RunHistoryEntry entry) async {
    final list = [entry, ...history.where((h) => h.runId != entry.runId)];
    await _prefs.setString(
      _history,
      jsonEncode(list.take(maxHistory).map((h) => h.toJson()).toList()),
    );
  }

  /// Archives an unfinished run before it is replaced.
  Future<void> abandonRun(GameState g) {
    final entry = _historyEntry(g..outcome = RunOutcome.abandoned);
    return _enqueue(() async {
      await _archive(entry);
      await _prefs.remove(_active);
      await _prefs.remove(_backup);
    });
  }

  List<RunHistoryEntry> get history {
    final raw = _prefs.getString(_history);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => RunHistoryEntry.fromJson((e as Map).cast<String, dynamic>()))
          .toList();
    } catch (_) {
      return [];
    }
  }

  // ── Progress across runs ──

  /// Kept apart from run history, which is trimmed.
  MetaProgress get meta {
    final raw = _prefs.getString(_meta);
    if (raw != null) {
      try {
        return MetaProgress.fromJson((jsonDecode(raw) as Map).cast<String, dynamic>());
      } catch (_) {
        // Fall through to what the history remembers.
      }
    }
    final past = history.map((h) => h.metaProgress).nonNulls;
    return MetaProgress(
      victoriesCount: past.fold(0, (m, p) => math.max(m, p.victoriesCount)),
      ngPlusLevel: past.fold(0, (m, p) => math.max(m, p.ngPlusLevel)),
    );
  }

  Future<void> _recordMeta(MetaProgress? run) async {
    final best = meta;
    if (run != null) {
      best.victoriesCount = math.max(best.victoriesCount, run.victoriesCount);
      best.ngPlusLevel = math.max(best.ngPlusLevel, run.ngPlusLevel);
    }
    await _prefs.setString(_meta, jsonEncode(best.toJson()));
  }

  // ── Settings ──

  AppSettings get settings {
    final raw = _prefs.getString(_settings);
    if (raw == null) return AppSettings();
    try {
      return AppSettings.fromJson((jsonDecode(raw) as Map).cast<String, dynamic>());
    } catch (_) {
      return AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings s) {
    final json = jsonEncode(s.toJson());
    return _enqueue(() => _prefs.setString(_settings, json));
  }
}
