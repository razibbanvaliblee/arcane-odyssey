enum ShopRewardType {
  gold,
  essence,
}

class ShopPackage {
  final String id;
  final String name;
  final ShopRewardType rewardType;
  final int amount;

  const ShopPackage({
    required this.id,
    required this.name,
    required this.rewardType,
    required this.amount,
  });
}