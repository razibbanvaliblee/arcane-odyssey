
import '../models/battle_model.dart';
import 'battle_service.dart';

class BattleTurnManager {
  /// Memulai pertarungan dan menentukan creature pertama.
  static BattleModel startBattle(BattleModel battle) {
    if (battle.isFinished) return battle;

    final turnOrder = BattleService.getTurnOrder(battle);

    if (turnOrder.isEmpty) {
      return battle.copyWith(
        status: battle.calculatedStatus,
      );
    }

    return battle.copyWith(
      currentActorId: turnOrder.first.id,
      turnNumber: 1,
      status: battle.calculatedStatus,
    );
  }

  /// Berpindah ke creature berikutnya berdasarkan SPD.
  static BattleModel nextTurn(BattleModel battle) {
    if (battle.isFinished) return battle;

    final updatedStatus = battle.calculatedStatus;

    if (updatedStatus != BattleStatus.ongoing) {
      return battle.copyWith(status: updatedStatus);
    }

    final turnOrder = BattleService.getTurnOrder(battle);

    if (turnOrder.isEmpty) {
      return battle.copyWith(status: updatedStatus);
    }

    final currentIndex = turnOrder.indexWhere(
      (creature) => creature.id == battle.currentActorId,
    );

    // Jika belum ada aktor, mulai dari creature tercepat.
    if (currentIndex == -1) {
      return battle.copyWith(
        currentActorId: turnOrder.first.id,
      );
    }

    final isNewRound = currentIndex == turnOrder.length - 1;
    final nextIndex = (currentIndex + 1) % turnOrder.length;

    return battle.copyWith(
      currentActorId: turnOrder[nextIndex].id,
      turnNumber: isNewRound
          ? battle.turnNumber + 1
          : battle.turnNumber,
      status: updatedStatus,
    );
  }
}
