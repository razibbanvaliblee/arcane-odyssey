
import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/data/boss_data.dart';
import 'package:arcane_odyssey/models/battle_skill.dart';

void main() {
  group('BossData', () {
    test('Contains all three regional Bosses', () {
      expect(BossData.getAll().length, 3);
      expect(BossData.findById('boss_forest_001'), isNotNull);
      expect(BossData.findById('boss_volcano_001'), isNotNull);
      expect(BossData.findById('boss_frozen_001'), isNotNull);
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

      expect(BossData.findByRegion('unknown_region'), isNull);
    });

    test('Unknown Boss ID returns null', () {
      expect(BossData.findById('unknown_boss'), isNull);
    });
  });
}
