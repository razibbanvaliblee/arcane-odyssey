
import '../models/battle_creature.dart';
import '../models/battle_skill.dart';
import '../models/boss_model.dart';

class BossData {
  static const BossDefinition ancientTreant = BossDefinition(
    id: 'boss_forest_001',
    regionId: 'forest_outskirts',
    title: 'Ancient Guardian of the Forest',
    creature: BattleCreature(
      id: 'boss_forest_001',
      name: 'Ancient Treant',
      imagePath: 'assets/images/enemies/ancient_treant.jpeg',
      element: 'Nature',
      rarity: 'Boss',
      maxHp: 1800,
      currentHp: 1800,
      attack: 55,
      defense: 30,
      speed: 14,
    ),
    phases: [
      // PHASE 1
      BossPhase(
        phaseNumber: 1,
        name: 'Ancient Guardian',
        description: 'The ancient guardian protects the forest.',
        hpThreshold: 1.0,
        skills: [
          BattleSkill(
            id: 'treant_root_strike',
            name: 'Root Strike',
            description: 'Strikes one creature with ancient roots.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 1.4,
            cooldown: 1,
          ),
          BattleSkill(
            id: 'treant_thorn_barrage',
            name: 'Thorn Barrage',
            description: 'Unleashes thorns against all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 0.85,
            cooldown: 2,
          ),
        ],
      ),

      // PHASE 2
      BossPhase(
        phaseNumber: 2,
        name: 'Awakened Forest',
        description: 'The forest awakens and restores its guardian.',
        hpThreshold: 0.5,
        attackMultiplier: 1.3,
        skills: [
          BattleSkill(
            id: 'treant_awakening_strike',
            name: 'Awakening Strike',
            description: 'A stronger attack empowered by nature.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 1.7,
            cooldown: 1,
          ),
          BattleSkill(
            id: 'treant_forest_regeneration',
            name: 'Forest Regeneration',
            description: 'Restores the guardian using forest energy.',
            type: SkillType.heal,
            target: SkillTarget.self,
            powerMultiplier: 0.8,
            cooldown: 3,
          ),
        ],
      ),

      // PHASE 3
      BossPhase(
        phaseNumber: 3,
        name: "Nature's Wrath",
        description: 'The guardian unleashes the forest’s full fury.',
        hpThreshold: 0.2,
        attackMultiplier: 1.7,
        skills: [
          BattleSkill(
            id: 'treant_wrath_of_forest',
            name: 'Wrath of the Forest',
            description: 'A devastating attack against all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 1.5,
            cooldown: 2,
          ),
          BattleSkill(
            id: 'treant_final_root',
            name: 'Final Root',
            description: 'Crushes one target with overwhelming roots.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 2.0,
            cooldown: 1,
          ),
        ],
      ),
    ],
  );

  static BossDefinition? findById(String id) {
    if (id == ancientTreant.id) {
      return ancientTreant;
    }

    return null;
  }

  static BossDefinition? findByRegion(String regionId) {
    if (regionId == ancientTreant.regionId) {
      return ancientTreant;
    }

    return null;
  }
}
