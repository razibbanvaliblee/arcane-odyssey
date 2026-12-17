
import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/models/player_model.dart';
import 'package:arcane_odyssey/services/luck_service.dart';

void main() {
  late LuckService luckService;

  setUp(() {
    luckService = LuckService();
  });

  group('LuckService Tests', () {
    test('Upgrade pertama membutuhkan 25 Essence', () {
      expect(luckService.getUpgradeCost(0), 25);
    });

    test('Upgrade kedua membutuhkan 50 Essence', () {
      expect(luckService.getUpgradeCost(1), 50);
    });

    test('Upgrade Luck mengurangi Essence', () {
      final player = Player(
        essence: 100,
        luckLevel: 0,
        lastActive: DateTime(2026, 12, 17),
      );

      final updatedPlayer = luckService.upgradeLuck(player);

      expect(updatedPlayer.essence, 75);
    });

    test('Upgrade Luck meningkatkan level', () {
      final player = Player(
        essence: 100,
        luckLevel: 0,
        lastActive: DateTime(2026, 12, 17),
      );

      final updatedPlayer = luckService.upgradeLuck(player);

      expect(updatedPlayer.luckLevel, 1);
    });

    test('Upgrade gagal jika Essence tidak mencukupi', () {
      final player = Player(
        essence: 10,
        luckLevel: 0,
        lastActive: DateTime(2026, 12, 17),
      );

      expect(
        () => luckService.upgradeLuck(player),
        throwsStateError,
      );
    });

    test('Upgrade gagal jika Luck sudah level maksimal', () {
      final player = Player(
        essence: 10000,
        luckLevel: 10,
        lastActive: DateTime(2026, 12, 17),
      );

      expect(
        () => luckService.upgradeLuck(player),
        throwsStateError,
      );
    });

    test('Player asli tidak berubah setelah upgrade', () {
      final player = Player(
        essence: 100,
        luckLevel: 0,
        lastActive: DateTime(2026, 12, 17),
      );

      luckService.upgradeLuck(player);

      expect(player.essence, 100);
      expect(player.luckLevel, 0);
    });

    test('Biaya upgrade level 10 tidak tersedia', () {
      expect(
        () => luckService.getUpgradeCost(10),
        throwsStateError,
      );
    });
  });
}
