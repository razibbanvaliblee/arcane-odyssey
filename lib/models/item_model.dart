
import 'rarity_model.dart';
import 'creature_role.dart';

class Creature {
  final String id;
  final String name;
  final String description;
  final Rarity rarity;
  final String element;
  final int power;
  final String imagePath;

  // Base stats khusus. Jika null, gunakan stat berdasarkan rarity.
  final int? baseHp;
  final int? baseAtk;
  final int? baseDef;
  final int? baseSpd;

  // Jumlah creature yang dimiliki pemain.
  final int ownedCount;

  // Hybrid Combat Roles.
  final CreatureRole? primaryRole;
  final CreatureRole? secondaryRole;

  const Creature({
    required this.id,
    required this.name,
    required this.description,
    required this.rarity,
    required this.element,
    required this.power,
    required this.imagePath,
    this.baseHp,
    this.baseAtk,
    this.baseDef,
    this.baseSpd,
    this.ownedCount = 0,
    this.primaryRole,
    this.secondaryRole,
  });

  Creature copyWith({
    String? id,
    String? name,
    String? description,
    Rarity? rarity,
    String? element,
    int? power,
    String? imagePath,
    int? baseHp,
    int? baseAtk,
    int? baseDef,
    int? baseSpd,
    int? ownedCount,
    CreatureRole? primaryRole,
    CreatureRole? secondaryRole,
  }) {
    return Creature(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      rarity: rarity ?? this.rarity,
      element: element ?? this.element,
      power: power ?? this.power,
      imagePath: imagePath ?? this.imagePath,
      baseHp: baseHp ?? this.baseHp,
      baseAtk: baseAtk ?? this.baseAtk,
      baseDef: baseDef ?? this.baseDef,
      baseSpd: baseSpd ?? this.baseSpd,
      ownedCount: ownedCount ?? this.ownedCount,
      primaryRole: primaryRole ?? this.primaryRole,
      secondaryRole: secondaryRole ?? this.secondaryRole,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'rarity': rarity.name,
      'element': element,
      'power': power,
      'imagePath': imagePath,
      'baseHp': baseHp,
      'baseAtk': baseAtk,
      'baseDef': baseDef,
      'baseSpd': baseSpd,
      'ownedCount': ownedCount,
      'primaryRole': primaryRole?.name,
      'secondaryRole': secondaryRole?.name,
    };
  }

  factory Creature.fromJson(Map<String, dynamic> json) {
    return Creature(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      rarity: Rarity.values.firstWhere(
        (value) => value.name == json['rarity'],
      ),
      element: json['element'] as String,
      power: (json['power'] as num).toInt(),
      imagePath: json['imagePath'] as String,
      baseHp: (json['baseHp'] as num?)?.toInt(),
      baseAtk: (json['baseAtk'] as num?)?.toInt(),
      baseDef: (json['baseDef'] as num?)?.toInt(),
      baseSpd: (json['baseSpd'] as num?)?.toInt(),
      ownedCount: (json['ownedCount'] as num?)?.toInt() ?? 0,
      primaryRole: _roleFromJson(json['primaryRole'] as String?),
      secondaryRole: _roleFromJson(json['secondaryRole'] as String?),
    );
  }
}

CreatureRole? _roleFromJson(String? value) {
  if (value == null) return null;

  for (final role in CreatureRole.values) {
    if (role.name == value) return role;
  }

  return null;
}
