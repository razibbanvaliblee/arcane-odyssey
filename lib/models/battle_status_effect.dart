import 'battle_skill.dart';

enum BattleEffectType { statModifier, mark, damageReduction, shield, taunt }

class BattleStatusEffect {
  final String id;
  final String targetCreatureId;
  final String sourceCreatureId;
  final String skillName;

  final BattleEffectType effectType;

  // Tetap dipertahankan untuk kompatibilitas.
  final SkillType type;

  final SkillStat? affectedStat;

  final double statMultiplier;

  final String? effectKey;

  final double damageReductionRatio;

  final int remainingTurns;

  const BattleStatusEffect({
    required this.id,
    required this.targetCreatureId,
    required this.sourceCreatureId,
    required this.skillName,
    this.effectType = BattleEffectType.statModifier,
    required this.type,
    this.affectedStat,
    this.statMultiplier = 0.0,
    this.effectKey,
    this.damageReductionRatio = 0.0,
    required this.remainingTurns,
  });

  BattleStatusEffect copyWith({int? remainingTurns}) {
    return BattleStatusEffect(
      id: id,
      targetCreatureId: targetCreatureId,
      sourceCreatureId: sourceCreatureId,
      skillName: skillName,
      effectType: effectType,
      type: type,
      affectedStat: affectedStat,
      statMultiplier: statMultiplier,
      effectKey: effectKey,
      damageReductionRatio: damageReductionRatio,
      remainingTurns: remainingTurns ?? this.remainingTurns,
    );
  }
}
