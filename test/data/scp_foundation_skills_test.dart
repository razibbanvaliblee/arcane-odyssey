import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/data/creature_skill_data.dart';
import 'package:arcane_odyssey/models/battle_skill.dart';

void main() {
  group('SCP Foundation Skill Data', () {
    const creatures = {
      'scp_foundation_001': {
        'signature': 'Adaptive Ravage',
        'ultimate': 'Evolutionary Extinction',
        'essence': 125,
      },
      'scp_foundation_002': {
        'signature': 'Distressed Pursuit',
        'ultimate': 'Relentless Pursuit',
        'essence': 75,
      },
      'scp_foundation_003': {
        'signature': 'Crimson Dominion',
        'ultimate': 'Apocalypse of the Scarlet King',
        'essence': 175,
      },
      'scp_foundation_004': {
        'signature': 'Divine Intervention',
        'ultimate': 'Creation of Miracles',
        'essence': 125,
      },
      'scp_foundation_005': {
        'signature': 'Narrative Corruption',
        'ultimate': 'The Final Annihilation',
        'essence': 75,
      },
    };

    test('Setiap SCP memiliki tepat dua skill', () {
      for (final id in creatures.keys) {
        final skills = CreatureSkillData.getSkillsForCreature(id);

        expect(skills.length, 2, reason: '$id harus memiliki 2 skill');
        expect(CreatureSkillData.hasSkills(id), isTrue);
      }
    });

    test(
      'Signature dan Ultimate memiliki nama serta Essence cost yang benar',
      () {
        for (final entry in creatures.entries) {
          final id = entry.key;
          final expected = entry.value;

          final signature = CreatureSkillData.getSignatureSkill(id);
          final ultimate = CreatureSkillData.getUltimateSkill(id);

          expect(signature, isNotNull);
          expect(ultimate, isNotNull);

          expect(signature!.name, expected['signature']);
          expect(signature.essenceCost, 0);

          expect(ultimate!.name, expected['ultimate']);
          expect(ultimate.essenceCost, expected['essence']);
        }
      },
    );

    test('SCP-682 memiliki efek Defense buff dan Defense debuff', () {
      final signature = CreatureSkillData.getSignatureSkill(
        'scp_foundation_001',
      )!;
      final ultimate = CreatureSkillData.getUltimateSkill(
        'scp_foundation_001',
      )!;

      expect(signature.selfStatEffects, hasLength(1));
      expect(signature.selfStatEffects.first.stat, SkillStat.defense);
      expect(signature.selfStatEffects.first.multiplier, 0.25);

      expect(ultimate.additionalStatEffects, hasLength(1));
      expect(ultimate.additionalStatEffects.first.stat, SkillStat.defense);
      expect(ultimate.additionalStatEffects.first.multiplier, -0.20);
    });

    test('SCP-096 memiliki Mark dan Ultimate Mark bonus', () {
      final signature = CreatureSkillData.getSignatureSkill(
        'scp_foundation_002',
      )!;
      final ultimate = CreatureSkillData.getUltimateSkill(
        'scp_foundation_002',
      )!;

      expect(signature.applyMark, isTrue);
      expect(signature.markId, 'scp096_mark');
      expect(signature.markDuration, 2);

      expect(ultimate.defenseIgnoreRatio, 0.30);
      expect(ultimate.bonusDamageAgainstMarked, 0.20);
      expect(ultimate.requiredMarkId, 'scp096_mark');
    });

    test('SCP-001 memiliki Crimson Mark dan Ultimate bonus damage', () {
      final signature = CreatureSkillData.getSignatureSkill(
        'scp_foundation_003',
      )!;
      final ultimate = CreatureSkillData.getUltimateSkill(
        'scp_foundation_003',
      )!;

      expect(signature.applyMark, isTrue);
      expect(signature.markId, 'scarlet_crimson_mark');

      expect(ultimate.defenseIgnoreRatio, 0.20);
      expect(ultimate.bonusDamageAgainstMarked, 0.25);
      expect(ultimate.requiredMarkId, 'scarlet_crimson_mark');
    });

    test('SCP-343 memiliki healing dan debuff removal', () {
      final signature = CreatureSkillData.getSignatureSkill(
        'scp_foundation_004',
      )!;
      final ultimate = CreatureSkillData.getUltimateSkill(
        'scp_foundation_004',
      )!;

      expect(signature.type, SkillType.heal);
      expect(signature.target, SkillTarget.allAllies);
      expect(signature.healMaxHpRatio, 0.25);
      expect(signature.removeDebuffCount, 1);

      expect(ultimate.healMaxHpRatio, 0.45);
      expect(ultimate.damageReductionRatio, 0.25);
      expect(ultimate.damageReductionDuration, 2);
    });

    test('SCP-2747 memiliki dua debuff stat pada Signature', () {
      final signature = CreatureSkillData.getSignatureSkill(
        'scp_foundation_005',
      )!;
      final ultimate = CreatureSkillData.getUltimateSkill(
        'scp_foundation_005',
      )!;

      expect(signature.additionalStatEffects, hasLength(2));

      expect(
        signature.additionalStatEffects.any(
          (effect) =>
              effect.stat == SkillStat.defense && effect.multiplier == -0.20,
        ),
        isTrue,
      );

      expect(
        signature.additionalStatEffects.any(
          (effect) =>
              effect.stat == SkillStat.speed && effect.multiplier == -0.15,
        ),
        isTrue,
      );

      expect(ultimate.defenseIgnoreRatio, 0.30);
      expect(ultimate.additionalStatEffects.first.stat, SkillStat.attack);
      expect(ultimate.additionalStatEffects.first.multiplier, -0.20);
    });
  });
}
