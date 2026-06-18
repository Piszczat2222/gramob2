class AchievementDefinition {
  const AchievementDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.reward,
    required this.check,
  });

  final String id;
  final String name;
  final String description;
  final int reward;
  final bool Function(AchievementStats stats) check;
}

class AchievementStats {
  const AchievementStats({
    required this.highestTile,
    required this.bestRunScore,
    required this.totalMerges,
    required this.maxCombo,
    required this.totalRuns,
    required this.lifetimeCoins,
  });

  final int highestTile;
  final int bestRunScore;
  final int totalMerges;
  final int maxCombo;
  final int totalRuns;
  final int lifetimeCoins;
}

final achievementCatalog = <AchievementDefinition>[
  AchievementDefinition(
    id: 'tile_64',
    name: 'Warm Up',
    description: 'Reach tile 64 in a run.',
    reward: 8,
    check: (s) => s.highestTile >= 64,
  ),
  AchievementDefinition(
    id: 'tile_128',
    name: 'Heating Up',
    description: 'Reach tile 128 in a run.',
    reward: 15,
    check: (s) => s.highestTile >= 128,
  ),
  AchievementDefinition(
    id: 'tile_256',
    name: 'On Fire',
    description: 'Reach tile 256 in a run.',
    reward: 25,
    check: (s) => s.highestTile >= 256,
  ),
  AchievementDefinition(
    id: 'tile_512',
    name: 'Fusion',
    description: 'Reach tile 512 in a run.',
    reward: 40,
    check: (s) => s.highestTile >= 512,
  ),
  AchievementDefinition(
    id: 'tile_1024',
    name: 'Supernova',
    description: 'Reach tile 1024 in a run.',
    reward: 70,
    check: (s) => s.highestTile >= 1024,
  ),
  AchievementDefinition(
    id: 'tile_2048',
    name: 'Legend',
    description: 'Reach tile 2048 in a run.',
    reward: 120,
    check: (s) => s.highestTile >= 2048,
  ),
  AchievementDefinition(
    id: 'score_500',
    name: 'Solid Run',
    description: 'Score 500+ in one run.',
    reward: 10,
    check: (s) => s.bestRunScore >= 500,
  ),
  AchievementDefinition(
    id: 'score_3000',
    name: 'Big Run',
    description: 'Score 3000+ in one run.',
    reward: 30,
    check: (s) => s.bestRunScore >= 3000,
  ),
  AchievementDefinition(
    id: 'combo_3',
    name: 'Combo x3',
    description: 'Hit a 3-chain combo.',
    reward: 12,
    check: (s) => s.maxCombo >= 3,
  ),
  AchievementDefinition(
    id: 'combo_5',
    name: 'Combo x5',
    description: 'Hit a 5-chain combo.',
    reward: 35,
    check: (s) => s.maxCombo >= 5,
  ),
  AchievementDefinition(
    id: 'runs_10',
    name: 'Persistent',
    description: 'Complete 10 runs.',
    reward: 15,
    check: (s) => s.totalRuns >= 10,
  ),
  AchievementDefinition(
    id: 'runs_50',
    name: 'Dedicated',
    description: 'Complete 50 runs.',
    reward: 50,
    check: (s) => s.totalRuns >= 50,
  ),
  AchievementDefinition(
    id: 'merges_100',
    name: 'Merger',
    description: 'Perform 100 total merges.',
    reward: 20,
    check: (s) => s.totalMerges >= 100,
  ),
  AchievementDefinition(
    id: 'coins_500',
    name: 'Coin Collector',
    description: 'Earn 500 lifetime coins.',
    reward: 25,
    check: (s) => s.lifetimeCoins >= 500,
  ),
];
