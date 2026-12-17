
import 'package:flutter/material.dart';

import '../data/enemy_data.dart';
import '../models/battle_creature.dart';
import '../models/battle_model.dart';
import '../services/battle_service.dart';
import '../services/battle_turn_manager.dart';

class BattleScreen extends StatefulWidget {
  final List<BattleCreature> playerTeam;

  const BattleScreen({
    super.key,
    required this.playerTeam,
  });

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen> {
  late BattleModel _battle;
  bool _selectingTarget = false;

  @override
  void initState() {
    super.initState();

    _battle = BattleModel(
      playerTeam: List<BattleCreature>.from(widget.playerTeam),
      enemyTeam: EnemyData.getRandomEnemies(2),
    );

    _battle = BattleTurnManager.startBattle(_battle);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runEnemyTurnIfNeeded();
    });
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

  Widget _buildCreatureCard(
    BattleCreature creature, {
    required bool isEnemy,
  }) {
    final hpPercentage = creature.hpPercentage;
    final elementColor = _elementColor(creature.element);

    final isCurrentActor =
        creature.id == _battle.currentActorId;

    final isTargetable =
        isEnemy && _selectingTarget && creature.isAlive;

    return GestureDetector(
      onTap: isTargetable
          ? () => _attackTarget(creature)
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
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: creature.imagePath.isNotEmpty
                      ? Image.asset(
                          creature.imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _imagePlaceholder(isEnemy);
                          },
                        )
                      : _imagePlaceholder(isEnemy),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                creature.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${creature.element} • ${creature.rarity}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: elementColor,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: hpPercentage,
                  minHeight: 7,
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
              const SizedBox(height: 4),
              Text(
                '${creature.currentHp} / ${creature.maxHp} HP',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 10,
                ),
              ),
              Text(
                'SPD ${creature.speed}',
                style: const TextStyle(
                  color: Color(0xFFFFD166),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (isCurrentActor)
                const Padding(
                  padding: EdgeInsets.only(top: 5),
                  child: Text(
                    'CURRENT TURN',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFFFD166),
                      fontWeight: FontWeight.bold,
                      fontSize: 9,
                    ),
                  ),
                ),
              if (isTargetable)
                const Padding(
                  padding: EdgeInsets.only(top: 5),
                  child: Text(
                    'TAP TO ATTACK',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFFFD166),
                      fontWeight: FontWeight.bold,
                      fontSize: 9,
                    ),
                  ),
                ),
              if (!creature.isAlive)
                const Padding(
                  padding: EdgeInsets.only(top: 5),
                  child: Text(
                    'DEFEATED',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
            ],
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
                  fontSize: 15,
                  letterSpacing: 1,
                ),
              ),
            ),
            Text(
              '${creatures.length} CREATURES',
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 10,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: creatures.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.82,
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
            _selectingTarget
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
          if (_selectingTarget) ...[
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
                    onPressed: null,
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
            const SizedBox(height: 8),
            const Text(
              'Skill will be available in the next update.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white38,
                fontSize: 10,
              ),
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

  Widget _buildBattleResult() {
    final victory = _battle.status == BattleStatus.victory;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: victory
            ? const Color(0xFF285B43)
            : const Color(0xFF71343F),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(
            victory ? Icons.emoji_events : Icons.close,
            size: 42,
            color: const Color(0xFFFFD166),
          ),
          const SizedBox(height: 8),
          Text(
            victory ? 'VICTORY!' : 'DEFEAT!',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            victory
                ? 'You defeated all enemies!'
                : 'Your entire team has been defeated.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('BACK TO HOME'),
          ),
        ],
      ),
    );
  }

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

  Future<void> _attackTarget(BattleCreature target) async {
    if (!_isPlayerTurn || !_selectingTarget || !target.isAlive) {
      return;
    }

    final actor = _currentActor;
    if (actor == null) return;

    final updatedBattle = BattleService.attack(
      battle: _battle,
      attackerId: actor.id,
      defenderId: target.id,
    );

    await _completePlayerAction(updatedBattle);
  }

  Future<void> _defend() async {
    if (!_isPlayerTurn) return;

    final actor = _currentActor;
    if (actor == null) return;

    final updatedBattle = BattleService.defend(
      battle: _battle,
      creatureId: actor.id,
    );

    await _completePlayerAction(updatedBattle);
  }

  Future<void> _completePlayerAction(
    BattleModel updatedBattle,
  ) async {
    if (!mounted) return;

    setState(() {
      _battle = BattleTurnManager.nextTurn(updatedBattle);
      _selectingTarget = false;
    });

    await _runEnemyTurnIfNeeded();
  }

  Future<void> _runEnemyTurnIfNeeded() async {
    while (mounted &&
        !_battle.isFinished &&
        !_isPlayerTurn) {
      await Future.delayed(
        const Duration(milliseconds: 800),
      );

      if (!mounted || _battle.isFinished) return;

      final actor = _currentActor;
      if (actor == null || !actor.isAlive) return;

      final targets = _battle.livingPlayerTeam;
      if (targets.isEmpty) return;

      // AI memilih target dengan HP terendah.
      targets.sort(
        (a, b) => a.currentHp.compareTo(b.currentHp),
      );

      final target = targets.first;

      final updatedBattle = BattleService.attack(
        battle: _battle,
        attackerId: actor.id,
        defenderId: target.id,
      );

      if (!mounted) return;

      setState(() {
        _battle = BattleTurnManager.nextTurn(updatedBattle);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF171329),
      appBar: AppBar(
        backgroundColor: const Color(0xFF171329),
        centerTitle: true,
        title: const Text(
          'BATTLE ARENA',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF49264F),
                      Color(0xFF211B38),
                      Color(0xFF171329),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.shield,
                      color: Color(0xFFFFD166),
                      size: 38,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'FOREST OUTSKIRTS',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ROUND ${_battle.turnNumber}',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _buildTeamSection(
                title: 'YOUR TEAM',
                creatures: _battle.playerTeam,
                isEnemy: false,
              ),
              const SizedBox(height: 22),
              const Row(
                children: [
                  Expanded(child: Divider(color: Colors.white24)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'VS',
                      style: TextStyle(
                        color: Color(0xFFFFD166),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: Colors.white24)),
                ],
              ),
              const SizedBox(height: 22),
              _buildTeamSection(
                title: 'ENEMY TEAM',
                creatures: _battle.enemyTeam,
                isEnemy: true,
              ),
              const SizedBox(height: 20),
              _buildTurnOrder(),
              const SizedBox(height: 20),
              _buildActionMenu(),
              const SizedBox(height: 16),
              _buildBattleLogs(),
              const SizedBox(height: 20),
              if (!_battle.isFinished)
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('RETREAT TO HOME'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(color: Colors.white24),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
