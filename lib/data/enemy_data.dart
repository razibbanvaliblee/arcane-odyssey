
import '../models/battle_creature.dart';

class EnemyData {
  static const List<BattleCreature> forestEnemies = [
    BattleCreature(
      id: 'enemy_001',
      name: 'Mossling',
      imagePath: 'assets/images/enemies/mossling.png',
      element: 'Nature',
      rarity: 'Common',
      maxHp: 100,
      currentHp: 100,
      attack: 18,
      defense: 8,
      speed: 16,
    ),
    BattleCreature(
      id: 'enemy_002',
      name: 'Ember Wolf',
      imagePath: 'assets/images/enemies/ember_wolf.png',
      element: 'Fire',
      rarity: 'Common',
      maxHp: 115,
      currentHp: 115,
      attack: 23,
      defense: 7,
      speed: 22,
    ),
    BattleCreature(
      id: 'enemy_003',
      name: 'Thornback',
      imagePath: 'assets/images/enemies/thornback.png',
      element: 'Nature',
      rarity: 'Uncommon',
      maxHp: 170,
      currentHp: 170,
      attack: 25,
      defense: 16,
      speed: 12,
    ),
    BattleCreature(
      id: 'enemy_004',
      name: 'Frostfang',
      imagePath: 'assets/images/enemies/frostfang.png',
      element: 'Ice',
      rarity: 'Uncommon',
      maxHp: 145,
      currentHp: 145,
      attack: 30,
      defense: 11,
      speed: 25,
    ),
    BattleCreature(
      id: 'enemy_005',
      name: 'Venom Stalker',
      imagePath: 'assets/images/enemies/venom_stalker.png',
      element: 'Dark',
      rarity: 'Rare',
      maxHp: 210,
      currentHp: 210,
      attack: 38,
      defense: 15,
      speed: 28,
    ),
    BattleCreature(
      id: 'enemy_006',
      name: 'Ancient Treant',
      imagePath: 'assets/images/enemies/ancient_treant.jpeg',
      element: 'Nature',
      rarity: 'Rare',
      maxHp: 300,
      currentHp: 300,
      attack: 35,
      defense: 25,
      speed: 10,
    ),
  ];

  static BattleCreature? findById(String id) {
    for (final enemy in forestEnemies) {
      if (enemy.id == id) {
        return enemy;
      }
    }

    return null;
  }

  static List<BattleCreature> getRandomEnemies(int count) {
    final enemies = List<BattleCreature>.from(forestEnemies);
    enemies.shuffle();

    final selectedCount = count.clamp(1, 3);

    return enemies.take(selectedCount).toList();
  }
}
