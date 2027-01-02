import '../models/battle_skill.dart';

class CreatureSkillData {
  static const Map<String, List<BattleSkill>> skillsByCreature = {
    // COMMON

    'creature_001': [
      BattleSkill(
        id: 'emberfox_signature',
        name: 'Eternal Flame Bite',
        description: 'Gigitan api abadi yang membakar satu musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.35,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'emberfox_ultimate',
        name: 'Foxfire Burst',
        description: 'Ledakan api rubah yang menghantam seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.45,
        cooldown: 4,
        essenceCost: 5,
      ),
    ],

    'creature_002': [
      BattleSkill(
        id: 'mistling_signature',
        name: 'Veil of Mist',
        description: 'Kabut air memulihkan sebagian HP Mistling.',
        type: SkillType.heal,
        target: SkillTarget.self,
        powerMultiplier: 0.65,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'mistling_ultimate',
        name: 'Silent Tsunami',
        description: 'Gelombang kabut pekat menghantam seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.4,
        cooldown: 4,
        essenceCost: 5,
      ),
    ],

    'creature_003': [
      BattleSkill(
        id: 'leafhopper_signature',
        name: 'Briar Leap',
        description: 'Lompatan lincah dengan serangan duri tajam.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.4,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'leafhopper_ultimate',
        name: 'Verdant Frenzy',
        description: 'Energi hutan meningkatkan Attack Leafhopper.',
        type: SkillType.buff,
        target: SkillTarget.self,
        affectedStat: SkillStat.attack,
        statMultiplier: 0.5,
        effectDuration: 2,
        cooldown: 4,
        essenceCost: 5,
      ),
    ],

    'creature_004': [
      BattleSkill(
        id: 'pebblet_signature',
        name: 'Stone Knuckle',
        description: 'Pukulan batu keras menghantam satu musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.4,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'pebblet_ultimate',
        name: 'Ancient Stone Shell',
        description: 'Lapisan batu kuno meningkatkan pertahanan Pebblet.',
        type: SkillType.buff,
        target: SkillTarget.self,
        affectedStat: SkillStat.defense,
        statMultiplier: 0.65,
        effectDuration: 2,
        cooldown: 4,
        essenceCost: 5,
      ),
    ],

    'creature_005': [
      BattleSkill(
        id: 'zephy_signature',
        name: 'Breezy Dash',
        description: 'Serangan angin cepat menerjang satu musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.3,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'zephy_ultimate',
        name: 'Cyclone Waltz',
        description: 'Pusaran angin menyerang seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.4,
        cooldown: 4,
        essenceCost: 5,
      ),
    ],

    'creature_006': [
      BattleSkill(
        id: 'glowmoth_signature',
        name: 'Luminous Dust',
        description: 'Debu cahaya melemahkan Attack satu musuh.',
        type: SkillType.debuff,
        target: SkillTarget.singleEnemy,
        affectedStat: SkillStat.attack,
        statMultiplier: -0.25,
        effectDuration: 2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'glowmoth_ultimate',
        name: 'Midnight Radiance',
        description: 'Cahaya malam memulihkan HP seluruh sekutu.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        powerMultiplier: 0.75,
        cooldown: 4,
        essenceCost: 5,
      ),
    ],

    'creature_007': [
      BattleSkill(
        id: 'dusksprout_signature',
        name: 'Dusk Thorn',
        description: 'Duri senja melemahkan Defense musuh.',
        type: SkillType.debuff,
        target: SkillTarget.singleEnemy,
        affectedStat: SkillStat.defense,
        statMultiplier: -0.25,
        effectDuration: 2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'dusksprout_ultimate',
        name: 'Twilight Devourer',
        description: 'Energi senja memperkuat Attack Dusksprout.',
        type: SkillType.buff,
        target: SkillTarget.self,
        affectedStat: SkillStat.attack,
        statMultiplier: 0.55,
        effectDuration: 2,
        cooldown: 4,
        essenceCost: 5,
      ),
    ],

    'creature_008': [
      BattleSkill(
        id: 'frostbit_signature',
        name: 'Frost Fang',
        description: 'Taring es menghantam satu musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.4,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'frostbit_ultimate',
        name: 'Frozen Ground',
        description: 'Badai es melemahkan Attack seluruh musuh.',
        type: SkillType.debuff,
        target: SkillTarget.allEnemies,
        affectedStat: SkillStat.attack,
        statMultiplier: -0.25,
        effectDuration: 2,
        cooldown: 4,
        essenceCost: 5,
      ),
    ],

    // UNCOMMON
    'creature_009': [
      BattleSkill(
        id: 'blazehound_signature',
        name: 'Volcanic Pounce',
        description: 'Terjangan serigala vulkanik membakar musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.55,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'blazehound_ultimate',
        name: 'Hellfire Howl',
        description: 'Raungan api menghantam seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.65,
        cooldown: 5,
        essenceCost: 8,
      ),
    ],

    'creature_010': [
      BattleSkill(
        id: 'tidewhisper_signature',
        name: 'Flowing Current',
        description: 'Arus sungai melemahkan Attack satu musuh.',
        type: SkillType.debuff,
        target: SkillTarget.singleEnemy,
        affectedStat: SkillStat.attack,
        statMultiplier: -0.3,
        effectDuration: 2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'tidewhisper_ultimate',
        name: 'Abyssal Undertow',
        description: 'Arus samudra menghantam seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.7,
        cooldown: 5,
        essenceCost: 8,
      ),
    ],

    'creature_011': [
      BattleSkill(
        id: 'thornback_signature',
        name: 'Thorn Shell',
        description: 'Cangkang berduri memperkuat Defense Thornback.',
        type: SkillType.buff,
        target: SkillTarget.self,
        affectedStat: SkillStat.defense,
        statMultiplier: 0.4,
        effectDuration: 2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'thornback_ultimate',
        name: 'Bramble Fortress',
        description: 'Kekuatan hutan memperkuat Defense seluruh sekutu.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.defense,
        statMultiplier: 0.4,
        effectDuration: 2,
        cooldown: 5,
        essenceCost: 8,
      ),
    ],

    'creature_012': [
      BattleSkill(
        id: 'stormwing_signature',
        name: 'Thunder Talon',
        description: 'Cakar petir menyerang satu musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.6,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'stormwing_ultimate',
        name: 'Tempest Barrage',
        description: 'Rentetan petir menyambar seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.7,
        cooldown: 5,
        essenceCost: 8,
      ),
    ],

    'creature_013': [
      BattleSkill(
        id: 'moonhare_signature',
        name: 'Moonlight Mend',
        description: 'Cahaya bulan memulihkan HP satu sekutu.',
        type: SkillType.heal,
        target: SkillTarget.singleAlly,
        powerMultiplier: 0.8,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'moonhare_ultimate',
        name: 'Lunar Blessing',
        description: 'Berkah bulan meningkatkan Attack seluruh sekutu.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.attack,
        statMultiplier: 0.35,
        effectDuration: 2,
        cooldown: 5,
        essenceCost: 8,
      ),
    ],

    'creature_014': [
      BattleSkill(
        id: 'grimling_signature',
        name: 'Shadow Claw',
        description: 'Cakar bayangan melemahkan Defense musuh.',
        type: SkillType.debuff,
        target: SkillTarget.singleEnemy,
        affectedStat: SkillStat.defense,
        statMultiplier: -0.3,
        effectDuration: 2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'grimling_ultimate',
        name: 'Nightmare Eclipse',
        description: 'Gerhana kegelapan melemahkan seluruh musuh.',
        type: SkillType.debuff,
        target: SkillTarget.allEnemies,
        affectedStat: SkillStat.attack,
        statMultiplier: -0.35,
        effectDuration: 2,
        cooldown: 5,
        essenceCost: 8,
      ),
    ],

    // RARE
    'creature_015': [
      BattleSkill(
        id: 'crimson_drake_signature',
        name: 'Crimson Breath',
        description: 'Napas naga merah membakar satu musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.7,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'crimson_drake_ultimate',
        name: 'Draconic Inferno',
        description: 'Neraka naga menyelimuti seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.85,
        cooldown: 5,
        essenceCost: 12,
      ),
    ],

    'creature_016': [
      BattleSkill(
        id: 'abyssal_serpent_signature',
        name: 'Tidal Coil',
        description: 'Lilitan arus laut melemahkan Attack musuh.',
        type: SkillType.debuff,
        target: SkillTarget.singleEnemy,
        affectedStat: SkillStat.attack,
        statMultiplier: -0.35,
        effectDuration: 2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'abyssal_serpent_ultimate',
        name: 'Leviathan Surge',
        description: 'Gelombang laut dalam menghantam seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.9,
        cooldown: 5,
        essenceCost: 12,
      ),
    ],

    'creature_017': [
      BattleSkill(
        id: 'terra_golem_signature',
        name: 'Seismic Fist',
        description: 'Pukulan bumi mengguncang satu musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.75,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'terra_golem_ultimate',
        name: 'Mountain Bastion',
        description: 'Kekuatan gunung memperkuat Defense seluruh sekutu.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.defense,
        statMultiplier: 0.5,
        effectDuration: 2,
        cooldown: 5,
        essenceCost: 12,
      ),
    ],

    'creature_018': [
      BattleSkill(
        id: 'tempest_roc_signature',
        name: 'Gale Dive',
        description: 'Serangan menukik dengan kecepatan badai.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.8,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'tempest_roc_ultimate',
        name: 'Skybreaker Cyclone',
        description: 'Topan raksasa menghantam seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.9,
        cooldown: 5,
        essenceCost: 12,
      ),
    ],

    'creature_019': [
      BattleSkill(
        id: 'spectral_lynx_signature',
        name: 'Phantom Pounce',
        description: 'Serangan roh mendadak menerjang musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.85,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'spectral_lynx_ultimate',
        name: 'Ethereal Veil',
        description: 'Energi roh memperkuat Attack seluruh sekutu.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.attack,
        statMultiplier: 0.45,
        effectDuration: 2,
        cooldown: 5,
        essenceCost: 12,
      ),
    ],

    // EPIC
    'creature_020': [
      BattleSkill(
        id: 'infernal_wyvern_signature',
        name: 'Infernal Talon',
        description: 'Cakar wyvern membelah pertahanan musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.0,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'infernal_wyvern_ultimate',
        name: 'Cataclysmic Firestorm',
        description: 'Badai api wyvern membakar seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.1,
        cooldown: 5,
        essenceCost: 18,
      ),
    ],

    'creature_021': [
      BattleSkill(
        id: 'glacial_kitsune_signature',
        name: 'Ninefold Frost',
        description: 'Sembilan ekor kristal melepaskan serangan es.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.95,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'glacial_kitsune_ultimate',
        name: 'Eternal Winter',
        description: 'Musim dingin abadi melemahkan seluruh musuh.',
        type: SkillType.debuff,
        target: SkillTarget.allEnemies,
        affectedStat: SkillStat.attack,
        statMultiplier: -0.4,
        effectDuration: 2,
        cooldown: 5,
        essenceCost: 18,
      ),
    ],

    'creature_022': [
      BattleSkill(
        id: 'void_stalker_signature',
        name: 'Dimensional Rend',
        description: 'Robekan dimensi melemahkan Defense musuh.',
        type: SkillType.debuff,
        target: SkillTarget.singleEnemy,
        affectedStat: SkillStat.defense,
        statMultiplier: -0.4,
        effectDuration: 2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'void_stalker_ultimate',
        name: 'Oblivion Collapse',
        description: 'Runtuhnya dimensi menghantam seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.15,
        cooldown: 5,
        essenceCost: 18,
      ),
    ],

    'creature_023': [
      BattleSkill(
        id: 'solar_griffin_signature',
        name: 'Solar Talonstrike',
        description: 'Cakar surya menghantam satu musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.0,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'solar_griffin_ultimate',
        name: 'Heavenly Sunburst',
        description: 'Cahaya matahari memulihkan seluruh sekutu.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        powerMultiplier: 1.15,
        cooldown: 5,
        essenceCost: 18,
      ),
    ],

    // LEGENDARY
    'creature_024': [
      BattleSkill(
        id: 'abyssal_wyrm_signature',
        name: 'Deep Sea Devour',
        description: 'Serangan naga laut purba menghantam musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'abyssal_wyrm_ultimate',
        name: 'Maelstrom of the Abyss',
        description: 'Pusaran samudra purba menyerang seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.3,
        cooldown: 5,
        essenceCost: 25,
      ),
    ],

    'creature_025': [
      BattleSkill(
        id: 'thunder_sovereign_signature',
        name: 'Sovereign Bolt',
        description: 'Petir penguasa badai menghantam satu musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.25,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'thunder_sovereign_ultimate',
        name: 'Heaven-Splitting Thunder',
        description: 'Petir dahsyat menyambar seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.4,
        cooldown: 5,
        essenceCost: 25,
      ),
    ],

    'creature_026': [
      BattleSkill(
        id: 'eternal_phoenix_signature',
        name: 'Ashen Rebirth',
        description: 'Api kehidupan memulihkan HP Eternal Phoenix.',
        type: SkillType.heal,
        target: SkillTarget.self,
        powerMultiplier: 1.25,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'eternal_phoenix_ultimate',
        name: 'Apocalypse of Flames',
        description: 'Kebangkitan api abadi menghancurkan seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.5,
        cooldown: 5,
        essenceCost: 25,
      ),
    ],

    // MYTHICAL
    'creature_027': [
      BattleSkill(
        id: 'worldroot_titan_signature',
        name: 'Worldroot Grasp',
        description: 'Akar dunia menahan dan melemahkan Attack musuh.',
        type: SkillType.debuff,
        target: SkillTarget.singleEnemy,
        affectedStat: SkillStat.attack,
        statMultiplier: -0.45,
        effectDuration: 2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'worldroot_titan_ultimate',
        name: 'Genesis of the Worldroot',
        description: 'Energi kehidupan dunia memulihkan seluruh sekutu.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        powerMultiplier: 1.5,
        cooldown: 5,
        essenceCost: 35,
      ),
    ],

    'creature_028': [
      BattleSkill(
        id: 'astral_leviathan_signature',
        name: 'Stellar Wave',
        description: 'Gelombang bintang menghantam satu musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.5,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'astral_leviathan_ultimate',
        name: 'Cosmic Devastation',
        description: 'Energi kosmik menghancurkan seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.7,
        cooldown: 5,
        essenceCost: 35,
      ),
    ],

    // DIVINE
    'creature_029': [
      BattleSkill(
        id: 'seraphiel_signature',
        name: 'Seraphic Judgment',
        description: 'Penghakiman suci menyerang satu musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.8,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'seraphiel_ultimate',
        name: 'Divine Sanctuary',
        description: 'Perlindungan surgawi memperkuat Defense seluruh sekutu.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.defense,
        statMultiplier: 0.7,
        effectDuration: 2,
        cooldown: 5,
        essenceCost: 50,
      ),
    ],

    // CELESTIAL
    'creature_030': [
      BattleSkill(
        id: 'aetherion_signature',
        name: 'Primordial Distortion',
        description: 'Distorsi primordial melemahkan Defense satu musuh.',
        type: SkillType.debuff,
        target: SkillTarget.singleEnemy,
        affectedStat: SkillStat.defense,
        statMultiplier: -0.5,
        effectDuration: 2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'aetherion_ultimate',
        name: 'Genesis of Eternity',
        description: 'Kekuatan primordial menghancurkan seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 3.0,
        cooldown: 5,
        essenceCost: 75,
      ),
    ],

    // CHRISTMAS CREATURES — REGULAR GOLD SUMMON
    'creature_031': [
      BattleSkill(
        id: 'noelara_signature',
        name: 'Frostfire Rebirth',
        description: 'Api es suci Noelara melemahkan Attack satu musuh.',
        type: SkillType.debuff,
        target: SkillTarget.singleEnemy,
        affectedStat: SkillStat.attack,
        statMultiplier: -0.4,
        effectDuration: 2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'noelara_ultimate',
        name: 'Divine Winter Ascension',
        description: 'Keajaiban musim dingin memulihkan HP seluruh sekutu.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        powerMultiplier: 1.5,
        cooldown: 4,
        essenceCost: 50,
      ),
    ],

    'creature_032': [
      BattleSkill(
        id: 'frosthorn_signature',
        name: 'Glacial Horn Pierce',
        description: 'Tanduk es Frosthorn menembus pertahanan satu musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.8,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'frosthorn_ultimate',
        name: 'Eternal Blizzard',
        description: 'Badai salju abadi menghantam seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 3.0,
        cooldown: 4,
        essenceCost: 50,
      ),
    ],

    'creature_033': [
      BattleSkill(
        id: 'krampus_signature',
        name: 'Punishment of the Wicked',
        description: 'Serangan kegelapan Krampus menghukum satu musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 3.0,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'krampus_ultimate',
        name: 'Nightmare Before Christmas',
        description: 'Kutukan Krampus melemahkan Attack seluruh musuh.',
        type: SkillType.debuff,
        target: SkillTarget.allEnemies,
        affectedStat: SkillStat.attack,
        statMultiplier: -0.55,
        effectDuration: 2,
        cooldown: 4,
        essenceCost: 75,
      ),
    ],

    // LIMITED CREATURES
    'limited_001': [
      BattleSkill(
        id: 'infernal_emperor_signature',
        name: "Emperor's Inferno",
        description:
            'Api kekaisaran membakar satu musuh dengan kekuatan dahsyat.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.5,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'infernal_emperor_ultimate',
        name: 'Throne of Hellfire',
        description: 'Takhta neraka melepaskan badai api ke seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.8,
        cooldown: 5,
        essenceCost: 25,
      ),
    ],

    'limited_002': [
      BattleSkill(
        id: 'celestial_kitsune_signature',
        name: 'Ninefold Radiance',
        description: 'Cahaya sembilan ekor memulihkan HP seluruh sekutu.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        powerMultiplier: 1.5,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'celestial_kitsune_ultimate',
        name: 'Celestial Revelation',
        description: 'Cahaya surgawi meningkatkan Attack seluruh sekutu.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.attack,
        statMultiplier: 0.75,
        effectDuration: 2,
        cooldown: 5,
        essenceCost: 35,
      ),
    ],

    'limited_003': [
      BattleSkill(
        id: 'void_archangel_signature',
        name: 'Void Judgment',
        description: 'Penghakiman kehampaan melemahkan Defense satu musuh.',
        type: SkillType.debuff,
        target: SkillTarget.singleEnemy,
        affectedStat: SkillStat.defense,
        statMultiplier: -0.6,
        effectDuration: 2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'void_archangel_ultimate',
        name: 'Eternal Oblivion',
        description: 'Kehampaan abadi menghancurkan seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 3.2,
        cooldown: 5,
        essenceCost: 50,
      ),
    ],

    // ARCANE SHOP - NEW LIMITED CREATURES

    // AURELIA - CELESTIAL
    'limited_004': [
      BattleSkill(
        id: 'aurelia_signature',
        name: 'Divine Restoration',
        description: 'Cahaya suci Aurelia memulihkan HP seluruh sekutu.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        powerMultiplier: 1.5,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'aurelia_ultimate',
        name: 'Celestial Benediction',
        description: 'Berkah surgawi Aurelia memulihkan HP seluruh sekutu dengan kekuatan luar biasa.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        powerMultiplier: 2.5,
        cooldown: 4,
        essenceCost: 175,
      ),
    ],

    // GRIFFIN — DIVINE
    'limited_005': [
      BattleSkill(
        id: 'griffin_signature',
        name: 'Emerald Aegis',
        description: 'Energi Emerald Core meningkatkan Defense seluruh sekutu sebesar 25% selama 2 giliran.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.defense,
        statMultiplier: 0.25,
        effectDuration: 2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'griffin_ultimate',
        name: "Sovereign's Blessing",
        description:
            'Berkah Sang Emerald Sovereign memulihkan HP seluruh sekutu.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        powerMultiplier: 1.8,
        cooldown: 4,
        essenceCost: 125,
      ),
    ],

    // VARKHAZAR — DIVINE
    'limited_006': [
      BattleSkill(
        id: 'varkhazar_signature',
        name: 'Thunderclap Rend',
        description:
            'Petir Varkhazar menghantam seluruh musuh dengan kekuatan dahsyat.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.5,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'varkhazar_ultimate',
        name: 'Cataclysmic Tempest',
        description: 'Badai petir dahsyat menghantam seluruh musuh dan mengurangi Speed mereka sebesar 20% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.2,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.speed,
            multiplier: -0.20,
            duration: 2,
          ),
        ],
        cooldown: 4,
        essenceCost: 125,
      ),
    ],

    // NYMIRA — MYTHICAL
    'limited_007': [
      BattleSkill(
        id: 'nymira_signature',
        name: 'Tidal Embrace',
        description: 'Arus samudra Nymira memulihkan HP seluruh sekutu.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        powerMultiplier: 1.2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'nymira_ultimate',
        name: 'Abyssal Tsunami',
        description: 'Tsunami abyssal menghantam seluruh musuh dan mengurangi Speed mereka sebesar 20% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.8,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.speed,
            multiplier: -0.20,
            duration: 2,
          ),
        ],
        cooldown: 4,
        essenceCost: 75,
      ),
    ],

    // CRYOVEX — MYTHICAL
    'limited_008': [
      BattleSkill(
        id: 'cryovex_signature',
        name: 'Glacial Fang',
        description: 'Taring es Cryovex menyerang satu musuh dan mengurangi Attack mereka sebesar 15% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.9,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.attack,
            multiplier: -0.15,
            duration: 2,
          ),
        ],
        cooldown: 2,
      ),
      BattleSkill(
        id: 'cryovex_ultimate',
        name: 'Absolute Zero',
        description: 'Kekuatan Absolute Zero menghantam seluruh musuh dan mengurangi Attack mereka sebesar 20% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.0,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.attack,
            multiplier: -0.20,
            duration: 2,
          ),
        ],
        cooldown: 4,
        essenceCost: 75,
      ),
    ],

    // ANCIENT GODS — LIMITED EVENT
    'ancient_gods_001': [
      BattleSkill(
        id: 'aurelthar_signature',
        name: 'Sovereign Judgment',
        description: 'Cahaya penghakiman primordial menghantam satu musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 3.0,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'aurelthar_ultimate',
        name: 'Genesis of Eternity',
        description: 'Kekuatan penciptaan menyerang seluruh musuh dan memperkuat Defense sekutu.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 3.2,
        cooldown: 5,
        essenceCost: 75,
      ),
    ],

    'ancient_gods_002': [
      BattleSkill(
        id: 'ignivar_signature',
        name: 'Ashen Rebirth',
        description: 'Api abadi memulihkan HP Ignivar.',
        type: SkillType.heal,
        target: SkillTarget.self,
        powerMultiplier: 2.0,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'ignivar_ultimate',
        name: 'Eternal Inferno',
        description: 'Badai api primordial membakar seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 3.5,
        cooldown: 5,
        essenceCost: 75,
      ),
    ],

    'ancient_gods_003': [
      BattleSkill(
        id: 'thalassyr_signature',
        name: 'Abyssal Current',
        description:
            'Arus samudra terdalam menyerang dan melemahkan Attack musuh.',
        type: SkillType.debuff,
        target: SkillTarget.singleEnemy,
        affectedStat: SkillStat.attack,
        statMultiplier: -0.45,
        effectDuration: 2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'thalassyr_ultimate',
        name: 'Memory of the Deep',
        description: 'Ingatan samudra memulihkan HP dan memperkuat Defense seluruh sekutu.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        powerMultiplier: 1.5,
        cooldown: 5,
        essenceCost: 75,
      ),
    ],

    // ============================================================
    // SCP FOUNDATION — LIMITED EVENT
    // ============================================================

    // SCP-682 — DIVINE
    'scp_foundation_001': [
      BattleSkill(
        id: 'scp682_signature',
        name: 'Adaptive Ravage',
        description: 'SCP-682 menerjang satu musuh dengan kekuatan adaptif dan meningkatkan Defense-nya sebesar 25% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.8,
        selfStatEffects: [
          SkillStatEffect(
            stat: SkillStat.defense,
            multiplier: 0.25,
            duration: 2,
          ),
        ],
        cooldown: 2,
      ),
      BattleSkill(
        id: 'scp682_ultimate',
        name: 'Evolutionary Extinction',
        description: 'SCP-682 menyerang seluruh musuh dan mengurangi Defense mereka sebesar 20% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.5,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.defense,
            multiplier: -0.20,
            duration: 2,
          ),
        ],
        cooldown: 4,
        essenceCost: 125,
      ),
    ],

    // SCP-096 — MYTHICAL
    'scp_foundation_002': [
      BattleSkill(
        id: 'scp096_signature',
        name: 'Distressed Pursuit',
        description: 'SCP-096 menyerang satu musuh, memberikan Mark, dan meningkatkan Speed-nya sebesar 20% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.0,
        applyMark: true,
        markId: 'scp096_mark',
        markDuration: 2,
        selfStatEffects: [
          SkillStatEffect(stat: SkillStat.speed, multiplier: 0.20, duration: 2),
        ],
        cooldown: 2,
      ),
      BattleSkill(
        id: 'scp096_ultimate',
        name: 'Relentless Pursuit',
        description: 'SCP-096 menyerang satu musuh dengan mengabaikan 30% Defense. Damage meningkat 20% terhadap target yang memiliki Mark SCP-096.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 3.5,
        defenseIgnoreRatio: 0.30,
        bonusDamageAgainstMarked: 0.20,
        requiredMarkId: 'scp096_mark',
        cooldown: 4,
        essenceCost: 75,
      ),
    ],

    // SCP-001: THE SCARLET KING — CELESTIAL
    'scp_foundation_003': [
      BattleSkill(
        id: 'scp001_signature',
        name: 'Crimson Dominion',
        description: 'SCP-001 menyerang seluruh musuh, mengurangi Attack mereka sebesar 15%, dan memberikan Crimson Mark selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.7,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.attack,
            multiplier: -0.15,
            duration: 2,
          ),
        ],
        applyMark: true,
        markId: 'scarlet_crimson_mark',
        markDuration: 2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'scp001_ultimate',
        name: 'Apocalypse of the Scarlet King',
        description: 'SCP-001 menghancurkan seluruh musuh dengan mengabaikan 20% Defense. Target dengan Crimson Mark menerima 25% damage tambahan. Defense seluruh musuh berkurang 20%.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 3.2,
        defenseIgnoreRatio: 0.20,
        bonusDamageAgainstMarked: 0.25,
        requiredMarkId: 'scarlet_crimson_mark',
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.defense,
            multiplier: -0.20,
            duration: 2,
          ),
        ],
        cooldown: 4,
        essenceCost: 175,
      ),
    ],

    // SCP-343 — DIVINE
    'scp_foundation_004': [
      BattleSkill(
        id: 'scp343_signature',
        name: 'Divine Intervention',
        description: 'SCP-343 memulihkan 25% Max HP seluruh sekutu dan menghapus satu debuff dari masing-masing sekutu.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        healMaxHpRatio: 0.25,
        removeDebuffCount: 1,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'scp343_ultimate',
        name: 'Creation of Miracles',
        description: 'SCP-343 memulihkan 45% Max HP seluruh sekutu dan memberikan Divine Protection yang mengurangi damage diterima sebesar 25% selama 2 giliran.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        healMaxHpRatio: 0.45,
        damageReductionRatio: 0.25,
        damageReductionDuration: 2,
        cooldown: 4,
        essenceCost: 125,
      ),
    ],

    // SCP-2747 — MYTHICAL
    'scp_foundation_005': [
      BattleSkill(
        id: 'scp2747_signature',
        name: 'Narrative Corruption',
        description: 'SCP-2747 menyerang seluruh musuh, mengurangi Defense sebesar 20% dan Speed sebesar 15% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.4,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.defense,
            multiplier: -0.20,
            duration: 2,
          ),
          SkillStatEffect(
            stat: SkillStat.speed,
            multiplier: -0.15,
            duration: 2,
          ),
        ],
        cooldown: 2,
      ),
      BattleSkill(
        id: 'scp2747_ultimate',
        name: 'The Final Annihilation',
        description: 'SCP-2747 menghancurkan seluruh musuh dengan mengabaikan 30% Defense dan mengurangi Attack mereka sebesar 20% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.8,
        defenseIgnoreRatio: 0.30,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.attack,
            multiplier: -0.20,
            duration: 2,
          ),
        ],
        cooldown: 4,
        essenceCost: 75,
      ),
    ],

    // ============================================================
    // ELDEN RING — THE SHATTERED LANDS LIMITED EVENT
    // ============================================================

    // MALENIA — CELESTIAL
    'elden_ring_001': [
      BattleSkill(
        id: 'malenia_signature',
        name: 'Waterfowl Dance',
        description: 'Malenia melakukan tarian pedang mematikan, menyerang satu musuh dan memulihkan 25% damage yang diberikan.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.8,
        selfHealDamageRatio: 0.25,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'malenia_ultimate',
        name: 'Scarlet Aeonia',
        description: 'Malenia melepaskan bunga Scarlet Aeonia, menghantam seluruh musuh dan mengurangi Attack mereka sebesar 20% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.0,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.attack,
            multiplier: -0.20,
            duration: 2,
          ),
        ],
        cooldown: 4,
        essenceCost: 175,
      ),
    ],

    // STARSCOURGE RADAHN — DIVINE
    'elden_ring_002': [
      BattleSkill(
        id: 'radahn_signature',
        name: 'Gravity Collapse',
        description: 'Radahn memanipulasi gravitasi dan menghantam seluruh musuh, mengurangi Speed mereka sebesar 15% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.4,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.speed,
            multiplier: -0.15,
            duration: 2,
          ),
        ],
        cooldown: 2,
      ),
      BattleSkill(
        id: 'radahn_ultimate',
        name: 'Starscourge Meteor',
        description: 'Radahn berubah menjadi meteor kosmik dan menghantam seluruh musuh dengan kekuatan bintang.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.2,
        cooldown: 4,
        essenceCost: 125,
      ),
    ],

    // MALIKETH — DIVINE
    'elden_ring_003': [
      BattleSkill(
        id: 'maliketh_signature',
        name: 'Destined Death',
        description: 'Maliketh melepaskan kekuatan Destined Death, menyerang satu musuh dan mengurangi Defense mereka sebesar 20% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.9,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.defense,
            multiplier: -0.20,
            duration: 2,
          ),
        ],
        cooldown: 2,
      ),
      BattleSkill(
        id: 'maliketh_ultimate',
        name: 'Black Blade Cataclysm',
        description: 'Maliketh melepaskan kekuatan Black Blade untuk menghantam seluruh musuh dan mengurangi Attack mereka sebesar 15% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.0,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.attack,
            multiplier: -0.15,
            duration: 2,
          ),
        ],
        cooldown: 4,
        essenceCost: 125,
      ),
    ],

    // MOHG — MYTHICAL
    'elden_ring_004': [
      BattleSkill(
        id: 'mohg_signature',
        name: 'Bloodflame Talons',
        description: 'Mohg menciptakan cakar Bloodflame yang menyerang satu musuh dan mengurangi Defense mereka sebesar 15% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.7,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.defense,
            multiplier: -0.15,
            duration: 2,
          ),
        ],
        cooldown: 2,
      ),
      BattleSkill(
        id: 'mohg_ultimate',
        name: 'NIHIL!',
        description: 'Mohg mengucapkan NIHIL dan melepaskan ledakan Bloodflame yang menghantam seluruh musuh, memulihkan 35% dari total damage yang diberikan.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.8,
        selfHealDamageRatio: 0.35,
        cooldown: 4,
        essenceCost: 75,
      ),
    ],

    // RANNI — MYTHICAL
    'elden_ring_005': [
      BattleSkill(
        id: 'ranni_signature',
        name: 'Carian Ice Blade',
        description: 'Ranni menciptakan pedang es Carian untuk menyerang satu musuh dan mengurangi Speed mereka sebesar 20% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.6,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.speed,
            multiplier: -0.20,
            duration: 2,
          ),
        ],
        cooldown: 2,
      ),
      BattleSkill(
        id: 'ranni_ultimate',
        name: "Ranni's Dark Moon",
        description: 'Ranni memanggil Dark Moon yang menghantam seluruh musuh dan mengurangi Attack mereka sebesar 20% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.7,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.attack,
            multiplier: -0.20,
            duration: 2,
          ),
        ],
        cooldown: 4,
        essenceCost: 75,
      ),
    ],

    // ============================================================
    // SOLO LEVELING — RISE OF THE SHADOW MONARCH LIMITED EVENT
    // ============================================================

    // IGRIS — LEGENDARY
    'solo_leveling_001': [
      BattleSkill(
        id: 'igris_signature',
        name: 'Crimson Sword Dance',
        description: 'Igris melancarkan tebasan pedang beruntun ke satu musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'igris_ultimate',
        name: 'Knight of the Shadow Monarch',
        description:
            'Igris menyerang seluruh musuh dengan kekuatan ksatria bayangan.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.5,
        cooldown: 4,
        essenceCost: 75,
      ),
    ],

    // BERU — DIVINE
    'solo_leveling_002': [
      BattleSkill(
        id: 'beru_signature',
        name: 'King of Insects',
        description: 'Beru menyerang satu musuh dengan kecepatan brutal dan memulihkan 25% damage yang diberikan.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.4,
        selfHealDamageRatio: 0.25,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'beru_ultimate',
        name: 'Monarch of the Ants',
        description: 'Beru melepaskan kekuatan rajanya, menghantam seluruh musuh dan memulihkan 35% damage yang diberikan.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.7,
        selfHealDamageRatio: 0.35,
        cooldown: 4,
        essenceCost: 125,
      ),
    ],

    // BELLION — DIVINE
    'solo_leveling_003': [
      BattleSkill(
        id: 'bellion_signature',
        name: 'Supreme Swordsmanship',
        description: 'Bellion menebas satu musuh dengan pedang ekornya dan mengurangi Defense target sebesar 25% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.5,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.defense,
            multiplier: -0.25,
            duration: 2,
          ),
        ],
        cooldown: 2,
      ),
      BattleSkill(
        id: 'bellion_ultimate',
        name: 'Grand Marshal’s Judgment',
        description: 'Bellion melancarkan tebasan dahsyat ke seluruh musuh dan mengurangi Defense mereka sebesar 20% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.8,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.defense,
            multiplier: -0.20,
            duration: 2,
          ),
        ],
        cooldown: 4,
        essenceCost: 125,
      ),
    ],

    // ASHBORN — CELESTIAL
    'solo_leveling_004': [
      BattleSkill(
        id: 'ashborn_signature',
        name: 'Shadow Exchange',
        description: 'Ashborn menyerang satu musuh dengan kekuatan Monarch dan meningkatkan Speed-nya sebesar 25% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.8,
        selfStatEffects: [
          SkillStatEffect(stat: SkillStat.speed, multiplier: 0.25, duration: 2),
        ],
        cooldown: 2,
      ),
      BattleSkill(
        id: 'ashborn_ultimate',
        name: 'The Original Shadow Monarch',
        description: 'Ashborn melepaskan kekuatan Monarch sejati, menghancurkan seluruh musuh dan mengurangi Attack mereka sebesar 25% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 3.0,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.attack,
            multiplier: -0.25,
            duration: 2,
          ),
        ],
        cooldown: 4,
        essenceCost: 175,
      ),
    ],

    // ANTARES — CELESTIAL
    'solo_leveling_005': [
      BattleSkill(
        id: 'antares_signature',
        name: 'Dragon Fear',
        description: 'Antares melepaskan aura ketakutan naga yang menghantam seluruh musuh dan mengurangi Attack mereka sebesar 25% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.5,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.attack,
            multiplier: -0.25,
            duration: 2,
          ),
        ],
        cooldown: 2,
      ),
      BattleSkill(
        id: 'antares_ultimate',
        name: 'Destruction Monarch',
        description: 'Antares berubah menjadi Monarch of Destruction dan menghancurkan seluruh musuh dengan serangan dahsyat.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 3.5,
        cooldown: 4,
        essenceCost: 175,
      ),
    ],

    // SUNG JIN-WOO — CELESTIAL
    'solo_leveling_006': [
      BattleSkill(
        id: 'sung_jin_woo_signature',
        name: 'Arise',
        description: 'Sung Jin-Woo menyerang satu musuh dengan kekuatan bayangan dan meningkatkan Attack serta Speed-nya sebesar 25% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.8,
        selfStatEffects: [
          SkillStatEffect(
            stat: SkillStat.attack,
            multiplier: 0.25,
            duration: 2,
          ),
          SkillStatEffect(stat: SkillStat.speed, multiplier: 0.25, duration: 2),
        ],
        cooldown: 2,
      ),
      BattleSkill(
        id: 'sung_jin_woo_ultimate',
        name: 'Domain of the Shadow Monarch',
        description: 'Sung Jin-Woo melepaskan Domain of the Shadow Monarch, menghantam seluruh musuh dan mengurangi Defense mereka sebesar 30% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 3.2,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.defense,
            multiplier: -0.30,
            duration: 2,
          ),
        ],
        cooldown: 4,
        essenceCost: 175,
      ),
    ],

    // SHATTERED NEXUS — ELYNDRA (DIVINE)
    'nexus_001': [
      BattleSkill(
        id: 'elyndra_signature',
        name: 'Celestial Crystal Restoration',
        description: 'Elyndra memancarkan cahaya kristal suci yang memulihkan seluruh sekutu.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        powerMultiplier: 1.6,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'elyndra_ultimate',
        name: 'Sanctuary of Eternal Light',
        description: 'Elyndra memulihkan seluruh sekutu sebesar 2.2x ATK dan memberikan Shield sebesar 20% Max HP selama 2 giliran.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        powerMultiplier: 2.2,
        shieldMaxHpRatio: 0.20,
        shieldDuration: 2,
        cooldown: 4,
        essenceCost: 125,
      ),
    ],

    // SHATTERED NEXUS — VORTHAK (LEGENDARY)
    'nexus_002': [
      BattleSkill(
        id: 'vorthak_signature',
        name: 'Riftstorm Claw',
        description: 'Vorthak melepaskan badai petir melalui cakarnya dan menghantam seluruh musuh.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.5,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'vorthak_ultimate',
        name: 'Devourer of the Rift',
        description: 'Vorthak menghancurkan seluruh musuh dengan energi Rift dan mengurangi Speed mereka sebesar 20% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.2,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.speed,
            multiplier: -0.20,
            duration: 2,
          ),
        ],
        cooldown: 4,
        essenceCost: 75,
      ),
    ],

    // SHATTERED NEXUS — NYXARA (MYTHICAL)
    'nexus_003': [
      BattleSkill(
        id: 'nyxara_signature',
        name: 'Fractured Reality',
        description: 'Nyxara merobek realitas dan menyerang satu musuh, mengurangi Defense target sebesar 15% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.9,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.defense,
            multiplier: -0.15,
            duration: 2,
          ),
        ],
        cooldown: 2,
      ),
      BattleSkill(
        id: 'nyxara_ultimate',
        name: 'Oblivion of Shattered Worlds',
        description: 'Nyxara melepaskan kehancuran dimensi kepada seluruh musuh dan mengurangi Defense mereka sebesar 25% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.0,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.defense,
            multiplier: -0.25,
            duration: 2,
          ),
        ],
        cooldown: 4,
        essenceCost: 75,
      ),
    ],
    // ============================================================
    // ETERNAL DAWN — AZARIEL (ETERNAL)
    // ============================================================

    'eternal_001': [
      BattleSkill(
        id: 'azariel_divine_judgment',
        name: 'Divine Judgment',
        description:
            'Azariel menjatuhkan penghakiman cahaya abadi kepada satu musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.5,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'azariel_celestial_execution',
        name: 'Celestial Execution',
        description: 'Azariel melepaskan eksekusi surgawi yang menghantam satu musuh dengan kekuatan besar.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 3.8,
        cooldown: 3,
      ),
      BattleSkill(
        id: 'azariel_eternal_ascension',
        name: 'Eternal Ascension',
        description: 'Azariel mencapai puncak kekuatan abadi dan menyerang satu musuh dengan mengabaikan 30% Defense.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 6.0,
        defenseIgnoreRatio: 0.30,
        cooldown: 4,
      ),
    ],
    // ============================================================
    // ETERNAL DAWN — SYLVARIA (ETERNAL)
    // ============================================================

    'eternal_002': [
      // SKILL 1 — BLESSING OF ETERNAL BLOOM
      BattleSkill(
        id: 'sylvaria_blessing_of_eternal_bloom',
        name: 'Blessing of Eternal Bloom',
        description:
            'Sylvaria memancarkan energi kehidupan primordial '
            'yang memulihkan HP seluruh sekutu sebesar 2.0x ATK.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        powerMultiplier: 2.0,
        cooldown: 2,
      ),

      // SKILL 2 — EMBRACE OF PRIMORDIAL LIFE
      BattleSkill(
        id: 'sylvaria_embrace_of_primordial_life',
        name: 'Embrace of Primordial Life',
        description:
            'Sylvaria menyelimuti satu sekutu dengan energi kehidupan, '
            'memulihkan HP sebesar 3.0x ATK dan memberikan Regeneration '
            'sebesar 15% Max HP selama 3 giliran.',
        type: SkillType.heal,
        target: SkillTarget.singleAlly,
        powerMultiplier: 3.0,
        regenerationMaxHpRatio: 0.15,
        regenerationDuration: 3,
        cooldown: 3,
      ),

      // SKILL 3 — GENESIS OF THE ETERNAL GODDESS
      BattleSkill(
        id: 'sylvaria_genesis_of_the_eternal_goddess',
        name: 'Genesis of the Eternal Goddess',
        description:
            'Sylvaria melepaskan kekuatan penciptaan primordial, '
            'memulihkan 60% Max HP seluruh sekutu, meningkatkan DEF '
            'seluruh sekutu sebesar 40% selama 3 giliran, dan '
            'membangkitkan satu sekutu yang tumbang dengan 35% Max HP.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        healMaxHpRatio: 0.60,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.defense,
            multiplier: 0.40,
            duration: 3,
          ),
        ],
        reviveHpRatio: 0.35,
        cooldown: 4,
      ),
    ],
    // ============================================================
    // ETERNAL DAWN — VAELORA (ETERNAL)
    // THE ETERNAL WIND
    // ============================================================

    'eternal_003': [
      // SKILL 1 — WHISPER OF THE ETERNAL WIND
      BattleSkill(
        id: 'vaelora_whisper_of_the_eternal_wind',
        name: 'Whisper of the Eternal Wind',
        description:
            'Vaelora mengalirkan energi angin abadi kepada seluruh '
            'sekutu, meningkatkan ATK mereka sebesar 35% selama '
            '2 giliran.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.attack,
        statMultiplier: 0.35,
        effectDuration: 2,
        cooldown: 2,
      ),

      // SKILL 2 — TEMPEST OF SUPPRESSION
      BattleSkill(
        id: 'vaelora_tempest_of_suppression',
        name: 'Tempest of Suppression',
        description:
            'Vaelora menciptakan badai penekan yang mengurangi '
            'ATK seluruh musuh sebesar 30% selama 2 giliran.',
        type: SkillType.debuff,
        target: SkillTarget.allEnemies,
        affectedStat: SkillStat.attack,
        statMultiplier: -0.30,
        effectDuration: 2,
        cooldown: 3,
      ),

      // SKILL 3 — GENESIS OF THE ETERNAL WIND
      BattleSkill(
        id: 'vaelora_genesis_of_the_eternal_wind',
        name: 'Genesis of the Eternal Wind',
        description:
            'Vaelora membangkitkan kekuatan angin primordial, '
            'meningkatkan ATK seluruh sekutu sebesar 50% dan '
            'DEF sebesar 40% selama 3 giliran.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.attack,
        statMultiplier: 0.50,
        effectDuration: 3,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.defense,
            multiplier: 0.40,
            duration: 3,
          ),
        ],
        cooldown: 4,
      ),
    ],
    'ben10_001': [
      BattleSkill(
        id: 'ben10_001_signature',
        name: 'Cosmic Impact',
        description:
            'Alien X unleashes a devastating cosmic strike against one enemy.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 3.0,
        cooldown: 2,
        essenceCost: 0,
      ),
      BattleSkill(
        id: 'ben10_001_ultimate',
        name: 'Universal Collapse',
        description: 'Alien X collapses cosmic energy into a devastating attack that ignores 30% of the target DEF.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 4.5,
        defenseIgnoreRatio: 0.30,
        cooldown: 4,
        essenceCost: 250,
      ),
    ],

    'ben10_002': [
      BattleSkill(
        id: 'ben10_002_signature',
        name: 'Energy Link',
        description: 'Feedback channels energy to increase the ATK of all allies by 30% for 2 turns.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.attack,
        statMultiplier: 1.30,
        effectDuration: 2,
        cooldown: 2,
        essenceCost: 0,
      ),
      BattleSkill(
        id: 'ben10_002_ultimate',
        name: 'Ultimate Amplification',
        description: 'Feedback unleashes a massive energy surge, increasing the ATK of all allies by 50% for 3 turns.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.attack,
        statMultiplier: 1.50,
        effectDuration: 3,
        cooldown: 4,
        essenceCost: 250,
      ),
    ],

    'ben10_003': [
      BattleSkill(
        id: 'ben10_003_signature',
        name: 'Titan Strike',
        description: 'Ultimate Humungousaur delivers a crushing strike against one enemy.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.8,
        cooldown: 2,
        essenceCost: 0,
      ),
      BattleSkill(
        id: 'ben10_003_ultimate',
        name: 'Ultimate Rampage',
        description: 'Ultimate Humungousaur unleashes a devastating blow that ignores 20% of the target DEF.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 4.0,
        defenseIgnoreRatio: 0.20,
        cooldown: 4,
        essenceCost: 250,
      ),
    ],

    'ben10_004': [
      BattleSkill(
        id: 'ben10_004_signature',
        name: 'Frost Breath',
        description: 'Big Chill releases freezing energy to damage one enemy.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.2,
        cooldown: 2,
        essenceCost: 0,
      ),
      BattleSkill(
        id: 'ben10_004_ultimate',
        name: 'Absolute Zero',
        description: 'Big Chill unleashes an absolute freezing attack, dealing heavy damage and reducing the target SPD by 20% for 2 turns.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 3.2,
        additionalStatEffects: [
          SkillStatEffect(stat: SkillStat.speed, multiplier: 0.80, duration: 2),
        ],
        cooldown: 4,
        essenceCost: 250,
      ),
    ],

    'ben10_005': [
      BattleSkill(
        id: 'ben10_005_signature',
        name: 'Fireball',
        description: 'Heatblast launches a blazing fireball at one enemy.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.3,
        cooldown: 2,
        essenceCost: 0,
      ),
      BattleSkill(
        id: 'ben10_005_ultimate',
        name: 'Inferno Explosion',
        description: 'Heatblast concentrates intense flames into a powerful explosion against one enemy.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 3.5,
        cooldown: 4,
        essenceCost: 250,
      ),
    ],

    // ============================================================
    // ABYSSAL KINGDOM — EXCLUSIVE CREATURES
    // ============================================================

    // THALRION — CELESTIAL TANK
    'abyssal_001': [
      BattleSkill(
        id: 'thalrion_signature',
        name: 'Abyssal Challenge',
        description:
            'Thalrion menghantam satu musuh dengan kekuatan abyssal '
            'dan memaksanya menyerang Thalrion selama 2 giliran musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.8,
        applyTaunt: true,
        tauntDuration: 2,
        cooldown: 2,
        essenceCost: 0,
      ),
      BattleSkill(
        id: 'thalrion_ultimate',
        name: 'Kingdom’s Aegis',
        description:
            'Thalrion memanggil perlindungan kerajaan abyssal, '
            'memberikan Shield sebesar 35% Max HP dan meningkatkan '
            'Defense seluruh sekutu sebesar 50% selama 2 giliran.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.defense,
        statMultiplier: 0.50,
        effectDuration: 2,
        shieldMaxHpRatio: 0.35,
        shieldDuration: 2,
        cooldown: 4,
        essenceCost: 125,
      ),
    ],

    // NERATHYS — DIVINE DPS / HEALER
    'abyssal_002': [
      BattleSkill(
        id: 'nerathys_signature',
        name: 'Tidal Lance',
        description:
            'Nerathys menciptakan tombak air purba dan '
            'menusuk satu musuh dengan kekuatan pasang surut.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 3.0,
        cooldown: 2,
        essenceCost: 0,
      ),
      BattleSkill(
        id: 'nerathys_ultimate',
        name: 'Ocean’s Judgment',
        description:
            'Nerathys menjatuhkan penghakiman samudra kepada satu musuh '
            'dengan damage besar sekaligus memulihkan HP seluruh sekutu '
            'sebesar 1.5x ATK.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 4.0,
        alliesHealMultiplier: 1.5,
        cooldown: 4,
        essenceCost: 125,
      ),
    ],
    // ============================================================
    // LEVIATHAN'S DOMINION — LIMITED EVENT
    // ============================================================

    // LEVIATHAN — CELESTIAL TANK
    'leviathans_dominion_001': [
      BattleSkill(
        id: 'leviathan_signature',
        name: 'Primordial Tide',
        description:
            'Leviathan menghantam satu musuh dengan kekuatan '
            'pasang surut purba dan memaksanya menyerang Leviathan '
            'selama 2 giliran musuh.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.8,
        applyTaunt: true,
        tauntDuration: 2,
        cooldown: 2,
        essenceCost: 0,
      ),
      BattleSkill(
        id: 'leviathan_ultimate',
        name: 'Sovereign of the Endless Deep',
        description:
            'Leviathan memanggil perlindungan samudra purba, '
            'memberikan Shield sebesar 40% Max HP dan meningkatkan '
            'Defense seluruh sekutu sebesar 50% selama 2 giliran.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.defense,
        statMultiplier: 0.50,
        effectDuration: 2,
        shieldMaxHpRatio: 0.40,
        shieldDuration: 2,
        cooldown: 4,
        essenceCost: 150,
      ),
    ],

    // GRAN MAJA — DIVINE DPS
    'leviathans_dominion_002': [
      BattleSkill(
        id: 'gran_maja_signature',
        name: 'Cataclysmic Surge',
        description:
            'Gran Maja melepaskan gelombang kehancuran samudra '
            'yang menghantam satu musuh dengan kekuatan besar.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.5,
        cooldown: 2,
        essenceCost: 0,
      ),
      BattleSkill(
        id: 'gran_maja_ultimate',
        name: 'Wrath of the Sea Titan',
        description:
            'Gran Maja membangkitkan amukan Titan Laut, '
            'menghantam seluruh musuh dengan gelombang dahsyat.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.8,
        cooldown: 4,
        essenceCost: 100,
      ),
    ],

    // MEGALODON — DIVINE DPS
    'leviathans_dominion_003': [
      BattleSkill(
        id: 'megalodon_signature',
        name: 'Predator’s Bite',
        description:
            'Megalodon menerkam satu musuh dengan gigitan '
            'predator laut purba yang mematikan.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 3.0,
        cooldown: 2,
        essenceCost: 0,
      ),
      BattleSkill(
        id: 'megalodon_ultimate',
        name: 'Blood in the Ocean',
        description:
            'Megalodon melepaskan serangan predator brutal '
            'yang menghancurkan satu musuh dengan damage besar.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 4.5,
        cooldown: 4,
        essenceCost: 100,
      ),
    ],

    // ABYSSAL KRAKEN — MYTHICAL SUPPORT
    'leviathans_dominion_004': [
      BattleSkill(
        id: 'abyssal_kraken_signature',
        name: 'Crushing Tentacles',
        description:
            'Abyssal Kraken menghancurkan satu musuh dengan '
            'tentakelnya dan mengurangi Attack target sebesar '
            '25% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 1.5,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.attack,
            multiplier: -0.25,
            duration: 2,
          ),
        ],
        cooldown: 2,
        essenceCost: 0,
      ),
      BattleSkill(
        id: 'abyssal_kraken_ultimate',
        name: 'Abyssal Domain',
        description:
            'Abyssal Kraken menciptakan domain laut dalam, '
            'menghantam seluruh musuh dan mengurangi Defense '
            'mereka sebesar 30% selama 2 giliran.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.8,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.defense,
            multiplier: -0.30,
            duration: 2,
          ),
        ],
        cooldown: 4,
        essenceCost: 80,
      ),
    ],

    // ANCIENT SEA BEHEMOTH — MYTHICAL TANK
    'leviathans_dominion_005': [
      BattleSkill(
        id: 'ancient_sea_behemoth_signature',
        name: 'Ancient Shell',
        description:
            'Ancient Sea Behemoth membangkitkan cangkang purba '
            'yang meningkatkan Defense dirinya sebesar 60% '
            'selama 2 giliran.',
        type: SkillType.buff,
        target: SkillTarget.self,
        affectedStat: SkillStat.defense,
        statMultiplier: 0.60,
        effectDuration: 2,
        cooldown: 2,
        essenceCost: 0,
      ),
      BattleSkill(
        id: 'ancient_sea_behemoth_ultimate',
        name: 'Unbreakable Deep',
        description:
            'Ancient Sea Behemoth memberikan Shield sebesar '
            '25% Max HP kepada seluruh sekutu dan meningkatkan '
            'Defense mereka sebesar 30% selama 2 giliran.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.defense,
        statMultiplier: 0.30,
        effectDuration: 2,
        shieldMaxHpRatio: 0.25,
        shieldDuration: 2,
        cooldown: 4,
        essenceCost: 75,
      ),
    ],
    // ============================================================
    // ECLIPSE OF THE LOST SOULS
    // ============================================================

    // KAELEN — THE ASHEN BELLKEEPER
    'eclipse_lost_souls_001': [
      BattleSkill(
        id: 'kaelen_signature',
        name: 'Ashen Resonance',
        description: 'Resonansi lonceng abu meningkatkan ATK dan DEF seluruh sekutu sebesar 25% selama 2 giliran.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.attack,
        statMultiplier: 0.25,
        effectDuration: 2,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.defense,
            multiplier: 0.25,
            duration: 2,
          ),
        ],
        cooldown: 2,
        essenceCost: 0,
      ),
      BattleSkill(
        id: 'kaelen_ultimate',
        name: 'Bell of the Departed',
        description: 'Lonceng para arwah memberikan Shield sebesar 30% Max HP kepada seluruh sekutu dan meningkatkan ATK mereka sebesar 30% selama 2 giliran.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.attack,
        statMultiplier: 0.30,
        effectDuration: 2,
        shieldMaxHpRatio: 0.30,
        shieldDuration: 2,
        cooldown: 4,
        essenceCost: 125,
      ),
    ],

    // NERISSA — THE TIDEBOUND ORACLE
    'eclipse_lost_souls_002': [
      BattleSkill(
        id: 'nerissa_signature',
        name: 'Tidal Grace',
        description: 'Anugerah pasang surut memulihkan HP seluruh sekutu sebesar 1.5x ATK Nerissa.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        powerMultiplier: 1.5,
        cooldown: 2,
        essenceCost: 0,
      ),
      BattleSkill(
        id: 'nerissa_ultimate',
        name: 'Oracle of the Eternal Tide',
        description: 'Ramalan pasang surut abadi memulihkan 50% Max HP seluruh sekutu dan meningkatkan DEF mereka sebesar 40% selama 2 giliran.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        healMaxHpRatio: 0.50,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.defense,
            multiplier: 0.40,
            duration: 2,
          ),
        ],
        cooldown: 4,
        essenceCost: 125,
      ),
    ],

    // ORVATH — THE LAST FERRYMAN KING
    'eclipse_lost_souls_003': [
      BattleSkill(
        id: 'orvath_signature',
        name: 'Ferryman’s Judgment',
        description: 'Penghakiman sang ferryman menyerang seluruh musuh dengan damage 1.8x ATK dan mengabaikan 10% DEF mereka.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 1.8,
        defenseIgnoreRatio: 0.10,
        cooldown: 2,
        essenceCost: 0,
      ),
      BattleSkill(
        id: 'orvath_ultimate',
        name: 'The Final Crossing',
        description: 'Penyeberangan terakhir menyerang seluruh musuh dengan damage 3.8x ATK dan mengabaikan 25% DEF mereka.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 3.8,
        defenseIgnoreRatio: 0.25,
        cooldown: 4,
        essenceCost: 125,
      ),
    ],
    // ============================================================
    // RENEGADE IMMORTAL LIMITED EVENT
    // PATH BEYOND HEAVEN
    // ============================================================

    'renegade_immortal_wang_lin_life_death': [
      BattleSkill(
        id: 'renegade_wang_lin_life_signature',
        name: 'Cycle of Life and Death',
        description: 'Deals massive damage to one enemy and inflicts Poison for 3 turns.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.2,
        poisonDamageMultiplier: 0.35,
        poisonDuration: 3,
      ),
      BattleSkill(
        id: 'renegade_wang_lin_life_ultimate',
        name: 'Samsara Annihilation',
        description: 'Deals devastating damage to one enemy and reduces their ATK by 25% for 2 turns.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 4.5,
        affectedStat: SkillStat.attack,
        statMultiplier: 0.75,
        effectDuration: 2,
      ),
    ],

    'renegade_immortal_wang_lin_ancient_god': [
      BattleSkill(
        id: 'renegade_wang_lin_god_signature',
        name: 'Ancient God Fist',
        description: 'Deals powerful damage to one enemy and applies the Ancient God Mark for 2 turns.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 3.0,
        applyMark: true,
        markId: 'ancient_god_mark',
        markDuration: 2,
      ),
      BattleSkill(
        id: 'renegade_wang_lin_god_ultimate',
        name: 'Seven-Star Ancient God Descent',
        description: 'Deals devastating damage, ignores 20% DEF, and deals 30% bonus damage against enemies with the Ancient God Mark.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 6.0,
        defenseIgnoreRatio: 0.20,
        requiredMarkId: 'ancient_god_mark',
        bonusDamageAgainstMarked: 0.30,
      ),
    ],

    'renegade_immortal_wang_lin_ancient_dao': [
      BattleSkill(
        id: 'renegade_wang_lin_dao_signature',
        name: 'Three Ancient Powers',
        description: 'Deals powerful damage to one enemy and increases the user ATK by 20% for 2 turns.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 3.5,
        selfStatEffects: [
          SkillStatEffect(
            stat: SkillStat.attack,
            multiplier: 1.20,
            duration: 2,
          ),
        ],
      ),
      BattleSkill(
        id: 'renegade_wang_lin_dao_ultimate',
        name: 'Ancient Dao: Heaven Suppression',
        description: 'Unleashes the supreme power of the Ancient Dao, dealing devastating damage while ignoring 25% DEF.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 7.0,
        defenseIgnoreRatio: 0.25,
      ),
    ],

    'renegade_immortal_li_muwan': [
      BattleSkill(
        id: 'renegade_li_muwan_signature',
        name: 'Immortal Pill Refinement',
        description: 'Restores 35% of one ally maximum HP and grants Regeneration for 3 turns.',
        type: SkillType.heal,
        target: SkillTarget.singleAlly,
        healMaxHpRatio: 0.35,
        regenerationMaxHpRatio: 0.08,
        regenerationDuration: 3,
      ),
      BattleSkill(
        id: 'renegade_li_muwan_ultimate',
        name: 'Nine Revolutions Immortal Pill',
        description: 'Restores 30% maximum HP to all allies and increases their DEF by 25% for 3 turns.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        healMaxHpRatio: 0.30,
        affectedStat: SkillStat.defense,
        statMultiplier: 1.25,
        effectDuration: 3,
      ),
    ],

    'renegade_immortal_situ_nan': [
      BattleSkill(
        id: 'renegade_situ_nan_signature',
        name: 'Master’s Guidance',
        description:
            'Increases one ally ATK by 25% and SPD by 15% for 2 turns.',
        type: SkillType.buff,
        target: SkillTarget.singleAlly,
        affectedStat: SkillStat.attack,
        statMultiplier: 1.25,
        effectDuration: 2,
        additionalStatEffects: [
          SkillStatEffect(stat: SkillStat.speed, multiplier: 1.15, duration: 2),
        ],
      ),
      BattleSkill(
        id: 'renegade_situ_nan_ultimate',
        name: 'Ancient Master’s Domain',
        description: 'Increases the ATK of all allies by 30% for 3 turns.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.attack,
        statMultiplier: 1.30,
        effectDuration: 3,
      ),
    ],

    'renegade_immortal_tuo_sen': [
      BattleSkill(
        id: 'renegade_tuo_sen_signature',
        name: 'Ancient God Devastation',
        description:
            'Deals devastating damage to one enemy while ignoring 15% DEF.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 3.5,
        defenseIgnoreRatio: 0.15,
      ),
      BattleSkill(
        id: 'renegade_tuo_sen_ultimate',
        name: 'Eight-Star God Destruction',
        description: 'Unleashes overwhelming destruction, ignoring 25% DEF and inflicting Burn for 2 turns.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 6.5,
        defenseIgnoreRatio: 0.25,
        burnDamageMultiplier: 0.35,
        burnDuration: 2,
      ),
    ],

    // ============================================================
    // BLEACH LIMITED EVENT
    // ============================================================

    // ------------------------------------------------------------
    // ICHIGO KUROSAKI - BANKAI (TENSA ZANGETSU)
    // ------------------------------------------------------------
    'bleach_ichigo_bankai_tensa_zangetsu': [
      BattleSkill(
        id: 'bleach_ichigo_bankai_signature',
        name: 'Getsuga Tensho',
        description: 'Unleashes a powerful Getsuga Tensho, dealing massive damage to one enemy.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 2.5,
      ),
      BattleSkill(
        id: 'bleach_ichigo_bankai_ultimate',
        name: 'Black Getsuga',
        description: 'Releases an enormous wave of black spiritual energy, dealing devastating damage to all enemies.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 3.5,
      ),
    ],

    // ------------------------------------------------------------
    // ICHIGO KUROSAKI - FINAL GETSUGA TENSHO (MUGETSU)
    // ------------------------------------------------------------
    'bleach_ichigo_mugetsu': [
      BattleSkill(
        id: 'bleach_ichigo_mugetsu_signature',
        name: 'Black Getsuga',
        description: 'Unleashes a massive wave of dark spiritual energy, damaging all enemies.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 3.0,
      ),
      BattleSkill(
        id: 'bleach_ichigo_mugetsu_ultimate',
        name: 'Final Getsuga Tensho: Mugetsu',
        description: 'Unleashes the ultimate power of Mugetsu, dealing devastating damage to one enemy.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 6.0,
      ),
    ],

    // ------------------------------------------------------------
    // ICHIGO KUROSAKI - TRUE BANKAI (TYBW)
    // ------------------------------------------------------------
    'bleach_ichigo_true_bankai_tybw': [
      BattleSkill(
        id: 'bleach_ichigo_true_bankai_signature',
        name: 'Getsuga Jujisho',
        description: 'Unleashes a powerful cross-shaped spiritual energy attack, dealing devastating damage to one enemy.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 3.0,
      ),
      BattleSkill(
        id: 'bleach_ichigo_true_bankai_ultimate',
        name: 'True Zangetsu: Getsuga Tensho',
        description: 'Unleashes the overwhelming power of True Zangetsu, dealing tremendous damage to one enemy.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 5.5,
      ),
    ],

    // ------------------------------------------------------------
    // SOSUKE AIZEN
    // ------------------------------------------------------------
    'bleach_sosuke_aizen': [
      BattleSkill(
        id: 'bleach_aizen_signature',
        name: 'Kyoka Suigetsu',
        description: 'Manipulates the senses of all enemies, dealing damage and reducing their ATK by 25% for 2 turns.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.0,
        affectedStat: SkillStat.attack,
        statMultiplier: 0.75,
        effectDuration: 2,
      ),
      BattleSkill(
        id: 'bleach_aizen_ultimate',
        name: 'Hado 99: Goryutenmetsu',
        description: 'Unleashes an overwhelming destructive Hado technique, dealing massive Dark damage to all enemies.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 4.0,
      ),
    ],

    // ------------------------------------------------------------
    // YHWACH
    // ------------------------------------------------------------
    'bleach_yhwach': [
      BattleSkill(
        id: 'bleach_yhwach_signature',
        name: 'Sankt Bogen',
        description: 'Fires a powerful spiritual arrow, dealing devastating Dark damage to one enemy.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 3.5,
      ),
      BattleSkill(
        id: 'bleach_yhwach_ultimate',
        name: 'The Almighty',
        description: 'Unleashes overwhelming Almighty power, dealing massive damage to all enemies and increasing Yhwach ATK by 30% for 2 turns.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 4.5,
        selfStatEffects: [
          SkillStatEffect(
            stat: SkillStat.attack,
            multiplier: 1.30,
            duration: 2,
          ),
        ],
      ),
    ],

    // ------------------------------------------------------------
    // KISUKE URAHARA
    // ------------------------------------------------------------
    'bleach_kisuke_urahara': [
      BattleSkill(
        id: 'bleach_urahara_signature',
        name: 'Benihime',
        description: 'Releases crimson spiritual energy through Benihime, dealing damage to all enemies and reducing their SPD by 25% for 2 turns.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 2.0,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.speed,
            multiplier: -0.25,
            duration: 2,
          ),
        ],
      ),
      BattleSkill(
        id: 'bleach_urahara_ultimate',
        name: 'Kannonbiraki Benihime Aratame',
        description: 'Unleashes Benihime Aratame, restoring 30% maximum HP to all allies and increasing their DEF by 25% for 3 turns.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        healMaxHpRatio: 0.30,
        affectedStat: SkillStat.defense,
        statMultiplier: 1.25,
        effectDuration: 3,
      ),
    ],

    // ------------------------------------------------------------
    // RUKIA KUCHIKI
    // ------------------------------------------------------------
    'bleach_rukia_kuchiki': [
      BattleSkill(
        id: 'bleach_rukia_signature',
        name: 'Sode no Shirayuki: Some no Mai, Tsukishiro',
        description: 'Unleashes a powerful freezing technique, dealing massive Ice damage to one enemy.',
        type: SkillType.damage,
        target: SkillTarget.singleEnemy,
        powerMultiplier: 3.0,
      ),
      BattleSkill(
        id: 'bleach_rukia_ultimate',
        name: 'Bankai: Hakka no Togame',
        description: 'Releases the absolute power of her Bankai, engulfing all enemies in devastating freezing energy.',
        type: SkillType.damage,
        target: SkillTarget.allEnemies,
        powerMultiplier: 3.8,
      ),
    ],

    // ============================================================
    // FRIEREN: BEYOND THE ETERNAL JOURNEY
    // ============================================================

    // ------------------------------------------------------------
    // FRIEREN - CELESTIAL
    // ------------------------------------------------------------
    'frieren_001': [
      BattleSkill(
        id: 'frieren_signature',
        name: 'Eternal Blessing',
        description: 'Restores 30% of all allies maximum HP and increases their DEF by 25% for 2 turns.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        healMaxHpRatio: 0.30,
        affectedStat: SkillStat.defense,
        statMultiplier: 1.25,
        effectDuration: 2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'frieren_ultimate',
        name: 'Goddess of Eternal Magic',
        description: 'Restores 45% of all allies maximum HP and increases their ATK and SPD by 25% for 3 turns.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        healMaxHpRatio: 0.45,
        affectedStat: SkillStat.attack,
        statMultiplier: 1.25,
        effectDuration: 3,
        additionalStatEffects: [
          SkillStatEffect(stat: SkillStat.speed, multiplier: 1.25, duration: 3),
        ],
        cooldown: 4,
      ),
    ],

    // ------------------------------------------------------------
    // FERN - DIVINE
    // ------------------------------------------------------------
    'frieren_002': [
      BattleSkill(
        id: 'fern_signature',
        name: 'Wind of Serenity',
        description:
            'Increases all allies ATK by 30% and SPD by 20% for 2 turns.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.attack,
        statMultiplier: 1.30,
        effectDuration: 2,
        additionalStatEffects: [
          SkillStatEffect(stat: SkillStat.speed, multiplier: 1.20, duration: 2),
        ],
        cooldown: 2,
      ),
      BattleSkill(
        id: 'fern_ultimate',
        name: 'Tempest of Absolute Suppression',
        description:
            'Decreases all enemies ATK by 25% and SPD by 20% for 3 turns.',
        type: SkillType.debuff,
        target: SkillTarget.allEnemies,
        affectedStat: SkillStat.attack,
        statMultiplier: -0.25,
        effectDuration: 3,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.speed,
            multiplier: -0.20,
            duration: 3,
          ),
        ],
        cooldown: 4,
      ),
    ],

    // ------------------------------------------------------------
    // HEITER - MYTHICAL
    // ------------------------------------------------------------
    'frieren_003': [
      BattleSkill(
        id: 'heiter_signature',
        name: 'Sacred Benediction',
        description: 'Restores 25% of all allies maximum HP.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        healMaxHpRatio: 0.25,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'heiter_ultimate',
        name: 'Divine Sanctuary',
        description: 'Restores 35% of all allies maximum HP and increases their DEF by 20% for 2 turns.',
        type: SkillType.heal,
        target: SkillTarget.allAllies,
        healMaxHpRatio: 0.35,
        affectedStat: SkillStat.defense,
        statMultiplier: 1.20,
        effectDuration: 2,
        cooldown: 4,
      ),
    ],

    // ------------------------------------------------------------
    // SERIE - MYTHICAL
    // ------------------------------------------------------------
    'frieren_004': [
      BattleSkill(
        id: 'serie_signature',
        name: 'Ancient Wind Blessing',
        description: 'Increases all allies ATK by 20% for 2 turns.',
        type: SkillType.buff,
        target: SkillTarget.allAllies,
        affectedStat: SkillStat.attack,
        statMultiplier: 1.20,
        effectDuration: 2,
        cooldown: 2,
      ),
      BattleSkill(
        id: 'serie_ultimate',
        name: 'Primordial Wind Dominion',
        description:
            'Decreases all enemies ATK by 20% and DEF by 15% for 2 turns.',
        type: SkillType.debuff,
        target: SkillTarget.allEnemies,
        affectedStat: SkillStat.attack,
        statMultiplier: -0.20,
        effectDuration: 2,
        additionalStatEffects: [
          SkillStatEffect(
            stat: SkillStat.defense,
            multiplier: -0.15,
            duration: 2,
          ),
        ],
        cooldown: 4,
      ),
    ],
  };

  static List<BattleSkill> getSkillsForCreature(String creatureId) {
    return skillsByCreature[creatureId] ?? const [];
  }

  static BattleSkill? getSignatureSkill(String creatureId) {
    final skills = getSkillsForCreature(creatureId);
    return skills.isNotEmpty ? skills[0] : null;
  }

  static BattleSkill? getUltimateSkill(String creatureId) {
    final skills = getSkillsForCreature(creatureId);
    return skills.length > 1 ? skills[1] : null;
  }

  static bool hasSkills(String creatureId) {
    return getSkillsForCreature(creatureId).isNotEmpty;
  }
}
