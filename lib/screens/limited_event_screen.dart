
import 'dart:async';

import 'package:flutter/material.dart';

import '../data/limited_event_data.dart';
import '../models/item_model.dart';
import '../models/limited_event_model.dart';
import '../models/limited_summon_result_model.dart';
import '../services/game_state_service.dart';

class LimitedEventScreen extends StatefulWidget {
  final GameStateService gameState;
  final LimitedEvent event;

  const LimitedEventScreen({
    super.key,
    required this.gameState,
    required this.event,
  });

  @override
  State<LimitedEventScreen> createState() => _LimitedEventScreenState();
}

class _LimitedEventScreenState extends State<LimitedEventScreen> {
  Timer? _timer;

  Duration _remaining = Duration.zero;
  bool _isProcessing = false;

  static const Color _background = Color(0xFF100D20);
  static const Color _panel = Color(0xFF211B38);
  static const Color _gold = Color(0xFFFFD166);
  static const Color _purple = Color(0xFF8B5CF6);

  @override
  void initState() {
    super.initState();

    _updateCountdown();

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _updateCountdown(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ==========================================
  // EVENT TIMER
  // ==========================================

  void _updateCountdown() {
    final now = DateTime.now().toUtc();

    final target = now.isBefore(widget.event.startAt.toUtc())
        ? widget.event.startAt.toUtc()
        : widget.event.endAt.toUtc();

    final difference = target.difference(now);

    if (!mounted) return;

    setState(() {
      _remaining =
          difference.isNegative ? Duration.zero : difference;
    });
  }

  bool get _isEventActive {
    return widget.event.isActive(DateTime.now().toUtc());
  }

  bool get _isUpcoming {
    return DateTime.now().toUtc().isBefore(
          widget.event.startAt.toUtc(),
        );
  }

  String _formatDuration(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    return '${days.toString().padLeft(2, '0')}:'
        '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  // ==========================================
  // MESSAGE
  // ==========================================

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError
              ? const Color(0xFF8B3030)
              : const Color(0xFF354D3B),
        ),
      );
  }

  String _errorMessage(Object error) {
    return error.toString().replaceFirst('Bad state: ', '');
  }

  // ==========================================
  // PURCHASE TICKETS
  // ==========================================

  Future<void> _purchaseTickets(int quantity) async {
    if (_isProcessing || !_isEventActive) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      await widget.gameState.purchaseEventTickets(
        widget.event,
        quantity: quantity,
      );

      if (!mounted) return;

      _showMessage(
        '$quantity Special Event Ticket berhasil dibeli!',
      );
    } catch (error) {
      _showMessage(
        _errorMessage(error),
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  // ==========================================
  // LIMITED SUMMON
  // ==========================================

  Future<void> _summon(int quantity) async {
    if (_isProcessing || !_isEventActive) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final result = await widget.gameState.limitedSummon(
        widget.event,
        quantity: quantity,
      );

      if (!mounted) return;

      await _showSummonResult(result);
    } catch (error) {
      _showMessage(
        _errorMessage(error),
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  // ==========================================
  // SUMMON RESULT DIALOG
  // ==========================================

  Future<void> _showSummonResult(
    LimitedSummonResult result,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: _panel,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: _gold.withValues(alpha: 0.5),
            ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 520,
              maxHeight: MediaQuery.sizeOf(context).height * 0.8,
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    color: _gold,
                    size: 36,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'SUMMON RESULTS',
                    style: TextStyle(
                      color: _gold,
                      fontWeight: FontWeight.bold,
                      fontSize: 19,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Flexible(
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 12,
                        alignment: WrapAlignment.center,
                        children: result.creatures.map((creature) {
                          return SizedBox(
                            width: 115,
                            child: Column(
                              children: [
                                Container(
                                  height: 105,
                                  width: 105,
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF302344),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: _gold.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Image.asset(
                                    creature.imagePath,
                                    fit: BoxFit.contain,
                                    errorBuilder: (
                                      context,
                                      error,
                                      stackTrace,
                                    ) {
                                      return const Icon(
                                        Icons.auto_awesome,
                                        color: _gold,
                                        size: 40,
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  creature.name,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  creature.rarity.name.toUpperCase(),
                                  style: const TextStyle(
                                    color: _gold,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    '+${result.tokensGained} Event Token',
                    style: const TextStyle(
                      color: _gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  if (result.essenceGained > 0) ...[
                    const SizedBox(height: 5),
                    Text(
                      '+${result.essenceGained} Essence from duplicates',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: _purple,
                      ),
                      child: const Text('CONTINUE'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // EXCHANGE SHOP
  // ==========================================

  Future<void> _exchangeCreature(String creatureId) async {
    if (_isProcessing || !_isEventActive) return;

    final creature = widget.event.creatures.firstWhere(
      (item) => item.id == creatureId,
    );

    final reward = widget.event.exchangeRewards.firstWhere(
      (item) => item.creatureId == creatureId,
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _panel,
          title: Text(
            'Exchange ${creature.name}?',
            style: const TextStyle(
              color: _gold,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Tukar ${reward.tokenCost} Event Token untuk mendapatkan '
            '${creature.name}?',
            style: const TextStyle(
              color: Colors.white70,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('CANCEL'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: FilledButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: _background,
              ),
              child: const Text('EXCHANGE'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      await widget.gameState.exchangeEventReward(
        widget.event,
        creatureId,
      );

      if (!mounted) return;

      _showMessage(
        '${creature.name} berhasil ditambahkan ke Collection!',
      );
    } catch (error) {
      _showMessage(
        _errorMessage(error),
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  // ==========================================
  // MAIN BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.gameState,
      builder: (context, child) {
        final player = widget.gameState.player;

        final tickets = player.eventTickets;
        final tokens = player.eventTokens[widget.event.id] ?? 0;

        return Scaffold(
          backgroundColor: _background,
          appBar: AppBar(
            backgroundColor: const Color(0xFF171329),
            title: const Text(
              'LIMITED EVENT',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1100,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeroBanner(),

                      const SizedBox(height: 18),

                      _buildCurrencyPanel(
                        gold: player.gold,
                        tickets: tickets,
                        tokens: tokens,
                      ),

                      const SizedBox(height: 24),

                      _buildSectionTitle('PRIMORDIAL BEINGS'),

                      const SizedBox(height: 12),

                      _buildCreatureRoster(),

                      const SizedBox(height: 26),

                      _buildSectionTitle('LIMITED SUMMON'),

                      const SizedBox(height: 12),

                      _buildSummonPanel(tickets),

                      const SizedBox(height: 26),

                      _buildSectionTitle('EXCHANGE SHOP'),

                      const SizedBox(height: 12),

                      _buildExchangeShop(tokens),

                      const SizedBox(height: 20),

                      if (!_isEventActive)
                        Text(
                          _isUpcoming
                              ? 'This event has not started yet. '
                                  'Your tickets and tokens are preserved.'
                              : 'This event has ended. '
                                  'Your tickets and tokens are preserved.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // HERO BANNER
  // ==========================================

  Widget _buildHeroBanner() {
    final statusText = _isEventActive
        ? 'EVENT ENDS IN'
        : _isUpcoming
            ? 'EVENT STARTS IN'
            : 'EVENT ENDED';

    return Container(
      height: 260,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: _gold.withValues(alpha: 0.6),
        ),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF49316C),
            Color(0xFF241936),
            Color(0xFF120F21),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            top: 0,
            bottom: 0,
            width: 300,
            child: Image.asset(
              LimitedEventData.aurelthar.imagePath,
              fit: BoxFit.contain,
              alignment: Alignment.centerRight,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.auto_awesome,
                  color: _gold,
                  size: 100,
                );
              },
            ),
          ),

          Positioned(
            left: 22,
            top: 20,
            bottom: 20,
            right: 165,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'LIMITED EVENT',
                  style: TextStyle(
                    color: _gold,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'ANCIENT GODS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),

                const SizedBox(height: 4),

                const Text(
                  'PRIMORDIAL COVENANT',
                  style: TextStyle(
                    color: _gold,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.3,
                  ),
                ),

                const SizedBox(height: 14),

                Text(
                  statusText,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 9,
                    letterSpacing: 1,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  _isEventActive || _isUpcoming
                      ? _formatDuration(_remaining)
                      : '00:00:00:00',
                  style: const TextStyle(
                    color: _gold,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Awaken the three primordial beings '
                  'who shaped the world.',
                  maxLines: 2,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // CURRENCY PANEL
  // ==========================================

  Widget _buildCurrencyPanel({
    required int gold,
    required int tickets,
    required int tokens,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _purple.withValues(alpha: 0.3),
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceAround,
        spacing: 18,
        runSpacing: 14,
        children: [
          _currencyInfo(
            Icons.monetization_on,
            'GOLD',
            gold,
          ),
          _currencyInfo(
            Icons.confirmation_number,
            'EVENT TICKETS',
            tickets,
          ),
          _currencyInfo(
            Icons.token,
            'EVENT TOKENS',
            tokens,
          ),
        ],
      ),
    );
  }

  Widget _currencyInfo(
    IconData icon,
    String label,
    int amount,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: _gold,
          size: 23,
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              amount.toString(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ==========================================
  // SECTION TITLE
  // ==========================================

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: _gold,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: _gold,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // CREATURE ROSTER
  // ==========================================

  Widget _buildCreatureRoster() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 24) / 3;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _creatureCard(
              LimitedEventData.aurelthar,
              'FEATURED',
              cardWidth,
            ),
            const SizedBox(width: 12),
            _creatureCard(
              LimitedEventData.ignivar,
              'DIVINE',
              cardWidth,
            ),
            const SizedBox(width: 12),
            _creatureCard(
              LimitedEventData.thalassyr,
              'MYTHICAL',
              cardWidth,
            ),
          ],
        );
      },
    );
  }

  Widget _creatureCard(
    Creature creature,
    String subtitle,
    double width,
  ) {
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: _panel,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: creature.id == LimitedEventData.aurelthar.id
                ? _gold.withValues(alpha: 0.6)
                : Colors.white12,
          ),
        ),
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Image.asset(
                creature.imagePath,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.auto_awesome,
                    color: _gold,
                    size: 40,
                  );
                },
              ),
            ),
            const SizedBox(height: 7),
            Text(
              creature.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: const TextStyle(
                color: _gold,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // SUMMON PANEL
  // ==========================================

  Widget _buildSummonPanel(int tickets) {
    final canInteract = _isEventActive && !_isProcessing;
    final ticketCost = widget.event.ticketGoldCost;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _purple.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Each summon grants 1 Event Token and one random creature.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 14),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: canInteract
                    ? () => _purchaseTickets(1)
                    : null,
                icon: const Icon(
                  Icons.add,
                  size: 17,
                ),
                label: Text(
                  'BUY 1 · $ticketCost GOLD',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF514078),
                  foregroundColor: Colors.white,
                ),
              ),

              FilledButton.icon(
                onPressed: canInteract
                    ? () => _purchaseTickets(10)
                    : null,
                icon: const Icon(
                  Icons.add,
                  size: 17,
                ),
                label: Text(
                  'BUY 10 · ${ticketCost * 10} GOLD',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF514078),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: canInteract && tickets >= 1
                      ? () => _summon(1)
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: _purple,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                  ),
                  child: const Text('SUMMON x1'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: canInteract && tickets >= 10
                      ? () => _summon(10)
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF9B6A2A),
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                  ),
                  child: const Text('SUMMON x10'),
                ),
              ),
            ],
          ),

          if (_isProcessing) ...[
            const SizedBox(height: 14),
            const LinearProgressIndicator(
              color: _gold,
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // EXCHANGE SHOP
  // ==========================================

  Widget _buildExchangeShop(int tokens) {
    if (widget.event.exchangeRewards.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _panel,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text(
          'No exchange rewards available.',
          style: TextStyle(
            color: Colors.white70,
          ),
        ),
      );
    }

    return Column(
      children: widget.event.exchangeRewards.map((reward) {
        final creature = widget.event.creatures.firstWhere(
          (item) => item.id == reward.creatureId,
        );

        final canExchange = _isEventActive &&
            !_isProcessing &&
            tokens >= reward.tokenCost;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _panel,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _gold.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 90,
                height: 90,
                child: Image.asset(
                  creature.imagePath,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.auto_awesome,
                      color: _gold,
                      size: 40,
                    );
                  },
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      creature.name.toUpperCase(),
                      style: const TextStyle(
                        color: _gold,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      creature.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 10,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '${reward.tokenCost} Event Tokens',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              FilledButton(
                onPressed: canExchange
                    ? () => _exchangeCreature(creature.id)
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: _gold,
                  foregroundColor: _background,
                ),
                child: const Text('EXCHANGE'),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
