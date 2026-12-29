import 'package:flutter_test/flutter_test.dart';

import 'package:arcane_odyssey/models/player_model.dart';
import 'package:arcane_odyssey/services/boss_raid_progress_service.dart';

void main() {
  late BossRaidProgressService service;

  Player createPlayer({
    List<String> clearedBosses = const [],
    int highestCleared = 0,
  }) {
    return Player(
      playerName: 'Test Summoner',
      lastActive: DateTime.now(),
      clearedBosses: clearedBosses,
      highestBossRaidLevelCleared: highestCleared,
    );
  }

  setUp(() {
    service = BossRaidProgressService();
  });

  group('BossRaidProgressService', () {
    test('Boss Raid terkunci sebelum Sylvarion dikalahkan', () {
      final player = createPlayer();

      expect(service.isBossRaidUnlocked(player), isFalse);
      expect(service.isLevelUnlocked(player: player, level: 1), isFalse);
      expect(service.getNextAvailableLevel(player), isNull);
    });

    test('Boss Raid terbuka setelah Sylvarion dikalahkan', () {
      final player = createPlayer(
        clearedBosses: [BossRaidProgressService.unlockBossId],
      );

      expect(service.isBossRaidUnlocked(player), isTrue);
      expect(service.isLevelUnlocked(player: player, level: 1), isTrue);
      expect(service.getNextAvailableLevel(player), 1);
    });

    test('Level 1 terbuka sebagai level pertama', () {
      final player = createPlayer(
        clearedBosses: [BossRaidProgressService.unlockBossId],
      );

      expect(service.isLevelUnlocked(player: player, level: 1), isTrue);
      expect(service.isLevelCleared(player: player, level: 1), isFalse);
      expect(service.isFirstClear(player: player, level: 1), isTrue);
    });

    test('Level berikutnya terkunci sebelum level sebelumnya selesai', () {
      final player = createPlayer(
        clearedBosses: [BossRaidProgressService.unlockBossId],
      );

      expect(service.isLevelUnlocked(player: player, level: 2), isFalse);
      expect(service.isLevelUnlocked(player: player, level: 10), isFalse);
    });

    test('Menyelesaikan Level 1 membuka Level 2', () {
      final player = createPlayer(
        clearedBosses: [BossRaidProgressService.unlockBossId],
      );

      final updatedPlayer = service.recordLevelClear(player: player, level: 1);

      expect(updatedPlayer.highestBossRaidLevelCleared, 1);
      expect(service.isLevelCleared(player: updatedPlayer, level: 1), isTrue);
      expect(service.isLevelUnlocked(player: updatedPlayer, level: 2), isTrue);
      expect(service.isFirstClear(player: updatedPlayer, level: 1), isFalse);
      expect(service.getNextAvailableLevel(updatedPlayer), 2);
    });

    test('Progress tidak berubah jika level belum terbuka', () {
      final player = createPlayer(
        clearedBosses: [BossRaidProgressService.unlockBossId],
      );

      final updatedPlayer = service.recordLevelClear(player: player, level: 5);

      expect(
        updatedPlayer.highestBossRaidLevelCleared,
        player.highestBossRaidLevelCleared,
      );
    });

    test('Mengulang level lama tidak menurunkan progress', () {
      final player = createPlayer(
        clearedBosses: [BossRaidProgressService.unlockBossId],
        highestCleared: 5,
      );

      final updatedPlayer = service.recordLevelClear(player: player, level: 3);

      expect(updatedPlayer.highestBossRaidLevelCleared, 5);
      expect(service.getNextAvailableLevel(updatedPlayer), 6);
    });

    test('Level yang sudah diselesaikan dapat dimainkan ulang', () {
      final player = createPlayer(
        clearedBosses: [BossRaidProgressService.unlockBossId],
        highestCleared: 3,
      );

      expect(service.isLevelUnlocked(player: player, level: 1), isTrue);
      expect(service.isLevelUnlocked(player: player, level: 2), isTrue);
      expect(service.isLevelUnlocked(player: player, level: 3), isTrue);

      expect(service.isLevelCleared(player: player, level: 1), isTrue);
      expect(service.isLevelCleared(player: player, level: 3), isTrue);
    });

    test('Menghitung jumlah level yang sudah diselesaikan', () {
      final player = createPlayer(
        clearedBosses: [BossRaidProgressService.unlockBossId],
        highestCleared: 5,
      );

      expect(service.getClearedLevelCount(player), 5);
    });

    test('Progress maksimal adalah 20 level', () {
      final player = createPlayer(
        clearedBosses: [BossRaidProgressService.unlockBossId],
        highestCleared: 20,
      );

      expect(service.getClearedLevelCount(player), 20);
      expect(service.getNextAvailableLevel(player), isNull);
      expect(service.isLevelUnlocked(player: player, level: 20), isTrue);
      expect(service.isLevelUnlocked(player: player, level: 21), isFalse);
    });

    test('Level tidak valid tidak tersedia', () {
      final player = createPlayer(
        clearedBosses: [BossRaidProgressService.unlockBossId],
      );

      expect(service.getAvailableLevel(player: player, level: 0), isNull);
      expect(service.getAvailableLevel(player: player, level: 21), isNull);
    });

    test('Mengambil konfigurasi level yang sudah terbuka', () {
      final player = createPlayer(
        clearedBosses: [BossRaidProgressService.unlockBossId],
      );

      final level = service.getAvailableLevel(player: player, level: 1);

      expect(level, isNotNull);
      expect(level!.level, 1);
      expect(level.maxHp, 30000);
      expect(level.attack, 650);
      expect(level.defense, 300);
      expect(level.speed, 90);
    });
  });
}
