// lib/presentation/screens/home/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_theme.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/common/role_badge.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profile = auth.userProfile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── Avatar ──────────────────────────────────────────────────────────
            Center(
              child: Stack(children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: AppTheme.primary.withOpacity(0.12),
                  child: Text(
                    auth.username.isNotEmpty
                        ? auth.username[0].toUpperCase() : '?',
                    style: const TextStyle(
                        fontSize: 36, color: AppTheme.primary,
                        fontWeight: FontWeight.w700),
                  ),
                ),
                Positioned(
                  right: 0, bottom: 0,
                  child: Container(
                    width: 24, height: 24,
                    decoration: const BoxDecoration(
                      color: AppTheme.success,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, color: Colors.white, size: 14),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 14),
            Text(profile?.fullName ?? auth.username,
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            RoleBadge(role: auth.role),
            const SizedBox(height: 28),

            // ── Info Card ──────────────────────────────────────────────────────
            Card(
              child: Column(children: [
                _InfoTile(Icons.person_outline, 'Username', auth.username),
                const Divider(height: 1),
                _InfoTile(Icons.email_outlined, 'Email', profile?.email ?? '-'),
                const Divider(height: 1),
                _InfoTile(Icons.badge_outlined, 'Nama Lengkap',
                    profile?.fullName ?? '-'),
                const Divider(height: 1),
                _InfoTile(Icons.shield_outlined, 'Role', profile?.roleDisplay ?? '-'),
                const Divider(height: 1),
                _InfoTile(Icons.access_time, 'Login Terakhir',
                    profile?.lastLogin ?? 'N/A'),
              ]),
            ),
            const SizedBox(height: 20),

            // ── Keamanan Card ──────────────────────────────────────────────────
            Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Keamanan Akun',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                  ),
                  const Divider(height: 1),
                  _InfoTile(Icons.lock_outline, 'Status Akun', 'Aktif & Aman',
                      valueColor: AppTheme.success),
                  const Divider(height: 1),
                  _InfoTile(Icons.token, 'Autentikasi', 'JWT Bearer Token'),
                  const Divider(height: 1),
                  _InfoTile(Icons.storage, 'Penyimpanan Token',
                      'Encrypted Secure Storage'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoTile(this.icon, this.label, this.value, {this.valueColor});

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: AppTheme.primary, size: 20),
    title: Text(label, style: const TextStyle(
        fontSize: 12, color: AppTheme.textGrey)),
    subtitle: Text(value,
        style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: valueColor ?? AppTheme.textDark)),
  );
}
