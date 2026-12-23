import 'package:flutter_test/flutter_test.dart';

import 'package:arcane_odyssey/models/player_model.dart';
import 'package:arcane_odyssey/data/region_data.dart';
import 'package:arcane_odyssey/services/region_progress_service.dart';

void main() {
  late RegionProgressService service;
  late Player player;

  final forest = RegionData.findById('forest_outskirts')!;

  setUp(() {
    service = RegionProgressService();

    player = Player(lastActive: DateTime(2026, 12, 19));
  });

  test('Forest Outskirts terbuka secara default', () {
    expect(service.isRegionUnlocked(player, forest.id), isTrue);
  });

  test('Boss belum terbuka sebelum 10 kemenangan', () {
    expect(service.isBossUnlocked(player, forest), isFalse);
  });

  test('Normal Battle menambah progres kemenangan', () {
    player = service.recordNormalWin(player: player, region: forest);

    expect(service.getNormalWins(player, forest.id), 1);
  });

  test('Boss terbuka setelah 10 kemenangan', () {
    for (var i = 0; i < 10; i++) {
      player = service.recordNormalWin(player: player, region: forest);
    }

    expect(service.isBossUnlocked(player, forest), isTrue);
  });

  test('Progres kemenangan tidak melebihi 10', () {
    for (var i = 0; i < 15; i++) {
      player = service.recordNormalWin(player: player, region: forest);
    }

    expect(service.getNormalWins(player, forest.id), 10);
  });

  test('Boss pertama membuka Region berikutnya', () {
    for (var i = 0; i < 10; i++) {
      player = service.recordNormalWin(player: player, region: forest);
    }

    player = service.recordBossClear(player: player, region: forest);

    expect(service.isBossCleared(player, forest), isTrue);

    expect(service.isRegionUnlocked(player, 'ashen_volcano'), isTrue);
  });

  test('Boss tidak bisa dicatat selesai dua kali', () {
    for (var i = 0; i < 10; i++) {
      player = service.recordNormalWin(player: player, region: forest);
    }

    player = service.recordBossClear(player: player, region: forest);

    final updatedPlayer = service.recordBossClear(
      player: player,
      region: forest,
    );

    expect(updatedPlayer.clearedBosses.length, 1);
  });
  // ============================================================
  // ETERNAL AUTUMN - SAVE MIGRATION
  // ============================================================

  test('Old save with Cursed Hollow Boss cleared unlocks Eternal Autumn', () {
    final oldPlayer = Player(
      lastActive: DateTime(2026, 12, 19),
      unlockedRegions: [
        'forest_outskirts',
        'ashen_volcano',
        'frozen_abyss',
        'abyssal_realm',
        'the_cursed_hollow',
      ],
      clearedBosses: [
        'boss_forest_001',
        'boss_volcano_001',
        'boss_frozen_001',
        'boss_abyssal_001',
        'boss_cursed_001',
      ],
    );

    final migratedPlayer = service.synchronizeUnlockedRegions(
      player: oldPlayer,
    );

    expect(service.isRegionUnlocked(migratedPlayer, 'eternal_autumn'), isTrue);
  });

  test(
    'Player without Cursed Hollow Boss clear cannot unlock Eternal Autumn',
    () {
      final oldPlayer = Player(
        lastActive: DateTime(2026, 12, 19),
        unlockedRegions: [
          'forest_outskirts',
          'ashen_volcano',
          'frozen_abyss',
          'abyssal_realm',
          'the_cursed_hollow',
        ],
        clearedBosses: [
          'boss_forest_001',
          'boss_volcano_001',
          'boss_frozen_001',
          'boss_abyssal_001',
        ],
      );

      final migratedPlayer = service.synchronizeUnlockedRegions(
        player: oldPlayer,
      );

      expect(
        service.isRegionUnlocked(migratedPlayer, 'eternal_autumn'),
        isFalse,
      );
    },
  );

  test(
    'Synchronizing unlocked regions repeatedly does not duplicate regions',
    () {
      final oldPlayer = Player(
        lastActive: DateTime(2026, 12, 19),
        unlockedRegions: [
          'forest_outskirts',
          'ashen_volcano',
          'frozen_abyss',
          'abyssal_realm',
          'the_cursed_hollow',
        ],
        clearedBosses: [
          'boss_forest_001',
          'boss_volcano_001',
          'boss_frozen_001',
          'boss_abyssal_001',
          'boss_cursed_001',
        ],
      );

      final firstSync = service.synchronizeUnlockedRegions(player: oldPlayer);

      final secondSync = service.synchronizeUnlockedRegions(player: firstSync);

      expect(
        secondSync.unlockedRegions.where((id) => id == 'eternal_autumn').length,
        1,
      );
    },
  );
}
