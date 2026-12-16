
import 'package:flutter_test/flutter_test.dart';
import 'package:arcane_odyssey/models/player_model.dart';
import 'package:arcane_odyssey/services/player_service.dart';

void main() {
  final service = PlayerService();

  Player createTestPlayer() {
    return Player(
      gold: 1000,
      essence: 100,
      lastActive: DateTime(2026, 12, 16),
    );
  }

  group('Player Service Tests', () {
    test('Gold dapat ditambahkan', () {
      final player = createTestPlayer();

      final updated = service.updateGold(player, 500);

      expect(updated.gold, 1500);
      expect(player.gold, 1000);
    });

    test('Gold dapat dikurangi', () {
      final player = createTestPlayer();

      final updated = service.updateGold(player, -300);

      expect(updated.gold, 700);
    });

    test('Gold tidak boleh menjadi negatif', () {
      final player = createTestPlayer();

      expect(
        () => service.updateGold(player, -1500),
        throwsStateError,
      );
    });

    test('Essence dapat ditambahkan dan digunakan', () {
      final player = createTestPlayer();

      final increased = service.addEssence(player, 50);
      final decreased = service.spendEssence(increased, 30);

      expect(increased.essence, 150);
      expect(decreased.essence, 120);
    });

    test('Essence tidak boleh digunakan melebihi saldo', () {
      final player = createTestPlayer();

      expect(
        () => service.spendEssence(player, 200),
        throwsStateError,
      );
    });

    test('Creature dapat ditambahkan ke koleksi', () {
      final player = createTestPlayer();

      final first = service.addCreature(player, 'creature_001');
      final second = service.addCreature(first, 'creature_001');

      expect(
        second.creatureCollection['creature_001'],
        2,
      );

      expect(player.creatureCollection, isEmpty);
    });

    test('Total summon dapat diperbarui', () {
      final player = createTestPlayer();

      final updated = service.updateTotalSummons(player, 10);

      expect(updated.totalSummons, 10);
    });
  });
}
