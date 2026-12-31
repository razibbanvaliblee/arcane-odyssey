import 'dart:math';

import '../data/abyssal_exchange_data.dart';
import '../data/item_data.dart';
import '../data/limited_creature_data.dart';
import '../data/limited_event_data.dart';
import '../models/battle_creature.dart';
import '../models/battle_rank_bot_profile.dart';
import '../models/creature_role.dart';
import '../models/item_model.dart';
import '../models/rarity_model.dart';
import '../services/creature_progression_service.dart';
import 'battle_rank_matchmaking_service.dart';

class BattleRankGeneratedOpponent {
  final BattleRankBotProfile profile;
  final List<Creature> creatures;
  final List<int> levels;
  final List<BattleCreature> battleTeam;

  const BattleRankGeneratedOpponent({
    required this.profile,
    required this.creatures,
    required this.levels,
    required this.battleTeam,
  });
}

class BattleRankOpponentGenerator {
  BattleRankOpponentGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  /// Menggabungkan seluruh roster creature yang dapat digunakan bot.
  /// Creature bot tidak harus dimiliki pemain.
  List<Creature> getAllCreatures() {
    final creatures = <Creature>[
      ...ItemData.creatures,
      ...LimitedCreatureData.creatures.map((item) => item.creature),
      ...LimitedEventData.allEventCreatures,
      ...AbyssalExchangeData.rewards.map((item) => item.creature),
    ];

    final unique = <String, Creature>{};

    for (final creature in creatures) {
      unique.putIfAbsent(creature.id, () => creature);
    }

    return unique.values.toList();
  }

  Creature? getCreatureById(String id) {
    for (final creature in getAllCreatures()) {
      if (creature.id == id) {
        return creature;
      }
    }

    return null;
  }

  /// Role Tank dipetakan menjadi Support khusus matchmaking.
  /// Role asli creature tetap tidak berubah.
  String _mapRole(CreatureRole role) {
    switch (role) {
      case CreatureRole.dps:
        return 'DPS';
      case CreatureRole.healer:
        return 'Healer';
      case CreatureRole.support:
      case CreatureRole.tank:
        return 'Support';
    }
  }

  List<String> getRoles(Creature creature) {
    final roles = <String>[];

    if (creature.primaryRole != null) {
      roles.add(_mapRole(creature.primaryRole!));
    }

    if (creature.secondaryRole != null) {
      final secondary = _mapRole(creature.secondaryRole!);

      if (!roles.contains(secondary)) {
        roles.add(secondary);
      }
    }

    if (roles.isEmpty) {
      roles.add('DPS');
    }

    return roles;
  }

  List<BattleRankBotCreature> getMatchmakingCandidates() {
    return getAllCreatures().map((creature) {
      return BattleRankBotCreature(
        id: creature.id,
        rarity: creature.rarity.displayName,
        roles: getRoles(creature),
      );
    }).toList();
  }

  /// Menghitung Power dari stat creature setelah level scaling.
  ///
  /// Menggunakan formula Battle Rank tersendiri.
  /// Formula ini dipakai sama oleh matchmaking dan preview.
  int calculateCreaturePower(Creature creature, int level) {
    final hp = CreatureProgressionService.scaleStat(
      creature.baseHp ?? 1000,
      level,
    );

    final atk = CreatureProgressionService.scaleStat(
      creature.baseAtk ?? 100,
      level,
    );

    final def = CreatureProgressionService.scaleStat(
      creature.baseDef ?? 100,
      level,
    );

    final spd = CreatureProgressionService.scaleStat(
      creature.baseSpd ?? 50,
      level,
    );

    return hp + (atk * 10) + (def * 5) + (spd * 10);
  }

  int calculateTeamPower(List<Creature> creatures, Map<String, int> levels) {
    return creatures.fold<int>(0, (total, creature) {
      return total + calculateCreaturePower(creature, levels[creature.id] ?? 1);
    });
  }

  BattleRankGeneratedOpponent generateOpponent({
    required int playerTier,
    required int playerTeamPower,
    required List<BattleRankBotIdentity> identities,
  }) {
    final matchmaking = BattleRankMatchmakingService(random: _random);

    final botTier = matchmaking.generateBotTier(playerTier);
    final difficulty = matchmaking.generateDifficulty();

    final targetPower = matchmaking.calculateTargetPower(
      playerTeamPower: playerTeamPower,
      tier: botTier,
      difficulty: difficulty,
    );

    final candidates = getMatchmakingCandidates();

    final matchedTeam = matchmaking.findMatchingTeamResult(
      tier: botTier,
      targetPower: targetPower,
      candidates: candidates,
      powerCalculator: (candidate, level) {
        final creature = getCreatureById(candidate.id);

        if (creature == null) {
          return 0;
        }

        return calculateCreaturePower(creature, level);
      },
    );

    final creatures = matchedTeam.team
        .map((candidate) => getCreatureById(candidate.id))
        .whereType<Creature>()
        .toList();

    final levels = matchedTeam.levels;

    final identity = matchmaking.generateIdentity(identities);
    final winRate = matchmaking.generateWinRate(botTier);

    final profile = BattleRankBotProfile(
      botId: identity.id,
      botName: identity.name,
      avatarPath: identity.avatarPath,
      tier: botTier,
      winRate: winRate,
      wins: 0,
      losses: 0,
      creatureIds: creatures.map((creature) => creature.id).toList(),
      creatureLevels: Map<String, int>.from(levels),
      teamPower: matchedTeam.teamPower,
      difficulty: difficulty.name,
    );

    final battleTeam = creatures.map((creature) {
      return BattleCreature.fromCreature(
        creature,
        level: levels[creature.id] ?? 1,
      );
    }).toList();

    return BattleRankGeneratedOpponent(
      profile: profile,
      creatures: creatures,
      levels: creatures.map((creature) {
        return levels[creature.id] ?? 1;
      }).toList(),
      battleTeam: battleTeam,
    );
  }
}
