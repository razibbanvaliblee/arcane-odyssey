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
  final double alliesHealMultiplier;

  final double damageReductionRatio;
  final int damageReductionDuration;

  final double shieldMaxHpRatio;
  final int shieldDuration;

  final bool applyTaunt;
  final int tauntDuration;

  final List<SkillStatEffect> selfStatEffects;
  final List<SkillStatEffect> additionalStatEffects;

  // Stun: target melewati giliran.
  final bool applyStun;
  final int stunDuration;

  // Poison dan Burn: damage berkala berdasarkan Attack pengguna skill.
  final double poisonDamageMultiplier;
  final int poisonDuration;

  final double burnDamageMultiplier;
  final int burnDuration;

  // Critical Rate: bonus peluang critical dalam bentuk desimal.
  // Contoh 0.15 = +15%.
  final double criticalRateBonus;
  final int criticalRateDuration;

  // Critical Damage: bonus damage critical dalam bentuk desimal.
  // Contoh 0.50 = +50%.
  final double criticalDamageBonus;
  final int criticalDamageDuration;

  // Dispel: menghapus buff dari target.
  final bool dispel;

  // Cleanse: menghapus debuff dari target.
  final bool cleanse;
  final int cleanseCount;

  // Regeneration: pemulihan Max HP berkala.
  final double regenerationMaxHpRatio;
  final int regenerationDuration;

  // Revive: menghidupkan ally KO dengan persentase Max HP.
  final double reviveHpRatio;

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
    this.applyStun = false,
    this.stunDuration = 1,
    this.poisonDamageMultiplier = 0.0,
    this.poisonDuration = 0,
    this.burnDamageMultiplier = 0.0,
    this.burnDuration = 0,
    this.criticalRateBonus = 0.0,
    this.criticalRateDuration = 2,
    this.criticalDamageBonus = 0.0,
    this.criticalDamageDuration = 2,
    this.dispel = false,
    this.cleanse = false,
    this.cleanseCount = 1,
    this.regenerationMaxHpRatio = 0.0,
    this.regenerationDuration = 0,
    this.reviveHpRatio = 0.0,
    this.cooldown = 0,
    this.essenceCost = 0,
  });
}
