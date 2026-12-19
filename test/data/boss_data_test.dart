
import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/data/boss_data.dart';
import 'package:arcane_odyssey/models/battle_skill.dart';

void main() {
  group('BossData', () {
    test('Contains all four regional Bosses', () {
      expect(BossData.getAll().length, 4);
      expect(BossData.findById('boss_forest_001'), isNotNull);
      expect(BossData.findById('boss_volcano_001'), isNotNull);
      expect(BossData.findById('boss_frozen_001'), isNotNull);
      expect(BossData.findById('boss_abyssal_001'), isNotNull);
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
        (skill) =>
            skill.id == 'abyssal_overlord_annihilation_judgment',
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

      expect(BossData.findByRegion('unknown_region'), isNull);
    });

    test('Unknown Boss ID returns null', () {
      expect(BossData.findById('unknown_boss'), isNull);
    });
  });
}
