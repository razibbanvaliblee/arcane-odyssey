import 'package:flutter/material.dart';

import '../data/limited_creature_data.dart';
import '../data/shop_data.dart';
import '../data/nexus_exchange_data.dart';
import '../data/abyssal_exchange_data.dart';
import '../models/limited_creature_model.dart';
import '../models/shop_package_model.dart';
import '../models/nexus_exchange_model.dart';
import '../models/abyssal_exchange_model.dart';
import '../services/game_state_service.dart';

class ShopScreen extends StatefulWidget {
  final GameStateService gameState;

  const ShopScreen({super.key, required this.gameState});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final Set<String> _processingIds = {};

  static const Color _background = Color(0xFF100D1C);
  static const Color _panel = Color(0xFF211B38);
  static const Color _purple = Color(0xFF8B5CF6);
  static const Color _gold = Color(0xFFFFD166);
  static const Color _nexusColor = Color(0xFF67E8F9);
  static const Color _abyssalColor = Color(0xFF38BDF8);

  Future<void> _claimPackage(ShopPackage package) async {
    if (_processingIds.contains(package.id)) return;

    setState(() => _processingIds.add(package.id));

    try {
      await widget.gameState.claimShopPackage(package);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Berhasil mendapatkan ${package.amount} '
            '${package.rewardType.name.toUpperCase()}!',
          ),
          backgroundColor: const Color(0xFF276749),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengklaim paket: $error'),
          backgroundColor: Colors.red.shade900,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _processingIds.remove(package.id));
      }
    }
  }

  Future<void> _purchaseCreature(LimitedCreature limitedCreature) async {
    final creature = limitedCreature.creature;
    final id = creature.id;

    if (_processingIds.contains(id)) return;

    setState(() => _processingIds.add(id));

    try {
      await widget.gameState.purchaseLimitedCreature(limitedCreature);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${creature.name} berhasil direkrut!'),
          backgroundColor: const Color(0xFF276749),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pembelian gagal: $error'),
          backgroundColor: Colors.red.shade900,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _processingIds.remove(id));
      }
    }
  }

  Future<void> _exchangeNexusCreature(NexusExchangeReward reward) async {
    final creature = reward.creature;
    final processingId = 'nexus_${creature.id}';

    if (_processingIds.contains(processingId)) return;

    setState(() => _processingIds.add(processingId));

    try {
      await widget.gameState.exchangeNexusCreature(reward);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${creature.name} berhasil direkrut!'),
          backgroundColor: const Color(0xFF276749),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Penukaran gagal: $error'),
          backgroundColor: Colors.red.shade900,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _processingIds.remove(processingId));
      }
    }
  }

  Future<void> _exchangeAbyssalCreature(AbyssalExchangeReward reward) async {
    final creature = reward.creature;
    final processingId = 'abyssal_${creature.id}';

    if (_processingIds.contains(processingId)) return;

    setState(() => _processingIds.add(processingId));

    try {
      await widget.gameState.exchangeAbyssalCreature(reward);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${creature.name} berhasil direkrut!'),
          backgroundColor: const Color(0xFF276749),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Penukaran gagal: $error'),
          backgroundColor: Colors.red.shade900,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _processingIds.remove(processingId));
      }
    }
  }

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
  }

  bool _isOwned(String creatureId) {
    return (widget.gameState.player.creatureCollection[creatureId] ?? 0) > 0;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _background,
      child: ListenableBuilder(
        listenable: widget.gameState,
        builder: (context, child) {
          final player = widget.gameState.player;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(
                  player.gold,
                  player.essence,
                  player.nexusTokens,
                  player.abyssalCore,
                ),
                const SizedBox(height: 28),

                _buildSectionTitle(
                  'CURRENCY PACKAGES',
                  'Claim unlimited Gold and Essence packages.',
                  Icons.account_balance_wallet,
                ),
                const SizedBox(height: 16),

                _buildPackageSection(
                  'GOLD PACKAGES',
                  ShopData.goldPackages,
                  Icons.monetization_on,
                  _gold,
                ),
                const SizedBox(height: 22),

                _buildPackageSection(
                  'ESSENCE PACKAGES',
                  ShopData.essencePackages,
                  Icons.auto_awesome,
                  const Color(0xFF60A5FA),
                ),
                const SizedBox(height: 32),

                _buildSectionTitle(
                  'LIMITED CREATURES',
                  'Powerful creatures available exclusively in Arcane Shop.',
                  Icons.stars,
                ),
                const SizedBox(height: 16),

                ...LimitedCreatureData.creatures.map(
                  (limited) => Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: _buildLimitedCreatureCard(limited),
                  ),
                ),

                const SizedBox(height: 32),

                _buildSectionTitle(
                  'NEXUS EXCHANGE',
                  'Exchange your Nexus Tokens for powerful creatures.',
                  Icons.diamond,
                ),
                const SizedBox(height: 16),

                ...NexusExchangeData.rewards.map(
                  (reward) => Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: _buildNexusExchangeCard(reward),
                  ),
                ),

                const SizedBox(height: 32),

                _buildSectionTitle(
                  'ABYSSAL EXCHANGE',
                  'Exchange Abyssal Core for exclusive creatures '
                      'from the Abyssal Kingdom.',
                  Icons.water,
                ),
                const SizedBox(height: 8),

                _buildAbyssalInfo(),
                const SizedBox(height: 16),

                ...AbyssalExchangeData.rewards.map(
                  (reward) => Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: _buildAbyssalExchangeCard(reward),
                  ),
                ),

                const SizedBox(height: 20),

                const Center(
                  child: Text(
                    'May your journey through Aetherion be legendary.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white38,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(int gold, int essence, int nexusTokens, int abyssalCore) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF452477), Color(0xFF211735), Color(0xFF171329)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: _purple.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ARCANE SHOP',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Acquire treasures and recruit extraordinary creatures.',
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildBalance(
                  Icons.monetization_on,
                  'GOLD',
                  _formatNumber(gold),
                  _gold,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildBalance(
                  Icons.auto_awesome,
                  'ESSENCE',
                  _formatNumber(essence),
                  const Color(0xFF60A5FA),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildBalance(
                  Icons.diamond,
                  'NEXUS TOKEN',
                  _formatNumber(nexusTokens),
                  _nexusColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildBalance(
                  Icons.water,
                  'ABYSSAL CORE',
                  _formatNumber(abyssalCore),
                  _abyssalColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalance(
    IconData icon,
    String title,
    String amount,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 9,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  amount,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _gold, size: 25),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.3,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPackageSection(
    String title,
    List<ShopPackage> packages,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 14),
          ...packages.map(
            (package) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildPackageTile(package, icon, color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPackageTile(ShopPackage package, IconData icon, Color color) {
    final isProcessing = _processingIds.contains(package.id);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 27),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  package.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '+${_formatNumber(package.amount)} '
                  '${package.rewardType.name.toUpperCase()}',
                  style: TextStyle(color: color, fontSize: 12),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: isProcessing ? null : () => _claimPackage(package),
            style: FilledButton.styleFrom(
              backgroundColor: color.withValues(alpha: 0.2),
              foregroundColor: color,
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            ),
            child: isProcessing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('CLAIM'),
          ),
        ],
      ),
    );
  }

  Widget _buildLimitedCreatureCard(LimitedCreature limited) {
    final creature = limited.creature;
    final owned = _isOwned(creature.id);
    final processing = _processingIds.contains(creature.id);
    final affordable = widget.gameState.player.gold >= limited.price;

    return Container(
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: owned
              ? Colors.greenAccent.withValues(alpha: 0.5)
              : _purple.withValues(alpha: 0.35),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              SizedBox(
                width: double.infinity,
                height: 165,
                child: ColoredBox(
                  color: const Color(0xFF171329),
                  child: Image.asset(
                    creature.imagePath,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(
                          Icons.broken_image,
                          size: 55,
                          color: Colors.white38,
                        ),
                      );
                    },
                  ),
                ),
              ),
              Positioned(top: 12, left: 12, child: _tag('LIMITED', _purple)),
              Positioned(
                top: 12,
                right: 12,
                child: _tag(
                  creature.rarity.toString().split('.').last.toUpperCase(),
                  _gold,
                ),
              ),
              if (owned)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.55),
                    child: const Center(
                      child: Icon(
                        Icons.check_circle,
                        color: Colors.greenAccent,
                        size: 55,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  creature.name,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${creature.element} Element  •  '
                  'Power ${_formatNumber(creature.power)}',
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
                const SizedBox(height: 10),
                Text(
                  creature.description,
                  style: const TextStyle(
                    color: Colors.white70,
                    height: 1.4,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.monetization_on, color: _gold, size: 23),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        '${_formatNumber(limited.price)} Gold',
                        style: const TextStyle(
                          color: _gold,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    if (owned)
                      const Text(
                        'OWNED',
                        style: TextStyle(
                          color: Colors.greenAccent,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      )
                    else
                      FilledButton(
                        onPressed: processing || !affordable
                            ? null
                            : () => _purchaseCreature(limited),
                        style: FilledButton.styleFrom(
                          backgroundColor: _purple,
                          foregroundColor: Colors.white,
                        ),
                        child: processing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                affordable ? 'PURCHASE' : 'NOT ENOUGH GOLD',
                                style: const TextStyle(fontSize: 11),
                              ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNexusExchangeCard(NexusExchangeReward reward) {
    final creature = reward.creature;
    final owned = _isOwned(creature.id);
    final processingId = 'nexus_${creature.id}';
    final processing = _processingIds.contains(processingId);
    final affordable = widget.gameState.player.nexusTokens >= reward.tokenCost;

    return _buildExchangeCard(
      creature: creature,
      owned: owned,
      processing: processing,
      affordable: affordable,
      label: 'NEXUS EXCLUSIVE',
      currencyName: 'Nexus Token',
      cost: reward.tokenCost,
      color: _nexusColor,
      onExchange: () => _exchangeNexusCreature(reward),
    );
  }

  Widget _buildAbyssalInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _abyssalColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _abyssalColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.water, color: _abyssalColor, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ABYSSAL CORE',
                  style: TextStyle(
                    color: _abyssalColor,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your balance: '
                  '${_formatNumber(widget.gameState.player.abyssalCore)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAbyssalExchangeCard(AbyssalExchangeReward reward) {
    final creature = reward.creature;
    final owned = _isOwned(creature.id);
    final processingId = 'abyssal_${creature.id}';
    final processing = _processingIds.contains(processingId);
    final affordable =
        widget.gameState.player.abyssalCore >= reward.abyssalCoreCost;

    return _buildExchangeCard(
      creature: creature,
      owned: owned,
      processing: processing,
      affordable: affordable,
      label: 'ABYSSAL EXCLUSIVE',
      currencyName: 'Abyssal Core',
      cost: reward.abyssalCoreCost,
      color: _abyssalColor,
      onExchange: () => _exchangeAbyssalCreature(reward),
    );
  }

  Widget _buildExchangeCard({
    required dynamic creature,
    required bool owned,
    required bool processing,
    required bool affordable,
    required String label,
    required String currencyName,
    required int cost,
    required Color color,
    required VoidCallback onExchange,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: owned
              ? Colors.greenAccent.withValues(alpha: 0.5)
              : color.withValues(alpha: 0.4),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              SizedBox(
                width: double.infinity,
                height: 165,
                child: ColoredBox(
                  color: const Color(0xFF171329),
                  child: Image.asset(
                    creature.imagePath,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(
                          Icons.broken_image,
                          size: 55,
                          color: Colors.white38,
                        ),
                      );
                    },
                  ),
                ),
              ),
              Positioned(top: 12, left: 12, child: _tag(label, color)),
              Positioned(
                top: 12,
                right: 12,
                child: _tag(
                  creature.rarity.toString().split('.').last.toUpperCase(),
                  _gold,
                ),
              ),
              if (owned)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.55),
                    child: const Center(
                      child: Icon(
                        Icons.check_circle,
                        color: Colors.greenAccent,
                        size: 55,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  creature.name,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${creature.element} Element • '
                  'Power ${_formatNumber(creature.power)}',
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
                const SizedBox(height: 10),
                Text(
                  creature.description,
                  style: const TextStyle(
                    color: Colors.white70,
                    height: 1.4,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.water, color: color, size: 23),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        '${_formatNumber(cost)} $currencyName',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (owned)
                      const Text(
                        'OWNED',
                        style: TextStyle(
                          color: Colors.greenAccent,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      )
                    else
                      FilledButton(
                        onPressed: processing || !affordable
                            ? null
                            : onExchange,
                        style: FilledButton.styleFrom(
                          backgroundColor: color,
                          foregroundColor: const Color(0xFF101827),
                        ),
                        child: processing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                affordable ? 'EXCHANGE' : 'NOT ENOUGH CORE',
                                style: const TextStyle(fontSize: 11),
                              ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.7)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 10,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
