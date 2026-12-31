
class BattleRankBotResource {
  static const int initialEssence = 1000;

  int _essence;

  BattleRankBotResource({
    int initialValue = initialEssence,
  }) : _essence = initialValue < 0 ? 0 : initialValue;

  int get essence => _essence;

  bool canUseSkill(int essenceCost) {
    return essenceCost >= 0 && _essence >= essenceCost;
  }

  bool spendEssence(int essenceCost) {
    if (!canUseSkill(essenceCost)) {
      return false;
    }

    _essence -= essenceCost;
    return true;
  }

  void reset() {
    _essence = initialEssence;
  }
}
