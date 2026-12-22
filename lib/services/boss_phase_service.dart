
import '../models/battle_model.dart';
import '../data/boss_data.dart';

class BossPhaseTransitionResult {
  final BattleModel battle;
  final bool transitioned;
  final int? previousPhase;
  final int? currentPhase;
  final int healedHp;

  const BossPhaseTransitionResult({
    required this.battle,
    required this.transitioned,
    this.previousPhase,
    this.currentPhase,
    this.healedHp = 0,
  });
}

class BossPhaseService {
  static BossPhaseTransitionResult checkTransition({
    required BattleModel battle,
    required String bossId,
  }) {
    final boss = BossData.findById(bossId);

    if (boss == null) {
      return BossPhaseTransitionResult(
        battle: battle,
        transitioned: false,
      );
    }

    final bossCreature = battle.enemyTeam
        .where((creature) => creature.id == bossId)
        .firstOrNull;

    if (bossCreature == null || !bossCreature.isAlive) {
      return BossPhaseTransitionResult(
        battle: battle,
        transitioned: false,
      );
    }

    final initialPhaseNumber =
        battle.bossPhaseNumbers[bossId] ?? 1;

    var currentPhaseNumber = initialPhaseNumber;
    var updatedBoss = bossCreature;
    var totalHealedHp = 0;

    final transitionLogs = <String>[];

    final orderedPhases = boss.phases
        .where((phase) => phase.phaseNumber > initialPhaseNumber)
        .toList()
      ..sort(
        (a, b) => a.phaseNumber.compareTo(b.phaseNumber),
      );

    for (final phase in orderedPhases) {
      final hpRatio =
          updatedBoss.currentHp / updatedBoss.maxHp;

      // Fase berikutnya belum memenuhi ambang HP.
      if (hpRatio > phase.hpThreshold) {
        continue;
      }

      currentPhaseNumber = phase.phaseNumber;

      transitionLogs.add(
        '${boss.creature.name} entered ${phase.name}!',
      );

      // Heal 10% hanya untuk transisi Eternal Reaper.
      final transitionHeal = bossId == 'boss_cursed_001'
          ? (updatedBoss.maxHp * 0.10).round()
          : 0;

      final actualHeal = transitionHeal.clamp(
        0,
        updatedBoss.maxHp - updatedBoss.currentHp,
      );

      if (actualHeal > 0) {
        updatedBoss = updatedBoss.copyWith(
          currentHp: updatedBoss.currentHp + actualHeal,
        );

        totalHealedHp += actualHeal;

        transitionLogs.add(
          '${boss.creature.name} restored $actualHeal HP!',
        );
      }
    }

    if (currentPhaseNumber == initialPhaseNumber) {
      return BossPhaseTransitionResult(
        battle: battle,
        transitioned: false,
      );
    }

    final updatedEnemyTeam = battle.enemyTeam.map((creature) {
      return creature.id == bossId ? updatedBoss : creature;
    }).toList();

    final updatedBattle = battle.copyWith(
      enemyTeam: updatedEnemyTeam,
      bossPhaseNumbers: {
        ...battle.bossPhaseNumbers,
        bossId: currentPhaseNumber,
      },
      battleLogs: [
        ...battle.battleLogs,
        ...transitionLogs,
      ],
    );

    return BossPhaseTransitionResult(
      battle: updatedBattle,
      transitioned: true,
      previousPhase: initialPhaseNumber,
      currentPhase: currentPhaseNumber,
      healedHp: totalHealedHp,
    );
  }
}
