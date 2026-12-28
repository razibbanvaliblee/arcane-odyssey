import 'battle_skill.dart';

enum BattleEffectType {
  statModifier,
  mark,
  damageReduction,
  shield,
  taunt,
  stun,
  poison,
  burn,
  criticalRate,
  criticalDamage,
  regeneration,
}

class BattleStatusEffect {
  final String id;
  final String targetCreatureId;
  final String sourceCreatureId;
  final String skillName;

  final BattleEffectType effectType;

  // Dipertahankan untuk kompatibilitas dengan sistem lama.
  final SkillType type;

  final SkillStat? affectedStat;

  final double statMultiplier;

  final String? effectKey;

  final double damageReductionRatio;

  // Damage berkala berdasarkan Attack sumber efek.
  final double periodicDamageMultiplier;

  // Bonus critical rate / damage.
  final double criticalRateBonus;
  final double criticalDamageBonus;

  // Regeneration berdasarkan Max HP target.
  final double regenerationMaxHpRatio;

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
    this.periodicDamageMultiplier = 0.0,
    this.criticalRateBonus = 0.0,
    this.criticalDamageBonus = 0.0,
    this.regenerationMaxHpRatio = 0.0,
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
      periodicDamageMultiplier: periodicDamageMultiplier,
      criticalRateBonus: criticalRateBonus,
      criticalDamageBonus: criticalDamageBonus,
      regenerationMaxHpRatio: regenerationMaxHpRatio,
      remainingTurns: remainingTurns ?? this.remainingTurns,
    );
  }
}
