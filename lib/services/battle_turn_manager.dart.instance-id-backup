import '../models/battle_model.dart';
import 'battle_service.dart';
import '../data/boss_data.dart';

class BattleTurnManager {
  static BattleModel _activateActor(BattleModel battle, String actorId) {
    var updatedBattle = BattleService.reduceCooldownForCreature(
      battle: battle,
      creatureId: actorId,
    );

    // Hanya boss terdaftar yang mengurangi cooldown skill boss.
    final isBossActor = BossData.findById(actorId) != null;

    if (isBossActor) {
      updatedBattle = BattleService.reduceBossSkillCooldowns(
        battle: updatedBattle,
        bossId: actorId,
      );
    }

    return updatedBattle.copyWith(currentActorId: actorId);
  }

  static BattleModel startBattle(BattleModel battle) {
    if (battle.isFinished) return battle;

    final turnOrder = BattleService.getTurnOrder(battle);

    if (turnOrder.isEmpty) {
      return battle.copyWith(status: battle.calculatedStatus);
    }

    final startedBattle = battle.copyWith(
      turnNumber: 1,
      status: battle.calculatedStatus,
    );

    return _activateActor(startedBattle, turnOrder.first.id);
  }

  static BattleModel nextTurn(BattleModel battle) {
    if (battle.isFinished) return battle;

    final updatedStatus = battle.calculatedStatus;

    if (updatedStatus != BattleStatus.ongoing) {
      return battle.copyWith(status: updatedStatus);
    }

    var nextBattle = battle;

    final currentActorId = battle.currentActorId;

    if (currentActorId != null) {
      nextBattle = BattleService.tickStatusEffectsForCreature(
        battle: nextBattle,
        creatureId: currentActorId,
      );

      // Periksa hasil setelah seluruh efek status diproses.
      final statusAfterEffects = nextBattle.calculatedStatus;

      if (statusAfterEffects != BattleStatus.ongoing) {
        return nextBattle.copyWith(status: statusAfterEffects);
      }
    }

    final turnOrder = BattleService.getTurnOrder(nextBattle);

    if (turnOrder.isEmpty) {
      return nextBattle.copyWith(status: nextBattle.calculatedStatus);
    }

    final currentIndex = turnOrder.indexWhere(
      (creature) => creature.id == currentActorId,
    );

    if (currentIndex == -1) {
      return _activateActor(
        nextBattle.copyWith(status: nextBattle.calculatedStatus),
        turnOrder.first.id,
      );
    }

    final isNewRound = currentIndex == turnOrder.length - 1;
    final nextIndex = (currentIndex + 1) % turnOrder.length;
    final nextActor = turnOrder[nextIndex];

    nextBattle = nextBattle.copyWith(
      turnNumber: isNewRound
          ? nextBattle.turnNumber + 1
          : nextBattle.turnNumber,
      status: nextBattle.calculatedStatus,
    );

    return _activateActor(nextBattle, nextActor.id);
  }
}
