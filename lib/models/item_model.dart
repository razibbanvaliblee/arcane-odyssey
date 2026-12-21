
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
    this.ownedCount = 0,
    this.primaryRole,
    this.secondaryRole,
  });

  // Membuat salinan creature dengan data yang diperbarui.
  Creature copyWith({
    String? id,
    String? name,
    String? description,
    Rarity? rarity,
    String? element,
    int? power,
    String? imagePath,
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
      ownedCount: ownedCount ?? this.ownedCount,
      primaryRole: primaryRole ?? this.primaryRole,
      secondaryRole: secondaryRole ?? this.secondaryRole,
    );
  }

  // Mengubah data creature menjadi Map untuk penyimpanan JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'rarity': rarity.name,
      'element': element,
      'power': power,
      'imagePath': imagePath,
      'ownedCount': ownedCount,
      'primaryRole': primaryRole?.name,
      'secondaryRole': secondaryRole?.name,
    };
  }

  // Membaca data creature dari Map JSON.
  factory Creature.fromJson(Map<String, dynamic> json) {
    return Creature(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      rarity: Rarity.values.firstWhere(
        (value) => value.name == json['rarity'],
      ),
      element: json['element'] as String,
      power: json['power'] as int,
      imagePath: json['imagePath'] as String,
      ownedCount: json['ownedCount'] as int? ?? 0,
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
