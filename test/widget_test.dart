
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arcane_odyssey/main.dart';
import 'package:arcane_odyssey/data/item_data.dart';
import 'package:arcane_odyssey/models/rarity_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // UI TEST
  testWidgets('Arcane Odyssey authentication screen loads', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const ArcaneOdysseyApp());
    await tester.pumpAndSettle();

    expect(find.text('ARCANE ODYSSEY'), findsOneWidget);
    expect(find.text('LOGIN'), findsOneWidget);
    expect(
      find.text("Don't have an account? Register"),
      findsOneWidget,
    );
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });

  // DATABASE TEST
  group('Creature Database Tests', () {
    test('Database contains exactly 33 creatures', () {
      expect(ItemData.creatures.length, 33);
    });

    test('Every creature has a unique ID', () {
      final ids = ItemData.creatures
          .map((creature) => creature.id)
          .toSet();

      expect(ids.length, ItemData.creatures.length);
    });

    test('Rarity distribution is correct', () {
      final expectedDistribution = {
        Rarity.common: 8,
        Rarity.uncommon: 6,
        Rarity.rare: 5,
        Rarity.epic: 4,
        Rarity.legendary: 3,
        Rarity.mythical: 2,
        Rarity.divine: 3,
        Rarity.celestial: 2,
      };

      for (final entry in expectedDistribution.entries) {
        final actualCount = ItemData.creatures
            .where((creature) => creature.rarity == entry.key)
            .length;

        expect(
          actualCount,
          entry.value,
          reason: 'Jumlah ${entry.key.displayName} tidak sesuai',
        );
      }
    });

    test('Every creature has valid essential data', () {
      for (final creature in ItemData.creatures) {
        expect(creature.id, isNotEmpty);
        expect(creature.name, isNotEmpty);
        expect(creature.description, isNotEmpty);
        expect(creature.element, isNotEmpty);
        expect(creature.power, greaterThan(0));
        expect(creature.imagePath, isNotEmpty);
      }
    });
  });
}
