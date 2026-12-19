
import 'item_model.dart';

enum ShopCurrency {
  gold,
}

class LimitedCreature {
  final Creature creature;
  final ShopCurrency currency;
  final int price;

  const LimitedCreature({
    required this.creature,
    required this.currency,
    required this.price,
  });
}
