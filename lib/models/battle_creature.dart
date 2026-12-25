import 'package:flutter/foundation.dart';

import 'item_model.dart';
import 'rarity_model.dart';
import '../services/creature_progression_service.dart';

@immutable
class BattleCreature {
  final String id;
  final String name;
  final String imagePath;
  final String element;
  final String rarity;

  final int maxHp;
  final int currentHp;
  final int attack;
  final int defense;
  final int speed;

  final bool isDefending;

  // Kapasitas Shield yang masih tersisa.
  final int shieldHp;

  // Cooldown legacy untuk creature dengan dua skill.
  final int signatureCooldown;
  final int ultimateCooldown;

  // Cooldown individual berdasarkan ID skill.
  // Digunakan oleh creature yang memiliki lebih dari dua skill.
  final Map<String, int> skillCooldowns;

  // Passive: pengurangan durasi debuff yang diterima.
  final int debuffDurationReduction;

  const BattleCreature({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.element,
    required this.rarity,
    required this.maxHp,
    required this.currentHp,
    required this.attack,
    required this.defense,
    required this.speed,
    this.isDefending = false,
    this.shieldHp = 0,
    this.signatureCooldown = 0,
    this.ultimateCooldown = 0,
    this.skillCooldowns = const {},
    this.debuffDurationReduction = 0,
  });

  factory BattleCreature.fromCreature(Creature creature, {int level = 1}) {
    final profile = _profileFor(creature.rarity);
    final powerRange = _powerRangeFor(creature.rarity);

    final minPower = powerRange.$1;
    final maxPower = powerRange.$2;

    final powerProgress = maxPower == minPower
        ? 0.5
        : ((creature.power - minPower) / (maxPower - minPower)).clamp(0.0, 1.0);

    final multiplier = 0.90 + (powerProgress * 0.20);

    final calculatedHp = (profile.hp * multiplier).round();
    final calculatedAttack = (profile.attack * multiplier).round();
    final calculatedDefense = (profile.defense * multiplier).round();
    final calculatedSpeed = profile.speed + (powerProgress * 4).round();

    final baseHp = creature.baseHp ?? calculatedHp;
    final baseAttack = creature.baseAtk ?? calculatedAttack;
    final baseDefense = creature.baseDef ?? calculatedDefense;
    final baseSpeed = creature.baseSpd ?? calculatedSpeed;

    final safeLevel = level.clamp(1, CreatureProgressionService.maxLevel);

    final hp = CreatureProgressionService.scaleStat(baseHp, safeLevel);
    final attack = CreatureProgressionService.scaleStat(baseAttack, safeLevel);
    final defense = CreatureProgressionService.scaleStat(
      baseDefense,
      safeLevel,
    );
    final speed = CreatureProgressionService.scaleStat(baseSpeed, safeLevel);

    return BattleCreature(
      id: creature.id,
      name: creature.name,
      imagePath: creature.imagePath,
      element: creature.element,
      rarity: creature.rarity.displayName,
      maxHp: hp,
      currentHp: hp,
      attack: attack,
      defense: defense,
      speed: speed,
    );
  }

  bool get isAlive => currentHp > 0;

  double get hpPercentage {
    if (maxHp <= 0) return 0;
    return (currentHp / maxHp).clamp(0.0, 1.0);
  }

  int getSkillCooldown(String skillId) {
    return skillCooldowns[skillId] ?? 0;
  }

  BattleCreature copyWith({
    int? currentHp,
    bool? isDefending,
    int? shieldHp,
    bool clearShield = false,
    int? signatureCooldown,
    int? ultimateCooldown,
    Map<String, int>? skillCooldowns,
    int? debuffDurationReduction,
  }) {
    return BattleCreature(
      id: id,
      name: name,
      imagePath: imagePath,
      element: element,
      rarity: rarity,
      maxHp: maxHp,
      currentHp: currentHp ?? this.currentHp,
      attack: attack,
      defense: defense,
      speed: speed,
      isDefending: isDefending ?? this.isDefending,
      shieldHp: clearShield ? 0 : shieldHp ?? this.shieldHp,
      signatureCooldown: signatureCooldown ?? this.signatureCooldown,
      ultimateCooldown: ultimateCooldown ?? this.ultimateCooldown,
      skillCooldowns: skillCooldowns ?? this.skillCooldowns,
      debuffDurationReduction:
          debuffDurationReduction ?? this.debuffDurationReduction,
    );
  }

  static _StatProfile _profileFor(Rarity rarity) {
    switch (rarity) {
      case Rarity.common:
        return const _StatProfile(120, 24, 10, 18);
      case Rarity.uncommon:
        return const _StatProfile(155, 31, 13, 20);
      case Rarity.rare:
        return const _StatProfile(210, 42, 18, 22);
      case Rarity.epic:
        return const _StatProfile(290, 58, 25, 24);
      case Rarity.legendary:
        return const _StatProfile(400, 80, 34, 26);
      case Rarity.mythical:
        return const _StatProfile(550, 110, 46, 28);
      case Rarity.divine:
        return const _StatProfile(760, 152, 64, 30);
      case Rarity.celestial:
        return const _StatProfile(1000, 200, 85, 32);
      case Rarity.eternal:
        return const _StatProfile(1850, 700, 150, 105);
    }
  }

  static (int, int) _powerRangeFor(Rarity rarity) {
    switch (rarity) {
      case Rarity.common:
        return (10, 17);
      case Rarity.uncommon:
        return (35, 48);
      case Rarity.rare:
        return (85, 110);
      case Rarity.epic:
        return (220, 270);
      case Rarity.legendary:
        return (550, 700);
      case Rarity.mythical:
        return (1500, 1800);
      case Rarity.divine:
        return (5000, 5000);
      case Rarity.celestial:
        return (15000, 15000);
      case Rarity.eternal:
        return (25000, 25000);
    }
  }
}

class _StatProfile {
  final int hp;
  final int attack;
  final int defense;
  final int speed;

  const _StatProfile(this.hp, this.attack, this.defense, this.speed);
}
