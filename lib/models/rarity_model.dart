enum Rarity {
  common,
  uncommon,
  rare,
  epic,
  legendary,
  mythical,
  divine,
  celestial,
  eternal,
}

extension RarityExtension on Rarity {
  String get displayName {
    switch (this) {
      case Rarity.common:
        return 'Common';
      case Rarity.uncommon:
        return 'Uncommon';
      case Rarity.rare:
        return 'Rare';
      case Rarity.epic:
        return 'Epic';
      case Rarity.legendary:
        return 'Legendary';
      case Rarity.mythical:
        return 'Mythical';
      case Rarity.divine:
        return 'Divine';
      case Rarity.celestial:
        return 'Celestial';
      case Rarity.eternal:
        return 'Eternal';
    }
  }

  // Bobot RNG dari total 100.000.
  // Eternal tidak tersedia melalui regular summon.
  int get weight {
    switch (this) {
      case Rarity.common:
        return 50000;
      case Rarity.uncommon:
        return 25000;
      case Rarity.rare:
        return 15000;
      case Rarity.epic:
        return 7000;
      case Rarity.legendary:
        return 2500;
      case Rarity.mythical:
        return 450;
      case Rarity.divine:
        return 49;
      case Rarity.celestial:
        return 1;
      case Rarity.eternal:
        return 0;
    }
  }

  // Persentase kemungkinan mendapatkan rarity.
  double get dropRate => weight / 1000;

  // Essence yang diperoleh dari duplicate creature.
  int get essenceValue {
    switch (this) {
      case Rarity.common:
        return 1;
      case Rarity.uncommon:
        return 2;
      case Rarity.rare:
        return 5;
      case Rarity.epic:
        return 15;
      case Rarity.legendary:
        return 50;
      case Rarity.mythical:
        return 150;
      case Rarity.divine:
        return 500;
      case Rarity.celestial:
        return 2000;
      case Rarity.eternal:
        return 0;
    }
  }
}
