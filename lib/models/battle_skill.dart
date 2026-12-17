
enum SkillType {
  damage,
  heal,
  buff,
  debuff,
}

enum SkillTarget {
  singleEnemy,
  allEnemies,
  self,
  singleAlly,
  allAllies,
}

enum SkillStat {
  attack,
  defense,
}

class BattleSkill {
  final String id;
  final String name;
  final String description;

  final SkillType type;
  final SkillTarget target;

  // Pengali damage atau jumlah pemulihan.
  final double powerMultiplier;

  // Besarnya perubahan statistik dalam persentase.
  // Contoh: 0.30 = peningkatan 30%.
  final SkillStat? affectedStat;
  final double statMultiplier;

  // Durasi buff/debuff dalam giliran target.
  final int effectDuration;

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
    this.cooldown = 0,
    this.essenceCost = 0,
  });
}
