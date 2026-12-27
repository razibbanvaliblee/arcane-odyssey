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
      BossPhase(
        phaseNumber: 3,
        name: "Nature's Wrath",
        description: "The guardian unleashes the forest's full fury.",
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

  static const BossDefinition infernalColossus = BossDefinition(
    id: 'boss_volcano_001',
    regionId: 'ashen_volcano',
    title: 'Infernal Colossus of Ashen Volcano',
    creature: BattleCreature(
      id: 'boss_volcano_001',
      name: 'Infernal Colossus',
      imagePath: 'assets/images/enemies/infernal_colossus.png',
      element: 'Fire',
      rarity: 'Boss',
      maxHp: 2400,
      currentHp: 2400,
      attack: 72,
      defense: 40,
      speed: 20,
    ),
    phases: [
      BossPhase(
        phaseNumber: 1,
        name: 'Molten Guardian',
        description: 'The Colossus guards the volcanic core with molten fury.',
        hpThreshold: 1.0,
        skills: [
          BattleSkill(
            id: 'colossus_magma_strike',
            name: 'Magma Strike',
            description: 'Slams one target with scorching volcanic force.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 1.5,
            cooldown: 1,
          ),
          BattleSkill(
            id: 'colossus_volcanic_burst',
            name: 'Volcanic Burst',
            description: 'Unleashes an explosion of magma against all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 0.9,
            cooldown: 2,
          ),
        ],
      ),
      BossPhase(
        phaseNumber: 2,
        name: 'Awakened Inferno',
        description:
            'The Colossus awakens its inner inferno and grows stronger.',
        hpThreshold: 0.5,
        attackMultiplier: 1.3,
        skills: [
          BattleSkill(
            id: 'colossus_eruption',
            name: 'Eruption',
            description: 'Causes a massive eruption beneath all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 1.2,
            cooldown: 2,
          ),
          BattleSkill(
            id: 'colossus_infernal_flame',
            name: 'Infernal Flame',
            description:
                'Burning flames weaken the attack of all enemies '
                'by 20% for 2 turns.',
            type: SkillType.debuff,
            target: SkillTarget.allEnemies,
            affectedStat: SkillStat.attack,
            statMultiplier: -0.2,
            effectDuration: 2,
            cooldown: 3,
          ),
        ],
      ),
      BossPhase(
        phaseNumber: 3,
        name: 'Cataclysmic Wrath',
        description:
            'The Colossus unleashes the destructive power '
            'of the volcanic core.',
        hpThreshold: 0.2,
        attackMultiplier: 1.7,
        skills: [
          BattleSkill(
            id: 'colossus_cataclysm',
            name: 'Cataclysm',
            description:
                'Unleashes a devastating volcanic explosion '
                'against all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 1.5,
            cooldown: 2,
          ),
          BattleSkill(
            id: 'colossus_magma_annihilation',
            name: 'Magma Annihilation',
            description:
                'Concentrates immense magma energy into '
                'one devastating attack.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 2.0,
            cooldown: 1,
          ),
        ],
      ),
    ],
  );

  // ============================================================
  // FROZEN ABYSS - FROSTBOUND DRAGON
  // ============================================================

  static const BossDefinition frostboundDragon = BossDefinition(
    id: 'boss_frozen_001',
    regionId: 'frozen_abyss',
    title: 'Frostbound Dragon of Frozen Abyss',
    creature: BattleCreature(
      id: 'boss_frozen_001',
      name: 'Frostbound Dragon',
      imagePath: 'assets/images/enemies/frostbound_dragon.png',
      element: 'Ice',
      rarity: 'Boss',
      maxHp: 3600,
      currentHp: 3600,
      attack: 88,
      defense: 48,
      speed: 24,
    ),
    phases: [
      BossPhase(
        phaseNumber: 1,
        name: 'Frozen Guardian',
        description:
            'The ancient dragon guards the frozen abyss '
            'with overwhelming glacial power.',
        hpThreshold: 1.0,
        skills: [
          BattleSkill(
            id: 'frost_dragon_glacial_strike',
            name: 'Glacial Strike',
            description: 'Strikes one creature with devastating frozen energy.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 1.5,
            cooldown: 1,
          ),
          BattleSkill(
            id: 'frost_dragon_ice_shards',
            name: 'Ice Shards',
            description: 'Launches sharp ice shards against all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 0.9,
            cooldown: 2,
          ),
        ],
      ),
      BossPhase(
        phaseNumber: 2,
        name: 'Eternal Blizzard',
        description:
            'The dragon summons an eternal blizzard '
            'and becomes more powerful.',
        hpThreshold: 0.5,
        attackMultiplier: 1.3,
        skills: [
          BattleSkill(
            id: 'frost_dragon_blizzard_storm',
            name: 'Blizzard Storm',
            description:
                'Unleashes a devastating blizzard against all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 1.2,
            cooldown: 2,
          ),
          BattleSkill(
            id: 'frost_dragon_frost_curse',
            name: 'Frost Curse',
            description:
                'Reduces the attack of all enemies by 20% '
                'for 2 turns.',
            type: SkillType.debuff,
            target: SkillTarget.allEnemies,
            affectedStat: SkillStat.attack,
            statMultiplier: -0.2,
            effectDuration: 2,
            cooldown: 3,
          ),
        ],
      ),
      BossPhase(
        phaseNumber: 3,
        name: 'Absolute Zero',
        description:
            'The dragon unleashes the ultimate power '
            'of absolute zero.',
        hpThreshold: 0.2,
        attackMultiplier: 1.7,
        skills: [
          BattleSkill(
            id: 'frost_dragon_absolute_zero',
            name: 'Absolute Zero',
            description:
                'Releases an overwhelming frozen explosion '
                'against all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 1.5,
            cooldown: 2,
          ),
          BattleSkill(
            id: 'frost_dragon_dragons_judgment',
            name: "Dragon's Judgment",
            description:
                'Concentrates the dragon’s frozen power '
                'into one devastating attack.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 2.0,
            cooldown: 1,
          ),
        ],
      ),
    ],
  );

  // ============================================================
  // ABYSSAL REALM - ABYSSAL OVERLORD
  // ============================================================

  static const BossDefinition abyssalOverlord = BossDefinition(
    id: 'boss_abyssal_001',
    regionId: 'abyssal_realm',
    title: 'Abyssal Overlord of Abyssal Realm',
    creature: BattleCreature(
      id: 'boss_abyssal_001',
      name: 'Abyssal Overlord',
      imagePath: 'assets/images/enemies/abyssal_overlord.png',
      element: 'Dark',
      rarity: 'Boss',
      maxHp: 5000,
      currentHp: 5000,
      attack: 115,
      defense: 65,
      speed: 30,
    ),
    phases: [
      // PHASE 1
      BossPhase(
        phaseNumber: 1,
        name: 'Void Emperor',
        description:
            'The supreme ruler of the Abyss commands the '
            'darkness with overwhelming authority.',
        hpThreshold: 1.0,
        skills: [
          BattleSkill(
            id: 'abyssal_overlord_void_cleave',
            name: 'Void Cleave',
            description:
                'Cuts a single target with a devastating blade of void energy.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 1.8,
            cooldown: 2,
          ),
          BattleSkill(
            id: 'abyssal_overlord_abyssal_rupture',
            name: 'Abyssal Rupture',
            description: 'Tears open the void and damages all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 1.25,
            cooldown: 3,
          ),
        ],
      ),

      // PHASE 2
      BossPhase(
        phaseNumber: 2,
        name: 'Awakened Abyss',
        description:
            'The Overlord awakens the ancient abyssal power '
            'and corrupts everything around it.',
        hpThreshold: 0.5,
        attackMultiplier: 1.3,
        skills: [
          BattleSkill(
            id: 'abyssal_overlord_abyssal_cataclysm',
            name: 'Abyssal Cataclysm',
            description:
                'Unleashes a catastrophic wave of void energy '
                'against all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 1.6,
            cooldown: 3,
          ),
          BattleSkill(
            id: 'abyssal_overlord_void_corruption',
            name: 'Void Corruption',
            description:
                'Corrupts all enemies, reducing their attack by 20% '
                'for 2 turns.',
            type: SkillType.debuff,
            target: SkillTarget.allEnemies,
            affectedStat: SkillStat.attack,
            statMultiplier: -0.2,
            effectDuration: 2,
            cooldown: 4,
          ),
        ],
      ),

      // PHASE 3
      BossPhase(
        phaseNumber: 3,
        name: 'Eternal Oblivion',
        description:
            'The Overlord reveals its ultimate form, '
            'threatening to erase all existence.',
        hpThreshold: 0.2,
        attackMultiplier: 1.7,
        skills: [
          BattleSkill(
            id: 'abyssal_overlord_eternal_oblivion',
            name: 'Eternal Oblivion',
            description:
                'Releases an overwhelming wave of destruction '
                'against all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 2.0,
            cooldown: 4,
          ),
          BattleSkill(
            id: 'abyssal_overlord_annihilation_judgment',
            name: 'Annihilation Judgment',
            description:
                'Condenses absolute void energy into one '
                'devastating judgment against a single target.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 2.8,
            cooldown: 4,
          ),
        ],
      ),
    ],
  );

  // ============================================================
  // THE CURSED HOLLOW - THE ETERNAL REAPER
  // ============================================================

  static const BossDefinition eternalReaper = BossDefinition(
    id: 'boss_cursed_001',
    regionId: 'the_cursed_hollow',
    title: 'God of Eternal Death',
    creature: BattleCreature(
      id: 'boss_cursed_001',
      name: 'The Eternal Reaper',
      imagePath: 'assets/images/enemies/eternal_reaper.png',
      element: 'Dark',
      rarity: 'Boss',
      maxHp: 10000,
      currentHp: 10000,
      attack: 230,
      defense: 130,
      speed: 60,
      debuffDurationReduction: 1,
    ),
    phases: [
      // PHASE 1
      BossPhase(
        phaseNumber: 1,
        name: 'The Soul Harvester',
        description:
            'The ancient God of Eternal Death begins harvesting '
            'the souls of those who dare enter his domain.',
        hpThreshold: 1.0,
        attackMultiplier: 1.0,
        skills: [
          BattleSkill(
            id: 'eternal_reaper_soul_rend',
            name: 'Soul Rend',
            description:
                'Slashes a single enemy with the spectral scythe, '
                'reducing their DEF by 15% for 2 turns.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 1.5,
            affectedStat: SkillStat.defense,
            statMultiplier: -0.15,
            effectDuration: 2,
            cooldown: 2,
          ),
          BattleSkill(
            id: 'eternal_reaper_soul_harvest',
            name: 'Soul Harvest',
            description:
                'Damages all enemies and restores HP equal to '
                '15% of the total damage dealt.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 0.9,
            selfHealDamageRatio: 0.15,
            cooldown: 3,
          ),
        ],
      ),

      // PHASE 2
      BossPhase(
        phaseNumber: 2,
        name: 'The Death Ascendant',
        description:
            'Spectral wings emerge as the Reaper unleashes '
            'a greater portion of his ancient power.',
        hpThreshold: 0.7,
        attackMultiplier: 1.2,
        skills: [
          BattleSkill(
            id: 'eternal_reaper_soul_rend',
            name: 'Soul Rend',
            description:
                'Slashes a single enemy with the spectral scythe, '
                'reducing their DEF by 15% for 2 turns.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 1.5,
            affectedStat: SkillStat.defense,
            statMultiplier: -0.15,
            effectDuration: 2,
            cooldown: 2,
          ),
          BattleSkill(
            id: 'eternal_reaper_soul_harvest',
            name: 'Soul Harvest',
            description:
                'Damages all enemies and restores HP equal to '
                '15% of the total damage dealt.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 0.9,
            selfHealDamageRatio: 0.15,
            cooldown: 3,
          ),
          BattleSkill(
            id: 'eternal_reaper_deathly_chains',
            name: 'Deathly Chains',
            description:
                'Unleashes cursed chains against all enemies, '
                'reducing their SPD by 20% for 2 turns.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 1.1,
            affectedStat: SkillStat.speed,
            statMultiplier: -0.2,
            effectDuration: 2,
            cooldown: 3,
          ),
          BattleSkill(
            id: 'eternal_reaper_reapers_judgment',
            name: "Reaper's Judgment",
            description:
                'Delivers a devastating strike against the enemy '
                'with the lowest HP, reducing their ATK by 15% '
                'for 2 turns.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 2.2,
            affectedStat: SkillStat.attack,
            statMultiplier: -0.15,
            effectDuration: 2,
            cooldown: 3,
          ),
        ],
      ),

      // PHASE 3
      BossPhase(
        phaseNumber: 3,
        name: 'The Eternal End',
        description:
            'The Reaper reveals his true form, surrounded by '
            'the power of the eternal void.',
        hpThreshold: 0.35,
        attackMultiplier: 1.45,
        skills: [
          BattleSkill(
            id: 'eternal_reaper_soul_rend',
            name: 'Soul Rend',
            description:
                'Slashes a single enemy with the spectral scythe, '
                'reducing their DEF by 15% for 2 turns.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 1.5,
            affectedStat: SkillStat.defense,
            statMultiplier: -0.15,
            effectDuration: 2,
            cooldown: 2,
          ),
          BattleSkill(
            id: 'eternal_reaper_soul_harvest',
            name: 'Soul Harvest',
            description:
                'Damages all enemies and restores HP equal to '
                '15% of the total damage dealt.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 0.9,
            selfHealDamageRatio: 0.15,
            cooldown: 3,
          ),
          BattleSkill(
            id: 'eternal_reaper_deathly_chains',
            name: 'Deathly Chains',
            description:
                'Unleashes cursed chains against all enemies, '
                'reducing their SPD by 20% for 2 turns.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 1.1,
            affectedStat: SkillStat.speed,
            statMultiplier: -0.2,
            effectDuration: 2,
            cooldown: 3,
          ),
          BattleSkill(
            id: 'eternal_reaper_reapers_judgment',
            name: "Reaper's Judgment",
            description:
                'Delivers a devastating strike against the enemy '
                'with the lowest HP, reducing their ATK by 15% '
                'for 2 turns.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 2.2,
            affectedStat: SkillStat.attack,
            statMultiplier: -0.15,
            effectDuration: 2,
            cooldown: 3,
          ),
          BattleSkill(
            id: 'eternal_reaper_eternal_oblivion',
            name: 'Eternal Oblivion',
            description:
                'Unleashes the ultimate power of eternal death '
                'against all enemies, reducing their ATK by 20% '
                'for 2 turns.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 1.8,
            affectedStat: SkillStat.attack,
            statMultiplier: -0.2,
            effectDuration: 2,
            cooldown: 4,
          ),
        ],
      ),
    ],
  );
  // ============================================================
  // ETERNAL AUTUMN - SYLVARION
  // ============================================================

  static const BossDefinition sylvarion = BossDefinition(
    id: 'boss_autumn_001',
    regionId: 'eternal_autumn',
    title: 'Guardian of the Eternal Grove',
    creature: BattleCreature(
      id: 'boss_autumn_001',
      name: 'Sylvarion',
      imagePath: 'assets/images/enemies/sylvarion.png',
      element: 'Nature',
      rarity: 'Boss',
      maxHp: 14000,
      currentHp: 14000,
      attack: 270,
      defense: 150,
      speed: 66,
    ),
    phases: [
      // PHASE 1
      BossPhase(
        phaseNumber: 1,
        name: 'Ancient Guardian',
        description:
            'Sylvarion protects the Eternal Grove with '
            'the ancient power of nature.',
        hpThreshold: 1.0,
        attackMultiplier: 1.0,
        skills: [
          BattleSkill(
            id: 'sylvarion_root_slam',
            name: 'Root Slam',
            description: 'Strikes one creature with enormous ancient roots.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 1.8,
            cooldown: 2,
          ),
          BattleSkill(
            id: 'sylvarion_natures_blessing',
            name: "Nature's Blessing",
            description:
                'Absorbs the life energy of the Eternal Grove '
                'to restore Sylvarion HP.',
            type: SkillType.heal,
            target: SkillTarget.self,
            powerMultiplier: 0.8,
            cooldown: 3,
          ),
        ],
      ),

      // PHASE 2
      BossPhase(
        phaseNumber: 2,
        name: 'Wrath of Autumn',
        description:
            'The eternal autumn awakens. Golden leaves become '
            'deadly weapons and ancient roots ensnare intruders.',
        hpThreshold: 0.6,
        attackMultiplier: 1.3,
        skills: [
          BattleSkill(
            id: 'sylvarion_falling_leaves',
            name: 'Falling Leaves',
            description:
                'Unleashes a storm of razor-sharp autumn leaves '
                'against all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 1.2,
            cooldown: 2,
          ),
          BattleSkill(
            id: 'sylvarion_entangling_roots',
            name: 'Entangling Roots',
            description:
                'Ancient roots strike all enemies, reducing '
                'their SPD by 20% for 2 turns.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 0.9,
            affectedStat: SkillStat.speed,
            statMultiplier: -0.2,
            effectDuration: 2,
            cooldown: 3,
          ),
        ],
      ),

      // PHASE 3
      BossPhase(
        phaseNumber: 3,
        name: 'Eternal Overgrowth',
        description:
            'Sylvarion reveals its ultimate form, awakening '
            'the overwhelming power of the Eternal Grove.',
        hpThreshold: 0.25,
        attackMultiplier: 1.7,
        skills: [
          BattleSkill(
            id: 'sylvarion_worldroot_cataclysm',
            name: 'Worldroot Cataclysm',
            description:
                'Unleashes the devastating power of the worldroots '
                'against all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 1.8,
            cooldown: 3,
          ),
          BattleSkill(
            id: 'sylvarion_last_bloom',
            name: 'Last Bloom',
            description:
                'Blooms with ancient energy, increasing '
                'Sylvarion DEF by 30% for 2 turns.',
            type: SkillType.buff,
            target: SkillTarget.self,
            affectedStat: SkillStat.defense,
            statMultiplier: 0.3,
            effectDuration: 2,
            cooldown: 4,
          ),
        ],
      ),
    ],
  );
  // ============================================================
  // REGION 7 - SHATTERED NEXUS
  // ============================================================

  static const BossDefinition nexarion = BossDefinition(
    id: 'boss_nexus_001',
    regionId: 'shattered_nexus',
    title: 'The Fractured God',
    creature: BattleCreature(
      id: 'boss_nexus_001',
      name: 'Nexarion',
      imagePath: 'assets/images/enemies/nexarion.png',
      element: 'Dark',
      rarity: 'Boss',
      maxHp: 50000,
      currentHp: 50000,
      attack: 850,
      defense: 450,
      speed: 115,
    ),
    phases: [
      BossPhase(
        phaseNumber: 1,
        name: 'Fractured God',
        description:
            'Nexarion unleashes the unstable power of the '
            'shattered dimension, distorting reality around '
            'its enemies.',
        hpThreshold: 1.0,
        attackMultiplier: 1.0,
        skills: [
          BattleSkill(
            id: 'nexarion_fractured_strike',
            name: 'Fractured Strike',
            description:
                'Strikes one creature with the destructive '
                'power of fractured reality.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 1.8,
            cooldown: 2,
          ),
          BattleSkill(
            id: 'nexarion_reality_collapse',
            name: 'Reality Collapse',
            description:
                'Unleashes a collapsing dimension against '
                'all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 1.3,
            cooldown: 3,
          ),
        ],
      ),
    ],
  );
  // ============================================================
  // REGION 8 - ASHEN DOMINION
  // ============================================================

  static const BossDefinition vulkaroth = BossDefinition(
    id: 'boss_ashen_001',
    regionId: 'ashen_dominion',
    title: 'The Ashen Calamity',
    creature: BattleCreature(
      id: 'boss_ashen_001',
      name: 'Vulkaroth',
      imagePath: 'assets/images/enemies/vulkaroth.png',
      element: 'Fire',
      rarity: 'Boss',
      maxHp: 65000,
      currentHp: 65000,
      attack: 950,
      defense: 500,
      speed: 125,
    ),
    phases: [
      // PHASE 1
      BossPhase(
        phaseNumber: 1,
        name: 'Magma Awakening',
        description:
            'Vulkaroth awakens within the heart of the volcanic '
            'kingdom, unleashing the destructive power of molten magma.',
        hpThreshold: 1.0,
        attackMultiplier: 1.0,
        skills: [
          BattleSkill(
            id: 'vulkaroth_magma_crush',
            name: 'Magma Crush',
            description: 'Crushes one enemy with overwhelming volcanic force.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 1.8,
            cooldown: 2,
          ),
          BattleSkill(
            id: 'vulkaroth_ashen_burst',
            name: 'Ashen Burst',
            description:
                'Releases an explosion of burning ash against all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 1.15,
            cooldown: 3,
          ),
        ],
      ),

      // PHASE 2
      BossPhase(
        phaseNumber: 2,
        name: 'Ashen Devastation',
        description:
            'The volcanic kingdom begins to collapse as Vulkaroth '
            'unleashes devastating waves of ash and molten fire.',
        hpThreshold: 0.65,
        attackMultiplier: 1.3,
        skills: [
          BattleSkill(
            id: 'vulkaroth_volcanic_cataclysm',
            name: 'Volcanic Cataclysm',
            description:
                'Unleashes a massive volcanic eruption against all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 1.5,
            cooldown: 3,
          ),
          BattleSkill(
            id: 'vulkaroth_ash_corruption',
            name: 'Ash Corruption',
            description:
                'Covers all enemies in destructive ash, reducing '
                'their DEF by 20% for 2 turns.',
            type: SkillType.debuff,
            target: SkillTarget.allEnemies,
            affectedStat: SkillStat.defense,
            statMultiplier: -0.2,
            effectDuration: 2,
            cooldown: 3,
          ),
          BattleSkill(
            id: 'vulkaroth_molten_execution',
            name: 'Molten Execution',
            description: 'Focuses concentrated magma energy into one devastating strike.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 2.0,
            cooldown: 2,
          ),
        ],
      ),

      // PHASE 3
      BossPhase(
        phaseNumber: 3,
        name: 'Calamity Unleashed',
        description:
            'Vulkaroth reveals its ultimate form. The entire Ashen '
            'Dominion trembles beneath the power of its final calamity.',
        hpThreshold: 0.30,
        attackMultiplier: 1.7,
        skills: [
          BattleSkill(
            id: 'vulkaroth_world_ender',
            name: 'World Ender',
            description: 'Unleashes overwhelming volcanic destruction against all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 1.9,
            cooldown: 4,
          ),
          BattleSkill(
            id: 'vulkaroth_infernal_judgment',
            name: 'Infernal Judgment',
            description: 'Delivers an extremely powerful magma strike against one enemy.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 2.5,
            cooldown: 3,
          ),
          BattleSkill(
            id: 'vulkaroth_calamity_overdrive',
            name: 'Calamity Overdrive',
            description: 'Vulkaroth empowers itself, increasing its SPD by 25% for 2 turns.',
            type: SkillType.buff,
            target: SkillTarget.self,
            affectedStat: SkillStat.speed,
            statMultiplier: 0.25,
            effectDuration: 2,
            cooldown: 4,
          ),
        ],
      ),
    ],
  );

  // ============================================================
  // REGION 9 - ABYSSAL KINGDOM
  // ============================================================

  static const BossDefinition abyssalSovereign = BossDefinition(
    id: 'boss_kingdom_001',
    regionId: 'abyssal_kingdom',
    title: 'The Drowned King',
    creature: BattleCreature(
      id: 'boss_kingdom_001',
      name: 'Abyssal Sovereign',
      imagePath: 'assets/images/enemies/abyssal_sovereign.png',
      element: 'Water',
      rarity: 'Boss',
      maxHp: 80000,
      currentHp: 80000,
      attack: 1100,
      defense: 600,
      speed: 130,
    ),
    phases: [
      // PHASE 1
      BossPhase(
        phaseNumber: 1,
        name: 'The Drowned King',
        description:
            'The ancient ruler awakens beneath the sunken '
            'kingdom, wielding the power of the endless abyss.',
        hpThreshold: 1.0,
        attackMultiplier: 1.0,
        skills: [
          BattleSkill(
            id: 'abyssal_sovereign_trident_strike',
            name: 'Trident Strike',
            description:
                'Pierces one enemy with the devastating '
                'power of the abyssal trident.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 1.9,
            cooldown: 2,
          ),
          BattleSkill(
            id: 'abyssal_sovereign_tidal_surge',
            name: 'Tidal Surge',
            description:
                'Unleashes a crushing tidal wave against '
                'all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 1.2,
            cooldown: 3,
          ),
        ],
      ),

      // PHASE 2
      BossPhase(
        phaseNumber: 2,
        name: 'Kingdom of Despair',
        description:
            'The drowned kingdom rises around its sovereign. '
            'Dark currents weaken those who challenge him.',
        hpThreshold: 0.65,
        attackMultiplier: 1.3,
        skills: [
          BattleSkill(
            id: 'abyssal_sovereign_depths_cataclysm',
            name: 'Depths Cataclysm',
            description:
                'Summons the crushing pressure of the deep '
                'sea against all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 1.6,
            cooldown: 3,
          ),
          BattleSkill(
            id: 'abyssal_sovereign_cursed_current',
            name: 'Cursed Current',
            description:
                'Dark currents reduce the DEF of all enemies '
                'by 20% for 2 turns.',
            type: SkillType.debuff,
            target: SkillTarget.allEnemies,
            affectedStat: SkillStat.defense,
            statMultiplier: -0.2,
            effectDuration: 2,
            cooldown: 3,
          ),
          BattleSkill(
            id: 'abyssal_sovereign_drowned_judgment',
            name: 'Drowned Judgment',
            description:
                'Condenses abyssal energy into one '
                'devastating strike.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 2.1,
            cooldown: 2,
          ),
        ],
      ),

      // PHASE 3
      BossPhase(
        phaseNumber: 3,
        name: 'Eternal Abyss',
        description:
            'The sovereign reveals his true power. '
            'The entire abyss trembles beneath his final wrath.',
        hpThreshold: 0.30,
        attackMultiplier: 1.7,
        skills: [
          BattleSkill(
            id: 'abyssal_sovereign_abyssal_annihilation',
            name: 'Abyssal Annihilation',
            description:
                'Unleashes the overwhelming destructive '
                'power of the eternal abyss against all enemies.',
            type: SkillType.damage,
            target: SkillTarget.allEnemies,
            powerMultiplier: 2.0,
            cooldown: 4,
          ),
          BattleSkill(
            id: 'abyssal_sovereign_final_execution',
            name: 'Final Execution',
            description:
                'Delivers a devastating trident strike '
                'against one enemy.',
            type: SkillType.damage,
            target: SkillTarget.singleEnemy,
            powerMultiplier: 2.6,
            cooldown: 3,
          ),
          BattleSkill(
            id: 'abyssal_sovereign_abyssal_empowerment',
            name: 'Abyssal Empowerment',
            description:
                'Empowers the sovereign, increasing '
                'his ATK by 25% for 2 turns.',
            type: SkillType.buff,
            target: SkillTarget.self,
            affectedStat: SkillStat.attack,
            statMultiplier: 0.25,
            effectDuration: 2,
            cooldown: 4,
          ),
        ],
      ),
    ],
  );

  static List<BossDefinition> getAll() {
    return const [
      ancientTreant,
      infernalColossus,
      frostboundDragon,
      abyssalOverlord,
      eternalReaper,
      sylvarion,
      nexarion,
      vulkaroth,
      abyssalSovereign,
    ];
  }

  static BossDefinition? findById(String id) {
    for (final boss in getAll()) {
      if (boss.id == id) {
        return boss;
      }
    }

    return null;
  }

  static BossDefinition? findByRegion(String regionId) {
    for (final boss in getAll()) {
      if (boss.regionId == regionId) {
        return boss;
      }
    }

    return null;
  }
}
