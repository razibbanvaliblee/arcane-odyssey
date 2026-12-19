
class UserModel {
  final String id;
  final String playerName;
  final String username;
  final String passwordHash;
  final String passwordSalt;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.playerName,
    required this.username,
    required this.passwordHash,
    required this.passwordSalt,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'playerName': playerName,
      'username': username,
      'passwordHash': passwordHash,
      'passwordSalt': passwordSalt,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      playerName: json['playerName'] as String,
      username: json['username'] as String,
      passwordHash: json['passwordHash'] as String,
      passwordSalt: json['passwordSalt'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
