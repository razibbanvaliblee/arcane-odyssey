import 'dart:async';

import 'package:flutter/material.dart';

import '../services/audio_service.dart';

import '../data/enemy_data.dart';
import '../data/creature_skill_data.dart';
import '../models/battle_creature.dart';
import '../models/battle_model.dart';
import '../models/battle_skill.dart';
import '../services/battle_service.dart';
import '../services/battle_turn_manager.dart';
import '../services/game_state_service.dart';
import '../services/battle_reward_service.dart';
import '../services/auto_battle_service.dart';
import '../data/boss_data.dart';
import '../services/boss_ai_service.dart';
import '../widgets/battle_card_animation.dart';
import '../widgets/skill_effect_animation.dart';
import '../services/boss_phase_service.dart';
import '../services/boss_raid_battle_service.dart';
import '../models/battle_status_effect.dart';
import '../models/battle_rank_bot_profile.dart';
import '../models/battle_rank_match_record.dart';
import '../models/battle_rank_bot_resource.dart';
import '../services/battle_rank_bot_ai_service.dart';

class BattleScreen extends StatefulWidget {
  final List<BattleCreature> playerTeam;
  final GameStateService gameState;
  final AudioService audioService;
  final String regionId;
  final bool isBoss;
  final bool isBossRaid;
  final int? raidLevel;
  final bool isBattleRank;
  final BattleRankBotProfile? battleRankBotProfile;
  final List<BattleCreature>? battleRankEnemyTeam;
  final String? battleRankMatchId;

  const BattleScreen({
    super.key,
    required this.playerTeam,
    required this.gameState,
    required this.audioService,
    this.regionId = 'forest_outskirts',
    this.isBoss = false,
    this.isBossRaid = false,
    this.raidLevel,
    this.isBattleRank = false,
    this.battleRankBotProfile,
    this.battleRankEnemyTeam,
    this.battleRankMatchId,
  });

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen> {
  final BossAIService _bossAIService = BossAIService();

  late BattleModel _battle;

  BattleReward? _battleReward;
  String? _rewardError;

  bool _rewardClaimStarted = false;
  bool _victorySfxPlayed = false;
  bool _defeatSfxPlayed = false;
  bool _regionProgressRecorded = false;
  bool _selectingTarget = false;
  bool _isProcessingAction = false;
  String? _animatingAttackerId;
  bool _isAutoBattle = false;
  bool _isAutomationRunning = false;

  BattleSkill? _pendingSkill;

  final Map<String, _SkillEffectData> _activeSkillEffects = {};
  int _skillEffectSequence = 0;

  late final String _battleId = DateTime.now().microsecondsSinceEpoch
      .toString();
  final BossRaidBattleService _bossRaidBattleService = BossRaidBattleService();
  final BattleRankBotResource _battleRankBotResource = BattleRankBotResource();
  bool _battleRankSettlementStarted = false;
  BattleRankMatchRecord? _battleRankRecord;

  Future<void> _settleBattleRankResult() async {
    if (!widget.isBattleRank || _battleRankSettlementStarted) {
      return;
    }

    final matchId = widget.battleRankMatchId;

    if (matchId == null || matchId.isEmpty) {
      _showMessage('Battle Rank match ID tidak ditemukan.');
      return;
    }

    _battleRankSettlementStarted = true;

    try {
      final record = await widget.gameState.settleBattleRankMatch(
        matchId: matchId,
        isVictory: _battle.status == BattleStatus.victory,
      );

      if (record == null) {
        throw StateError('Battle Rank settlement tidak menghasilkan record.');
      }

      if (mounted) {
        setState(() {
          _battleRankRecord = record;
        });
      }
    } catch (error) {
      _battleRankSettlementStarted = false;

      if (mounted) {
        _showMessage('Gagal menyimpan hasil Battle Rank.');
      }
    }
  }

  int _bossRaidTurnNumber = 0;

  bool _isBossRaidWarningActive = false;
  bool _isBossRaidImpactActive = false;
  int _lastBossRaidLifesteal = 0;

  @override
  void initState() {
    super.initState();

    final enemyCount =
        widget.regionId == 'eternal_autumn' ||
            widget.regionId == 'shattered_nexus' ||
            widget.regionId == 'ashen_dominion' ||
            widget.regionId == 'abyssal_kingdom'
        ? 3
        : 2;

    final List<BattleCreature> enemyTeam;

    if (widget.isBattleRank) {
      final botTeam = widget.battleRankEnemyTeam;

      if (botTeam == null || botTeam.length != 4) {
        throw StateError('Battle Rank requires exactly 4 bot creatures.');
      }

      enemyTeam = List<BattleCreature>.from(botTeam);
    } else if (widget.isBossRaid) {
      final level = widget.raidLevel;

      if (level == null) {
        throw StateError('Boss Raid level tidak boleh kosong.');
      }

      enemyTeam = [_bossRaidBattleService.createBossCreature(level)];
    } else if (widget.isBoss) {
      enemyTeam = _getBossEnemyTeam();
    } else {
      enemyTeam = EnemyData.getRandomEnemies(
        enemyCount,
        regionId: widget.regionId,
      );
    }

    _battle = BattleModel(
      playerTeam: List<BattleCreature>.from(widget.playerTeam),
      enemyTeam: enemyTeam,
    );

    _battle = BattleTurnManager.startBattle(_battle);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runBattleAutomation();
    });
  }

  List<BattleCreature> _getBossEnemyTeam() {
    final boss = BossData.findByRegion(widget.regionId);

    if (boss == null) {
      throw StateError('Boss untuk Region ${widget.regionId} tidak ditemukan.');
    }

    return [boss.creature];
  }

  BattleCreature? get _currentActor {
    for (final creature in [..._battle.playerTeam, ..._battle.enemyTeam]) {
      if (creature.id == _battle.currentActorId) {
        return creature;
      }
    }

    return null;
  }

  bool get _isPlayerTurn {
    final actor = _currentActor;
    if (actor == null) return false;

    return _battle.playerTeam.any((creature) => creature.id == actor.id);
  }

  Color _elementColor(String element) {
    switch (element.toLowerCase()) {
      case 'fire':
        return const Color(0xFFFF7043);
      case 'water':
        return const Color(0xFF42A5F5);
      case 'nature':
        return const Color(0xFF66BB6A);
      case 'earth':
        return const Color(0xFFBCAAA4);
      case 'lightning':
        return const Color(0xFFFFD54F);
      case 'ice':
        return const Color(0xFF80DEEA);
      case 'dark':
        return const Color(0xFFAB47BC);
      case 'light':
        return const Color(0xFFFFF176);
      default:
        return const Color(0xFFB0BEC5);
    }
  }

  // ==========================================
  // CREATURE CARD
  // ==========================================

  bool _isSkillTargetable(BattleCreature creature, bool isEnemy) {
    final skill = _pendingSkill;

    if (skill == null) return false;

    final isSingleAllyRevive =
        skill.target == SkillTarget.singleAlly && skill.reviveHpRatio > 0;

    // Skill Revive singleAlly hanya dapat memilih sekutu satu tim.
    if (isSingleAllyRevive && !isEnemy) {
      final knockedOutAllies = _battle.playerTeam
          .where((ally) => !ally.isAlive)
          .toList();

      // Jika terdapat sekutu KO, hanya kartu mereka yang dapat dipilih.
      if (knockedOutAllies.isNotEmpty) {
        return !creature.isAlive;
      }

      // Jika tidak ada sekutu KO, skill masih dapat digunakan
      // untuk menyembuhkan sekutu yang masih hidup.
      return creature.isAlive;
    }

    // Skill biasa tidak dapat menargetkan creature yang KO.
    if (!creature.isAlive) {
      return false;
    }

    switch (skill.target) {
      case SkillTarget.singleEnemy:
        return isEnemy;

      case SkillTarget.singleAlly:
        return !isEnemy;

      default:
        return false;
    }
  }

  String _getBossPhaseImage(BattleCreature creature) {
    final boss = BossData.findByRegion(widget.regionId);

    if (boss == null ||
        boss.id != creature.id ||
        boss.id != 'boss_cursed_001') {
      return creature.imagePath;
    }

    final storedPhaseNumber = _battle.bossPhaseNumbers[creature.id];

    final phase = storedPhaseNumber == null
        ? boss.getPhaseForHp(creature.currentHp)
        : boss.phases.firstWhere(
            (phase) => phase.phaseNumber == storedPhaseNumber,
            orElse: () => boss.getPhaseForHp(creature.currentHp),
          );

    switch (phase.phaseNumber) {
      case 1:
        return 'assets/images/enemies/eternal_reaper_phase_1.png';
      case 2:
        return 'assets/images/enemies/eternal_reaper_phase_2.png';
      case 3:
        return 'assets/images/enemies/eternal_reaper_phase_3.png';
      default:
        return creature.imagePath;
    }
  }

  Widget _buildCreatureCard(BattleCreature creature, {required bool isEnemy}) {
    final hpPercentage = creature.hpPercentage;
    final elementColor = _elementColor(creature.element);
    final isCurrentActor = creature.id == _battle.currentActorId;

    final isSkillTarget = _isSkillTargetable(creature, isEnemy);
    final isAttackTarget = isEnemy && _selectingTarget && creature.isAlive;
    final isTargetable = isSkillTarget || isAttackTarget;

    final skillEffect = _activeSkillEffects[creature.id];
    final displayImagePath = widget.isBoss && isEnemy
        ? _getBossPhaseImage(creature)
        : creature.imagePath;

    return SkillEffectAnimation(
      element: skillEffect?.element ?? creature.element,
      type: skillEffect?.type ?? SkillType.damage,
      isUltimate: skillEffect?.isUltimate ?? false,
      trigger: skillEffect?.trigger ?? 0,
      child: BattleCardAnimation(
        key: ValueKey(creature.id),
        currentHp: creature.currentHp,
        isAttacking: creature.id == _animatingAttackerId,
        isEnemy: isEnemy,
        child: GestureDetector(
          onTap: isTargetable
              ? () => _handleCreatureSelection(creature, isEnemy)
              : null,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF211B38),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isTargetable
                    ? const Color(0xFFFFD166)
                    : isCurrentActor
                    ? const Color(0xFFFFD166)
                    : isEnemy
                    ? const Color(0xFFB94A55)
                    : elementColor.withValues(alpha: 0.7),
                width: isCurrentActor || isTargetable ? 2.5 : 1.3,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // MAIN ARTWORK
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      color: const Color(0xFF100D1C),
                      child: displayImagePath.isNotEmpty
                          ? Image.asset(
                              displayImagePath,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return _imagePlaceholder(isEnemy);
                              },
                            )
                          : _imagePlaceholder(isEnemy),
                    ),
                  ),

                  // COMPACT NAME AND HP SECTION
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 5,
                    ),
                    color: const Color(0xFF171226),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          creature.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: hpPercentage.clamp(0.0, 1.0),
                            minHeight: 4,
                            backgroundColor: Colors.white12,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              hpPercentage > 0.5
                                  ? const Color(0xFF66BB6A)
                                  : hpPercentage > 0.2
                                  ? const Color(0xFFFFA726)
                                  : const Color(0xFFEF5350),
                            ),
                          ),
                        ),

                        if (isCurrentActor || isTargetable || !creature.isAlive)
                          const SizedBox(height: 3),

                        if (isCurrentActor)
                          const Text(
                            'CURRENT TURN',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFFFFD166),
                              fontWeight: FontWeight.bold,
                              fontSize: 8,
                            ),
                          ),

                        if (isTargetable)
                          Text(
                            isSkillTarget ? 'TAP TO SELECT' : 'TAP TO ATTACK',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFFFD166),
                              fontWeight: FontWeight.bold,
                              fontSize: 8,
                            ),
                          ),

                        if (!creature.isAlive)
                          const Text(
                            'DEFEATED',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 8,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _imagePlaceholder(bool isEnemy) {
    return Container(
      color: const Color(0xFF171329),
      child: Center(
        child: Icon(
          isEnemy ? Icons.pest_control : Icons.pets,
          size: 45,
          color: Colors.white38,
        ),
      ),
    );
  }

  // ==========================================
  // TEAM SECTION
  // ==========================================

  Widget _buildTeamSection({
    required String title,
    required List<BattleCreature> creatures,
    required bool isEnemy,
  }) {
    final aliveCount = creatures.where((c) => c.isAlive).length;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: isEnemy ? 10 : 7, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF1D1830),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isEnemy ? const Color(0xFF71343F) : const Color(0xFF493477),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: isEnemy
                        ? const Color(0xFFFF8A80)
                        : const Color(0xFFB39DDB),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
              ),
              Text(
                '$aliveCount/${creatures.length} ALIVE',
                style: const TextStyle(color: Colors.white54, fontSize: 9),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Expanded(
            child: creatures.length == 1 && isEnemy
                ? Center(
                    child: SizedBox(
                      width: 330,
                      child: _buildCreatureCard(creatures.first, isEnemy: true),
                    ),
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: creatures.map((creature) {
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isEnemy ? 6 : 3,
                          ),
                          child: _buildCreatureCard(creature, isEnemy: isEnemy),
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildBossRaidPanel() {
    final boss = _battle.enemyTeam.first;
    final hpPercentage = boss.maxHp > 0 ? boss.currentHp / boss.maxHp : 0.0;

    final turnsUntilSpecial = 3 - (_bossRaidTurnNumber % 3);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF28133F), Color(0xFF160E29), Color(0xFF32152F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF9C4DCC), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF9C27B0).withValues(alpha: 0.2),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          // RAID LEVEL HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'BOSS RAID',
                style: TextStyle(
                  color: Color(0xFFE1BEE7),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF7134A5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'LEVEL ${widget.raidLevel}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 5),

          // BOSS ARTWORK
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            height: 85,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: _isBossRaidImpactActive
                      ? const Color(0xFFCE93D8).withValues(alpha: 0.8)
                      : const Color(0xFF9C27B0).withValues(alpha: 0.25),
                  blurRadius: _isBossRaidImpactActive ? 35 : 15,
                  spreadRadius: _isBossRaidImpactActive ? 8 : 2,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  'assets/images/bosses/world_devourer.png',
                  height: 85,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.crisis_alert,
                      size: 90,
                      color: Color(0xFFAB47BC),
                    );
                  },
                ),

                // SPECIAL ATTACK IMPACT
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  height: _isBossRaidImpactActive ? 90 : 0,
                  width: _isBossRaidImpactActive ? 90 : 0,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFE1BEE7)
                          .withValues(alpha: _isBossRaidImpactActive ? 0.9 : 0),
                      width: 4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _isBossRaidWarningActive
                ? Container(
                    key: const ValueKey('boss_raid_warning'),
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7B1FA2).withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFE1BEE7),
                        width: 1.5,
                      ),
                    ),
                    child: const Text(
                      '⚠️ THE WORLD DEVOURER IS CONSUMING ESSENCE!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFE1BEE7),
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                      ),
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('boss_raid_no_warning')),
          ),
          const SizedBox(height: 8),

          // BOSS NAME
          const Text(
            'THE WORLD DEVOURER',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFE1BEE7),
              fontSize: 15,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),

          const SizedBox(height: 3),

          const Text(
            'THE EATER OF WORLDS',
            style: TextStyle(
              color: Colors.white60,
              fontSize: 10,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(height: 14),

          // ELEMENT AND BOSS STATUS
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.dark_mode, color: Color(0xFFCE93D8), size: 16),
              const SizedBox(width: 5),
              const Text(
                'DARK ELEMENT',
                style: TextStyle(
                  color: Color(0xFFCE93D8),
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
              const SizedBox(width: 14),
              const Icon(Icons.favorite, color: Colors.redAccent, size: 15),
              const SizedBox(width: 5),
              Text(
                boss.isAlive ? 'ALIVE' : 'DEFEATED',
                style: TextStyle(
                  color: boss.isAlive ? Colors.greenAccent : Colors.redAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ],
          ),

          const SizedBox(height: 7),

          // BOSS HP
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'BOSS HP',
                style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
              Text(
                '${boss.currentHp} / ${boss.maxHp}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 7),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: hpPercentage.clamp(0.0, 1.0),
              minHeight: 9,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFFAB47BC),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            child: _lastBossRaidLifesteal > 0
                ? Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7B1FA2).withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFCE93D8)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.favorite,
                          color: Color(0xFFE1BEE7),
                          size: 17,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'LIFESTEAL +$_lastBossRaidLifesteal HP',
                            style: const TextStyle(
                              color: Color(0xFFE1BEE7),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 7),

          // SPECIAL ATTACK COUNTDOWN
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFF4A1768).withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFF9C27B0).withValues(alpha: 0.6),
              ),
            ),
            child: Column(
              children: [
                const Text(
                  'ESSENCE DEVOURER',
                  style: TextStyle(
                    color: Color(0xFFE1BEE7),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Next special attack in $turnsUntilSpecial boss turn(s)',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
                const SizedBox(height: 8),
                const Text(
                  '20% Lifesteal • Maximum recovery 5% Max HP',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFCE93D8), fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TURN ORDER
  // ==========================================

  Widget _buildTurnOrder() {
    final turnOrder = BattleService.getTurnOrder(_battle);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF211B38),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TURN ORDER',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(turnOrder.length, (index) {
              final creature = turnOrder[index];

              final isPlayer = _battle.playerTeam.any(
                (item) => item.id == creature.id,
              );

              final isCurrent = creature.id == _battle.currentActorId;

              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: isCurrent
                      ? const Color(0xFF806021)
                      : isPlayer
                      ? const Color(0xFF493477)
                      : const Color(0xFF71343F),
                  borderRadius: BorderRadius.circular(20),
                  border: isCurrent
                      ? Border.all(color: const Color(0xFFFFD166))
                      : null,
                ),
                child: Text(
                  '${index + 1}. ${creature.name} (${creature.speed})',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SKILL SELECTION
  // ==========================================

  String? _getValidationTarget(BattleSkill skill, BattleCreature actor) {
    switch (skill.target) {
      case SkillTarget.singleEnemy:
        return _battle.livingEnemyTeam.firstOrNull?.id;

      case SkillTarget.singleAlly:
        if (skill.reviveHpRatio > 0) {
          final knockedOutAlly = _battle.playerTeam
              .where((creature) => !creature.isAlive)
              .firstOrNull;

          if (knockedOutAlly != null) {
            return knockedOutAlly.id;
          }
        }

        return _battle.livingPlayerTeam.firstOrNull?.id;

      case SkillTarget.allEnemies:
      case SkillTarget.allAllies:
      case SkillTarget.self:
        return actor.id;
    }
  }

  bool _canSelectSkill(
    BattleSkill skill,
    BattleCreature actor,
    int availableEssence,
  ) {
    final targetId = _getValidationTarget(skill, actor);

    if (targetId == null) return false;

    return BattleService.canUseSkill(
      battle: _battle,
      attackerId: actor.id,
      targetId: targetId,
      skill: skill,
      availableEssence: availableEssence,
    );
  }

  void _showSkillSelection() {
    final actor = _currentActor;

    if (actor == null ||
        !_isPlayerTurn ||
        _isProcessingAction ||
        _isAutoBattle) {
      return;
    }

    final skills = CreatureSkillData.getSkillsForCreature(actor.id);

    final availableEssence = widget.gameState.player.essence;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF211B38),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'CREATURE SKILLS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFFFD166),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  actor.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$availableEssence Essence Available',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
                const SizedBox(height: 18),
                if (skills.isEmpty)
                  const Text(
                    'Creature ini belum memiliki skill.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white54),
                  ),
                ...skills.map(
                  (skill) => _buildSkillCard(
                    skill: skill,
                    actor: actor,
                    availableEssence: availableEssence,
                    sheetContext: sheetContext,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white70,
                    side: const BorderSide(color: Colors.white24),
                  ),
                  child: const Text('CLOSE'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSkillCard({
    required BattleSkill skill,
    required BattleCreature actor,
    required int availableEssence,
    required BuildContext sheetContext,
  }) {
    final isUltimate = skill.essenceCost > 0;
    final usesIndividualSkillCooldown = actor.id.startsWith('eternal_');

    final cooldown = usesIndividualSkillCooldown
        ? (actor.skillCooldowns[skill.id] ?? 0)
        : isUltimate
        ? actor.ultimateCooldown
        : actor.signatureCooldown;

    final skillTypeLabel = usesIndividualSkillCooldown
        ? 'SPECIAL SKILL'
        : isUltimate
        ? 'ULTIMATE'
        : 'SIGNATURE';

    final enoughEssence = availableEssence >= skill.essenceCost;

    final canUse = _canSelectSkill(skill, actor, availableEssence);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF302747),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: canUse ? const Color(0xFFFFD166) : Colors.white12,
        ),
      ),
      child: ListTile(
        enabled: canUse,
        onTap: canUse ? () => _selectSkill(skill, sheetContext) : null,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        title: Text(
          skill.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                skill.description,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Text(
                '$skillTypeLabel'
                ' • ${skill.essenceCost} Essence'
                ' • Cooldown: $cooldown',
                style: TextStyle(
                  color: canUse ? const Color(0xFFFFD166) : Colors.white38,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (!enoughEssence)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    'Essence tidak mencukupi',
                    style: TextStyle(color: Colors.redAccent, fontSize: 11),
                  ),
                ),
              if (cooldown > 0)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    'Skill sedang cooldown',
                    style: TextStyle(color: Colors.orangeAccent, fontSize: 11),
                  ),
                ),
            ],
          ),
        ),
        trailing: Icon(
          canUse ? Icons.check_circle : Icons.lock_clock,
          color: canUse ? const Color(0xFFFFD166) : Colors.white30,
        ),
      ),
    );
  }

  Future<void> _selectSkill(
    BattleSkill skill,
    BuildContext sheetContext,
  ) async {
    final actor = _currentActor;

    if (actor == null || !_isPlayerTurn || _isAutoBattle) {
      return;
    }

    final targetId = _getValidationTarget(skill, actor);

    if (targetId == null) return;

    if (!BattleService.canUseSkill(
      battle: _battle,
      attackerId: actor.id,
      targetId: targetId,
      skill: skill,
      availableEssence: widget.gameState.player.essence,
    )) {
      return;
    }

    Navigator.pop(sheetContext);

    if (skill.target == SkillTarget.singleEnemy ||
        skill.target == SkillTarget.singleAlly) {
      setState(() {
        _pendingSkill = skill;
        _selectingTarget = false;
      });
      return;
    }

    await _executeSkill(skill: skill, targetId: actor.id);
  }

  // ==========================================
  // AUTO BATTLE CONTROL
  // ==========================================

  Widget _buildAutoBattleControl() {
    if (_battle.isFinished) {
      return const SizedBox.shrink();
    }

    return IconButton(
      tooltip: _isAutoBattle ? 'Stop Auto Battle' : 'Start Auto Battle',
      onPressed: _isProcessingAction ? null : _toggleAutoBattle,
      icon: Icon(
        _isAutoBattle ? Icons.stop_circle : Icons.play_circle,
        color: _isAutoBattle ? Colors.redAccent : Colors.greenAccent,
        size: 28,
      ),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
    );
  }

  Future<void> _toggleAutoBattle() async {
    if (_battle.isFinished || _isProcessingAction) return;

    final enable = !_isAutoBattle;

    setState(() {
      _isAutoBattle = enable;
      _selectingTarget = false;
      _pendingSkill = null;
    });

    if (enable) {
      await _runBattleAutomation();
    }
  }

  // ==========================================
  // ACTION MENU
  // ==========================================

  Widget _buildActionMenu() {
    if (_battle.isFinished) {
      return _buildBattleResult();
    }

    if (!_isPlayerTurn) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF71343F),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Enemy is taking its turn...',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    final selectingSkill = _pendingSkill != null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF211B38),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFD166)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            selectingSkill
                ? 'SELECT SKILL TARGET'
                : _selectingTarget
                ? 'SELECT YOUR TARGET'
                : '${_currentActor!.name.toUpperCase()} - YOUR TURN',
            style: const TextStyle(
              color: Color(0xFFFFD166),
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          if (_isAutoBattle) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  Icon(Icons.auto_awesome, color: Color(0xFFFFD166), size: 30),
                  SizedBox(height: 8),
                  Text(
                    'AUTO BATTLE ACTIVE',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFFFD166),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Your creatures are fighting automatically.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60, fontSize: 10),
                  ),
                ],
              ),
            ),
          ] else if (selectingSkill) ...[
            Text(
              'Pilih target untuk ${_pendingSkill!.name}.',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () {
                setState(() {
                  _pendingSkill = null;
                });
              },
              child: const Text('CANCEL SKILL'),
            ),
          ] else if (_selectingTarget) ...[
            const Text(
              'Pilih monster yang ingin diserang.',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () {
                setState(() {
                  _selectingTarget = false;
                });
              },
              child: const Text('CANCEL'),
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: _actionButton(
                    label: 'ATTACK',
                    icon: Icons.flash_on,
                    color: const Color(0xFFB94A55),
                    onPressed: () {
                      setState(() {
                        _selectingTarget = true;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _actionButton(
                    label: 'SKILL',
                    icon: Icons.auto_awesome,
                    color: const Color(0xFF493477),
                    onPressed: _showSkillSelection,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _actionButton(
                    label: 'DEFEND',
                    icon: Icons.shield,
                    color: const Color(0xFF246B78),
                    onPressed: _defend,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      height: 75,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.white10,
          disabledForegroundColor: Colors.white30,
          padding: const EdgeInsets.all(5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 23),
            const SizedBox(height: 5),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // BATTLE RESULT
  // ==========================================

  Future<void> _leaveBattle() async {
    if (widget.isBattleRank) {
      final hasActiveMatch =
          widget.gameState.player.battleRankProgress.hasActiveMatch;

      if (hasActiveMatch) {
        if (_battleRankSettlementStarted) {
          _showMessage('Sedang menyimpan hasil pertandingan. Tunggu sebentar.');
          return;
        }

        await _settleBattleRankResult();

        if (!mounted) return;

        if (widget.gameState.player.battleRankProgress.hasActiveMatch) {
          _showMessage(
            'Hasil pertandingan belum tersimpan. Coba keluar kembali.',
          );
          return;
        }
      }
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Widget _buildBattleResult() {
    final victory = _battle.status == BattleStatus.victory;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: victory ? const Color(0xFF285B43) : const Color(0xFF71343F),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: victory ? const Color(0xFF66BB6A) : const Color(0xFFEF5350),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                victory ? Icons.emoji_events : Icons.close,
                size: 38,
                color: const Color(0xFFFFD166),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      victory ? 'VICTORY!' : 'DEFEAT!',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      victory
                          ? 'You defeated all enemies!'
                          : 'Your entire team has been defeated.',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (widget.isBattleRank) ...[
            const SizedBox(height: 12),
            _buildBattleRankResultPanel(),
          ] else if (victory) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF171329),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFD166)),
              ),
              child: Column(
                children: [
                  const Text(
                    'BATTLE REWARDS',
                    style: TextStyle(
                      color: Color(0xFFFFD166),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 10),

                  if (_battleReward != null)
                    Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildRewardItem(
                                icon: Icons.monetization_on,
                                amount: '+${_battleReward!.gold}',
                                label: 'GOLD',
                                color: const Color(0xFFFFD166),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildRewardItem(
                                icon: Icons.auto_awesome,
                                amount: '+${_battleReward!.essence}',
                                label: 'ESSENCE',
                                color: Colors.lightBlueAccent,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildRewardItem(
                                icon: Icons.trending_up,
                                amount: '+${_battleReward!.exp}',
                                label: 'EXP',
                                color: const Color(0xFF69F0AE),
                              ),
                            ),
                            if (_battleReward!.nexusTokens > 0) ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: _buildRewardItem(
                                  icon: Icons.diamond,
                                  amount: '+${_battleReward!.nexusTokens}',
                                  label: 'NEXUS TOKEN',
                                  color: const Color(0xFF80DEEA),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF203B35),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFF69F0AE)
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.groups,
                                size: 16,
                                color: Color(0xFF69F0AE),
                              ),
                              SizedBox(width: 7),
                              Flexible(
                                child: Text(
                                  'All 4 team creatures received EXP!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Color(0xFF69F0AE),
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  else if (_rewardError != null)
                    Column(
                      children: [
                        Text(
                          _rewardError!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 40,
                          child: ElevatedButton.icon(
                            onPressed: _rewardClaimStarted
                                ? null
                                : _processVictoryReward,
                            icon: const Icon(Icons.refresh, size: 17),
                            label: const Text(
                              'RETRY REWARD',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFB7791F),
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: Colors.white10,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    const Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            height: 42,
            child: ElevatedButton.icon(
              onPressed: _leaveBattle,
              icon: const Icon(Icons.home, size: 17),
              label: const Text(
                'BACK TO HOME',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF493477),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBattleRankResultPanel() {
    final record = _battleRankRecord;

    if (record == null) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF171329),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFFD166)),
        ),
        child: const Column(
          children: [
            CircularProgressIndicator(color: Color(0xFFFFD166)),
            SizedBox(height: 10),
            Text(
              'SAVING BATTLE RANK RESULT...',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFFFD166),
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ],
        ),
      );
    }

    final promoted = record.tierAfter > record.tierBefore;
    final demoted = record.tierAfter < record.tierBefore;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF171329),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFD166)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'BATTLE RANK RESULT',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFFFD166),
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildRankValue('PREVIOUS', 'TIER ${record.tierBefore + 1}'),
              const Icon(
                Icons.arrow_forward,
                color: Color(0xFFFFD166),
                size: 22,
              ),
              _buildRankValue('CURRENT', 'TIER ${record.tierAfter + 1}'),
            ],
          ),
          const SizedBox(height: 14),
          if (promoted || demoted)
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: promoted
                    ? const Color(0xFF285B43)
                    : const Color(0xFF71343F),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                promoted ? 'RANK PROMOTION!' : 'RANK DEMOTION',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildRewardItem(
                  icon: Icons.star,
                  amount: '${record.starsAfter}',
                  label: 'CURRENT STARS',
                  color: const Color(0xFFFFD166),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildRewardItem(
                  icon: Icons.military_tech,
                  amount: '${record.rankPointsAfter}',
                  label: 'RANK POINTS',
                  color: Colors.lightBlueAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'MATCH REWARDS',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.bold,
              fontSize: 10,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildRewardItem(
                  icon: Icons.monetization_on,
                  amount: '+${record.goldEarned}',
                  label: 'GOLD',
                  color: const Color(0xFFFFD166),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildRewardItem(
                  icon: Icons.auto_awesome,
                  amount: '+${record.essenceEarned}',
                  label: 'ESSENCE',
                  color: Colors.lightBlueAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRankValue(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFFFFD166),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildRewardItem({
    required IconData icon,
    required String amount,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF302747),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(height: 5),
          Text(
            amount,
            style: TextStyle(
              color: color,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BATTLE LOGS
  // ==========================================

  Widget _buildBattleLogs() {
    final logs = _battle.battleLogs.reversed.take(4).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF211B38),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'BATTLE LOG',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          if (logs.isEmpty)
            const Text(
              'The battle has begun...',
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ...logs.map(
            (log) => Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Text(
                '• $log',
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // MANUAL BATTLE ACTIONS
  // ==========================================

  Future<void> _handleCreatureSelection(
    BattleCreature target,
    bool isEnemy,
  ) async {
    if (_isProcessingAction || _isAutoBattle || !_isPlayerTurn) {
      return;
    }

    if (_pendingSkill != null) {
      if (!_isSkillTargetable(target, isEnemy)) return;

      await _executeSkill(skill: _pendingSkill!, targetId: target.id);
      return;
    }

    if (_selectingTarget && isEnemy && target.isAlive) {
      await _attackTarget(target);
    }
  }

  Future<void> _attackTarget(BattleCreature target) async {
    if (!_isPlayerTurn ||
        !_selectingTarget ||
        !target.isAlive ||
        _isProcessingAction ||
        _isAutoBattle) {
      return;
    }

    final actor = _currentActor;
    if (actor == null) return;

    final updatedBattle = BattleService.attack(
      battle: _battle,
      attackerId: actor.id,
      defenderId: target.id,
    );

    if (identical(updatedBattle, _battle)) return;

    await _completePlayerAction(updatedBattle, attackerId: actor.id);
  }

  Future<void> _executeSkill({
    required BattleSkill skill,
    required String targetId,
  }) async {
    if (!_isPlayerTurn || _isProcessingAction || _isAutoBattle) {
      return;
    }

    final actor = _currentActor;
    if (actor == null) return;

    final availableEssence = widget.gameState.player.essence;

    final canUse = BattleService.canUseSkill(
      battle: _battle,
      attackerId: actor.id,
      targetId: targetId,
      skill: skill,
      availableEssence: availableEssence,
    );

    if (!canUse) {
      _showMessage('Skill tidak dapat digunakan.');

      setState(() {
        _pendingSkill = null;
      });
      return;
    }

    setState(() {
      _isProcessingAction = true;
    });

    try {
      final updatedBattle = BattleService.useSkill(
        battle: _battle,
        attackerId: actor.id,
        targetId: targetId,
        skill: skill,
        availableEssence: availableEssence,
      );

      if (identical(updatedBattle, _battle)) {
        _showMessage('Skill gagal digunakan.');
        return;
      }

      if (skill.essenceCost > 0) {
        final spent = await widget.gameState.spendEssence(skill.essenceCost);

        if (!spent) {
          _showMessage('Essence tidak mencukupi.');
          return;
        }
      }

      if (!mounted) return;

      await _completePlayerAction(
        updatedBattle,
        attackerId: actor.id,
        usedSkill: skill,
        skillTargetId: targetId,
        skillElement: actor.element,
      );
    } catch (error) {
      _showMessage('Terjadi kesalahan saat menggunakan skill.');
    } finally {
      if (mounted) {
        setState(() {
          _isProcessingAction = false;
          _pendingSkill = null;
          _selectingTarget = false;
        });
      }
    }
  }

  Future<void> _defend() async {
    if (!_isPlayerTurn || _isProcessingAction || _isAutoBattle) {
      return;
    }

    final actor = _currentActor;
    if (actor == null) return;

    final updatedBattle = BattleService.defend(
      battle: _battle,
      creatureId: actor.id,
    );

    if (identical(updatedBattle, _battle)) return;

    await _completePlayerAction(updatedBattle);
  }

  // ==========================================
  // BATTLE TURN AUTOMATION
  // ==========================================

  Future<void> _completePlayerAction(
    BattleModel updatedBattle, {
    String? attackerId,
    BattleSkill? usedSkill,
    String? skillTargetId,
    String? skillElement,
  }) async {
    if (!mounted) return;

    setState(() {
      _isProcessingAction = true;
      _selectingTarget = false;
      _pendingSkill = null;
    });

    try {
      await _animateAndAdvanceTurn(
        updatedBattle,
        attackerId: attackerId,
        usedSkill: usedSkill,
        skillTargetId: skillTargetId,
        skillElement: skillElement,
      );

      if (!mounted) return;

      if (widget.isBattleRank && _battle.isFinished) {
        await _settleBattleRankResult();
      }

      if (!widget.isBattleRank) {
        await _processVictoryReward();
      }
      await _runBattleAutomation();
    } finally {
      if (mounted) {
        setState(() {
          _isProcessingAction = false;
        });
      }
    }
  }

  Future<void> _animateAndAdvanceTurn(
    BattleModel updatedBattle, {
    String? attackerId,
    BattleSkill? usedSkill,
    String? skillTargetId,
    String? skillElement,
    bool isBossRaidSpecialAttack = false,
    int bossRaidLifesteal = 0,
  }) async {
    if (!mounted) return;

    // Battle SFX untuk serangan biasa.
    if (attackerId != null && usedSkill == null) {
      final isPlayerAttack = _battle.playerTeam.any(
        (creature) => creature.id == attackerId,
      );

      final isEnemyAttack = _battle.enemyTeam.any(
        (creature) => creature.id == attackerId,
      );

      if (isPlayerAttack) {
        unawaited(widget.audioService.playSfx('audio/sfx/attack.mp3'));
      } else if (isEnemyAttack) {
        unawaited(widget.audioService.playSfx('audio/sfx/enemy_attack.mp3'));
      }
    }

    // Battle SFX untuk penggunaan skill (Signature dan Ultimate).
    if (usedSkill != null) {
      unawaited(widget.audioService.playSfx('audio/sfx/skill.mp3'));
    }

    final previousCreatures = [..._battle.playerTeam, ..._battle.enemyTeam];
    final updatedCreatures = [
      ...updatedBattle.playerTeam,
      ...updatedBattle.enemyTeam,
    ];

    final hasHpChanged = updatedCreatures.any((updated) {
      final previous = previousCreatures.firstWhere(
        (creature) => creature.id == updated.id,
        orElse: () => updated,
      );

      return previous.currentHp != updated.currentHp;
    });

    // Battle SFX untuk skill Heal yang benar-benar memulihkan HP.
    final hasHpRestored =
        usedSkill?.type == SkillType.heal &&
        updatedCreatures.any((updated) {
          final previous = previousCreatures.firstWhere(
            (creature) => creature.id == updated.id,
            orElse: () => updated,
          );

          return updated.currentHp > previous.currentHp;
        });

    if (hasHpRestored) {
      unawaited(widget.audioService.playSfx('audio/sfx/heal.mp3'));
    }

    final nextSkillEffects = <String, _SkillEffectData>{};

    if (usedSkill != null && attackerId != null) {
      final casterIsPlayer = _battle.playerTeam.any(
        (creature) => creature.id == attackerId,
      );

      final caster = [
        ..._battle.playerTeam,
        ..._battle.enemyTeam,
      ].where((creature) => creature.id == attackerId).firstOrNull;

      final playerIds = _battle.playerTeam
          .map((creature) => creature.id)
          .toSet();

      final enemyIds = _battle.enemyTeam.map((creature) => creature.id).toSet();

      final targetIds = <String>{};

      switch (usedSkill.target) {
        case SkillTarget.singleEnemy:
        case SkillTarget.singleAlly:
          if (skillTargetId != null) {
            targetIds.add(skillTargetId);
          }
          break;

        case SkillTarget.allEnemies:
          targetIds.addAll(casterIsPlayer ? enemyIds : playerIds);
          break;

        case SkillTarget.allAllies:
          targetIds.addAll(casterIsPlayer ? playerIds : enemyIds);
          break;

        case SkillTarget.self:
          targetIds.add(attackerId);
          break;
      }

      final element = skillElement ?? caster?.element ?? 'Aether';

      for (final targetId in targetIds) {
        nextSkillEffects[targetId] = _SkillEffectData(
          element: element,
          type: usedSkill.type,
          isUltimate: usedSkill.essenceCost > 0,
          trigger: ++_skillEffectSequence,
        );
      }
    }

    setState(() {
      _activeSkillEffects
        ..clear()
        ..addAll(nextSkillEffects);

      _battle = updatedBattle;
      _animatingAttackerId = attackerId;
      _selectingTarget = false;
      _pendingSkill = null;

      _isBossRaidWarningActive = false;
      _isBossRaidImpactActive = isBossRaidSpecialAttack;
      _lastBossRaidLifesteal = bossRaidLifesteal;
    });

    final animationDuration = isBossRaidSpecialAttack
        ? 2000
        : usedSkill == null
        ? (hasHpChanged
              ? 700
              : attackerId != null
              ? 250
              : 0)
        : (usedSkill.essenceCost > 0 ? 1550 : 1150);

    if (animationDuration > 0) {
      await Future.delayed(Duration(milliseconds: animationDuration));
    }

    if (!mounted) return;

    // Periksa transisi fase boss hanya setelah aksi pemain.
    final isPlayerAction =
        attackerId != null &&
        _battle.playerTeam.any((creature) => creature.id == attackerId);

    if (widget.isBoss && isPlayerAction) {
      final boss = BossData.findByRegion(widget.regionId);

      if (boss != null) {
        final transition = BossPhaseService.checkTransition(
          battle: _battle,
          bossId: boss.id,
        );

        if (transition.transitioned) {
          _battle = transition.battle;

          unawaited(widget.audioService.playSfx('audio/sfx/heal.mp3'));
        }
      }
    }

    setState(() {
      _battle = BattleTurnManager.nextTurn(_battle);
      _animatingAttackerId = null;
      _activeSkillEffects.clear();

      _isBossRaidImpactActive = false;
      _lastBossRaidLifesteal = 0;
    });

    _playDefeatSfxIfNeeded();
  }

  void _playDefeatSfxIfNeeded() {
    if (_battle.status != BattleStatus.defeat || _defeatSfxPlayed) {
      return;
    }

    _defeatSfxPlayed = true;
    unawaited(widget.audioService.playSfx('audio/sfx/defeat.mp3'));
  }

  // VICTORY REWARD PROCESSING
  // ==========================================

  Future<void> _processVictoryReward() async {
    if (_battle.status != BattleStatus.victory ||
        _rewardClaimStarted ||
        _battleReward != null) {
      return;
    }

    _rewardClaimStarted = true;

    // Victory SFX hanya diputar sekali untuk setiap BattleScreen.
    if (!_victorySfxPlayed) {
      _victorySfxPlayed = true;
      unawaited(widget.audioService.playSfx('audio/sfx/victory.mp3'));
    }

    if (mounted) {
      setState(() {
        _rewardError = null;
      });
    }

    bool claimSucceeded = false;

    try {
      if (widget.isBossRaid) {
        final level = widget.raidLevel;

        if (level == null) {
          throw StateError('Boss Raid level tidak ditemukan.');
        }

        final reward = await widget.gameState.claimBossRaidReward(
          battleId: _battleId,
          raidLevel: level,
          creatureIds: _battle.playerTeam
              .map((creature) => creature.id)
              .toList(),
        );

        if (!mounted) return;

        if (reward != null) {
          setState(() {
            _battleReward = BattleReward(
              gold: reward.gold,
              essence: reward.essence,
              exp: reward.creatureExp,
            );
            _rewardError = null;
          });

          claimSucceeded = true;
        } else {
          setState(() {
            _rewardError = 'Boss Raid reward could not be claimed.';
          });
        }
      } else if (widget.isBoss) {
        final reward = await widget.gameState.claimBossReward(
          battleId: _battleId,
          regionId: widget.regionId,
          creatureIds: _battle.playerTeam
              .map((creature) => creature.id)
              .toList(),
        );

        if (!mounted) return;

        if (reward != null) {
          setState(() {
            _battleReward = reward;
            _rewardError = null;
          });

          claimSucceeded = true;
        } else {
          setState(() {
            _rewardError = 'Reward could not be claimed. Please try again.';
          });
        }
      } else {
        if (!_regionProgressRecorded) {
          await widget.gameState.recordRegionNormalWin(
            regionId: widget.regionId,
          );

          // Tandai setelah penyimpanan progress berhasil.
          _regionProgressRecorded = true;
        }

        final reward = await widget.gameState.claimNormalBattleReward(
          battleId: _battleId,
          regionId: widget.regionId,
          creatureIds: _battle.playerTeam
              .map((creature) => creature.id)
              .toList(),
        );

        if (!mounted) return;

        if (reward != null) {
          setState(() {
            _battleReward = reward;
            _rewardError = null;
          });

          claimSucceeded = true;
        } else {
          setState(() {
            _rewardError = 'Reward could not be claimed. Please try again.';
          });
        }
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _rewardError = 'Failed to save battle rewards.';
      });

      _showMessage('Failed to save battle rewards.');
    } finally {
      if (mounted && !claimSucceeded) {
        // Membuka kesempatan mencoba klaim kembali.
        _rewardClaimStarted = false;
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _runBattleAutomation() async {
    if (_isAutomationRunning || !mounted) return;

    _isAutomationRunning = true;

    try {
      while (mounted && !_battle.isFinished) {
        // --------------------------------------
        // ENEMY TURN
        // --------------------------------------

        if (!_isPlayerTurn) {
          await Future.delayed(const Duration(milliseconds: 800));

          if (!mounted || _battle.isFinished) break;

          final actor = _currentActor;

          if (actor == null || !actor.isAlive) break;

          BattleModel updatedBattle = _battle;

          var isBossRaidSpecialAttack = false;
          var bossRaidLifesteal = 0;
          BattleSkill? usedSkill;
          String? skillTargetId;
          String? skillElement;

          if (widget.isBattleRank) {
            final botProfile = widget.battleRankBotProfile;

            if (botProfile == null) {
              throw StateError('Battle Rank bot profile tidak ditemukan.');
            }

            final decision = BattleRankBotAIService.chooseAction(
              battle: _battle,
              actorId: actor.id,
              botTier: botProfile.tier,
              availableEssence: _battleRankBotResource.essence,
            );

            if (decision.type == AutoBattleActionType.attack) {
              updatedBattle = BattleService.attack(
                battle: _battle,
                attackerId: actor.id,
                defenderId: decision.targetId,
              );
            } else {
              final skill = decision.skill;

              if (skill == null) {
                throw StateError('Skill bot tidak ditemukan.');
              }

              final essenceCost = skill.essenceCost;

              final canUse =
                  _battleRankBotResource.canUseSkill(essenceCost) &&
                  BattleService.canUseSkill(
                    battle: _battle,
                    attackerId: actor.id,
                    targetId: decision.targetId,
                    skill: skill,
                    availableEssence: _battleRankBotResource.essence,
                  );

              if (!canUse) {
                updatedBattle = BattleService.attack(
                  battle: _battle,
                  attackerId: actor.id,
                  defenderId: decision.targetId,
                );
              } else {
                updatedBattle = BattleService.useSkill(
                  battle: _battle,
                  attackerId: actor.id,
                  targetId: decision.targetId,
                  skill: skill,
                  availableEssence: _battleRankBotResource.essence,
                );

                if (!identical(updatedBattle, _battle)) {
                  _battleRankBotResource.spendEssence(essenceCost);

                  usedSkill = skill;
                  skillTargetId = decision.targetId;
                  skillElement = actor.element;
                }
              }
            }
          } else if (widget.isBossRaid) {
            // BOSS RAID: THE WORLD DEVOURER
            final nextBossTurn = _bossRaidTurnNumber + 1;

            // Peringatan sebelum Essence Devourer.
            if (_bossRaidBattleService.willUseSpecialAttack(nextBossTurn)) {
              if (!mounted) break;

              setState(() {
                _isBossRaidWarningActive = true;

                _battle = _battle.copyWith(
                  battleLogs: [
                    ..._battle.battleLogs,
                    '[WARNING]',
                    '⚠️ THE WORLD DEVOURER IS CONSUMING ESSENCE!',
                  ],
                );
              });

              await Future.delayed(const Duration(milliseconds: 1500));

              if (!mounted || _battle.isFinished) break;
            }

            final result = _bossRaidBattleService.executeTurn(
              battle: _battle,
              bossTurnNumber: _bossRaidTurnNumber,
            );

            _bossRaidTurnNumber = result.bossTurnNumber;
            updatedBattle = result.battle;

            isBossRaidSpecialAttack = result.isSpecialAttack;
            bossRaidLifesteal = result.lifesteal;
          } else if (widget.isBoss) {
            // REGIONAL BOSS
            final boss = BossData.findByRegion(widget.regionId);

            if (boss == null) {
              throw StateError(
                'Boss tidak ditemukan untuk ${widget.regionId}.',
              );
            }

            final result = _bossAIService.executeTurn(
              battle: _battle,
              boss: boss,
            );

            updatedBattle = result.battle;

            if (result.actionName != 'No Action' &&
                result.actionName != 'No Target') {
              updatedBattle = updatedBattle.copyWith(
                battleLogs: [
                  ...updatedBattle.battleLogs,
                  '${boss.creature.name} used ${result.actionName} '
                      '(${result.phase.name})!',
                ],
              );
            }
          } else {
            // NORMAL ENEMY
            final targets = _battle.livingPlayerTeam;

            if (targets.isEmpty) break;

            // PRIORITIZE ACTIVE TAUNT
            BattleCreature? tauntTarget;

            for (final effect in _battle.statusEffects) {
              if (effect.effectType != BattleEffectType.taunt ||
                  effect.remainingTurns <= 0 ||
                  effect.targetCreatureId != actor.id) {
                continue;
              }

              for (final player in targets) {
                if (player.id == effect.sourceCreatureId && player.isAlive) {
                  tauntTarget = player;
                  break;
                }
              }

              if (tauntTarget != null) break;
            }

            // FALLBACK: LOWEST HP TARGET
            if (tauntTarget == null) {
              targets.sort((a, b) => a.currentHp.compareTo(b.currentHp));
            }

            final target = tauntTarget ?? targets.first;

            updatedBattle = BattleService.attack(
              battle: _battle,
              attackerId: actor.id,
              defenderId: target.id,
            );
          }

          if (identical(updatedBattle, _battle)) break;

          if (!mounted) break;

          await _animateAndAdvanceTurn(
            updatedBattle,
            attackerId: actor.id,
            usedSkill: usedSkill,
            skillTargetId: skillTargetId,
            skillElement: skillElement,
            isBossRaidSpecialAttack: isBossRaidSpecialAttack,
            bossRaidLifesteal: bossRaidLifesteal,
          );

          if (widget.isBattleRank && _battle.isFinished) {
            await _settleBattleRankResult();
          }

          if (!widget.isBattleRank) {
            await _processVictoryReward();
          }

          continue;
        }

        // --------------------------------------
        // PLAYER TURN - MANUAL MODE
        // --------------------------------------

        if (!_isAutoBattle) {
          break;
        }

        final actor = _currentActor;

        if (actor == null || !actor.isAlive) break;

        await Future.delayed(const Duration(milliseconds: 500));

        if (!mounted || _battle.isFinished) break;

        if (!_isAutoBattle || !_isPlayerTurn) {
          continue;
        }

        final currentActor = _currentActor;

        if (currentActor == null || !currentActor.isAlive) {
          break;
        }

        final availableEssence = widget.gameState.player.essence;

        final decision = AutoBattleService.chooseAction(
          battle: _battle,
          actorId: currentActor.id,
          availableEssence: availableEssence,
        );

        if (decision == null) break;

        BattleModel updatedBattle = _battle;

        switch (decision.type) {
          case AutoBattleActionType.attack:
            updatedBattle = BattleService.attack(
              battle: _battle,
              attackerId: decision.actorId,
              defenderId: decision.targetId,
            );
            break;

          case AutoBattleActionType.defend:
            updatedBattle = BattleService.defend(
              battle: _battle,
              creatureId: decision.actorId,
            );
            break;

          case AutoBattleActionType.skill:
            final skill = decision.skill;

            if (skill == null) break;

            updatedBattle = BattleService.useSkill(
              battle: _battle,
              attackerId: decision.actorId,
              targetId: decision.targetId,
              skill: skill,
              availableEssence: availableEssence,
            );

            if (identical(updatedBattle, _battle)) {
              break;
            }

            if (skill.essenceCost > 0) {
              final spent = await widget.gameState.spendEssence(
                skill.essenceCost,
              );

              if (!spent) {
                updatedBattle = _battle;

                if (mounted) {
                  setState(() {
                    _isAutoBattle = false;
                  });

                  _showMessage(
                    'Essence tidak mencukupi. Auto Battle dihentikan.',
                  );
                }
              }
            }
            break;
        }

        if (!mounted || identical(updatedBattle, _battle)) {
          break;
        }

        await _animateAndAdvanceTurn(
          updatedBattle,
          attackerId: decision.type == AutoBattleActionType.defend
              ? null
              : decision.actorId,
          usedSkill: decision.type == AutoBattleActionType.skill
              ? decision.skill
              : null,
          skillTargetId: decision.targetId,
          skillElement: decision.type == AutoBattleActionType.skill
              ? currentActor.element
              : null,
        );

        if (widget.isBattleRank && _battle.isFinished) {
          await _settleBattleRankResult();
        }

        if (!widget.isBattleRank) {
          await _processVictoryReward();
        }
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _isAutoBattle = false;
        });

        _showMessage('Terjadi kesalahan saat Auto Battle.');
      }
    } finally {
      _isAutomationRunning = false;
    }
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: const Color(0xFF100D1B),
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            SizedBox(
              height: 42,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: _leaveBattle,
                  ),
                  _buildAutoBattleControl(),
                  const Spacer(),
                  Text(
                    'ROUND ${_battle.turnNumber}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'ESSENCE ${widget.gameState.player.essence}',
                    style: const TextStyle(
                      color: Colors.deepPurpleAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
            ),

            // ARENA + BATTLE CONTROLS
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height:
                          screenHeight *
                          (widget.isBossRaid
                              ? 0.60
                              : widget.isBoss
                              ? 0.40
                              : 0.34),
                      child: widget.isBossRaid
                          ? SingleChildScrollView(child: _buildBossRaidPanel())
                          : _buildTeamSection(
                              title: 'ENEMY TEAM',
                              creatures: _battle.enemyTeam,
                              isEnemy: true,
                            ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'VS',
                      style: TextStyle(
                        color: Colors.amber,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    SizedBox(
                      height: screenHeight * 0.48,
                      child: _buildTeamSection(
                        title: 'YOUR TEAM',
                        creatures: _battle.playerTeam,
                        isEnemy: false,
                      ),
                    ),

                    const SizedBox(height: 10),

                    _buildTurnOrder(),

                    const SizedBox(height: 12),

                    _buildActionMenu(),

                    const SizedBox(height: 12),

                    _buildBattleLogs(),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkillEffectData {
  final String element;
  final SkillType type;
  final bool isUltimate;
  final int trigger;

  const _SkillEffectData({
    required this.element,
    required this.type,
    required this.isUltimate,
    required this.trigger,
  });
}
