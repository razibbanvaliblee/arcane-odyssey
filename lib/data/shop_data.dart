import '../models/shop_package_model.dart';

class ShopData {
  static const List<ShopPackage> goldPackages = [
    ShopPackage(
      id: 'gold_small',
      name: 'Small',
      rewardType: ShopRewardType.gold,
      amount: 100,
    ),
    ShopPackage(
      id: 'gold_medium',
      name: 'Medium',
      rewardType: ShopRewardType.gold,
      amount: 300,
    ),
    ShopPackage(
      id: 'gold_large',
      name: 'Large',
      rewardType: ShopRewardType.gold,
      amount: 500,
    ),
    ShopPackage(
      id: 'gold_mega',
      name: 'Mega',
      rewardType: ShopRewardType.gold,
      amount: 1000,
    ),
  ];

  static const List<ShopPackage> essencePackages = [
    ShopPackage(
      id: 'essence_small',
      name: 'Small',
      rewardType: ShopRewardType.essence,
      amount: 5,
    ),
    ShopPackage(
      id: 'essence_medium',
      name: 'Medium',
      rewardType: ShopRewardType.essence,
      amount: 15,
    ),
    ShopPackage(
      id: 'essence_large',
      name: 'Large',
      rewardType: ShopRewardType.essence,
      amount: 30,
    ),
    ShopPackage(
      id: 'essence_mega',
      name: 'Mega',
      rewardType: ShopRewardType.essence,
      amount: 50,
    ),
  ];
}