
import 'battle_skill.dart';

class BattleStatusEffect {
  final String id;
  final String targetCreatureId;
  final String sourceCreatureId;
  final String skillName;
  final SkillType type;
  final SkillStat affectedStat;

  // 0.30 berarti +30%, sedangkan -0.25 berarti -25%.
  final double statMultiplier;

  final int remainingTurns;

  const BattleStatusEffect({
    required this.id,
    required this.targetCreatureId,
    required this.sourceCreatureId,
    required this.skillName,
    required this.type,
    required this.affectedStat,
    required this.statMultiplier,
    required this.remainingTurns,
  });

  BattleStatusEffect copyWith({
    int? remainingTurns,
  }) {
    return BattleStatusEffect(
      id: id,
      targetCreatureId: targetCreatureId,
      sourceCreatureId: sourceCreatureId,
      skillName: skillName,
      type: type,
      affectedStat: affectedStat,
      statMultiplier: statMultiplier,
      remainingTurns: remainingTurns ?? this.remainingTurns,
    );
  }
}
