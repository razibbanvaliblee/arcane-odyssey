import 'package:flutter/material.dart';

class CollaborationBadge {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  const CollaborationBadge({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });
}

class CollaborationBadgeData {
  static const CollaborationBadge ancientGods = CollaborationBadge(
    label: 'ANCIENT GODS',
    backgroundColor: Color(0xFF6B4F19),
    textColor: Color(0xFFFFD166),
  );

  static const CollaborationBadge scpFoundation = CollaborationBadge(
    label: 'SCP FOUNDATION',
    backgroundColor: Color(0xFF263B35),
    textColor: Color(0xFFB9E4C9),
  );

  static const CollaborationBadge eldenRing = CollaborationBadge(
    label: 'ELDEN RING',
    backgroundColor: Color(0xFF8C2635),
    textColor: Color(0xFFFFDCA8),
  );

  static const CollaborationBadge soloLeveling = CollaborationBadge(
    label: 'SOLO LEVELING',
    backgroundColor: Color(0xFF39205C),
    textColor: Color(0xFFD7B8FF),
  );

  static const CollaborationBadge ben10 = CollaborationBadge(
    label: 'BEN 10',
    backgroundColor: Color(0xFF164D27),
    textColor: Color(0xFF7CFF65),
  );

  static const CollaborationBadge eclipseLostSouls = CollaborationBadge(
    label: 'ECLIPSE OF SOULS',
    backgroundColor: Color(0xFF292B49),
    textColor: Color(0xFFC9D4FF),
  );

  static const CollaborationBadge leviathansDominion = CollaborationBadge(
    label: 'LEVIATHAN\'S DOMINION',
    backgroundColor: Color(0xFF103B4A),
    textColor: Color(0xFF72E6E8),
  );
  static const CollaborationBadge renegadeImmortal = CollaborationBadge(
    label: 'RENEGADE IMMORTAL',
    backgroundColor: Color(0xFF54251F),
    textColor: Color(0xFFFFD18A),
  );
  static const CollaborationBadge bleach = CollaborationBadge(
    label: 'BLEACH',
    backgroundColor: Color(0xFF542323),
    textColor: Color(0xFFFFB4B4),
  );
  static const CollaborationBadge frieren = CollaborationBadge(
    label: 'FRIEREN',
    backgroundColor: Color(0xFF254B68),
    textColor: Color(0xFF8BCBFF),
  );
  static const Map<String, CollaborationBadge> badgesByCreatureId = {
    'ancient_gods_001': ancientGods,
    'ancient_gods_002': ancientGods,
    'ancient_gods_003': ancientGods,

    'scp_foundation_001': scpFoundation,
    'scp_foundation_002': scpFoundation,
    'scp_foundation_003': scpFoundation,
    'scp_foundation_004': scpFoundation,
    'scp_foundation_005': scpFoundation,

    'elden_ring_001': eldenRing,
    'elden_ring_002': eldenRing,
    'elden_ring_003': eldenRing,
    'elden_ring_004': eldenRing,
    'elden_ring_005': eldenRing,

    'solo_leveling_001': soloLeveling,
    'solo_leveling_002': soloLeveling,
    'solo_leveling_003': soloLeveling,
    'solo_leveling_004': soloLeveling,
    'solo_leveling_005': soloLeveling,
    'solo_leveling_006': soloLeveling,

    'ben10_001': ben10,
    'ben10_002': ben10,
    'ben10_003': ben10,
    'ben10_004': ben10,
    'ben10_005': ben10,

    'eclipse_lost_souls_001': eclipseLostSouls,
    'eclipse_lost_souls_002': eclipseLostSouls,
    'eclipse_lost_souls_003': eclipseLostSouls,

    'leviathans_dominion_001': leviathansDominion,
    'leviathans_dominion_002': leviathansDominion,
    'leviathans_dominion_003': leviathansDominion,
    'leviathans_dominion_004': leviathansDominion,
    'leviathans_dominion_005': leviathansDominion,

    'renegade_immortal_wang_lin_life_death': renegadeImmortal,
    'renegade_immortal_wang_lin_ancient_god': renegadeImmortal,
    'renegade_immortal_wang_lin_ancient_dao': renegadeImmortal,
    'renegade_immortal_li_muwan': renegadeImmortal,
    'renegade_immortal_situ_nan': renegadeImmortal,
    'renegade_immortal_tuo_sen': renegadeImmortal,

    'bleach_ichigo_bankai_tensa_zangetsu': bleach,
    'bleach_ichigo_mugetsu': bleach,
    'bleach_ichigo_true_bankai_tybw': bleach,
    'bleach_sosuke_aizen': bleach,
    'bleach_yhwach': bleach,
    'bleach_kisuke_urahara': bleach,
    'bleach_rukia_kuchiki': bleach,

    'frieren_001': frieren,
    'frieren_002': frieren,
    'frieren_003': frieren,
    'frieren_004': frieren,
  };

  static CollaborationBadge? getBadge(String creatureId) {
    return badgesByCreatureId[creatureId];
  }
}
