
import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/models/battle_creature.dart';
import 'package:arcane_odyssey/models/battle_model.dart';
import 'package:arcane_odyssey/models/battle_skill.dart';
import 'package:arcane_odyssey/models/battle_status_effect.dart';
import 'package:arcane_odyssey/services/auto_battle_service.dart';

void main() {
  late BattleCreature player;
  late BattleCreature enemy;

  setUp(() {
    player = const BattleCreature(
      id: 'creature_001',
      name: 'Emberfox',
      imagePath: '',
      element: 'Fire',
      rarity: 'Common',
      maxHp: 300,
      currentHp: 300,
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
      maxHp: 1000,
      currentHp: 1000,
      attack: 50,
      defense: 20,
      speed: 20,
    );
  });

  group('AutoBattleService', () {
    test('Mengembalikan null jika battle sudah selesai', () {
      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
        status: BattleStatus.victory,
      );

      final decision = AutoBattleService.chooseAction(
        battle: battle,
        actorId: player.id,
        availableEssence: 100,
      );

      expect(decision, isNull);
    });

    test('Mengembalikan null jika giliran bukan creature pemain', () {
      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
      );

      final decision = AutoBattleService.chooseAction(
        battle: battle,
        actorId: enemy.id,
        availableEssence: 100,
      );

      expect(decision, isNull);
    });

    test('Memilih Signature Skill damage ketika lebih efektif', () {
      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
      );

      final decision = AutoBattleService.chooseAction(
        battle: battle,
        actorId: player.id,
        availableEssence: 0,
      );

      expect(decision, isNotNull);
      expect(decision!.type, AutoBattleActionType.skill);
      expect(decision.skill!.id, 'emberfox_signature');
      expect(decision.targetId, enemy.id);
    });

    test('Memilih Ultimate area ketika Essence cukup dan musuh banyak', () {
      const secondEnemy = BattleCreature(
        id: 'enemy_002',
        name: 'Ancient Treant',
        imagePath: '',
        element: 'Nature',
        rarity: 'Rare',
        maxHp: 1000,
        currentHp: 1000,
        attack: 50,
        defense: 20,
        speed: 20,
      );

      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy, secondEnemy],
      );

      final decision = AutoBattleService.chooseAction(
        battle: battle,
        actorId: player.id,
        availableEssence: 5,
      );

      expect(decision, isNotNull);
      expect(decision!.type, AutoBattleActionType.skill);
      expect(decision.skill!.id, 'emberfox_ultimate');
    });

    test('Tidak memilih Ultimate jika Essence tidak cukup', () {
      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy],
      );

      final decision = AutoBattleService.chooseAction(
        battle: battle,
        actorId: player.id,
        availableEssence: 0,
      );

      expect(decision, isNotNull);
      expect(decision!.skill!.essenceCost, 0);
    });

    test('Memilih heal ketika HP sendiri sangat rendah', () {
      const mistling = BattleCreature(
        id: 'creature_002',
        name: 'Mistling',
        imagePath: '',
        element: 'Water',
        rarity: 'Common',
        maxHp: 300,
        currentHp: 50,
        attack: 100,
        defense: 30,
        speed: 40,
      );

      final battle = BattleModel(
        playerTeam: [mistling],
        enemyTeam: [enemy],
      );

      final decision = AutoBattleService.chooseAction(
        battle: battle,
        actorId: mistling.id,
        availableEssence: 0,
      );

      expect(decision, isNotNull);
      expect(decision!.type, AutoBattleActionType.skill);
      expect(decision.skill!.id, 'mistling_signature');
    });

    test('Tidak menggunakan buff jika efek yang sama masih aktif', () {
      const pebblet = BattleCreature(
        id: 'creature_004',
        name: 'Pebblet',
        imagePath: '',
        element: 'Earth',
        rarity: 'Common',
        maxHp: 300,
        currentHp: 300,
        attack: 100,
        defense: 30,
        speed: 40,
      );

      final battle = BattleModel(
        playerTeam: [pebblet],
        enemyTeam: [enemy],
        statusEffects: [
          const BattleStatusEffect(
            id: 'existing_buff',
            targetCreatureId: 'creature_004',
            sourceCreatureId: 'creature_004',
            skillName: 'Ancient Stone Shell',
            type: SkillType.buff,
            affectedStat: SkillStat.defense,
            statMultiplier: 0.65,
            remainingTurns: 2,
          ),
        ],
      );

      final decision = AutoBattleService.chooseAction(
        battle: battle,
        actorId: pebblet.id,
        availableEssence: 100,
      );

      expect(decision, isNotNull);
      expect(
        decision!.skill?.id,
        isNot('pebblet_ultimate'),
      );
    });

    test('Infernal Emperor memilih Signature Skill tanpa Essence', () {
      const infernalEmperor = BattleCreature(
        id: 'limited_001',
        name: 'Infernal Emperor',
        imagePath: '',
        element: 'Fire',
        rarity: 'Legendary',
        maxHp: 500,
        currentHp: 500,
        attack: 150,
        defense: 50,
        speed: 30,
      );

      final battle = BattleModel(
        playerTeam: [infernalEmperor],
        enemyTeam: [enemy],
      );

      final decision = AutoBattleService.chooseAction(
        battle: battle,
        actorId: infernalEmperor.id,
        availableEssence: 0,
      );

      expect(decision, isNotNull);
      expect(decision!.type, AutoBattleActionType.skill);
      expect(decision.skill!.id, 'infernal_emperor_signature');
    });

    test('Infernal Emperor dapat memilih Ultimate Skill', () {
      const infernalEmperor = BattleCreature(
        id: 'limited_001',
        name: 'Infernal Emperor',
        imagePath: '',
        element: 'Fire',
        rarity: 'Legendary',
        maxHp: 500,
        currentHp: 500,
        attack: 150,
        defense: 50,
        speed: 30,
      );

      const secondEnemy = BattleCreature(
        id: 'enemy_002',
        name: 'Ancient Treant',
        imagePath: '',
        element: 'Nature',
        rarity: 'Rare',
        maxHp: 1000,
        currentHp: 1000,
        attack: 50,
        defense: 20,
        speed: 20,
      );

      final battle = BattleModel(
        playerTeam: [infernalEmperor],
        enemyTeam: [enemy, secondEnemy],
      );

      final decision = AutoBattleService.chooseAction(
        battle: battle,
        actorId: infernalEmperor.id,
        availableEssence: 25,
      );

      expect(decision, isNotNull);
      expect(decision!.type, AutoBattleActionType.skill);
      expect(decision.skill!.id, 'infernal_emperor_ultimate');
      expect(decision.skill!.essenceCost, 25);
    });

    test('Celestial Kitsune memilih Signature Skill untuk healing', () {
      const celestialKitsune = BattleCreature(
        id: 'limited_002',
        name: 'Celestial Kitsune',
        imagePath: '',
        element: 'Light',
        rarity: 'Mythical',
        maxHp: 600,
        currentHp: 50,
        attack: 150,
        defense: 50,
        speed: 30,
      );

      final battle = BattleModel(
        playerTeam: [celestialKitsune],
        enemyTeam: [enemy],
      );

      final decision = AutoBattleService.chooseAction(
        battle: battle,
        actorId: celestialKitsune.id,
        availableEssence: 0,
      );

      expect(decision, isNotNull);
      expect(decision!.type, AutoBattleActionType.skill);
      expect(decision.skill!.id, 'celestial_kitsune_signature');
    });

    test('Void Archangel dapat memilih Ultimate Skill', () {
      const voidArchangel = BattleCreature(
        id: 'limited_003',
        name: 'Void Archangel',
        imagePath: '',
        element: 'Dark',
        rarity: 'Divine',
        maxHp: 800,
        currentHp: 800,
        attack: 200,
        defense: 70,
        speed: 35,
      );

      const secondEnemy = BattleCreature(
        id: 'enemy_002',
        name: 'Ancient Treant',
        imagePath: '',
        element: 'Nature',
        rarity: 'Rare',
        maxHp: 1000,
        currentHp: 1000,
        attack: 50,
        defense: 20,
        speed: 20,
      );

      final battle = BattleModel(
        playerTeam: [voidArchangel],
        enemyTeam: [enemy, secondEnemy],
      );

      final decision = AutoBattleService.chooseAction(
        battle: battle,
        actorId: voidArchangel.id,
        availableEssence: 50,
      );

      expect(decision, isNotNull);
      expect(decision!.type, AutoBattleActionType.skill);
      expect(decision.skill!.id, 'void_archangel_ultimate');
      expect(decision.skill!.essenceCost, 50);
    });

    test('Memilih target dengan HP paling rendah untuk serangan', () {
      const weakEnemy = BattleCreature(
        id: 'enemy_weak',
        name: 'Weak Forest Guardian',
        imagePath: '',
        element: 'Nature',
        rarity: 'Rare',
        maxHp: 1000,
        currentHp: 50,
        attack: 50,
        defense: 20,
        speed: 20,
      );

      final battle = BattleModel(
        playerTeam: [player],
        enemyTeam: [enemy, weakEnemy],
      );

      final decision = AutoBattleService.chooseAction(
        battle: battle,
        actorId: player.id,
        availableEssence: 0,
      );

      expect(decision, isNotNull);
      expect(decision!.targetId, weakEnemy.id);
    });
  });
}
