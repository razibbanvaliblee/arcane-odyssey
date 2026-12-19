
class Region {
  final String id;
  final String name;
  final String description;
  final String difficulty;
  final String bossId;
  final String bossName;
  final String? nextRegionId;
  final int normalEnemyCount;
  final int winsRequiredForBoss;
  final String imagePath;

  const Region({
    required this.id,
    required this.name,
    required this.description,
    required this.difficulty,
    required this.bossId,
    required this.bossName,
    this.nextRegionId,
    required this.normalEnemyCount,
    this.winsRequiredForBoss = 10,
    required this.imagePath,
  });
}
