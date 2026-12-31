import '../models/battle_rank_bot_profile.dart';
import 'battle_rank_opponent_generator.dart';
import '../screens/battle_rank_opponent_screen.dart';
import 'battle_rank_matchmaking_service.dart';

class BattleRankOpponentPreviewService {
  BattleRankOpponentPreviewService({BattleRankOpponentGenerator? generator})
    : _generator = generator ?? BattleRankOpponentGenerator();

  final BattleRankOpponentGenerator _generator;

  BattleRankGeneratedOpponent generate({
    required int playerTier,
    required int playerTeamPower,
    required List<BattleRankBotIdentity> identities,
  }) {
    return _generator.generateOpponent(
      playerTier: playerTier,
      playerTeamPower: playerTeamPower,
      identities: identities,
    );
  }

  List<BattleRankPreviewCreature> toPreviewCreatures(
    BattleRankGeneratedOpponent opponent,
  ) {
    return List.generate(opponent.creatures.length, (index) {
      final creature = opponent.creatures[index];
      final level = opponent.levels[index];

      return BattleRankPreviewCreature(
        name: creature.name,
        imagePath: creature.imagePath,
        rarity: creature.rarity.toString().split('.').last,
        level: level,
        power: _generator.calculateCreaturePower(creature, level),
      );
    });
  }

  BattleRankBotProfile getProfile(BattleRankGeneratedOpponent opponent) {
    return opponent.profile;
  }
}
