
import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/models/battle_creature.dart';
import 'package:arcane_odyssey/models/battle_model.dart';
import 'package:arcane_odyssey/models/battle_skill.dart';
import 'package:arcane_odyssey/services/battle_service.dart';

void main() {
  late BattleCreature player;
  late BattleCreature enemy;

  setUp(() {
    player = const BattleCreature(
      id: 'player_001',
      name: 'Flame Dragon',
      imagePath: '',
      element: 'Fire',
      rarity: 'Legendary',
      maxHp: 400,
      currentHp: 400,
      attack: 100,
      defense: 30,
      speed: 40,
    );

    enemy = const BattleCreature(
      id: 'enemy_001',
      name: 'Forest Guardian',
      imagePath: '',
      element: 'Nature',
      rarity: 'Rare',
      maxHp: 300,
      currentHp: 300,
      attack: 40,
      defense: 20,
      speed: 20,
    );
  });

  group('BattleService - Damage Calculation', () {
    test('Menghitung damage tanpa bonus elemen', () {
      const neutralEnemy = BattleCreature(
        id: 'enemy_neutral',
        name: 'Neutral Guardian',
        imagePath: '',
        element: 'Water',
        rarity: 'Rare',
        maxHp: 300,
        currentHp: 300,
        attack: 40,
        defense: 20,
        speed: 20,
      );

      final damage = BattleService.calculateDamage(
        attacker: player,
        defender: neutralEnemy,
      );

      expect(damage, 90);
    });

    test('Bonus elemen Fire vs Nature memberikan damage 20%', () {
      final damage = BattleService.calculateDamage(
        attacker: player,
        defender: enemy,
      );

      expect(damage, 110);
    });

    test('Defend mengurangi damage sebesar 50%', () {
      final defendingEnemy = enemy.copyWith(
        isDefending: true,
      );

      final damage = BattleService.calculateDamage(
        attacker: player,
        defender: defendingEnemy,
      );

      expect(damage, 55);
    });

    test('Damage minimum adalah 1', () {
      const strongEnemy = BattleCreature(
        id: 'enemy_002',
        name: 'Iron Golem',
        imagePath: '',
        element: 'Earth',
        rarity: 'Rare',
        maxHp: 500,
        currentHp: 500,
        attack: 10,
        defense: 999,
        speed: 10,
      );

      final damage = BattleService.calculateDamage(
        attacker: player,
        defender: strongEnemy,
      );

      expect(damage, 1);
    });
  });

  group('BattleService - Turn Order', () {
    test('Creature dengan SPD tertinggi bergerak lebih dahulu', () {
      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
      );

      final turnOrder = BattleService.getTurnOrder(battle);

      expect(turnOrder.first.id, 'player_001');
      expect(turnOrder.last.id, 'enemy_001');
    });

    test('Creature yang kalah HP tidak masuk urutan giliran', () {
      final deadEnemy = enemy.copyWith(currentHp: 0);

      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [deadEnemy],
      );

      final turnOrder = BattleService.getTurnOrder(battle);

      expect(turnOrder.length, 1);
      expect(turnOrder.first.id, 'player_001');
    });
  });

  group('BattleService - Attack', () {
    test('Serangan mengurangi HP target', () {
      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
      );

      final result = BattleService.attack(
        battle: battle,
        attackerId: 'player_001',
        defenderId: 'enemy_001',
      );

      expect(result.enemyTeam.first.currentHp, 190);
      expect(result.battleLogs, isNotEmpty);
    });

    test('Serangan memicu Victory ketika musuh kalah', () {
      final weakEnemy = enemy.copyWith(currentHp: 50);

      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [weakEnemy],
      );

      final result = BattleService.attack(
        battle: battle,
        attackerId: 'player_001',
        defenderId: 'enemy_001',
      );

      expect(result.status, BattleStatus.victory);
    });

    test('Battle yang sudah selesai tidak menerima serangan', () {
      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
        status: BattleStatus.victory,
      );

      final result = BattleService.attack(
        battle: battle,
        attackerId: 'player_001',
        defenderId: 'enemy_001',
      );

      expect(result.enemyTeam.first.currentHp, 300);
    });
  });

  group('BattleService - Defend', () {
    test('Defend mengaktifkan pertahanan creature', () {
      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
      );

      final result = BattleService.defend(
        battle: battle,
        creatureId: 'player_001',
      );

      expect(result.playerTeam.first.isDefending, true);
    });
  });

  group('BattleService - Skill', () {
    const fireSkill = BattleSkill(
      id: 'skill_001',
      name: 'Inferno Strike',
      description: 'Serangan api kuat.',
      type: SkillType.damage,
      target: SkillTarget.singleEnemy,
      powerMultiplier: 2.0,
      cooldown: 2,
    );

    test('Signature Skill damage mengurangi HP target', () {
      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
      );

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: 'player_001',
        targetId: 'enemy_001',
        skill: fireSkill,
      );

      expect(result.enemyTeam.first.currentHp, 70);
      expect(result.playerTeam.first.signatureCooldown, 2);
      expect(result.playerTeam.first.ultimateCooldown, 0);
    });

    test('Signature Skill tidak bisa digunakan saat cooldown aktif', () {
      final playerOnCooldown = player.copyWith(
        signatureCooldown: 2,
      );

      final battle = BattleModel(
        playerTeam: [playerOnCooldown],
        enemyTeam: [enemy],
      );

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: 'player_001',
        targetId: 'enemy_001',
        skill: fireSkill,
      );

      expect(result.enemyTeam.first.currentHp, 300);
    });

    test('Ultimate Skill memiliki cooldown terpisah', () {
      const ultimateSkill = BattleSkill(
        id: 'ultimate_001',
        name: 'Inferno Apocalypse',
        description: 'Ultimate api.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 3.0,
        cooldown: 4,
        essenceCost: 5,
      );

      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
      );

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: 'player_001',
        targetId: 'enemy_001',
        skill: ultimateSkill,
        availableEssence: 5,
      );

      expect(result.playerTeam.first.signatureCooldown, 0);
      expect(result.playerTeam.first.ultimateCooldown, 4);
    });

    test('Ultimate tidak bisa digunakan jika Essence tidak cukup', () {
      const ultimateSkill = BattleSkill(
        id: 'ultimate_002',
        name: 'Inferno Apocalypse',
        description: 'Ultimate api.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 3.0,
        cooldown: 4,
        essenceCost: 5,
      );

      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
      );

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: 'player_001',
        targetId: 'enemy_001',
        skill: ultimateSkill,
        availableEssence: 3,
      );

      expect(result.enemyTeam.first.currentHp, 300);
      expect(result.playerTeam.first.ultimateCooldown, 0);
    });

    test('Skill heal memulihkan HP target', () {
      const healSkill = BattleSkill(
        id: 'skill_002',
        name: 'Healing Light',
        description: 'Memulihkan HP.',
        type: SkillType.heal,
        target: SkillTarget.singleAlly,
        powerMultiplier: 1.5,
        cooldown: 3,
      );

      final injuredPlayer = player.copyWith(currentHp: 200);

      final battle = BattleModel(
        playerTeam: [injuredPlayer],
        enemyTeam: [enemy],
      );

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: 'player_001',
        targetId: 'player_001',
        skill: healSkill,
      );

      expect(result.playerTeam.first.currentHp, 350);
      expect(result.playerTeam.first.signatureCooldown, 3);
    });
  });

  group('BattleService - Cooldown', () {
    test('Cooldown hanya berkurang untuk creature yang mendapat giliran', () {
      final playerOnCooldown = player.copyWith(
        signatureCooldown: 2,
        ultimateCooldown: 3,
      );

      final enemyOnCooldown = enemy.copyWith(
        signatureCooldown: 2,
      );

      final battle = BattleModel(
        playerTeam: [playerOnCooldown],
        enemyTeam: [enemyOnCooldown],
      );

      final result = BattleService.reduceCooldownForCreature(
        battle: battle,
        creatureId: 'player_001',
      );

      expect(result.playerTeam.first.signatureCooldown, 1);
      expect(result.playerTeam.first.ultimateCooldown, 2);
      expect(result.enemyTeam.first.signatureCooldown, 2);
    });
  });

  group('BattleModel - Battle Status', () {
    test('Status Victory ketika semua musuh kalah', () {
      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy.copyWith(currentHp: 0)],
      );

      expect(battle.calculatedStatus, BattleStatus.victory);
    });

    test('Status Defeat ketika semua creature pemain kalah', () {
      final battle = BattleModel(
        playerTeam: [player.copyWith(currentHp: 0)],
        enemyTeam: [enemy],
      );

      expect(battle.calculatedStatus, BattleStatus.defeat);
    });
  });
}
