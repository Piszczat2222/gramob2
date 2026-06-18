import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/ad_service.dart';
import 'src/achievement.dart';
import 'src/animated_game_board.dart';
import 'src/board.dart';
import 'src/game_state.dart';
import 'src/main_menu_screen.dart';
import 'src/number_format.dart';
import 'src/save_service.dart';
import 'src/tile_theme.dart';
import 'src/upgrade_definition.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FusionStackApp());
}

class FusionStackApp extends StatelessWidget {
  const FusionStackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fusion Stack',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF43A047),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0D1117),
      ),
      home: const FusionStackHome(),
    );
  }
}

class FusionStackHome extends StatefulWidget {
  const FusionStackHome({super.key});

  @override
  State<FusionStackHome> createState() => _FusionStackHomeState();
}

enum _AppScreen { mainMenu, game, shop, badges }

class _FusionStackHomeState extends State<FusionStackHome> {
  GameState? _state;
  late final AdService _ads;
  SaveService? _saveService;
  Timer? _saveTimer;
  Timer? _persistDebounce;
  _AppScreen _screen = _AppScreen.mainMenu;
  int? _flashMergeCount;
  final GlobalKey<AnimatedGameBoardState> _boardKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _ads = AdService(
      enabled: !kIsWeb && !Platform.environment.containsKey('FLUTTER_TEST'),
    );
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await _ads.initialize();
    final prefs = await SharedPreferences.getInstance();
    _saveService = SaveService(prefs);
    final state = await _saveService!.load();
    state.collectOfflineCoins(DateTime.now());
    if (!mounted) {
      return;
    }
    setState(() => _state = state);
    _saveTimer = Timer.periodic(const Duration(seconds: 30), (_) => _persist());
  }

  void _onPieceLocked() {
    if (state.runGameOver) {
      _ads.onGameOver();
    }
    _onStatsChanged(persistNow: true);
  }

  void _onStatsChanged({bool persistNow = false}) {
    if (mounted) {
      setState(() {});
    }
    if (persistNow) {
      _persistDebounce?.cancel();
      unawaited(_persist());
    } else {
      _persistDebounce?.cancel();
      _persistDebounce = Timer(const Duration(seconds: 4), _persist);
    }
  }

  void _onMerge(int combo) {
    setState(() => _flashMergeCount = combo);
  }

  Future<void> _persist() async {
    final state = _state;
    final save = _saveService;
    if (state == null || save == null) {
      return;
    }
    await save.save(state);
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _persistDebounce?.cancel();
    _persist();
    _ads.dispose();
    super.dispose();
  }

  void _refresh({bool persistNow = false}) {
    if (mounted) {
      setState(() {});
    }
    if (persistNow) {
      _persistDebounce?.cancel();
      unawaited(_persist());
    } else {
      _persistDebounce?.cancel();
      _persistDebounce = Timer(const Duration(seconds: 4), _persist);
    }
  }

  GameState get state => _state!;

  void _openPlay() {
    if (state.needsRunStart) {
      state.startRun();
      unawaited(_persist());
    }
    setState(() {
      _screen = _AppScreen.game;
      _flashMergeCount = null;
    });
  }

  void _openShop() {
    setState(() => _screen = _AppScreen.shop);
  }

  void _openBadges() {
    setState(() => _screen = _AppScreen.badges);
  }

  void _returnToMainMenu() {
    setState(() => _screen = _AppScreen.mainMenu);
    unawaited(_persist());
  }

  Widget _buildBackScaffold({
    required String title,
    required Widget body,
  }) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 48,
        leading: IconButton(
          tooltip: 'Main Menu',
          onPressed: _returnToMainMenu,
          icon: const Icon(Icons.home_outlined),
        ),
        title: Text(title, style: const TextStyle(fontSize: 18)),
        centerTitle: true,
      ),
      body: body,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_state == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return switch (_screen) {
      _AppScreen.mainMenu => MainMenuScreen(
          bestScore: state.bestRunScore,
          coins: state.coins,
          onPlay: _openPlay,
          onShop: _openShop,
          onBadges: _openBadges,
        ),
      _AppScreen.game => _buildGameShell(),
      _AppScreen.shop => _buildBackScaffold(
          title: 'Shop',
          body: _buildShopTab(),
        ),
      _AppScreen.badges => _buildBackScaffold(
          title: 'Badges',
          body: _buildAchievementsTab(),
        ),
    };
  }

  Widget _buildGameShell() {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 48,
        leading: IconButton(
          tooltip: 'Main Menu',
          onPressed: _returnToMainMenu,
          icon: const Icon(Icons.home_outlined),
        ),
        title: const Text('Fusion Stack', style: TextStyle(fontSize: 18)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildStatsBar(),
          Expanded(child: _buildGameTab()),
        ],
      ),
    );
  }

  Widget _buildStatsBar() {
    final now = DateTime.now();
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 2),
      child: Row(
        children: [
          _statChip('Score', formatNumber(state.runScore)),
          const SizedBox(width: 6),
          _statChip('Coins', formatNumber(state.coins)),
          const SizedBox(width: 6),
          _statChip(
            'Tile',
            formatTile(max(state.runHighestTile, state.board.highestTileOnBoard())),
          ),
          if (state.pendingOfflineCoins(now) > 0) ...[
            const Spacer(),
            TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: _collectOffline,
              child: Text('+${state.pendingOfflineCoins(now)}', style: const TextStyle(fontSize: 12)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statChip(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF161B22),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10)),
            Text(
              value,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameTab() {
    if (state.runGameOver) {
      return _buildGameOverPanel();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final bottomInset = MediaQuery.paddingOf(context).bottom;
        var boardWidth = constraints.maxWidth - 16;

        return Column(
          children: [
            _buildNextPreview(),
            if (_flashMergeCount != null && _flashMergeCount! > 1)
              TweenAnimationBuilder<double>(
                key: ValueKey(_flashMergeCount),
                tween: Tween(begin: 0.8, end: 1.0),
                duration: const Duration(milliseconds: 350),
                curve: Curves.elasticOut,
                builder: (context, scale, child) {
                  return Transform.scale(scale: scale, child: child);
                },
                child: Text(
                  'COMBO x$_flashMergeCount!',
                  style: const TextStyle(
                    color: Color(0xFFFFCA28),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: LayoutBuilder(
                  builder: (context, boardConstraints) {
                    final metrics = Board.layoutMetrics(
                      availW: boardConstraints.maxWidth,
                      availH: boardConstraints.maxHeight,
                      cols: state.board.cols,
                    );
                    boardWidth = metrics.boardWidth;
                    return AnimatedGameBoard(
                      key: _boardKey,
                      state: state,
                      onStatsChanged: _onStatsChanged,
                      onLocked: _onPieceLocked,
                      onMerge: _onMerge,
                    );
                  },
                ),
              ),
            ),
            _buildCompactControls(
              boardWidth: boardWidth,
              bottomInset: bottomInset,
            ),
          ],
        );
      },
    );
  }

  Widget _buildCompactControls({
    required double boardWidth,
    required double bottomInset,
  }) {
    const sideStyle = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(72, 72)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    const dropStyle = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(80, 80)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 4, 12, 12 + bottomInset),
      child: Center(
        child: SizedBox(
          width: boardWidth,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton.filledTonal(
                tooltip: 'Left',
                style: sideStyle,
                iconSize: 40,
                onPressed: () => _boardKey.currentState?.moveLeft(),
                icon: const Icon(Icons.chevron_left),
              ),
              IconButton.filled(
                tooltip: 'Drop',
                style: dropStyle,
                iconSize: 44,
                onPressed: () => _boardKey.currentState?.hardDrop(),
                icon: const Icon(Icons.arrow_downward),
              ),
              IconButton.filledTonal(
                tooltip: 'Right',
                style: sideStyle,
                iconSize: 40,
                onPressed: () => _boardKey.currentState?.moveRight(),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNextPreview() {
    final next = state.board.nextValue;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Next', style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(width: 6),
          if (next != null)
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tileColor(next),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '$next',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: tileTextColor(next),
                ),
              ),
            )
          else
            const SizedBox(width: 28, height: 28),
        ],
      ),
    );
  }

  Widget _buildGameOverPanel() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.layers, size: 56, color: Color(0xFFEF5350)),
            const SizedBox(height: 12),
            Text('Stack Full!', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Score: ${formatNumber(state.runScore)}'),
            Text(
              state.doubleCoinsUsedThisRun
                  ? 'Coins earned: ${formatNumber(state.runCoins * 2)}'
                  : 'Coins earned: ${formatNumber(state.runCoins)}',
            ),
            Text('Highest tile: ${formatTile(state.runHighestTile)}'),
            const SizedBox(height: 20),
            if (!state.removeRowUsedThisRun)
              FilledButton.icon(
                onPressed: _removeRowWithAd,
                icon: const Icon(Icons.play_circle),
                label: const Text('Watch Ad: Remove Bottom Row'),
              ),
            if (!state.undoUsedThisRun && state.lastSnapshot != null) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _undoWithAd,
                icon: const Icon(Icons.replay),
                label: const Text('Watch Ad: Undo Last Move'),
              ),
            ],
            if (!state.doubleCoinsUsedThisRun) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _doubleCoinsWithAd,
                icon: const Icon(Icons.monetization_on),
                label: const Text('Watch Ad: 2x Run Coins'),
              ),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _endRun,
              child: const Text('Collect'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShopTab() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text(
          'Coins: ${formatNumber(state.coins)}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text('Best score: ${formatNumber(state.bestRunScore)}'),
        const SizedBox(height: 12),
        ...upgradeCatalog.map(_buildUpgradeCard),
        if (state.pendingOfflineCoins(DateTime.now()) > 0) ...[
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              title: const Text('Offline Coins'),
              subtitle: Text('+${state.pendingOfflineCoins(DateTime.now())} waiting'),
              trailing: FilledButton(
                onPressed: _collectOffline,
                child: const Text('Collect'),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildUpgradeCard(UpgradeDefinition upgrade) {
    final level = state.upgradeLevel(upgrade.id);
    final maxed = level >= upgrade.maxLevel;
    final cost = upgrade.costForLevel(level);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text('${upgrade.name} (Lv $level/${upgrade.maxLevel})'),
        subtitle: Text(upgrade.description),
        trailing: maxed
            ? const Chip(label: Text('MAX'))
            : FilledButton(
                onPressed: state.canAffordUpgrade(upgrade)
                    ? () {
                        state.buyUpgrade(upgrade.id);
                        if (upgrade.id == 'wider_board') {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Wider board applies on your next run.'),
                            ),
                          );
                        }
                        _refresh();
                      }
                    : null,
                child: Text('$cost'),
              ),
      ),
    );
  }

  Widget _buildAchievementsTab() {
    final claimable = state.claimableAchievements();
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text('Lifetime Stats', style: Theme.of(context).textTheme.titleMedium),
        _statRow('Best run', formatNumber(state.bestRunScore)),
        _statRow('Highest tile', formatTile(state.highestTileEver)),
        _statRow('Total merges', formatNumber(state.totalMerges)),
        _statRow('Max combo', '${state.maxComboEver}'),
        _statRow('Runs', '${state.totalRuns}'),
        _statRow('Lifetime coins', formatNumber(state.lifetimeCoins)),
        const SizedBox(height: 16),
        Row(
          children: [
            Text('Achievements', style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            if (claimable.isNotEmpty)
              FilledButton(
                onPressed: () {
                  final gained = state.claimAchievements();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Claimed $gained coins!')),
                  );
                  _refresh();
                },
                child: Text('Claim ${claimable.length}'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        ...achievementCatalog.map(_buildAchievementTile),
      ],
    );
  }

  Widget _statRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildAchievementTile(AchievementDefinition achievement) {
    final claimed = state.claimedAchievements.contains(achievement.id);
    final done = achievement.check(state._statsForUi());

    return ListTile(
      dense: true,
      leading: Icon(
        claimed
            ? Icons.check_circle
            : done
                ? Icons.star
                : Icons.radio_button_unchecked,
        color: claimed
            ? Colors.greenAccent
            : done
                ? Colors.amber
                : Colors.grey,
      ),
      title: Text(achievement.name),
      subtitle: Text(achievement.description),
      trailing: Text('+${achievement.reward}'),
    );
  }

  Future<void> _removeRowWithAd() async {
    final watched = await _ads.showRewarded();
    if (!watched || !mounted) {
      return;
    }
    if (state.removeBottomRow()) {
      _refresh();
    }
    _refresh();
  }

  Future<void> _undoWithAd() async {
    final watched = await _ads.showRewarded();
    if (!watched || !mounted) {
      return;
    }
    state.undoLastMove();
    _refresh();
  }

  Future<void> _doubleCoinsWithAd() async {
    final watched = await _ads.showRewarded();
    if (!watched || !mounted) {
      return;
    }
    state.doubleCoinsUsedThisRun = true;
    _refresh();
  }

  void _endRun() {
    state.finalizeRun(applyDoubleCoins: state.doubleCoinsUsedThisRun);
    state.clearRunAfterCollect();
    _refresh();
    setState(() => _screen = _AppScreen.mainMenu);
  }

  void _collectOffline() {
    final gained = state.collectOfflineCoins(DateTime.now());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Collected $gained coins')),
    );
    _refresh();
  }
}

extension on GameState {
  AchievementStats _statsForUi() => AchievementStats(
        highestTile: highestTileEver > runHighestTile ? highestTileEver : runHighestTile,
        bestRunScore: bestRunScore > runScore ? bestRunScore : runScore,
        totalMerges: totalMerges,
        maxCombo: maxComboEver,
        totalRuns: totalRuns,
        lifetimeCoins: lifetimeCoins,
      );
}