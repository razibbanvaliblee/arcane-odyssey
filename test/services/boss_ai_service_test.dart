import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:arcane_odyssey/models/battle_creature.dart';
import 'package:arcane_odyssey/models/battle_model.dart';
import 'package:arcane_odyssey/models/battle_skill.dart';
import 'package:arcane_odyssey/models/boss_model.dart';
import 'package:arcane_odyssey/services/boss_ai_service.dart';

void main() {
  late BossAIService ai;

  const bossCreature = BattleCreature(
    id: 'test_boss',
    name: 'Test Boss',
    imagePath: '',
    element: 'Dark',
    rarity: 'Boss',
    maxHp: 1000,
    currentHp: 1000,
    attack: 200,
    defense: 50,
    speed: 30,
  );

  const playerOne = BattleCreature(
    id: 'player_1',
    name: 'Player One',
    imagePath: '',
    element: 'Fire',
    rarity: 'Legendary',
    maxHp: 1000,
    currentHp: 1000,
    attack: 100,
    defense: 20,
    speed: 20,
  );

  const playerTwo = BattleCreature(
    id: 'player_2',
    name: 'Player Two',
    imagePath: '',
    element: 'Water',
    rarity: 'Legendary',
    maxHp: 1000,
    currentHp: 500,
    attack: 100,
    defense: 20,
    speed: 15,
  );

  const singleAttack = BattleSkill(
    id: 'test_single_attack',
    name: 'Test Strike',
    description: 'A single-target attack.',
    type: SkillType.damage,
    target: SkillTarget.singleEnemy,
    powerMultiplier: 1.5,
    cooldown: 2,
  );

  const areaAttack = BattleSkill(
    id: 'test_area_attack',
    name: 'Test Explosion',
    description: 'An area attack.',
    type: SkillType.damage,
    target: SkillTarget.allEnemies,
    powerMultiplier: 1.0,
    cooldown: 2,
  );

  const testBoss = BossDefinition(
    id: 'test_boss',
    regionId: 'test_region',
    title: 'Test Boss',
    creature: bossCreature,
    phases: [
      BossPhase(
        phaseNumber: 1,
        name: 'Phase One',
        description: 'First phase.',
        hpThreshold: 1.0,
        attackMultiplier: 1.0,
        skills: [singleAttack],
      ),
      BossPhase(
        phaseNumber: 2,
        name: 'Phase Two',
        description: 'Second phase.',
        hpThreshold: 0.5,
        attackMultiplier: 2.0,
        skills: [singleAttack],
      ),
    ],
  );

  BattleModel createBattle({
    int bossHp = 1000,
    List<BattleCreature>? players,
    BattleStatus status = BattleStatus.ongoing,
    Map<String, int> cooldowns = const {},
    Map<String, int> phases = const {},
  }) {
    return BattleModel(
      playerTeam: players ?? [playerOne],
      enemyTeam: [bossCreature.copyWith(currentHp: bossHp)],
      status: status,
      bossSkillCooldowns: cooldowns,
      bossPhaseNumbers: phases,
    );
  }

  setUp(() {
    ai = BossAIService(random: Random(1));
  });

  group('BossAIService', () {
    test('uses the skill available in the current phase', () {
      final battle = createBattle();

      final result = ai.executeTurn(battle: battle, boss: testBoss);

      expect(result.actionName, 'Test Strike');
      expect(result.battle.bossSkillCooldowns[singleAttack.id], 2);
      expect(result.battle.playerTeam.first.currentHp, lessThan(1000));
    });

    test('targets the player with the lowest HP', () {
      final battle = createBattle(players: [playerOne, playerTwo]);

      final result = ai.executeTurn(battle: battle, boss: testBoss);

      expect(result.battle.playerTeam[0].currentHp, 1000);
      expect(result.battle.playerTeam[1].currentHp, lessThan(500));
    });

    test('area skill damages all living player targets', () {
      const areaBoss = BossDefinition(
        id: 'test_boss',
        regionId: 'test_region',
        title: 'Area Test Boss',
        creature: bossCreature,
        phases: [
          BossPhase(
            phaseNumber: 1,
            name: 'Area Phase',
            description: 'Area attack phase.',
            hpThreshold: 1.0,
            skills: [areaAttack],
          ),
        ],
      );

      final battle = createBattle(players: [playerOne, playerTwo]);

      final result = ai.executeTurn(battle: battle, boss: areaBoss);

      expect(result.actionName, 'Test Explosion');
      expect(result.battle.playerTeam[0].currentHp, lessThan(1000));
      expect(result.battle.playerTeam[1].currentHp, lessThan(500));
    });

    test('uses basic attack when all boss skills are on cooldown', () {
      final battle = createBattle(cooldowns: {singleAttack.id: 2});

      final result = ai.executeTurn(battle: battle, boss: testBoss);

      expect(result.actionName, 'Basic Attack');
      expect(result.battle.playerTeam.first.currentHp, lessThan(1000));
      expect(result.battle.bossSkillCooldowns[singleAttack.id], 2);
    });

    test('detects phase from boss HP when no phase is stored', () {
      final battle = createBattle(bossHp: 400);

      final result = ai.executeTurn(battle: battle, boss: testBoss);

      expect(result.phase.phaseNumber, 2);
    });

    test('uses stored phase instead of recalculating from HP', () {
      final battle = createBattle(bossHp: 400, phases: {'test_boss': 1});

      final result = ai.executeTurn(battle: battle, boss: testBoss);

      expect(result.phase.phaseNumber, 1);
    });

    test('phase multiplier increases damage output', () {
      final phaseOneBattle = createBattle(
        players: [playerOne],
        phases: {'test_boss': 1},
      );

      final phaseTwoBattle = createBattle(
        players: [playerOne],
        phases: {'test_boss': 2},
      );

      final phaseOneResult = ai.executeTurn(
        battle: phaseOneBattle,
        boss: testBoss,
      );

      final phaseTwoResult = ai.executeTurn(
        battle: phaseTwoBattle,
        boss: testBoss,
      );

      final phaseOneDamage =
          1000 - phaseOneResult.battle.playerTeam.first.currentHp;

      final phaseTwoDamage =
          1000 - phaseTwoResult.battle.playerTeam.first.currentHp;

      expect(phaseTwoDamage, greaterThan(phaseOneDamage));
    });

    test('does nothing when boss is defeated', () {
      final battle = createBattle(bossHp: 0);

      final result = ai.executeTurn(battle: battle, boss: testBoss);

      expect(result.actionName, 'No Action');
      expect(identical(result.battle, battle), isTrue);
    });

    test('does nothing when battle is already finished', () {
      final battle = createBattle(status: BattleStatus.victory);

      final result = ai.executeTurn(battle: battle, boss: testBoss);

      expect(result.actionName, 'No Action');
      expect(identical(result.battle, battle), isTrue);
    });

    test('does nothing when no living player targets remain', () {
      final defeatedPlayer = playerOne.copyWith(currentHp: 0);

      final battle = createBattle(players: [defeatedPlayer]);

      final result = ai.executeTurn(battle: battle, boss: testBoss);

      expect(result.actionName, 'No Target');
      expect(identical(result.battle, battle), isTrue);
    });
  });
}
