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

  bool get _isScpEvent => widget.event.id == LimitedEventData.scpFoundationId;

  bool get _isSoloLevelingEvent =>
      widget.event.id == LimitedEventData.soloLevelingId;

  bool get _isEldenRingEvent => widget.event.id == LimitedEventData.eldenRingId;

  bool get _isEternalDawnEvent =>
      widget.event.id == LimitedEventData.eternalDawnId;

  bool get _isBen10Event => widget.event.id == LimitedEventData.ben10Id;
  bool get _isLeviathansDominionEvent =>
      widget.event.id == LimitedEventData.leviathansDominionId;
  bool get _isEclipseLostSoulsEvent =>
      widget.event.id == LimitedEventData.eclipseLostSoulsId;
  bool get _isRenegadeImmortalEvent =>
      widget.event.id == LimitedEventData.renegadeImmortalId;
  bool get _isBleachEvent => widget.event.id == LimitedEventData.bleachId;
  bool get _isFrierenEvent => widget.event.id == LimitedEventData.frierenId;

  bool get _isOneTimeExchangeEvent =>
      _isEternalDawnEvent ||
      _isEldenRingEvent ||
      _isBen10Event ||
      _isLeviathansDominionEvent ||
      _isEclipseLostSoulsEvent ||
      _isRenegadeImmortalEvent ||
      _isBleachEvent ||
      _isFrierenEvent;

  String get _tokenName {
    if (_isEternalDawnEvent) return 'Primordial Tokens';
    if (_isSoloLevelingEvent) return 'Shadow Tokens';
    if (_isEldenRingEvent) return 'Great Runes';
    if (_isBen10Event) return 'Omnitrix Energy';
    if (_isLeviathansDominionEvent) return 'Leviathan Tokens';
    if (_isEclipseLostSoulsEvent) return 'Eclipse Tokens';
    if (_isRenegadeImmortalEvent) return 'Renegade Tokens';
    if (_isBleachEvent) return 'Bleach Tokens';
    if (_isFrierenEvent) return 'Grimoire Tokens';
    return 'Event Tokens';
  }

  String get _tokenLabel {
    if (_isEternalDawnEvent) return 'PRIMORDIAL TOKENS';
    if (_isSoloLevelingEvent) return 'SHADOW TOKENS';
    if (_isEldenRingEvent) return 'GREAT RUNES';
    if (_isBen10Event) return 'OMNITRIX ENERGY';
    if (_isLeviathansDominionEvent) return 'LEVIATHAN TOKENS';
    if (_isEclipseLostSoulsEvent) return 'ECLIPSE TOKENS';
    if (_isRenegadeImmortalEvent) return 'RENEGADE TOKENS';
    if (_isBleachEvent) return 'BLEACH TOKENS';
    if (_isFrierenEvent) return 'GRIMOIRE TOKENS';
    return 'EVENT TOKENS';
  }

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
      _remaining = difference.isNegative ? Duration.zero : difference;
    });
  }

  bool get _isEventActive {
    return widget.event.isActive(DateTime.now().toUtc());
  }

  bool get _isUpcoming {
    return DateTime.now().toUtc().isBefore(widget.event.startAt.toUtc());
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

  void _showMessage(String message, {bool isError = false}) {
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
      _showMessage(_errorMessage(error), isError: true);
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

  Future<void> _showSummonResult(LimitedSummonResult result) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: _panel,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: _gold.withValues(alpha: 0.5)),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 480,
              maxHeight: MediaQuery.sizeOf(context).height * 0.8,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.token, color: _gold, size: 40),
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
                  const SizedBox(height: 6),
                  Text(
                    '${result.tokenRewards.length} $_tokenName rolls',
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                  const SizedBox(height: 20),

                  if (_isEclipseLostSoulsEvent || _isEternalDawnEvent) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF302344),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _purple.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'ESSENCE GAINED',
                            style: TextStyle(
                              color: Colors.white60,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.3,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '+${result.essenceGained}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 30,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      for (int i = 0; i < result.tokenRewards.length; i++)
                        _tokenRewardCard(i + 1, result.tokenRewards[i]),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF302344),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _gold.withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _tokenLabel,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.3,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '+${result.tokensGained}',
                          style: const TextStyle(
                            color: _gold,
                            fontWeight: FontWeight.w900,
                            fontSize: 30,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                      },
                      style: FilledButton.styleFrom(backgroundColor: _purple),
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

  Widget _tokenRewardCard(int rollNumber, int amount) {
    return Container(
      width: 76,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF302344),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _gold.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Text(
            '#$rollNumber',
            style: const TextStyle(color: Colors.white54, fontSize: 10),
          ),
          const SizedBox(height: 7),
          const Icon(Icons.token, color: _gold, size: 23),
          const SizedBox(height: 5),
          Text(
            '+$amount',
            style: const TextStyle(
              color: _gold,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
        ],
      ),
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
            style: const TextStyle(color: _gold, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Tukar ${reward.tokenCost} $_tokenName untuk mendapatkan '
            '${creature.name}?',
            style: const TextStyle(color: Colors.white70, height: 1.5),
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
      await widget.gameState.exchangeEventReward(widget.event, creatureId);

      if (!mounted) return;

      _showMessage('${creature.name} berhasil ditambahkan ke Collection!');
    } catch (error) {
      _showMessage(_errorMessage(error), isError: true);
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

        final tokens = player.eventTokens[widget.event.id] ?? 0;

        return Scaffold(
          backgroundColor: _background,
          appBar: AppBar(
            backgroundColor: const Color(0xFF171329),
            title: const Text(
              'LIMITED EVENT',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeroBanner(),
                      const SizedBox(height: 18),
                      _buildCurrencyPanel(
                        gold: player.gold,
                        tokens: tokens,
                        essence: player.essence,
                      ),
                      const SizedBox(height: 24),
                      _buildSectionTitle(
                        _isScpEvent
                            ? 'SCP FOUNDATION SUBJECTS'
                            : _isBen10Event
                            ? 'OMNITRIX ALIENS'
                            : _isEternalDawnEvent
                            ? 'ETERNAL BEING'
                            : _isLeviathansDominionEvent
                            ? 'ANCIENT SEA MONSTERS'
                            : _isEclipseLostSoulsEvent
                            ? 'GUARDIANS OF THE LOST SOULS'
                            : _isRenegadeImmortalEvent
                            ? 'RENEGADE IMMORTAL CHARACTERS'
                            : _isBleachEvent
                            ? 'SOUL REAPERS & WARRIORS'
                            : _isFrierenEvent
                            ? 'MAGES OF THE ETERNAL JOURNEY'
                            : 'PRIMORDIAL BEINGS',
                      ),
                      const SizedBox(height: 12),
                      _buildCreatureRoster(),
                      const SizedBox(height: 26),
                      _buildSectionTitle('LIMITED SUMMON'),
                      const SizedBox(height: 12),
                      _buildSummonPanel(player.gold),
                      const SizedBox(height: 26),
                      _buildSectionTitle('EXCHANGE SHOP'),
                      const SizedBox(height: 12),
                      _buildExchangeShop(tokens, player.creatureCollection),
                      const SizedBox(height: 20),
                      if (!_isEventActive)
                        Text(
                          _isUpcoming
                              ? 'This event has not started yet.'
                              : 'This event has ended.',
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

    final featuredCreature = widget.event.creatures.firstWhere(
      (creature) => creature.id == widget.event.featuredCreatureId,
      orElse: () => widget.event.creatures.first,
    );

    final String title;
    final String subtitle;
    final String description;

    if (_isScpEvent) {
      title = 'SCP FOUNDATION';
      subtitle = 'CONTAINMENT BREACH';
      description = 'Five anomalous entities have entered the Aetherion world.';
    } else if (_isSoloLevelingEvent) {
      title = 'SOLO LEVELING';
      subtitle = 'RISE OF THE SHADOW MONARCH';
      description = 'Gather Shadow Tokens and recruit the legendary shadows and Monarchs.';
    } else if (_isEldenRingEvent) {
      title = 'ELDEN RING';
      subtitle = 'THE SHATTERED LANDS';
      description = 'When the Golden Order Falls, a New Age Begins.';
    } else if (_isEternalDawnEvent) {
      title = 'ETERNAL DAWN';
      subtitle = 'THE GODDESS OF THE ETERNAL WIND';
      description =
          'Witness the awakening of Vaelora, the Goddess of '
          'the Eternal Wind. Gather Primordial Tokens to recruit '
          'the Eternal Goddess.';
    } else if (_isBen10Event) {
      title = 'BEN 10';
      subtitle = 'OMNITRIX AWAKENING';
      description =
          'The Omnitrix has awakened. Summon powerful alien heroes and '
          'collect Omnitrix Energy to recruit them!';
    } else if (_isLeviathansDominionEvent) {
      title = 'LEVIATHAN';
      subtitle = 'LEVIATHAN\'S DOMINION';
      description =
          'When ancient terrors rise from the endless deep, '
          'the ocean itself trembles. Collect Leviathan Tokens '
          'and recruit five legendary sea monsters!';
    } else if (_isEclipseLostSoulsEvent) {
      title = 'ECLIPSE';
      subtitle = 'ECLIPSE OF THE LOST SOULS';
      description =
          'When the final bell tolls beneath the eclipsed sky, '
          'gather Essence and rare Eclipse Tokens to recruit '
          'three Celestial guardians of the lost souls.';
    } else if (_isRenegadeImmortalEvent) {
      title = 'RENEGADE IMMORTAL';
      subtitle = 'PATH BEYOND HEAVEN';
      description =
          'Step into the path of cultivation with Wang Lin, Li Muwan, '
          'Situ Nan, and Tuo Sen. Gather Renegade Tokens to recruit '
          'six powerful cultivators!';
    } else if (_isBleachEvent) {
      title = 'BLEACH';
      subtitle = 'SOUL REAPER EMBLEM';
      description =
          'The worlds of Soul Reapers and powerful warriors collide. '
          'Gather Soul Reaper Emblems to recruit Ichigo, Aizen, Yhwach, '
          'Urahara, Rukia, and other legendary characters!';
    } else if (_isFrierenEvent) {
      title = 'FRIEREN';
      subtitle = 'BEYOND THE ETERNAL JOURNEY';
      description =
          'Journey alongside Frieren, Fern, Heiter, and Serie. '
          'Gather Grimoire Tokens and recruit four legendary mages!';
    } else {
      title = 'ANCIENT GODS';
      subtitle = 'PRIMORDIAL COVENANT';
      description = 'Awaken the primordial beings who shaped the world.';
    }

    return Container(
      height: 260,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _gold.withValues(alpha: 0.6)),
        gradient: const LinearGradient(
          colors: [Color(0xFF49316C), Color(0xFF241936), Color(0xFF120F21)],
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
              featuredCreature.imagePath,
              fit: BoxFit.contain,
              alignment: Alignment.centerRight,
              errorBuilder: (context, error, stackTrace) {
                debugPrint(
                  'Event hero artwork failed: ${featuredCreature.imagePath} | $error',
                );
                return const Icon(Icons.auto_awesome, color: _gold, size: 100);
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
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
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
                Text(
                  description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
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
    required int tokens,
    required int essence,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _purple.withValues(alpha: 0.3)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceAround,
        spacing: 18,
        runSpacing: 14,
        children: [
          _currencyInfo(Icons.monetization_on, 'GOLD', gold),
          if (_isEclipseLostSoulsEvent || _isEternalDawnEvent)
            _currencyInfo(Icons.auto_awesome, 'ESSENCE', essence),
          _currencyInfo(Icons.token, _tokenLabel, tokens),
        ],
      ),
    );
  }

  Widget _currencyInfo(IconData icon, String label, int amount) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: _gold, size: 23),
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
    return SizedBox(
      height: 205,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: widget.event.creatures.length,
        separatorBuilder: (context, index) {
          return const SizedBox(width: 12);
        },
        itemBuilder: (context, index) {
          final creature = widget.event.creatures[index];

          final isFeatured = creature.id == widget.event.featuredCreatureId;

          return _creatureCard(
            creature,
            isFeatured ? 'FEATURED' : creature.rarity.name.toUpperCase(),
          );
        },
      ),
    );
  }

  Widget _creatureCard(Creature creature, String subtitle) {
    final isFeatured = subtitle == 'FEATURED';

    return SizedBox(
      width: 145,
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: _panel,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isFeatured ? _gold.withValues(alpha: 0.7) : Colors.white12,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Image.asset(
                creature.imagePath,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.auto_awesome, color: _gold, size: 40);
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
              style: TextStyle(
                color: isFeatured ? _gold : Colors.white60,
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

  Widget _buildSummonPanel(int gold) {
    final canInteract = _isEventActive && !_isProcessing;

    final isEclipse = _isEclipseLostSoulsEvent;
    final isEternalDawn = _isEternalDawnEvent;

    final summonCost = isEternalDawn
        ? LimitedEventData.eternalDawnTicketGoldCost
        : isEclipse
        ? LimitedEventData.eclipseLostSoulsTicketGoldCost
        : _isBen10Event
        ? 2000
        : widget.event.ticketGoldCost;

    final summonQuantity = (isEclipse || isEternalDawn) ? 5 : 10;

    final summonMultiCost = isEternalDawn
        ? LimitedEventData.eternalDawnX5GoldCost
        : summonCost * summonQuantity;

    final canSummonOne = canInteract && gold >= summonCost;
    final canSummonMulti = canInteract && gold >= summonMultiCost;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _purple.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isEclipse
                ? 'Setiap summon memberikan 1–50 Essence secara acak. '
                      'Peluang mendapatkan 1 Eclipse Token adalah 0,5% '
                      'untuk setiap summon. Creature hanya tersedia melalui Exchange.'
                : _isEternalDawnEvent
                ? 'Setiap summon memberikan 1–10 Primordial Essence secara acak. '
                      'Peluang mendapatkan 1 Primordial Token adalah 0,3% '
                      'untuk setiap summon. Vaelora hanya tersedia melalui Exchange.'
                : _isBen10Event
                ? 'Summon untuk mendapatkan 1–10 Omnitrix Energy secara acak.'
                : _isLeviathansDominionEvent
                ? 'Summon untuk mendapatkan 1–10 Leviathan Tokens secara acak.'
                : _isRenegadeImmortalEvent
                ? 'Summon untuk mendapatkan 1–10 Renegade Tokens secara acak. '
                      'All six cultivators are available exclusively through Exchange.'
                : _isBleachEvent
                ? 'Summon untuk mendapatkan 1–10 Soul Reaper Emblems secara acak. '
                      'All seven characters are available exclusively through Exchange.'
                : _isFrierenEvent
                ? 'Summon untuk mendapatkan 1–10 Grimoire Tokens secara acak. '
                      'Frieren, Fern, Heiter, and Serie are available exclusively through Exchange.'
                : 'Summon untuk mendapatkan $_tokenName.',

            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.monetization_on, color: _gold, size: 19),
              const SizedBox(width: 7),
              Text(
                '$summonCost Gold per summon',
                style: const TextStyle(
                  color: _gold,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: canSummonOne ? () => _summon(1) : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: _purple,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'SUMMON x1\n$summonCost GOLD',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: canSummonMulti
                      ? () => _summon(summonQuantity)
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF9B6A2A),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'SUMMON x$summonQuantity\n$summonMultiCost GOLD',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
          if (gold < summonCost) ...[
            const SizedBox(height: 10),
            const Text(
              'Not enough Gold to summon.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.redAccent, fontSize: 11),
            ),
          ],
          if (_isProcessing) ...[
            const SizedBox(height: 14),
            const LinearProgressIndicator(color: _gold),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // EXCHANGE SHOP
  // ==========================================

  Widget _buildExchangeShop(int tokens, Map<String, int> creatureCollection) {
    if (widget.event.exchangeRewards.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _panel,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text(
          'No exchange rewards available.',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    return Column(
      children: widget.event.exchangeRewards.map((reward) {
        final creature = widget.event.creatures.firstWhere(
          (item) => item.id == reward.creatureId,
        );

        final isOneTimeExchange = _isOneTimeExchangeEvent;

        final isOwned = (creatureCollection[creature.id] ?? 0) > 0;

        final canExchange =
            _isEventActive &&
            !_isProcessing &&
            tokens >= reward.tokenCost &&
            !(isOneTimeExchange && isOwned);

        final buttonLabel = isOneTimeExchange && isOwned ? 'OWNED' : 'EXCHANGE';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _panel,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _gold.withValues(alpha: 0.35)),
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
                      '${reward.tokenCost} $_tokenName',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    if (isOneTimeExchange && isOwned) ...[
                      const SizedBox(height: 4),
                      const Text(
                        'Already owned. This reward can only be exchanged once.',
                        style: TextStyle(color: Colors.white54, fontSize: 9),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: canExchange
                    ? () => _exchangeCreature(creature.id)
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: isOwned && isOneTimeExchange
                      ? Colors.grey
                      : _gold,
                  foregroundColor: _background,
                  disabledBackgroundColor: Colors.grey.shade800,
                  disabledForegroundColor: Colors.white54,
                ),
                child: Text(buttonLabel),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
