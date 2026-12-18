
import '../models/battle_model.dart';
import 'battle_service.dart';

class BattleTurnService {
  /// Memulai pertarungan dan menentukan creature pertama.
  static BattleModel startBattle(BattleModel battle) {
    final order = BattleService.getTurnOrder(battle);

    if (order.isEmpty) {
      return battle.copyWith(
        status: battle.calculatedStatus,
      );
    }

    return battle.copyWith(
      currentActorId: order.first.id,
      battleLogs: [
        ...battle.battleLogs,
        'Pertarungan dimulai!',
        'Giliran ${order.first.name}.',
      ],
    );
  }

  /// Memindahkan giliran ke creature berikutnya.
  static BattleModel advanceTurn(BattleModel battle) {
    if (battle.isFinished) return battle;

    final order = BattleService.getTurnOrder(battle);

    if (order.isEmpty) {
      return battle.copyWith(
        status: battle.calculatedStatus,
      );
    }

    final currentIndex = order.indexWhere(
      (creature) => creature.id == battle.currentActorId,
    );

    final nextIndex = currentIndex < 0
        ? 0
        : (currentIndex + 1) % order.length;

    final nextActor = order[nextIndex];

    // Putaran baru dimulai ketika urutan kembali ke posisi pertama.
    final isNewRound = currentIndex >= 0 && nextIndex == 0;

    final updatedBattle = battle.copyWith(
      currentActorId: nextActor.id,
      turnNumber: isNewRound
          ? battle.turnNumber + 1
          : battle.turnNumber,
    );

    return updatedBattle.copyWith(
      battleLogs: [
        ...updatedBattle.battleLogs,
        if (isNewRound) '--- Round ${updatedBattle.turnNumber} ---',
        'Giliran ${nextActor.name}.',
      ],
    );
  }
}
