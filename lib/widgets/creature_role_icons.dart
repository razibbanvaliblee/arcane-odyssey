import 'package:flutter/material.dart';

import '../models/creature_role.dart';

class CreatureRoleIcons extends StatelessWidget {
  final CreatureRole? primaryRole;
  final CreatureRole? secondaryRole;

  const CreatureRoleIcons({
    super.key,
    required this.primaryRole,
    this.secondaryRole,
  });

  IconData _roleIcon(CreatureRole role) {
    switch (role) {
      case CreatureRole.dps:
        return Icons.flash_on_rounded;
      case CreatureRole.healer:
        return Icons.favorite_rounded;
      case CreatureRole.support:
        return Icons.auto_awesome_rounded;
      case CreatureRole.tank:
        return Icons.shield_rounded;
    }
  }

  Color _roleColor(CreatureRole role) {
    switch (role) {
      case CreatureRole.dps:
        return const Color(0xFFFFB74D);
      case CreatureRole.healer:
        return const Color(0xFFFF6B81);
      case CreatureRole.support:
        return const Color(0xFF80DEEA);
      case CreatureRole.tank:
        return const Color(0xFF64B5F6);
    }
  }

  Widget _buildIcon(CreatureRole role, {required bool isPrimary}) {
    final color = _roleColor(role);

    return Container(
      width: isPrimary ? 29 : 25,
      height: isPrimary ? 29 : 25,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: isPrimary ? 0.82 : 0.68),
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withValues(alpha: isPrimary ? 0.9 : 0.55),
          width: isPrimary ? 1.3 : 1,
        ),
      ),
      child: Icon(
        _roleIcon(role),
        color: color.withValues(alpha: isPrimary ? 1 : 0.72),
        size: isPrimary ? 17 : 14,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (primaryRole == null) {
      return const SizedBox.shrink();
    }

    final showSecondary = secondaryRole != null && secondaryRole != primaryRole;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildIcon(primaryRole!, isPrimary: true),
        if (showSecondary) ...[
          const SizedBox(width: 4),
          _buildIcon(secondaryRole!, isPrimary: false),
        ],
      ],
    );
  }
}
