import 'package:flutter_test/flutter_test.dart';

import 'package:arcane_odyssey/data/creature_skill_data.dart';
import 'package:arcane_odyssey/data/item_data.dart';
import 'package:arcane_odyssey/models/battle_skill.dart';
import 'package:arcane_odyssey/data/limited_event_data.dart';

void main() {
  group('Creature Skill Database Tests', () {
    test('Semua 33 creature memiliki skill', () {
      expect(ItemData.creatures.length, 33);

      for (final creature in ItemData.creatures) {
        expect(
          CreatureSkillData.hasSkills(creature.id),
          isTrue,
          reason: '${creature.name} belum memiliki dua skill.',
        );
      }
    });

    test('Setiap creature memiliki tepat dua skill', () {
      for (final creature in ItemData.creatures) {
        final skills = CreatureSkillData.getSkillsForCreature(creature.id);

        expect(
          skills.length,
          2,
          reason: '${creature.name} harus memiliki dua skill.',
        );
      }
    });

    test('Semua ID skill unik', () {
      final allSkillIds = CreatureSkillData.skillsByCreature.values
          .expand((skills) => skills)
          .map((skill) => skill.id)
          .toList();

      expect(allSkillIds.length, 129);
      expect(allSkillIds.toSet().length, 129);
    });

    test('Signature Skill tidak membutuhkan Essence', () {
      for (final skills in CreatureSkillData.skillsByCreature.values) {
        expect(skills.first.essenceCost, 0);
      }
    });

    test('Semua Ancient Gods memiliki tepat dua skill', () {
      for (final creature in LimitedEventData.ancientGodsCreatures) {
        final skills = CreatureSkillData.getSkillsForCreature(creature.id);

        expect(
          skills.length,
          2,
          reason: '${creature.name} harus memiliki dua skill.',
        );

        expect(
          skills.first.essenceCost,
          0,
          reason: 'Signature ${creature.name} tidak boleh memakai Essence.',
        );

        expect(
          skills.last.essenceCost,
          75,
          reason: 'Ultimate ${creature.name} harus memakai 75 Essence.',
        );
      }
    });

    test('Semua Christmas Creature memiliki dua skill unik', () {
      final christmasCreatures = {
        'creature_031': {
          'signature': 'noelara_signature',
          'ultimate': 'noelara_ultimate',
          'ultimateCost': 50,
        },
        'creature_032': {
          'signature': 'frosthorn_signature',
          'ultimate': 'frosthorn_ultimate',
          'ultimateCost': 50,
        },
        'creature_033': {
          'signature': 'krampus_signature',
          'ultimate': 'krampus_ultimate',
          'ultimateCost': 75,
        },
      };

      for (final entry in christmasCreatures.entries) {
        final skills = CreatureSkillData.getSkillsForCreature(entry.key);

        expect(skills.length, 2);
        expect(skills[0].id, entry.value['signature']);
        expect(skills[0].essenceCost, 0);
        expect(skills[1].id, entry.value['ultimate']);
        expect(skills[1].essenceCost, entry.value['ultimateCost']);
      }
    });

    test('Ultimate Skill memiliki biaya Essence sesuai rarity', () {
      final expectedCosts = {
        'common': 5,
        'uncommon': 8,
        'rare': 12,
        'epic': 18,
        'legendary': 25,
        'mythical': 35,
        'divine': 50,
        'celestial': 75,
      };

      for (final creature in ItemData.creatures) {
        final ultimate = CreatureSkillData.getUltimateSkill(creature.id);

        expect(ultimate, isNotNull);

        final rarity = creature.rarity.name;
        expect(
          ultimate!.essenceCost,
          expectedCosts[rarity],
          reason: '${creature.name} memiliki biaya Essence yang salah.',
        );
      }
    });

    test('Signature dan Ultimate memiliki ID berbeda', () {
      for (final skills in CreatureSkillData.skillsByCreature.values) {
        expect(skills.first.id, isNot(skills.last.id));
      }
    });

    test('Buff dan debuff memiliki konfigurasi efek yang valid', () {
      for (final skills in CreatureSkillData.skillsByCreature.values) {
        for (final skill in skills) {
          if (skill.type == SkillType.buff || skill.type == SkillType.debuff) {
            expect(skill.affectedStat, isNotNull);
            expect(skill.effectDuration, greaterThan(0));

            if (skill.type == SkillType.buff) {
              expect(skill.statMultiplier, greaterThan(0));
            } else {
              expect(skill.statMultiplier, lessThan(0));
            }
          }
        }
      }
    });
    test('Semua Elden Ring Creature memiliki dua skill unik', () {
      final expectedSkills = {
        'elden_ring_001': {
          'signature': 'malenia_signature',
          'ultimate': 'malenia_ultimate',
          'ultimateCost': 175,
        },
        'elden_ring_002': {
          'signature': 'radahn_signature',
          'ultimate': 'radahn_ultimate',
          'ultimateCost': 125,
        },
        'elden_ring_003': {
          'signature': 'maliketh_signature',
          'ultimate': 'maliketh_ultimate',
          'ultimateCost': 125,
        },
        'elden_ring_004': {
          'signature': 'mohg_signature',
          'ultimate': 'mohg_ultimate',
          'ultimateCost': 75,
        },
        'elden_ring_005': {
          'signature': 'ranni_signature',
          'ultimate': 'ranni_ultimate',
          'ultimateCost': 75,
        },
      };

      for (final entry in expectedSkills.entries) {
        final skills = CreatureSkillData.getSkillsForCreature(entry.key);

        expect(skills.length, 2);
        expect(skills[0].id, entry.value['signature']);
        expect(skills[0].essenceCost, 0);
        expect(skills[1].id, entry.value['ultimate']);
        expect(skills[1].essenceCost, entry.value['ultimateCost']);
      }
    });
  });
}
