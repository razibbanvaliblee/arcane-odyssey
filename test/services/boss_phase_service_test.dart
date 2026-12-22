
import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/data/boss_data.dart';
import 'package:arcane_odyssey/models/battle_model.dart';
import 'package:arcane_odyssey/services/boss_phase_service.dart';

void main() {
  group('BossPhaseService - Eternal Reaper', () {
    final boss = BossData.eternalReaper.creature;

    BattleModel createBattle(int hp, {int phase = 1}) {
      return BattleModel(
        playerTeam: const [],
        enemyTeam: [
          boss.copyWith(currentHp: hp),
        ],
        bossPhaseNumbers: {
          boss.id: phase,
        },
      );
    }

    test('Phase 1 transitions to Phase 2 and heals 1000 HP', () {
      final battle = createBattle(7000);

      final result = BossPhaseService.checkTransition(
        battle: battle,
        bossId: boss.id,
      );

      expect(result.transitioned, isTrue);
      expect(result.previousPhase, 1);
      expect(result.currentPhase, 2);
      expect(result.healedHp, 1000);
      expect(result.battle.enemyTeam.first.currentHp, 8000);
      expect(result.battle.bossPhaseNumbers[boss.id], 2);
    });

    test('Phase 2 transitions to Phase 3 and heals 1000 HP', () {
      final battle = createBattle(3500, phase: 2);

      final result = BossPhaseService.checkTransition(
        battle: battle,
        bossId: boss.id,
      );

      expect(result.transitioned, isTrue);
      expect(result.previousPhase, 2);
      expect(result.currentPhase, 3);
      expect(result.healedHp, 1000);
      expect(result.battle.enemyTeam.first.currentHp, 4500);
    });

    test('Phase does not transition when threshold is not reached', () {
      final battle = createBattle(8000);

      final result = BossPhaseService.checkTransition(
        battle: battle,
        bossId: boss.id,
      );

      expect(result.transitioned, isFalse);
      expect(result.battle.bossPhaseNumbers[boss.id], 1);
    });

    test('Phase does not revert after transition heal', () {
      final battle = createBattle(7000, phase: 2);

      final result = BossPhaseService.checkTransition(
        battle: battle,
        bossId: boss.id,
      );

      expect(result.transitioned, isFalse);
      expect(result.battle.bossPhaseNumbers[boss.id], 2);
      expect(result.battle.enemyTeam.first.currentHp, 7000);
    });

    test('Transition heal never exceeds maximum HP', () {
      final battle = createBattle(10000, phase: 1);

      final result = BossPhaseService.checkTransition(
        battle: battle,
        bossId: boss.id,
      );

      expect(result.transitioned, isFalse);
      expect(result.battle.enemyTeam.first.currentHp, 10000);
    });

    test('Dead boss cannot transition phases', () {
      final battle = createBattle(0);

      final result = BossPhaseService.checkTransition(
        battle: battle,
        bossId: boss.id,
      );

      expect(result.transitioned, isFalse);
      expect(result.battle.bossPhaseNumbers[boss.id], 1);
    });

    test('Transitions through multiple phases and heals for each transition', () {
      final battle = createBattle(2000);

      final result = BossPhaseService.checkTransition(
        battle: battle,
        bossId: boss.id,
      );

      expect(result.transitioned, isTrue);
      expect(result.previousPhase, 1);
      expect(result.currentPhase, 3);
      expect(result.healedHp, 2000);

      final updatedBoss = result.battle.enemyTeam.first;

      expect(updatedBoss.currentHp, 4000);
      expect(
        result.battle.bossPhaseNumbers[boss.id],
        3,
      );
    });
  });
}
