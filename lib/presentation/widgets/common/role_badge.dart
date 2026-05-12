// lib/presentation/widgets/common/role_badge.dart
import 'package:flutter/material.dart';
import '../../../core/constants/app_theme.dart';

class RoleBadge extends StatelessWidget {
  final String role;
  const RoleBadge({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final config = _badgeConfig(role);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: config.$1.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: config.$1.withOpacity(0.3)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(config.$3, size: 10, color: config.$1),
        const SizedBox(width: 4),
        Text(config.$2, style: TextStyle(
            fontSize: 11, color: config.$1, fontWeight: FontWeight.w700)),
      ]),
    );
  }

  (Color, String, IconData) _badgeConfig(String role) => switch (role) {
    'ROLE_ADMIN'     => (AppTheme.warning, 'Admin', Icons.admin_panel_settings),
    'ROLE_MODERATOR' => (AppTheme.accent, 'Moderator', Icons.shield_outlined),
    _                => (AppTheme.primary, 'User', Icons.person),
  };
}
