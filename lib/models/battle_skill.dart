enum SkillType { damage, heal, buff, debuff }

enum SkillTarget { singleEnemy, allEnemies, self, singleAlly, allAllies }

enum SkillStat { attack, defense, speed }

class SkillStatEffect {
  final SkillStat stat;
  final double multiplier;
  final int duration;

  const SkillStatEffect({
    required this.stat,
    required this.multiplier,
    this.duration = 2,
  });
}

class BattleSkill {
  final String id;
  final String name;
  final String description;

  final SkillType type;
  final SkillTarget target;

  final double powerMultiplier;

  final SkillStat? affectedStat;
  final double statMultiplier;
  final int effectDuration;

  final double selfHealDamageRatio;
  final double defenseIgnoreRatio;
  final double bonusDamageAgainstMarked;

  final String? requiredMarkId;

  final bool applyMark;
  final String? markId;
  final int markDuration;

  final int removeDebuffCount;

  final double healMaxHpRatio;
  // Healing seluruh sekutu setelah skill damage digunakan.
  final double alliesHealMultiplier;

  final double damageReductionRatio;
  final int damageReductionDuration;

  // Shield berdasarkan persentase Max HP target.
  final double shieldMaxHpRatio;
  final int shieldDuration;

  // Taunt: memaksa AI musuh normal memprioritaskan target.
  final bool applyTaunt;
  final int tauntDuration;

  final List<SkillStatEffect> selfStatEffects;
  final List<SkillStatEffect> additionalStatEffects;

  final int cooldown;
  final int essenceCost;

  const BattleSkill({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.target,
    this.powerMultiplier = 1.0,
    this.affectedStat,
    this.statMultiplier = 0.0,
    this.effectDuration = 2,
    this.selfHealDamageRatio = 0.0,
    this.defenseIgnoreRatio = 0.0,
    this.bonusDamageAgainstMarked = 0.0,
    this.requiredMarkId,
    this.applyMark = false,
    this.markId,
    this.markDuration = 2,
    this.removeDebuffCount = 0,
    this.healMaxHpRatio = 0.0,
    this.alliesHealMultiplier = 0.0,
    this.damageReductionRatio = 0.0,
    this.damageReductionDuration = 2,
    this.shieldMaxHpRatio = 0.0,
    this.shieldDuration = 2,
    this.applyTaunt = false,
    this.tauntDuration = 2,
    this.selfStatEffects = const [],
    this.additionalStatEffects = const [],
    this.cooldown = 0,
    this.essenceCost = 0,
  });
}
