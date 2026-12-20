
import 'package:flutter/material.dart';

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

class BattleScreen extends StatefulWidget {
  final List<BattleCreature> playerTeam;
  final GameStateService gameState;
  final String regionId;
  final bool isBoss;

  const BattleScreen({
    super.key,
    required this.playerTeam,
    required this.gameState,
    this.regionId = 'forest_outskirts',
    this.isBoss = false,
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
  bool _regionProgressRecorded = false;
  bool _selectingTarget = false;
  bool _isProcessingAction = false;
  String? _animatingAttackerId;
  bool _isAutoBattle = false;
  bool _isAutomationRunning = false;

  BattleSkill? _pendingSkill;

  final Map<String, _SkillEffectData> _activeSkillEffects = {};
  int _skillEffectSequence = 0;

  late final String _battleId =
      DateTime.now().microsecondsSinceEpoch.toString();

  @override
  void initState() {
    super.initState();

    final enemyTeam = widget.isBoss
        ? _getBossEnemyTeam()
        : EnemyData.getRandomEnemies(
            2,
            regionId: widget.regionId,
          );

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
      throw StateError(
        'Boss untuk Region ${widget.regionId} tidak ditemukan.',
      );
    }

    return [boss.creature];
  }

  BattleCreature? get _currentActor {
    for (final creature in [
      ..._battle.playerTeam,
      ..._battle.enemyTeam,
    ]) {
      if (creature.id == _battle.currentActorId) {
        return creature;
      }
    }

    return null;
  }

  bool get _isPlayerTurn {
    final actor = _currentActor;
    if (actor == null) return false;

    return _battle.playerTeam.any(
      (creature) => creature.id == actor.id,
    );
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

  bool _isSkillTargetable(
    BattleCreature creature,
    bool isEnemy,
  ) {
    final skill = _pendingSkill;

    if (skill == null || !creature.isAlive) return false;

    switch (skill.target) {
      case SkillTarget.singleEnemy:
        return isEnemy;
      case SkillTarget.singleAlly:
        return !isEnemy;
      default:
        return false;
    }
  }

  
  Widget _buildCreatureCard(
    BattleCreature creature, {
    required bool isEnemy,
  }) {
    final hpPercentage = creature.hpPercentage;
    final elementColor = _elementColor(creature.element);
    final isCurrentActor = creature.id == _battle.currentActorId;

    final isSkillTarget = _isSkillTargetable(creature, isEnemy);
    final isAttackTarget =
        isEnemy && _selectingTarget && creature.isAlive;
    final isTargetable = isSkillTarget || isAttackTarget;

    final skillEffect = _activeSkillEffects[creature.id];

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
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 10,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: double.infinity,
                    color: const Color(0xFF100D1C),
                    child: creature.imagePath.isNotEmpty
                        ? Image.asset(
                            creature.imagePath,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return _imagePlaceholder(isEnemy);
                            },
                          )
                        : _imagePlaceholder(isEnemy),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                creature.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${creature.element} • ${creature.rarity}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: elementColor,
                  fontSize: 9,
                ),
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: hpPercentage,
                  minHeight: 5,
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
              const SizedBox(height: 3),
              Text(
                '${creature.currentHp}/${creature.maxHp} HP • SPD ${creature.speed}',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 8,
                ),
              ),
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
                    fontSize: 9,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  letterSpacing: 1,
                ),
              ),
            ),
            Text(
              '${creatures.where((c) => c.isAlive).length}/${creatures.length} ALIVE',
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 9,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: creatures.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isEnemy ? 1 : 2,
            crossAxisSpacing: 6,
            mainAxisSpacing: 8,
            childAspectRatio: isEnemy ? 0.85 : 0.65,
          ),
          itemBuilder: (context, index) {
            return _buildCreatureCard(
              creatures[index],
              isEnemy: isEnemy,
            );
          },
        ),
      ],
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

              final isCurrent =
                  creature.id == _battle.currentActorId;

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

  String? _getValidationTarget(
    BattleSkill skill,
    BattleCreature actor,
  ) {
    switch (skill.target) {
      case SkillTarget.singleEnemy:
        return _battle.livingEnemyTeam.firstOrNull?.id;

      case SkillTarget.singleAlly:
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

    final skills =
        CreatureSkillData.getSkillsForCreature(actor.id);

    final availableEssence = widget.gameState.player.essence;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF211B38),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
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
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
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

    final cooldown = isUltimate
        ? actor.ultimateCooldown
        : actor.signatureCooldown;

    final enoughEssence =
        availableEssence >= skill.essenceCost;

    final canUse = _canSelectSkill(
      skill,
      actor,
      availableEssence,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF302747),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: canUse
              ? const Color(0xFFFFD166)
              : Colors.white12,
        ),
      ),
      child: ListTile(
        enabled: canUse,
        onTap: canUse
            ? () => _selectSkill(skill, sheetContext)
            : null,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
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
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${isUltimate ? 'ULTIMATE' : 'SIGNATURE'}'
                ' • ${skill.essenceCost} Essence'
                ' • Cooldown: $cooldown',
                style: TextStyle(
                  color: canUse
                      ? const Color(0xFFFFD166)
                      : Colors.white38,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (!enoughEssence)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    'Essence tidak mencukupi',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontSize: 11,
                    ),
                  ),
                ),
              if (cooldown > 0)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    'Skill sedang cooldown',
                    style: TextStyle(
                      color: Colors.orangeAccent,
                      fontSize: 11,
                    ),
                  ),
                ),
            ],
          ),
        ),
        trailing: Icon(
          canUse ? Icons.check_circle : Icons.lock_clock,
          color: canUse
              ? const Color(0xFFFFD166)
              : Colors.white30,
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

    await _executeSkill(
      skill: skill,
      targetId: actor.id,
    );
  }

  // ==========================================
  // AUTO BATTLE CONTROL
  // ==========================================

  Widget _buildAutoBattleControl() {
    if (_battle.isFinished) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 42,
      child: ElevatedButton.icon(
        onPressed: _isProcessingAction
            ? null
            : _toggleAutoBattle,
        icon: Icon(
          _isAutoBattle
              ? Icons.stop_circle
              : Icons.play_circle,
          size: 19,
        ),
        label: Text(
          _isAutoBattle ? 'STOP AUTO BATTLE' : 'AUTO BATTLE',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _isAutoBattle
              ? const Color(0xFFB94A55)
              : const Color(0xFF246B78),
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.white10,
        ),
      ),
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
                  Icon(
                    Icons.auto_awesome,
                    color: Color(0xFFFFD166),
                    size: 30,
                  ),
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
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 10,
                    ),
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
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // BATTLE RESULT
  // ==========================================

  Widget _buildBattleResult() {
    final victory = _battle.status == BattleStatus.victory;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: victory
            ? const Color(0xFF285B43)
            : const Color(0xFF71343F),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: victory
              ? const Color(0xFF66BB6A)
              : const Color(0xFFEF5350),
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
          if (victory) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF171329),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFFFD166),
                ),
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
                            icon: const Icon(
                              Icons.refresh,
                              size: 17,
                            ),
                            label: const Text(
                              'RETRY REWARD',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFFB7791F),
                              foregroundColor: Colors.white,
                              disabledBackgroundColor:
                                  Colors.white10,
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
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.home, size: 17),
              label: const Text(
                'BACK TO HOME',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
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

  Widget _buildRewardItem({
    required IconData icon,
    required String amount,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 10,
        horizontal: 5,
      ),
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
              style: TextStyle(
                color: Colors.white54,
                fontSize: 11,
              ),
            ),
          ...logs.map(
            (log) => Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Text(
                '• $log',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                ),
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
    if (_isProcessingAction ||
        _isAutoBattle ||
        !_isPlayerTurn) {
      return;
    }

    if (_pendingSkill != null) {
      if (!_isSkillTargetable(target, isEnemy)) return;

      await _executeSkill(
        skill: _pendingSkill!,
        targetId: target.id,
      );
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

    await _completePlayerAction(
      updatedBattle,
      attackerId: actor.id,
    );
  }

  Future<void> _executeSkill({
    required BattleSkill skill,
    required String targetId,
  }) async {
    if (!_isPlayerTurn ||
        _isProcessingAction ||
        _isAutoBattle) {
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
        final spent = await widget.gameState.spendEssence(
          skill.essenceCost,
        );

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
    if (!_isPlayerTurn ||
        _isProcessingAction ||
        _isAutoBattle) {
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

      await _processVictoryReward();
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
  }) async {
    if (!mounted) return;

    final previousCreatures = [
      ..._battle.playerTeam,
      ..._battle.enemyTeam,
    ];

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

      final enemyIds = _battle.enemyTeam
          .map((creature) => creature.id)
          .toSet();

      final targetIds = <String>{};

      switch (usedSkill.target) {
        case SkillTarget.singleEnemy:
        case SkillTarget.singleAlly:
          if (skillTargetId != null) {
            targetIds.add(skillTargetId);
          }
          break;

        case SkillTarget.allEnemies:
          targetIds.addAll(
            casterIsPlayer ? enemyIds : playerIds,
          );
          break;

        case SkillTarget.allAllies:
          targetIds.addAll(
            casterIsPlayer ? playerIds : enemyIds,
          );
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
    });

    final animationDuration = usedSkill == null
        ? (hasHpChanged ? 700 : attackerId != null ? 250 : 0)
        : (usedSkill.essenceCost > 0 ? 1550 : 1150);

    if (animationDuration > 0) {
      await Future.delayed(
        Duration(milliseconds: animationDuration),
      );
    }

    if (!mounted) return;

    setState(() {
      _battle = BattleTurnManager.nextTurn(_battle);
      _animatingAttackerId = null;
      _activeSkillEffects.clear();
    });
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

    if (mounted) {
      setState(() {
        _rewardError = null;
      });
    }

    bool claimSucceeded = false;

    try {
      if (widget.isBoss) {
        final reward = await widget.gameState.claimBossReward(
          battleId: _battleId,
          regionId: widget.regionId,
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
            _rewardError =
                'Reward could not be claimed. Please try again.';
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

        final reward =
            await widget.gameState.claimNormalBattleReward(
          battleId: _battleId,
          regionId: widget.regionId,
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
            _rewardError =
                'Reward could not be claimed. Please try again.';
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
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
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
          await Future.delayed(
            const Duration(milliseconds: 800),
          );

          if (!mounted || _battle.isFinished) break;

          final actor = _currentActor;

          if (actor == null || !actor.isAlive) break;

          BattleModel updatedBattle = _battle;

          if (widget.isBoss) {
            final boss = BossData.findByRegion(
              widget.regionId,
            );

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
            final targets = _battle.livingPlayerTeam;

            if (targets.isEmpty) break;

            targets.sort(
              (a, b) => a.currentHp.compareTo(b.currentHp),
            );

            final target = targets.first;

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
          );

          await _processVictoryReward();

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

        await Future.delayed(
          const Duration(milliseconds: 500),
        );

        if (!mounted || _battle.isFinished) break;

        if (!_isAutoBattle || !_isPlayerTurn) {
          continue;
        }

        final currentActor = _currentActor;

        if (currentActor == null || !currentActor.isAlive) {
          break;
        }

        final availableEssence =
            widget.gameState.player.essence;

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

        await _processVictoryReward();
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
    return Scaffold(
      backgroundColor: const Color(0xFF171329),
      appBar: AppBar(
        backgroundColor: const Color(0xFF171329),
        centerTitle: true,
        toolbarHeight: 48,
        title: const Text(
          'BATTLE ARENA',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            fontSize: 16,
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
              child: Column(
                children: [
                  Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF49264F),
                          Color(0xFF211B38),
                          Color(0xFF171329),
                        ],
                      ),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.shield,
                          color: Color(0xFFFFD166),
                          size: 25,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.regionId.toUpperCase().replaceAll(
                                  '_',
                                  ' ',
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'ROUND ${_battle.turnNumber}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.auto_awesome,
                          color: Color(0xFFFFD166),
                          size: 17,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${widget.gameState.player.essence} ESSENCE',
                          style: const TextStyle(
                            color: Color(0xFFFFD166),
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 32,
                          child: Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1D1830),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFF493477),
                              ),
                            ),
                            child: SingleChildScrollView(
                              child: _buildTeamSection(
                                title: 'YOUR TEAM',
                                creatures: _battle.playerTeam,
                                isEnemy: false,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          flex: 25,
                          child: Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1D1830),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFF71343F),
                              ),
                            ),
                            child: Column(
                              children: [
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: _buildTeamSection(
                                      title: widget.isBoss
                                          ? 'BOSS'
                                          : 'ENEMY TEAM',
                                      creatures: _battle.enemyTeam,
                                      isEnemy: true,
                                    ),
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 5),
                                  child: Text(
                                    '⚔ VS ⚔',
                                    style: TextStyle(
                                      color: Color(0xFFFFD166),
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 2,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          flex: 34,
                          child: Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1D1830),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildTurnOrder(),
                                  const SizedBox(height: 9),
                                  _buildAutoBattleControl(),
                                  const SizedBox(height: 9),
                                  _buildActionMenu(),
                                  const SizedBox(height: 9),
                                  _buildBattleLogs(),
                                  const SizedBox(height: 9),
                                  if (!_battle.isFinished)
                                    SizedBox(
                                      height: 40,
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            Navigator.pop(context),
                                        icon: const Icon(
                                          Icons.arrow_back,
                                          size: 16,
                                        ),
                                        label: const Text(
                                          'RETREAT TO HOME',
                                          style: TextStyle(fontSize: 11),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white70,
                                          side: const BorderSide(
                                            color: Colors.white24,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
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