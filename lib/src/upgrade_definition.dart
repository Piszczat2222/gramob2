class UpgradeDefinition {
  const UpgradeDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.baseCost,
    required this.costScale,
    required this.maxLevel,
  });

  final String id;
  final String name;
  final String description;
  final int baseCost;
  final double costScale;
  final int maxLevel;

  int costForLevel(int currentLevel) {
    if (currentLevel >= maxLevel) {
      return 0;
    }
    var cost = baseCost.toDouble();
    for (var i = 0; i < currentLevel; i++) {
      cost *= costScale;
    }
    return cost.round();
  }
}

const upgradeCatalog = <UpgradeDefinition>[
  UpgradeDefinition(
    id: 'stronger_blocks',
    name: 'Stronger Blocks',
    description: 'More 4-blocks instead of 2 when pieces spawn.',
    baseCost: 20,
    costScale: 2.0,
    maxLevel: 8,
  ),
  UpgradeDefinition(
    id: 'slower_fall',
    name: 'Slower Fall',
    description: 'Blocks fall 8% slower per level.',
    baseCost: 25,
    costScale: 2.1,
    maxLevel: 8,
  ),
  UpgradeDefinition(
    id: 'wider_board',
    name: 'Wider Board',
    description: 'Unlock a 6th column (one-time at level 1).',
    baseCost: 80,
    costScale: 1.0,
    maxLevel: 1,
  ),
  UpgradeDefinition(
    id: 'coin_bonus',
    name: 'Coin Bonus',
    description: '+12% coins from merges per level.',
    baseCost: 30,
    costScale: 2.2,
    maxLevel: 10,
  ),
  UpgradeDefinition(
    id: 'combo_window',
    name: 'Combo Window',
    description: '+300ms combo timer per level.',
    baseCost: 35,
    costScale: 2.0,
    maxLevel: 6,
  ),
  UpgradeDefinition(
    id: 'offline_cap',
    name: 'Offline Cap',
    description: '+2 hours offline coin cap per level.',
    baseCost: 50,
    costScale: 2.5,
    maxLevel: 4,
  ),
  UpgradeDefinition(
    id: 'merge_bonus',
    name: 'Merge Bonus',
    description: '+10% score from merges per level.',
    baseCost: 28,
    costScale: 2.1,
    maxLevel: 8,
  ),
  UpgradeDefinition(
    id: 'lucky_start',
    name: 'Lucky Start',
    description: 'Start each run with a free 4-block at the bottom.',
    baseCost: 45,
    costScale: 2.4,
    maxLevel: 1,
  ),
];

UpgradeDefinition? upgradeById(String id) {
  for (final upgrade in upgradeCatalog) {
    if (upgrade.id == id) {
      return upgrade;
    }
  }
  return null;
}
