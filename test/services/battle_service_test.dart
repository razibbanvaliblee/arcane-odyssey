import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/models/battle_creature.dart';
import 'package:arcane_odyssey/models/battle_model.dart';
import 'package:arcane_odyssey/models/battle_skill.dart';
import 'package:arcane_odyssey/services/battle_service.dart';
import 'package:arcane_odyssey/data/boss_data.dart';
import 'package:arcane_odyssey/data/creature_skill_data.dart';
import 'package:arcane_odyssey/models/battle_status_effect.dart';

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
      final defendingEnemy = enemy.copyWith(isDefending: true);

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
      final battle = BattleModel(playerTeam: [player], enemyTeam: [enemy]);

      final turnOrder = BattleService.getTurnOrder(battle);

      expect(turnOrder.first.id, 'player_001');
      expect(turnOrder.last.id, 'enemy_001');
    });

    test('Creature yang kalah HP tidak masuk urutan giliran', () {
      final deadEnemy = enemy.copyWith(currentHp: 0);

      final battle = BattleModel(playerTeam: [player], enemyTeam: [deadEnemy]);

      final turnOrder = BattleService.getTurnOrder(battle);

      expect(turnOrder.length, 1);
      expect(turnOrder.first.id, 'player_001');
    });
  });

  group('BattleService - Attack', () {
    test('Serangan mengurangi HP target', () {
      final battle = BattleModel(playerTeam: [player], enemyTeam: [enemy]);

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

      final battle = BattleModel(playerTeam: [player], enemyTeam: [weakEnemy]);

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
      final battle = BattleModel(playerTeam: [player], enemyTeam: [enemy]);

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
      final battle = BattleModel(playerTeam: [player], enemyTeam: [enemy]);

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
      final playerOnCooldown = player.copyWith(signatureCooldown: 2);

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

      final battle = BattleModel(playerTeam: [player], enemyTeam: [enemy]);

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

      final battle = BattleModel(playerTeam: [player], enemyTeam: [enemy]);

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

      final enemyOnCooldown = enemy.copyWith(signatureCooldown: 2);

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

  group('BattleService - Abyssal Kingdom Skills', () {
    final thalrionSkills = CreatureSkillData.getSkillsForCreature(
      'abyssal_001',
    );

    final nerathysSkills = CreatureSkillData.getSkillsForCreature(
      'abyssal_002',
    );

    test('Abyssal Challenge memberikan damage dan menerapkan Taunt', () {
      final thalrion = const BattleCreature(
        id: 'abyssal_001',
        name: 'Thalrion',
        imagePath: '',
        element: 'Water',
        rarity: 'Celestial',
        maxHp: 3200,
        currentHp: 3200,
        attack: 280,
        defense: 260,
        speed: 45,
      );

      // HP dibuat tinggi agar target tetap hidup setelah menerima damage.
      final durableEnemy = const BattleCreature(
        id: 'enemy_taunt_test',
        name: 'Durable Enemy',
        imagePath: '',
        element: 'Fire',
        rarity: 'Legendary',
        maxHp: 2000,
        currentHp: 2000,
        attack: 100,
        defense: 20,
        speed: 20,
      );

      final battle = BattleModel(
        playerTeam: [thalrion],
        enemyTeam: [durableEnemy],
      );

      final skill = thalrionSkills.firstWhere(
        (skill) => skill.id == 'thalrion_signature',
      );

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: thalrion.id,
        targetId: durableEnemy.id,
        skill: skill,
      );

      expect(
        result.enemyTeam.first.currentHp,
        lessThan(durableEnemy.currentHp),
      );

      expect(
        result.statusEffects.any(
          (effect) =>
              effect.effectType == BattleEffectType.taunt &&
              effect.targetCreatureId == durableEnemy.id &&
              effect.remainingTurns == 2,
        ),
        isTrue,
      );

      expect(result.playerTeam.first.signatureCooldown, 2);
    });

    test('Kingdom’s Aegis memberikan Shield dan buff DEF seluruh sekutu', () {
      final thalrion = const BattleCreature(
        id: 'abyssal_001',
        name: 'Thalrion',
        imagePath: '',
        element: 'Water',
        rarity: 'Celestial',
        maxHp: 3200,
        currentHp: 3200,
        attack: 280,
        defense: 260,
        speed: 45,
      );

      final ally = const BattleCreature(
        id: 'ally_001',
        name: 'Allied Guardian',
        imagePath: '',
        element: 'Light',
        rarity: 'Legendary',
        maxHp: 1000,
        currentHp: 1000,
        attack: 100,
        defense: 100,
        speed: 40,
      );

      final battle = BattleModel(
        playerTeam: [thalrion, ally],
        enemyTeam: [enemy],
      );

      final skill = thalrionSkills.firstWhere(
        (skill) => skill.id == 'thalrion_ultimate',
      );

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: thalrion.id,
        targetId: thalrion.id,
        skill: skill,
        availableEssence: 125,
      );

      expect(result.playerTeam[0].shieldHp, 1120);
      expect(result.playerTeam[1].shieldHp, 350);

      for (final creature in result.playerTeam) {
        expect(
          result.statusEffects.any(
            (effect) =>
                effect.targetCreatureId == creature.id &&
                effect.affectedStat == SkillStat.defense &&
                effect.statMultiplier == 0.50 &&
                effect.remainingTurns == 2,
          ),
          isTrue,
        );

        expect(
          result.statusEffects.any(
            (effect) =>
                effect.targetCreatureId == creature.id &&
                effect.effectType == BattleEffectType.shield &&
                effect.remainingTurns == 2,
          ),
          isTrue,
        );
      }

      expect(result.playerTeam.first.ultimateCooldown, 4);
    });

    test('Tidal Lance memberikan damage single-target', () {
      final nerathys = const BattleCreature(
        id: 'abyssal_002',
        name: 'Nerathys',
        imagePath: '',
        element: 'Water',
        rarity: 'Divine',
        maxHp: 1850,
        currentHp: 1850,
        attack: 440,
        defense: 135,
        speed: 78,
      );

      final battle = BattleModel(playerTeam: [nerathys], enemyTeam: [enemy]);

      final skill = nerathysSkills.firstWhere(
        (skill) => skill.id == 'nerathys_signature',
      );

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: nerathys.id,
        targetId: enemy.id,
        skill: skill,
      );

      expect(result.enemyTeam.first.currentHp, lessThan(enemy.currentHp));

      expect(result.playerTeam.first.signatureCooldown, 2);
    });

    test('Ocean’s Judgment memberikan damage dan healing seluruh sekutu', () {
      final nerathys = const BattleCreature(
        id: 'abyssal_002',
        name: 'Nerathys',
        imagePath: '',
        element: 'Water',
        rarity: 'Divine',
        maxHp: 1850,
        currentHp: 1000,
        attack: 440,
        defense: 135,
        speed: 78,
      );

      final ally = const BattleCreature(
        id: 'ally_002',
        name: 'Allied Guardian',
        imagePath: '',
        element: 'Light',
        rarity: 'Legendary',
        maxHp: 1000,
        currentHp: 500,
        attack: 100,
        defense: 100,
        speed: 40,
      );

      final durableEnemy = const BattleCreature(
        id: 'enemy_ocean_test',
        name: 'Abyssal Training Dummy',
        imagePath: '',
        element: 'Earth',
        rarity: 'Legendary',
        maxHp: 10000,
        currentHp: 10000,
        attack: 100,
        defense: 20,
        speed: 20,
      );

      final battle = BattleModel(
        playerTeam: [nerathys, ally],
        enemyTeam: [durableEnemy],
      );

      final skill = nerathysSkills.firstWhere(
        (skill) => skill.id == 'nerathys_ultimate',
      );

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: nerathys.id,
        targetId: durableEnemy.id,
        skill: skill,
        availableEssence: 125,
      );

      // Damage single-target.
      expect(
        result.enemyTeam.first.currentHp,
        lessThan(durableEnemy.currentHp),
      );

      // Healing 1.5x ATK = 660 HP untuk setiap sekutu.
      expect(result.playerTeam[0].currentHp, 1660);
      expect(result.playerTeam[1].currentHp, 1000);

      // Tidak menyerang musuh lain atau mengubah tim musuh lainnya.
      expect(result.enemyTeam.length, 1);

      expect(result.playerTeam.first.ultimateCooldown, 4);

      expect(
        result.battleLogs.any(
          (log) => log.contains('memulihkan') && log.contains('HP'),
        ),
        isTrue,
      );
    });
  });

  group('BattleService - Eternal Reaper Skills', () {
    final boss = BossData.eternalReaper.creature;

    test('Soul Rend memberikan damage dan debuff DEF -15%', () {
      final battle = BattleModel(playerTeam: [player], enemyTeam: [boss]);

      final skill = BossData.eternalReaper.phases[0].skills[0];

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: boss.id,
        targetId: player.id,
        skill: skill,
        useBossCooldown: true,
      );

      expect(result.playerTeam.first.currentHp, lessThan(400));

      final effect = result.statusEffects.single;

      expect(effect.targetCreatureId, player.id);
      expect(effect.affectedStat, SkillStat.defense);
      expect(effect.statMultiplier, -0.15);
      expect(effect.remainingTurns, 2);

      expect(result.bossSkillCooldowns[skill.id], skill.cooldown);
    });

    test('Soul Harvest memberikan damage area dan memulihkan HP boss', () {
      final injuredBoss = boss.copyWith(currentHp: 5000);

      final battle = BattleModel(
        playerTeam: [player, enemy],
        enemyTeam: [injuredBoss],
      );

      final skill = BossData.eternalReaper.phases[0].skills[1];

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: boss.id,
        targetId: player.id,
        skill: skill,
        useBossCooldown: true,
      );

      expect(result.playerTeam[0].currentHp, lessThan(400));
      expect(result.playerTeam[1].currentHp, lessThan(300));

      expect(result.enemyTeam.first.currentHp, greaterThan(5000));

      expect(result.bossSkillCooldowns[skill.id], skill.cooldown);
    });

    test('Deathly Chains memberikan damage area dan debuff SPD -20%', () {
      final battle = BattleModel(
        playerTeam: [player, enemy],
        enemyTeam: [boss],
      );

      final skill = BossData.eternalReaper.phases[1].skills[2];

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: boss.id,
        targetId: player.id,
        skill: skill,
        useBossCooldown: true,
      );

      expect(result.playerTeam[0].currentHp, lessThan(400));
      expect(result.playerTeam[1].currentHp, lessThan(300));
      expect(result.statusEffects, hasLength(2));

      for (final effect in result.statusEffects) {
        expect(effect.affectedStat, SkillStat.speed);
        expect(effect.statMultiplier, -0.2);
        expect(effect.remainingTurns, 2);
      }
    });

    test("Reaper's Judgment memberikan damage dan debuff ATK -15%", () {
      final durablePlayer = BattleCreature(
        id: 'durable_player',
        name: 'Durable Player',
        imagePath: '',
        element: 'Fire',
        rarity: 'Legendary',
        maxHp: 1000,
        currentHp: 1000,
        attack: 100,
        defense: 30,
        speed: 40,
      );

      final battle = BattleModel(
        playerTeam: [durablePlayer],
        enemyTeam: [boss],
      );

      final skill = BossData.eternalReaper.phases[1].skills[3];

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: boss.id,
        targetId: durablePlayer.id,
        skill: skill,
        useBossCooldown: true,
      );

      expect(result.playerTeam.first.currentHp, lessThan(1000));

      final effect = result.statusEffects.single;

      expect(effect.targetCreatureId, durablePlayer.id);
      expect(effect.affectedStat, SkillStat.attack);
      expect(effect.statMultiplier, -0.15);
      expect(effect.remainingTurns, 2);
    });

    test('Eternal Oblivion memberikan damage area dan debuff ATK -20%', () {
      final durablePlayer = BattleCreature(
        id: 'durable_player',
        name: 'Durable Player',
        imagePath: '',
        element: 'Fire',
        rarity: 'Legendary',
        maxHp: 1000,
        currentHp: 1000,
        attack: 100,
        defense: 30,
        speed: 40,
      );

      final durableEnemy = BattleCreature(
        id: 'durable_enemy',
        name: 'Durable Enemy',
        imagePath: '',
        element: 'Nature',
        rarity: 'Rare',
        maxHp: 1000,
        currentHp: 1000,
        attack: 40,
        defense: 20,
        speed: 20,
      );

      final battle = BattleModel(
        playerTeam: [durablePlayer, durableEnemy],
        enemyTeam: [boss],
      );

      final skill = BossData.eternalReaper.phases[2].skills[4];

      final result = BattleService.useSkill(
        battle: battle,
        attackerId: boss.id,
        targetId: durablePlayer.id,
        skill: skill,
        useBossCooldown: true,
      );

      expect(result.playerTeam[0].currentHp, lessThan(1000));
      expect(result.playerTeam[1].currentHp, lessThan(1000));
      expect(result.statusEffects, hasLength(2));

      for (final effect in result.statusEffects) {
        expect(effect.affectedStat, SkillStat.attack);
        expect(effect.statMultiplier, -0.2);
        expect(effect.remainingTurns, 2);
      }
    });
  });

  group('BattleModel - Battle Status', () {
    test('Status Victory ketika semua musuh kalah', () {
      final deadEnemy = enemy.copyWith(currentHp: 0);

      final battle = BattleModel(playerTeam: [player], enemyTeam: [deadEnemy]);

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
