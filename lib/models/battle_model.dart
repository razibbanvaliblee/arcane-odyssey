
import 'battle_creature.dart';
import 'battle_status_effect.dart';

enum BattleStatus {
  ongoing,
  victory,
  defeat,
}

class BattleModel {
  final List<BattleCreature> playerTeam;
  final List<BattleCreature> enemyTeam;
  final BattleStatus status;
  final int turnNumber;
  final String? currentActorId;
  final List<String> battleLogs;
  final List<BattleStatusEffect> statusEffects;
  final Map<String, int> bossSkillCooldowns;
  final Map<String, int> bossPhaseNumbers;

  const BattleModel({
    required this.playerTeam,
    required this.enemyTeam,
    this.status = BattleStatus.ongoing,
    this.turnNumber = 1,
    this.currentActorId,
    this.battleLogs = const [],
    this.statusEffects = const [],
    this.bossSkillCooldowns = const {},
    this.bossPhaseNumbers = const {},
  });

  bool get isFinished => status != BattleStatus.ongoing;

  List<BattleCreature> get livingPlayerTeam =>
      playerTeam.where((creature) => creature.isAlive).toList();

  List<BattleCreature> get livingEnemyTeam =>
      enemyTeam.where((creature) => creature.isAlive).toList();

  bool get hasPlayerWon =>
      livingEnemyTeam.isEmpty && livingPlayerTeam.isNotEmpty;

  bool get hasPlayerLost => livingPlayerTeam.isEmpty;

  BattleStatus get calculatedStatus {
    if (hasPlayerWon) return BattleStatus.victory;
    if (hasPlayerLost) return BattleStatus.defeat;
    return BattleStatus.ongoing;
  }

  BattleModel copyWith({
    List<BattleCreature>? playerTeam,
    List<BattleCreature>? enemyTeam,
    BattleStatus? status,
    int? turnNumber,
    String? currentActorId,
    List<String>? battleLogs,
    List<BattleStatusEffect>? statusEffects,
    Map<String, int>? bossSkillCooldowns,
    Map<String, int>? bossPhaseNumbers,
    
  }) {
    return BattleModel(
      playerTeam: playerTeam ?? this.playerTeam,
      enemyTeam: enemyTeam ?? this.enemyTeam,
      status: status ?? this.status,
      turnNumber: turnNumber ?? this.turnNumber,
      currentActorId: currentActorId ?? this.currentActorId,
      battleLogs: battleLogs ?? this.battleLogs,
      statusEffects: statusEffects ?? this.statusEffects,
      bossSkillCooldowns:
      bossSkillCooldowns ?? this.bossSkillCooldowns,
      bossPhaseNumbers: bossPhaseNumbers ?? this.bossPhaseNumbers,
    );
  }
}
