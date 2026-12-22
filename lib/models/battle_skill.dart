enum SkillType { damage, heal, buff, debuff }

enum SkillTarget { singleEnemy, allEnemies, self, singleAlly, allAllies }

enum SkillStat { attack, defense, speed }

/// Satu efek perubahan statistik yang bisa diterapkan pada target tertentu.
class SkillStatEffect {
  final SkillStat stat;

  /// 0.25 = +25%, -0.20 = -20%.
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

  // Pengali damage atau heal berbasis Attack.
  final double powerMultiplier;

  // Properti lama untuk kompatibilitas skill yang sudah ada.
  final SkillStat? affectedStat;
  final double statMultiplier;
  final int effectDuration;

  // Lifesteal berdasarkan damage aktual.
  final double selfHealDamageRatio;

  // Pengabaian Defense target.
  // 0.30 berarti mengabaikan 30% Defense.
  final double defenseIgnoreRatio;

  // Bonus damage terhadap target yang memiliki Mark.
  final double bonusDamageAgainstMarked;

  // ID Mark yang harus dimiliki target agar bonus damage aktif.
  final String? requiredMarkId;

  // Mark yang diberikan kepada target.
  final bool applyMark;
  final String? markId;
  final int markDuration;

  // Menghapus sejumlah debuff dari target.
  final int removeDebuffCount;

  // Heal berdasarkan persentase Max HP target.
  final double healMaxHpRatio;

  // Pengurangan damage yang diterima.
  final double damageReductionRatio;
  final int damageReductionDuration;

  // Efek statistik tambahan kepada pengguna skill sendiri.
  final List<SkillStatEffect> selfStatEffects;

  // Efek statistik tambahan kepada target skill.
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
    this.damageReductionRatio = 0.0,
    this.damageReductionDuration = 2,
    this.selfStatEffects = const [],
    this.additionalStatEffects = const [],
    this.cooldown = 0,
    this.essenceCost = 0,
  });
}
