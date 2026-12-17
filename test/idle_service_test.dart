
import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/models/player_model.dart';
import 'package:arcane_odyssey/services/idle_service.dart';

void main() {
  late IdleService idleService;

  setUp(() {
    idleService = IdleService();
  });

  group('IdleService Tests', () {
    final lastActive = DateTime(2026, 12, 17, 8, 0);

    test('Offline 30 menit menghasilkan 30 Gold', () {
      final gold = idleService.calculateOfflineGold(
        lastActive: lastActive,
        currentTime: lastActive.add(const Duration(minutes: 30)),
      );

      expect(gold, 30);
    });

    test('Offline 3 jam menghasilkan 180 Gold', () {
      final gold = idleService.calculateOfflineGold(
        lastActive: lastActive,
        currentTime: lastActive.add(const Duration(hours: 3)),
      );

      expect(gold, 180);
    });

    test('Offline 8 jam menghasilkan 480 Gold', () {
      final gold = idleService.calculateOfflineGold(
        lastActive: lastActive,
        currentTime: lastActive.add(const Duration(hours: 8)),
      );

      expect(gold, 480);
    });

    test('Offline lebih dari 8 jam tetap maksimal 480 Gold', () {
      final gold = idleService.calculateOfflineGold(
        lastActive: lastActive,
        currentTime: lastActive.add(const Duration(hours: 12)),
      );

      expect(gold, 480);
    });

    test('Waktu sekarang lebih awal menghasilkan 0 Gold', () {
      final gold = idleService.calculateOfflineGold(
        lastActive: lastActive,
        currentTime: lastActive.subtract(const Duration(hours: 1)),
      );

      expect(gold, 0);
    });

    test('Claim offline Gold menambahkan Gold pemain', () {
      final player = Player(
        gold: 1000,
        lastActive: lastActive,
      );

      final updatedPlayer = idleService.claimOfflineGold(
        player: player,
        currentTime: lastActive.add(const Duration(hours: 3)),
      );

      expect(updatedPlayer.gold, 1180);
    });

    test('Claim memperbarui waktu lastActive', () {
      final player = Player(
        gold: 1000,
        lastActive: lastActive,
      );

      final currentTime = lastActive.add(const Duration(hours: 2));

      final updatedPlayer = idleService.claimOfflineGold(
        player: player,
        currentTime: currentTime,
      );

      expect(updatedPlayer.lastActive, currentTime);
    });

    test('Player asli tidak berubah setelah claim', () {
      final player = Player(
        gold: 1000,
        lastActive: lastActive,
      );

      idleService.claimOfflineGold(
        player: player,
        currentTime: lastActive.add(const Duration(hours: 2)),
      );

      expect(player.gold, 1000);
    });
  });
}
