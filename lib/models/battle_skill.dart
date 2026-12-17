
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

class BattleSkill {
  final String id;
  final String name;
  final String description;
  final SkillType type;
  final SkillTarget target;

  final double powerMultiplier;
  final int cooldown;
  final int essenceCost;

  const BattleSkill({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.target,
    this.powerMultiplier = 1.0,
    this.cooldown = 0,
    this.essenceCost = 0,
  });
}
