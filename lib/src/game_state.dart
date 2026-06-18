import 'dart:math';

import 'achievement.dart';
import 'board.dart';
import 'upgrade_definition.dart';

class GameSnapshot {
  const GameSnapshot({
    required this.board,
    required this.runScore,
    required this.runCoins,
    required this.runHighestTile,
    required this.comboCount,
  });

  final Board board;
  final int runScore;
  final int runCoins;
  final int runHighestTile;
  final int comboCount;
}

class GameState {
  GameState({
    Board? board,
    this.runScore = 0,
    this.runCoins = 0,
    this.runHighestTile = 0,
    this.coins = 0,
    this.lifetimeCoins = 0,
    this.bestRunScore = 0,
    this.highestTileEver = 0,
    this.totalMerges = 0,
    this.maxComboEver = 0,
    this.totalRuns = 0,
    this.comboCount = 0,
    this.runGameOver = false,
    this.undoUsedThisRun = false,
    this.removeRowUsedThisRun = false,
    this.doubleCoinsUsedThisRun = false,
    DateTime? lastMergeAt,
    DateTime? lastSavedAt,
    DateTime? boostUntil,
    Map<String, int>? upgradeLevels,
    Set<String>? claimedAchievements,
    GameSnapshot? lastSnapshot,
    Random? random,
  })  : board = board ?? Board(cols: Board.baseCols, random: random),
        upgradeLevels = Map<String, int>.from(upgradeLevels ?? {}),
        claimedAchievements = Set<String>.from(claimedAchievements ?? {}),
        lastMergeAt = lastMergeAt ?? DateTime.fromMillisecondsSinceEpoch(0),
        lastSavedAt = lastSavedAt ?? DateTime.now(),
        boostUntil = boostUntil ?? DateTime.fromMillisecondsSinceEpoch(0),
        lastSnapshot = lastSnapshot;

  static const baseOfflineCap = Duration(hours: 8);
  static const baseFallMs = 480;
  static const baseComboWindow = Duration(milliseconds: 1500);
  static const boostDuration = Duration(minutes: 5);

  Board board;
  int runScore;
  int runCoins;
  int runHighestTile;
  int coins;
  int lifetimeCoins;
  int bestRunScore;
  int highestTileEver;
  int totalMerges;
  int maxComboEver;
  int totalRuns;
  int comboCount;
  bool runGameOver;
  bool undoUsedThisRun;
  bool removeRowUsedThisRun;
  bool doubleCoinsUsedThisRun;
  DateTime lastMergeAt;
  DateTime lastSavedAt;
  DateTime boostUntil;
  final Map<String, int> upgradeLevels;
  final Set<String> claimedAchievements;
  GameSnapshot? lastSnapshot;

  int get columnCount =>
      upgradeLevel('wider_board') > 0 ? Board.baseCols + 1 : Board.baseCols;

  int get strongerBlocksLevel => upgradeLevel('stronger_blocks');
  int get slowerFallLevel => upgradeLevel('slower_fall');
  int get coinBonusLevel => upgradeLevel('coin_bonus');
  int get comboWindowLevel => upgradeLevel('combo_window');
  int get offlineCapLevel => upgradeLevel('offline_cap');
  int get mergeBonusLevel => upgradeLevel('merge_bonus');
  int get luckyStartLevel => upgradeLevel('lucky_start');

  Duration get offlineCap =>
      baseOfflineCap + Duration(hours: offlineCapLevel * 2);

  Duration get comboWindow =>
      baseComboWindow + Duration(milliseconds: comboWindowLevel * 300);

  int get fallIntervalMs {
    final slowed = baseFallMs * pow(1.08, slowerFallLevel);
    return slowed.round().clamp(280, baseFallMs);
  }

  double get coinMultiplier => 1 + coinBonusLevel * 0.12;

  double get mergeScoreMultiplier => 1 + mergeBonusLevel * 0.10;

  bool isBoostActive(DateTime now) => boostUntil.isAfter(now);

  double scoreMultiplier(DateTime now) =>
      mergeScoreMultiplier * (isBoostActive(now) ? 2 : 1);

  int upgradeLevel(String id) => upgradeLevels[id] ?? 0;

  bool canAffordUpgrade(UpgradeDefinition upgrade) =>
      upgradeLevel(upgrade.id) < upgrade.maxLevel &&
      coins >= upgrade.costForLevel(upgradeLevel(upgrade.id));

  bool buyUpgrade(String id) {
    final upgrade = upgradeById(id);
    if (upgrade == null || !canAffordUpgrade(upgrade)) {
      return false;
    }
    coins -= upgrade.costForLevel(upgradeLevel(id));
    upgradeLevels[id] = upgradeLevel(id) + 1;
    return true;
  }

  bool get needsRunStart =>
      !runGameOver && !board.hasActivePiece && runScore == 0;

  void startRun() {
    board.reset(columnCount: columnCount);
    runScore = 0;
    runCoins = 0;
    runHighestTile = 0;
    runGameOver = false;
    comboCount = 0;
    undoUsedThisRun = false;
    removeRowUsedThisRun = false;
    doubleCoinsUsedThisRun = false;
    lastSnapshot = null;
    lastMergeAt = DateTime.fromMillisecondsSinceEpoch(0);

    if (luckyStartLevel > 0) {
      board.placeStartBonus();
    }

    final spawned = board.spawn(strongerBlocksLevel: strongerBlocksLevel);
    runGameOver = !spawned;
    if (spawned) {
      _saveSnapshot();
    }
  }

  void _saveSnapshot() {
    lastSnapshot = GameSnapshot(
      board: board.copy(),
      runScore: runScore,
      runCoins: runCoins,
      runHighestTile: runHighestTile,
      comboCount: comboCount,
    );
  }

  bool moveLeft() {
    if (runGameOver || !board.hasActivePiece) {
      return false;
    }
    return board.moveHorizontal(-1);
  }

  bool moveRight() {
    if (runGameOver || !board.hasActivePiece) {
      return false;
    }
    return board.moveHorizontal(1);
  }

  bool moveToColumn(int col) {
    if (runGameOver || !board.hasActivePiece) {
      return false;
    }
    return board.moveToColumn(col);
  }

  bool tickFall(DateTime now) {
    if (runGameOver || !board.hasActivePiece) {
      return false;
    }

    if (board.canFall()) {
      board.stepFall();
      return true;
    }

    return _lockAndContinue(now);
  }

  bool hardDrop(DateTime now) {
    if (runGameOver || !board.hasActivePiece) {
      return false;
    }
    board.hardDrop();
    return _lockAndContinue(now);
  }

  bool _lockAndContinue(DateTime now) {
    _saveSnapshot();
    final mergeResult = board.lockActivePiece();
    _applyMergeResult(mergeResult, now);

    final spawned = board.spawn(strongerBlocksLevel: strongerBlocksLevel);
    if (!spawned) {
      runGameOver = true;
    } else {
      _saveSnapshot();
    }
    return false;
  }

  void _applyMergeResult(MergeResult result, DateTime now) {
    if (result.merges <= 0) {
      comboCount = 0;
      return;
    }

    final inCombo = now.difference(lastMergeAt) <= comboWindow;
    comboCount = inCombo ? comboCount + 1 : 1;
    lastMergeAt = now;
    maxComboEver = max(maxComboEver, comboCount);

    final comboBonus = 1 + (comboCount - 1) * 0.08;
    final scoreGain =
        (result.merges * 15 * scoreMultiplier(now) * comboBonus).round();
    final coinGain = (result.merges * 3 * coinMultiplier).round();

    runScore += scoreGain;
    runCoins += coinGain;
    totalMerges += result.merges;

    final highest = max(result.highestTile, board.highestTileOnBoard());
    runHighestTile = max(runHighestTile, highest);
    highestTileEver = max(highestTileEver, highest);
  }

  void finalizeRun({bool applyDoubleCoins = false}) {
    if (runGameOver) {
      totalRuns++;
    }
    var earned = runCoins;
    if (applyDoubleCoins) {
      earned *= 2;
    }
    coins += earned;
    lifetimeCoins += earned;
    if (runScore > bestRunScore) {
      bestRunScore = runScore;
    }
    claimAchievements();
    runCoins = 0;
  }

  void clearRunAfterCollect() {
    runGameOver = false;
    runScore = 0;
    runCoins = 0;
    runHighestTile = 0;
    comboCount = 0;
    undoUsedThisRun = false;
    removeRowUsedThisRun = false;
    doubleCoinsUsedThisRun = false;
    lastSnapshot = null;
    lastMergeAt = DateTime.fromMillisecondsSinceEpoch(0);
    board.reset(columnCount: columnCount);
  }

  bool undoLastMove() {
    final snapshot = lastSnapshot;
    if (snapshot == null || undoUsedThisRun || runGameOver) {
      return false;
    }
    board = snapshot.board.copy();
    runScore = snapshot.runScore;
    runCoins = snapshot.runCoins;
    runHighestTile = snapshot.runHighestTile;
    comboCount = snapshot.comboCount;
    undoUsedThisRun = true;
    runGameOver = false;
    return true;
  }

  bool removeBottomRow() {
    if (!runGameOver || removeRowUsedThisRun) {
      return false;
    }
    board.clearBottomRow();
    removeRowUsedThisRun = true;
    final spawned = board.spawn(strongerBlocksLevel: strongerBlocksLevel);
    runGameOver = !spawned;
    return !runGameOver;
  }

  void activateBoost(DateTime now) {
    boostUntil = now.add(boostDuration);
  }

  int collectOfflineCoins(DateTime now) {
    final earned = pendingOfflineCoins(now);
    if (earned > 0) {
      coins += earned;
      lifetimeCoins += earned;
      claimAchievements();
    }
    lastSavedAt = now;
    return earned;
  }

  int pendingOfflineCoins(DateTime now) {
    final elapsed = now.difference(lastSavedAt);
    final capped = elapsed > offlineCap ? offlineCap : elapsed;
    if (capped.inMinutes < 5) {
      return 0;
    }
    return (capped.inMinutes / 30).floor().clamp(0, 48);
  }

  List<AchievementDefinition> claimableAchievements() {
    final stats = _achievementStats();
    return achievementCatalog
        .where((a) => !claimedAchievements.contains(a.id) && a.check(stats))
        .toList();
  }

  int claimAchievements() {
    final claimable = claimableAchievements();
    var total = 0;
    for (final achievement in claimable) {
      claimedAchievements.add(achievement.id);
      total += achievement.reward;
    }
    if (total > 0) {
      coins += total;
      lifetimeCoins += total;
    }
    return total;
  }

  AchievementStats _achievementStats() => AchievementStats(
        highestTile: max(highestTileEver, runHighestTile),
        bestRunScore: max(bestRunScore, runScore),
        totalMerges: totalMerges,
        maxCombo: maxComboEver,
        totalRuns: totalRuns,
        lifetimeCoins: lifetimeCoins,
      );

  Map<String, Object?> toJson() => {
        'board': board.toJson(),
        'runScore': runScore,
        'runCoins': runCoins,
        'runHighestTile': runHighestTile,
        'coins': coins,
        'lifetimeCoins': lifetimeCoins,
        'bestRunScore': bestRunScore,
        'highestTileEver': highestTileEver,
        'totalMerges': totalMerges,
        'maxComboEver': maxComboEver,
        'totalRuns': totalRuns,
        'comboCount': comboCount,
        'runGameOver': runGameOver,
        'undoUsedThisRun': undoUsedThisRun,
        'removeRowUsedThisRun': removeRowUsedThisRun,
        'doubleCoinsUsedThisRun': doubleCoinsUsedThisRun,
        'lastMergeAt': lastMergeAt.toIso8601String(),
        'lastSavedAt': lastSavedAt.toIso8601String(),
        'boostUntil': boostUntil.toIso8601String(),
        'upgradeLevels': upgradeLevels,
        'claimedAchievements': claimedAchievements.toList(),
      };

  factory GameState.fromJson(Map<String, Object?> json) => GameState(
        board: Board.fromJson(
          Map<String, Object?>.from(json['board'] as Map? ?? {}),
        ),
        runScore: json['runScore'] as int? ?? 0,
        runCoins: json['runCoins'] as int? ?? 0,
        runHighestTile: json['runHighestTile'] as int? ?? 0,
        coins: json['coins'] as int? ?? 0,
        lifetimeCoins: json['lifetimeCoins'] as int? ?? 0,
        bestRunScore: json['bestRunScore'] as int? ?? 0,
        highestTileEver: json['highestTileEver'] as int? ?? 0,
        totalMerges: json['totalMerges'] as int? ?? 0,
        maxComboEver: json['maxComboEver'] as int? ?? 0,
        totalRuns: json['totalRuns'] as int? ?? 0,
        comboCount: json['comboCount'] as int? ?? 0,
        runGameOver: json['runGameOver'] as bool? ?? false,
        undoUsedThisRun: json['undoUsedThisRun'] as bool? ?? false,
        removeRowUsedThisRun: json['removeRowUsedThisRun'] as bool? ?? false,
        doubleCoinsUsedThisRun: json['doubleCoinsUsedThisRun'] as bool? ?? false,
        lastMergeAt: DateTime.tryParse(json['lastMergeAt'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        lastSavedAt: DateTime.tryParse(json['lastSavedAt'] as String? ?? '') ??
            DateTime.now(),
        boostUntil: DateTime.tryParse(json['boostUntil'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        upgradeLevels: Map<String, int>.from(
          (json['upgradeLevels'] as Map<dynamic, dynamic>? ?? {})
              .map((k, v) => MapEntry(k.toString(), v as int? ?? 0)),
        ),
        claimedAchievements: Set<String>.from(
          (json['claimedAchievements'] as List<dynamic>? ?? [])
              .map((e) => '$e'),
        ),
      );
}
