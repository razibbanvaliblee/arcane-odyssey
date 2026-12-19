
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

    player = Player(
      lastActive: DateTime(2026, 12, 19),
    );
  });

  test('Forest Outskirts terbuka secara default', () {
    expect(
      service.isRegionUnlocked(player, forest.id),
      isTrue,
    );
  });

  test('Boss belum terbuka sebelum 10 kemenangan', () {
    expect(
      service.isBossUnlocked(player, forest),
      isFalse,
    );
  });

  test('Normal Battle menambah progres kemenangan', () {
    player = service.recordNormalWin(
      player: player,
      region: forest,
    );

    expect(
      service.getNormalWins(player, forest.id),
      1,
    );
  });

  test('Boss terbuka setelah 10 kemenangan', () {
    for (var i = 0; i < 10; i++) {
      player = service.recordNormalWin(
        player: player,
        region: forest,
      );
    }

    expect(
      service.isBossUnlocked(player, forest),
      isTrue,
    );
  });

  test('Progres kemenangan tidak melebihi 10', () {
    for (var i = 0; i < 15; i++) {
      player = service.recordNormalWin(
        player: player,
        region: forest,
      );
    }

    expect(
      service.getNormalWins(player, forest.id),
      10,
    );
  });

  test('Boss pertama membuka Region berikutnya', () {
    for (var i = 0; i < 10; i++) {
      player = service.recordNormalWin(
        player: player,
        region: forest,
      );
    }

    player = service.recordBossClear(
      player: player,
      region: forest,
    );

    expect(
      service.isBossCleared(player, forest),
      isTrue,
    );

    expect(
      service.isRegionUnlocked(player, 'ashen_volcano'),
      isTrue,
    );
  });

  test('Boss tidak bisa dicatat selesai dua kali', () {
    for (var i = 0; i < 10; i++) {
      player = service.recordNormalWin(
        player: player,
        region: forest,
      );
    }

    player = service.recordBossClear(
      player: player,
      region: forest,
    );

    final updatedPlayer = service.recordBossClear(
      player: player,
      region: forest,
    );

    expect(
      updatedPlayer.clearedBosses.length,
      1,
    );
  });
}
