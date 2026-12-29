import 'package:flutter/foundation.dart';

import 'battle_creature.dart';
import 'battle_skill.dart';

@immutable
class BossPhase {
  final int phaseNumber;
  final String name;
  final String description;

  // Fase aktif ketika HP Boss berada pada atau di bawah batas ini.
  final double hpThreshold;

  // Pengali ATK untuk fase tersebut.
  final double attackMultiplier;

  final List<BattleSkill> skills;

  const BossPhase({
    required this.phaseNumber,
    required this.name,
    required this.description,
    required this.hpThreshold,
    this.attackMultiplier = 1.0,
    required this.skills,
  });
}

@immutable
class BossDefinition {
  final String id;
  final String regionId;
  final BattleCreature creature;
  final String title;
  final List<BossPhase> phases;

  const BossDefinition({
    required this.id,
    required this.regionId,
    required this.creature,
    required this.title,
    required this.phases,
  });

  BossPhase getPhaseForHp(int currentHp) {
    final hpPercentage = creature.maxHp <= 0 ? 0.0 : currentHp / creature.maxHp;

    for (final phase in phases.reversed) {
      if (hpPercentage <= phase.hpThreshold) {
        return phase;
      }
    }

    return phases.first;
  }
}
