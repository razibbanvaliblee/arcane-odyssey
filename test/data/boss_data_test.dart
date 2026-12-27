import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/data/boss_data.dart';
import 'package:arcane_odyssey/models/battle_skill.dart';

void main() {
  group('BossData', () {
    test('Contains all eight regional Bosses', () {
      expect(BossData.getAll().length, 9);
      expect(BossData.findById('boss_forest_001'), isNotNull);
      expect(BossData.findById('boss_volcano_001'), isNotNull);
      expect(BossData.findById('boss_frozen_001'), isNotNull);
      expect(BossData.findById('boss_abyssal_001'), isNotNull);
      expect(BossData.findById('boss_cursed_001'), isNotNull);
      expect(BossData.findById('boss_autumn_001'), isNotNull);
      expect(BossData.findById('boss_nexus_001'), isNotNull);
      expect(BossData.findById('boss_ashen_001'), isNotNull);
      expect(BossData.findById('boss_kingdom_001'), isNotNull);
    });

    test('Ancient Treant has correct configuration', () {
      final boss = BossData.findById('boss_forest_001')!;

      expect(boss.regionId, 'forest_outskirts');
      expect(boss.creature.name, 'Ancient Treant');
      expect(boss.creature.element, 'Nature');
      expect(boss.creature.maxHp, 1800);
      expect(boss.phases.length, 3);
    });

    test('Infernal Colossus has correct configuration', () {
      final boss = BossData.findById('boss_volcano_001')!;

      expect(boss.regionId, 'ashen_volcano');
      expect(boss.creature.name, 'Infernal Colossus');
      expect(boss.creature.element, 'Fire');
      expect(boss.creature.maxHp, 2400);
      expect(boss.creature.attack, 72);
      expect(boss.creature.defense, 40);
      expect(boss.creature.speed, 20);
      expect(boss.phases.length, 3);
    });

    test('Infernal Colossus has correct phase progression', () {
      final boss = BossData.infernalColossus;

      expect(boss.getPhaseForHp(2400).name, 'Molten Guardian');
      expect(boss.getPhaseForHp(1200).name, 'Awakened Inferno');
      expect(boss.getPhaseForHp(480).name, 'Cataclysmic Wrath');
    });

    test('Infernal Colossus has six unique skills', () {
      final boss = BossData.infernalColossus;
      final skills = boss.phases.expand((phase) => phase.skills).toList();
      final skillIds = skills.map((skill) => skill.id).toSet();

      expect(skillIds.length, skills.length);
      expect(skills.length, 6);
    });

    test('Infernal Flame applies attack debuff to all enemies', () {
      final boss = BossData.infernalColossus;

      final skill = boss.phases[1].skills.firstWhere(
        (skill) => skill.id == 'colossus_infernal_flame',
      );

      expect(skill.type, SkillType.debuff);
      expect(skill.target, SkillTarget.allEnemies);
      expect(skill.affectedStat, SkillStat.attack);
      expect(skill.statMultiplier, -0.2);
      expect(skill.effectDuration, 2);
    });

    test('Frostbound Dragon has correct configuration', () {
      final boss = BossData.findById('boss_frozen_001')!;

      expect(boss.regionId, 'frozen_abyss');
      expect(boss.creature.name, 'Frostbound Dragon');
      expect(boss.creature.element, 'Ice');
      expect(boss.creature.maxHp, 3600);
      expect(boss.creature.attack, 88);
      expect(boss.creature.defense, 48);
      expect(boss.creature.speed, 24);
      expect(boss.phases.length, 3);
    });

    test('Frostbound Dragon has correct phase progression', () {
      final boss = BossData.frostboundDragon;

      expect(boss.getPhaseForHp(3600).name, 'Frozen Guardian');
      expect(boss.getPhaseForHp(1800).name, 'Eternal Blizzard');
      expect(boss.getPhaseForHp(720).name, 'Absolute Zero');
    });

    test('Frostbound Dragon has six unique skills', () {
      final boss = BossData.frostboundDragon;
      final skills = boss.phases.expand((phase) => phase.skills).toList();
      final skillIds = skills.map((skill) => skill.id).toSet();

      expect(skillIds.length, skills.length);
      expect(skills.length, 6);
    });

    test('Frost Curse applies attack debuff to all enemies', () {
      final boss = BossData.frostboundDragon;

      final skill = boss.phases[1].skills.firstWhere(
        (skill) => skill.id == 'frost_dragon_frost_curse',
      );

      expect(skill.type, SkillType.debuff);
      expect(skill.target, SkillTarget.allEnemies);
      expect(skill.affectedStat, SkillStat.attack);
      expect(skill.statMultiplier, -0.2);
      expect(skill.effectDuration, 2);
    });

    // ============================================================
    // ABYSSAL OVERLORD
    // ============================================================

    test('Abyssal Overlord has correct configuration', () {
      final boss = BossData.abyssalOverlord;

      expect(boss.id, 'boss_abyssal_001');
      expect(boss.regionId, 'abyssal_realm');
      expect(boss.title, 'Abyssal Overlord of Abyssal Realm');
      expect(boss.creature.name, 'Abyssal Overlord');
      expect(boss.creature.element, 'Dark');
      expect(boss.creature.rarity, 'Boss');
      expect(boss.creature.maxHp, 5000);
      expect(boss.creature.currentHp, 5000);
      expect(boss.creature.attack, 115);
      expect(boss.creature.defense, 65);
      expect(boss.creature.speed, 30);
      expect(boss.phases.length, 3);
    });

    test('Abyssal Overlord has correct phase progression', () {
      final boss = BossData.abyssalOverlord;

      expect(boss.getPhaseForHp(5000).name, 'Void Emperor');
      expect(boss.getPhaseForHp(2500).name, 'Awakened Abyss');
      expect(boss.getPhaseForHp(1000).name, 'Eternal Oblivion');
    });

    test('Abyssal Overlord has six unique skills', () {
      final boss = BossData.abyssalOverlord;
      final skills = boss.phases.expand((phase) => phase.skills).toList();
      final skillIds = skills.map((skill) => skill.id).toSet();

      expect(skills.length, 6);
      expect(skillIds.length, 6);
    });

    test('Abyssal Overlord has correct phase attack multipliers', () {
      final boss = BossData.abyssalOverlord;

      expect(boss.phases[0].attackMultiplier, 1.0);
      expect(boss.phases[1].attackMultiplier, 1.3);
      expect(boss.phases[2].attackMultiplier, 1.7);
    });

    test('Void Corruption applies attack debuff to all enemies', () {
      final boss = BossData.abyssalOverlord;

      final skill = boss.phases[1].skills.firstWhere(
        (skill) => skill.id == 'abyssal_overlord_void_corruption',
      );

      expect(skill.name, 'Void Corruption');
      expect(skill.type, SkillType.debuff);
      expect(skill.target, SkillTarget.allEnemies);
      expect(skill.affectedStat, SkillStat.attack);
      expect(skill.statMultiplier, -0.2);
      expect(skill.effectDuration, 2);
      expect(skill.cooldown, 4);
    });

    test('Abyssal Overlord has correct ultimate skills', () {
      final boss = BossData.abyssalOverlord;

      final eternalOblivion = boss.phases[2].skills.firstWhere(
        (skill) => skill.id == 'abyssal_overlord_eternal_oblivion',
      );

      final annihilationJudgment = boss.phases[2].skills.firstWhere(
        (skill) => skill.id == 'abyssal_overlord_annihilation_judgment',
      );

      expect(eternalOblivion.type, SkillType.damage);
      expect(eternalOblivion.target, SkillTarget.allEnemies);
      expect(eternalOblivion.powerMultiplier, 2.0);
      expect(eternalOblivion.cooldown, 4);

      expect(annihilationJudgment.type, SkillType.damage);
      expect(annihilationJudgment.target, SkillTarget.singleEnemy);
      expect(annihilationJudgment.powerMultiplier, 2.8);
      expect(annihilationJudgment.cooldown, 4);
    });

    // ============================================================
    // THE ETERNAL REAPER
    // ============================================================

    test('The Eternal Reaper has correct configuration', () {
      final boss = BossData.eternalReaper;

      expect(boss.id, 'boss_cursed_001');
      expect(boss.regionId, 'the_cursed_hollow');
      expect(boss.title, 'God of Eternal Death');
      expect(boss.creature.name, 'The Eternal Reaper');
      expect(boss.creature.element, 'Dark');
      expect(boss.creature.rarity, 'Boss');
      expect(boss.creature.maxHp, 10000);
      expect(boss.creature.currentHp, 10000);
      expect(boss.creature.attack, 230);
      expect(boss.creature.defense, 130);
      expect(boss.creature.speed, 60);
      expect(boss.creature.debuffDurationReduction, 1);
      expect(boss.phases.length, 3);
    });

    test('The Eternal Reaper has correct phase progression', () {
      final boss = BossData.eternalReaper;

      expect(boss.getPhaseForHp(10000).name, 'The Soul Harvester');
      expect(boss.getPhaseForHp(7000).name, 'The Death Ascendant');
      expect(boss.getPhaseForHp(3500).name, 'The Eternal End');
    });

    test('The Eternal Reaper has correct phase attack multipliers', () {
      final boss = BossData.eternalReaper;

      expect(boss.phases[0].attackMultiplier, 1.0);
      expect(boss.phases[1].attackMultiplier, 1.2);
      expect(boss.phases[2].attackMultiplier, 1.45);
    });

    test('The Eternal Reaper has five unique skills', () {
      final boss = BossData.eternalReaper;
      final skills = boss.phases.expand((phase) => phase.skills).toList();
      final skillIds = skills.map((skill) => skill.id).toSet();

      expect(skillIds.length, 5);
      expect(
        skillIds,
        containsAll([
          'eternal_reaper_soul_rend',
          'eternal_reaper_soul_harvest',
          'eternal_reaper_deathly_chains',
          'eternal_reaper_reapers_judgment',
          'eternal_reaper_eternal_oblivion',
        ]),
      );
    });

    test('Eternal Oblivion is only available in Phase 3', () {
      final boss = BossData.eternalReaper;

      final phase1Ids = boss.phases[0].skills.map((skill) => skill.id);
      final phase2Ids = boss.phases[1].skills.map((skill) => skill.id);
      final phase3Ids = boss.phases[2].skills.map((skill) => skill.id);

      expect(phase1Ids, isNot(contains('eternal_reaper_eternal_oblivion')));
      expect(phase2Ids, isNot(contains('eternal_reaper_eternal_oblivion')));
      expect(phase3Ids, contains('eternal_reaper_eternal_oblivion'));
    });

    test('The Eternal Reaper has correct skill cooldowns', () {
      final boss = BossData.eternalReaper;

      for (final phase in boss.phases) {
        for (final skill in phase.skills) {
          expect(skill.cooldown, greaterThan(0));
        }
      }
    });
    // ============================================================
    // SYLVARION - ETERNAL AUTUMN
    // ============================================================

    test('Sylvarion has correct configuration', () {
      final boss = BossData.sylvarion;

      expect(boss.id, 'boss_autumn_001');
      expect(boss.regionId, 'eternal_autumn');
      expect(boss.title, 'Guardian of the Eternal Grove');
      expect(boss.creature.name, 'Sylvarion');
      expect(boss.creature.element, 'Nature');
      expect(boss.creature.rarity, 'Boss');
      expect(boss.creature.maxHp, 14000);
      expect(boss.creature.currentHp, 14000);
      expect(boss.creature.attack, 270);
      expect(boss.creature.defense, 150);
      expect(boss.creature.speed, 66);
      expect(boss.phases.length, 3);
    });

    test('Sylvarion has correct phase progression', () {
      final boss = BossData.sylvarion;

      expect(boss.getPhaseForHp(14000).name, 'Ancient Guardian');
      expect(boss.getPhaseForHp(8000).name, 'Wrath of Autumn');
      expect(boss.getPhaseForHp(3000).name, 'Eternal Overgrowth');
    });

    test('Sylvarion has correct phase attack multipliers', () {
      final boss = BossData.sylvarion;

      expect(boss.phases[0].attackMultiplier, 1.0);
      expect(boss.phases[1].attackMultiplier, 1.3);
      expect(boss.phases[2].attackMultiplier, 1.7);
    });

    test('Sylvarion has six unique skills', () {
      final boss = BossData.sylvarion;
      final skills = boss.phases.expand((phase) => phase.skills).toList();
      final skillIds = skills.map((skill) => skill.id).toSet();

      expect(skills.length, 6);
      expect(skillIds.length, 6);
    });

    test('Sylvarion has correct Phase 1 skills', () {
      final boss = BossData.sylvarion;

      final rootSlam = boss.phases[0].skills.firstWhere(
        (skill) => skill.id == 'sylvarion_root_slam',
      );

      final naturesBlessing = boss.phases[0].skills.firstWhere(
        (skill) => skill.id == 'sylvarion_natures_blessing',
      );

      expect(rootSlam.type, SkillType.damage);
      expect(rootSlam.target, SkillTarget.singleEnemy);
      expect(rootSlam.powerMultiplier, 1.8);
      expect(rootSlam.cooldown, 2);

      expect(naturesBlessing.type, SkillType.heal);
      expect(naturesBlessing.target, SkillTarget.self);
      expect(naturesBlessing.powerMultiplier, 0.8);
      expect(naturesBlessing.cooldown, 3);
    });

    test('Sylvarion has correct Phase 2 skills', () {
      final boss = BossData.sylvarion;

      final fallingLeaves = boss.phases[1].skills.firstWhere(
        (skill) => skill.id == 'sylvarion_falling_leaves',
      );

      final entanglingRoots = boss.phases[1].skills.firstWhere(
        (skill) => skill.id == 'sylvarion_entangling_roots',
      );

      expect(fallingLeaves.type, SkillType.damage);
      expect(fallingLeaves.target, SkillTarget.allEnemies);
      expect(fallingLeaves.powerMultiplier, 1.2);
      expect(fallingLeaves.cooldown, 2);

      expect(entanglingRoots.type, SkillType.damage);
      expect(entanglingRoots.target, SkillTarget.allEnemies);
      expect(entanglingRoots.powerMultiplier, 0.9);
      expect(entanglingRoots.affectedStat, SkillStat.speed);
      expect(entanglingRoots.statMultiplier, -0.2);
      expect(entanglingRoots.effectDuration, 2);
      expect(entanglingRoots.cooldown, 3);
    });

    test('Sylvarion has correct Phase 3 skills', () {
      final boss = BossData.sylvarion;

      final worldrootCataclysm = boss.phases[2].skills.firstWhere(
        (skill) => skill.id == 'sylvarion_worldroot_cataclysm',
      );

      final lastBloom = boss.phases[2].skills.firstWhere(
        (skill) => skill.id == 'sylvarion_last_bloom',
      );

      expect(worldrootCataclysm.type, SkillType.damage);
      expect(worldrootCataclysm.target, SkillTarget.allEnemies);
      expect(worldrootCataclysm.powerMultiplier, 1.8);
      expect(worldrootCataclysm.cooldown, 3);

      expect(lastBloom.type, SkillType.buff);
      expect(lastBloom.target, SkillTarget.self);
      expect(lastBloom.affectedStat, SkillStat.defense);
      expect(lastBloom.statMultiplier, 0.3);
      expect(lastBloom.effectDuration, 2);
      expect(lastBloom.cooldown, 4);
    });

    test('Sylvarion skills have unique IDs and positive cooldowns', () {
      final boss = BossData.sylvarion;
      final skills = boss.phases.expand((phase) => phase.skills).toList();
      final skillIds = skills.map((skill) => skill.id).toSet();

      expect(skillIds.length, skills.length);

      for (final skill in skills) {
        expect(skill.cooldown, greaterThan(0));
      }
    });
    // ============================================================
    // NEXARION - SHATTERED NEXUS
    // ============================================================

    test('Nexarion has correct configuration', () {
      final boss = BossData.nexarion;

      expect(boss.id, 'boss_nexus_001');
      expect(boss.regionId, 'shattered_nexus');
      expect(boss.title, 'The Fractured God');
      expect(boss.creature.name, 'Nexarion');
      expect(boss.creature.element, 'Dark');
      expect(boss.creature.rarity, 'Boss');
      expect(boss.creature.maxHp, 50000);
      expect(boss.creature.currentHp, 50000);
      expect(boss.creature.attack, 850);
      expect(boss.creature.defense, 450);
      expect(boss.creature.speed, 115);
      expect(boss.phases.length, 1);
    });

    test('Nexarion has correct single phase', () {
      final boss = BossData.nexarion;

      expect(boss.phases[0].phaseNumber, 1);
      expect(boss.phases[0].name, 'Fractured God');
      expect(boss.phases[0].hpThreshold, 1.0);
      expect(boss.phases[0].attackMultiplier, 1.0);

      expect(boss.getPhaseForHp(50000).name, 'Fractured God');
      expect(boss.getPhaseForHp(25000).name, 'Fractured God');
      expect(boss.getPhaseForHp(1000).name, 'Fractured God');
    });

    test('Nexarion has two correct skills', () {
      final boss = BossData.nexarion;
      final skills = boss.phases[0].skills;

      expect(skills.length, 2);

      final fracturedStrike = skills.firstWhere(
        (skill) => skill.id == 'nexarion_fractured_strike',
      );

      expect(fracturedStrike.name, 'Fractured Strike');
      expect(fracturedStrike.type, SkillType.damage);
      expect(fracturedStrike.target, SkillTarget.singleEnemy);
      expect(fracturedStrike.powerMultiplier, 1.8);
      expect(fracturedStrike.cooldown, 2);

      final realityCollapse = skills.firstWhere(
        (skill) => skill.id == 'nexarion_reality_collapse',
      );

      expect(realityCollapse.name, 'Reality Collapse');
      expect(realityCollapse.type, SkillType.damage);
      expect(realityCollapse.target, SkillTarget.allEnemies);
      expect(realityCollapse.powerMultiplier, 1.3);
      expect(realityCollapse.cooldown, 3);
    });

    test('Nexarion skills have unique IDs and positive cooldowns', () {
      final skills = BossData.nexarion.phases
          .expand((phase) => phase.skills)
          .toList();

      final skillIds = skills.map((skill) => skill.id).toSet();

      expect(skillIds.length, skills.length);

      for (final skill in skills) {
        expect(skill.cooldown, greaterThan(0));
      }
    });
    // ============================================================
    // VULKAROTH - ASHEN DOMINION
    // ============================================================

    test('Vulkaroth has correct configuration', () {
      final boss = BossData.vulkaroth;

      expect(boss.id, 'boss_ashen_001');
      expect(boss.regionId, 'ashen_dominion');
      expect(boss.title, 'The Ashen Calamity');
      expect(boss.creature.name, 'Vulkaroth');
      expect(boss.creature.element, 'Fire');
      expect(boss.creature.rarity, 'Boss');
      expect(boss.creature.maxHp, 65000);
      expect(boss.creature.currentHp, 65000);
      expect(boss.creature.attack, 950);
      expect(boss.creature.defense, 500);
      expect(boss.creature.speed, 125);
      expect(boss.phases.length, 3);
    });

    test('Vulkaroth has correct phase progression', () {
      final boss = BossData.vulkaroth;

      expect(boss.getPhaseForHp(65000).name, 'Magma Awakening');
      expect(boss.getPhaseForHp(42250).name, 'Ashen Devastation');
      expect(boss.getPhaseForHp(19500).name, 'Calamity Unleashed');
    });

    test('Vulkaroth has correct phase attack multipliers', () {
      final boss = BossData.vulkaroth;

      expect(boss.phases[0].attackMultiplier, 1.0);
      expect(boss.phases[1].attackMultiplier, 1.3);
      expect(boss.phases[2].attackMultiplier, 1.7);
    });

    test('Vulkaroth has nine unique skills', () {
      final boss = BossData.vulkaroth;
      final skills = boss.phases.expand((phase) => phase.skills).toList();
      final skillIds = skills.map((skill) => skill.id).toSet();

      expect(skills.length, 8);
      expect(skillIds.length, skills.length);
    });

    test('Vulkaroth has correct Phase 1 skills', () {
      final boss = BossData.vulkaroth;

      final magmaCrush = boss.phases[0].skills.firstWhere(
        (skill) => skill.id == 'vulkaroth_magma_crush',
      );

      final ashenBurst = boss.phases[0].skills.firstWhere(
        (skill) => skill.id == 'vulkaroth_ashen_burst',
      );

      expect(magmaCrush.type, SkillType.damage);
      expect(magmaCrush.target, SkillTarget.singleEnemy);
      expect(magmaCrush.powerMultiplier, 1.8);
      expect(magmaCrush.cooldown, 2);

      expect(ashenBurst.type, SkillType.damage);
      expect(ashenBurst.target, SkillTarget.allEnemies);
      expect(ashenBurst.powerMultiplier, 1.15);
      expect(ashenBurst.cooldown, 3);
    });

    test('Vulkaroth has correct Phase 2 skills', () {
      final boss = BossData.vulkaroth;

      final cataclysm = boss.phases[1].skills.firstWhere(
        (skill) => skill.id == 'vulkaroth_volcanic_cataclysm',
      );

      final corruption = boss.phases[1].skills.firstWhere(
        (skill) => skill.id == 'vulkaroth_ash_corruption',
      );

      final execution = boss.phases[1].skills.firstWhere(
        (skill) => skill.id == 'vulkaroth_molten_execution',
      );

      expect(cataclysm.type, SkillType.damage);
      expect(cataclysm.target, SkillTarget.allEnemies);
      expect(cataclysm.powerMultiplier, 1.5);

      expect(corruption.type, SkillType.debuff);
      expect(corruption.target, SkillTarget.allEnemies);
      expect(corruption.affectedStat, SkillStat.defense);
      expect(corruption.statMultiplier, -0.2);
      expect(corruption.effectDuration, 2);

      expect(execution.type, SkillType.damage);
      expect(execution.target, SkillTarget.singleEnemy);
      expect(execution.powerMultiplier, 2.0);
    });

    test('Vulkaroth has correct Phase 3 skills', () {
      final boss = BossData.vulkaroth;

      final worldEnder = boss.phases[2].skills.firstWhere(
        (skill) => skill.id == 'vulkaroth_world_ender',
      );

      final judgment = boss.phases[2].skills.firstWhere(
        (skill) => skill.id == 'vulkaroth_infernal_judgment',
      );

      final overdrive = boss.phases[2].skills.firstWhere(
        (skill) => skill.id == 'vulkaroth_calamity_overdrive',
      );

      expect(worldEnder.type, SkillType.damage);
      expect(worldEnder.target, SkillTarget.allEnemies);
      expect(worldEnder.powerMultiplier, 1.9);

      expect(judgment.type, SkillType.damage);
      expect(judgment.target, SkillTarget.singleEnemy);
      expect(judgment.powerMultiplier, 2.5);

      expect(overdrive.type, SkillType.buff);
      expect(overdrive.target, SkillTarget.self);
      expect(overdrive.affectedStat, SkillStat.speed);
      expect(overdrive.statMultiplier, 0.25);
      expect(overdrive.effectDuration, 2);
    });

    test('Vulkaroth skills have unique IDs and positive cooldowns', () {
      final boss = BossData.vulkaroth;
      final skills = boss.phases.expand((phase) => phase.skills).toList();
      final skillIds = skills.map((skill) => skill.id).toSet();

      expect(skillIds.length, skills.length);

      for (final skill in skills) {
        expect(skill.cooldown, greaterThan(0));
      }
    });
    // ============================================================
    // ABYSSAL SOVEREIGN - ABYSSAL KINGDOM
    // ============================================================

    test('Abyssal Sovereign has correct configuration', () {
      final boss = BossData.abyssalSovereign;

      expect(boss.id, 'boss_kingdom_001');
      expect(boss.regionId, 'abyssal_kingdom');
      expect(boss.title, 'The Drowned King');
      expect(boss.creature.name, 'Abyssal Sovereign');
      expect(boss.creature.element, 'Water');
      expect(boss.creature.rarity, 'Boss');
      expect(boss.creature.maxHp, 80000);
      expect(boss.creature.currentHp, 80000);
      expect(boss.creature.attack, 1100);
      expect(boss.creature.defense, 600);
      expect(boss.creature.speed, 130);
      expect(boss.phases.length, 3);
    });

    test('Abyssal Sovereign has correct phase progression', () {
      final boss = BossData.abyssalSovereign;

      expect(boss.getPhaseForHp(80000).name, 'The Drowned King');
      expect(boss.getPhaseForHp(52000).name, 'Kingdom of Despair');
      expect(boss.getPhaseForHp(24000).name, 'Eternal Abyss');
    });

    test('Abyssal Sovereign has correct phase attack multipliers', () {
      final boss = BossData.abyssalSovereign;

      expect(boss.phases[0].attackMultiplier, 1.0);
      expect(boss.phases[1].attackMultiplier, 1.3);
      expect(boss.phases[2].attackMultiplier, 1.7);
    });

    test('Abyssal Sovereign has eight unique skills', () {
      final boss = BossData.abyssalSovereign;
      final skills = boss.phases.expand((phase) => phase.skills).toList();
      final skillIds = skills.map((skill) => skill.id).toSet();

      expect(skills.length, 8);
      expect(skillIds.length, skills.length);
    });

    test('Abyssal Sovereign has correct phase skills', () {
      final boss = BossData.abyssalSovereign;

      final tridentStrike = boss.phases[0].skills.firstWhere(
        (skill) => skill.id == 'abyssal_sovereign_trident_strike',
      );

      expect(tridentStrike.type, SkillType.damage);
      expect(tridentStrike.target, SkillTarget.singleEnemy);
      expect(tridentStrike.powerMultiplier, 1.9);
      expect(tridentStrike.cooldown, 2);

      final cursedCurrent = boss.phases[1].skills.firstWhere(
        (skill) => skill.id == 'abyssal_sovereign_cursed_current',
      );

      expect(cursedCurrent.type, SkillType.debuff);
      expect(cursedCurrent.target, SkillTarget.allEnemies);
      expect(cursedCurrent.affectedStat, SkillStat.defense);
      expect(cursedCurrent.statMultiplier, -0.2);
      expect(cursedCurrent.effectDuration, 2);

      final abyssalAnnihilation = boss.phases[2].skills.firstWhere(
        (skill) => skill.id == 'abyssal_sovereign_abyssal_annihilation',
      );

      expect(abyssalAnnihilation.type, SkillType.damage);
      expect(abyssalAnnihilation.target, SkillTarget.allEnemies);
      expect(abyssalAnnihilation.powerMultiplier, 2.0);
      expect(abyssalAnnihilation.cooldown, 4);
    });

    test('Abyssal Sovereign skills have unique IDs and positive cooldowns', () {
      final boss = BossData.abyssalSovereign;
      final skills = boss.phases.expand((phase) => phase.skills).toList();
      final skillIds = skills.map((skill) => skill.id).toSet();

      expect(skillIds.length, skills.length);

      for (final skill in skills) {
        expect(skill.cooldown, greaterThan(0));
      }
    });
    // ============================================================
    // LOOKUP
    // ============================================================

    test('findByRegion returns the correct Boss', () {
      expect(
        BossData.findByRegion('forest_outskirts')?.creature.name,
        'Ancient Treant',
      );

      expect(
        BossData.findByRegion('ashen_volcano')?.creature.name,
        'Infernal Colossus',
      );

      expect(
        BossData.findByRegion('frozen_abyss')?.creature.name,
        'Frostbound Dragon',
      );

      expect(
        BossData.findByRegion('abyssal_realm')?.creature.name,
        'Abyssal Overlord',
      );

      expect(
        BossData.findByRegion('the_cursed_hollow')?.creature.name,
        'The Eternal Reaper',
      );
      expect(
        BossData.findByRegion('eternal_autumn')?.creature.name,
        'Sylvarion',
      );
      expect(
        BossData.findByRegion('shattered_nexus')?.creature.name,
        'Nexarion',
      );
      expect(
        BossData.findByRegion('ashen_dominion')?.creature.name,
        'Vulkaroth',
      );
      expect(
        BossData.findByRegion('abyssal_kingdom')?.creature.name,
        'Abyssal Sovereign',
      );
      expect(BossData.findByRegion('unknown_region'), isNull);
    });

    test('Unknown Boss ID returns null', () {
      expect(BossData.findById('unknown_boss'), isNull);
    });
  });
}
