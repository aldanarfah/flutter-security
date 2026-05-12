// lib/presentation/screens/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_theme.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/common/role_badge.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profile = auth.userProfile;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: RefreshIndicator(
        onRefresh: () => auth.refreshProfile(),
        child: CustomScrollView(
          slivers: [
            // ── AppBar ─────────────────────────────────────────────────────────
            SliverAppBar(
              floating: true,
              backgroundColor: Colors.white,
              elevation: 0,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Selamat datang,',
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
                  Text(profile?.fullName.isNotEmpty == true
                      ? profile!.fullName
                      : auth.username,
                    style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: CircleAvatar(
                    backgroundColor: AppTheme.primary,
                    child: Text(
                      auth.username.isNotEmpty
                          ? auth.username[0].toUpperCase() : '?',
                      style: const TextStyle(color: Colors.white,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Kartu Profil ───────────────────────────────────────────
                    _ProfileCard(auth: auth),
                    const SizedBox(height: 24),

                    // ── Menu berdasarkan Role ──────────────────────────────────
                    Text('Menu', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 14),
                    _MenuGrid(isAdmin: auth.isAdmin, isModerator: auth.isModerator),
                    const SizedBox(height: 24),

                    // ── Info Keamanan ──────────────────────────────────────────
                    _SecurityInfoCard(),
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

// ── Profile Card ───────────────────────────────────────────────────────────────
class _ProfileCard extends StatelessWidget {
  final AuthProvider auth;
  const _ProfileCard({required this.auth});

  @override
  Widget build(BuildContext context) {
    final profile = auth.userProfile;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppTheme.primary.withOpacity(0.12),
                child: Text(
                  auth.username.isNotEmpty ? auth.username[0].toUpperCase() : '?',
                  style: const TextStyle(
                    fontSize: 22, color: AppTheme.primary, fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile?.fullName ?? auth.username,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16)),
                    Text(profile?.email ?? '',
                        style: const TextStyle(
                            color: AppTheme.textGrey, fontSize: 13)),
                    const SizedBox(height: 6),
                    RoleBadge(role: auth.role),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios, size: 16,
                    color: AppTheme.textGrey),
                onPressed: () =>
                    Navigator.pushNamed(context, AppConstants.routeProfile),
              ),
            ]),
            if (profile?.lastLogin != null && profile!.lastLogin != 'N/A') ...[
              const Divider(height: 24),
              Row(children: [
                const Icon(Icons.access_time, size: 14, color: AppTheme.textGrey),
                const SizedBox(width: 6),
                Text('Login terakhir: ${profile.lastLogin}',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textGrey)),
              ]),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Menu Grid ─────────────────────────────────────────────────────────────────
class _MenuGrid extends StatelessWidget {
  final bool isAdmin;
  final bool isModerator;
  const _MenuGrid({required this.isAdmin, required this.isModerator});

  @override
  Widget build(BuildContext context) {
    final menus = [
      _MenuItem(
        icon: Icons.person_outline,
        label: 'Profil Saya',
        color: AppTheme.primary,
        onTap: () => Navigator.pushNamed(context, AppConstants.routeProfile),
      ),
      if (isModerator)
        _MenuItem(
          icon: Icons.dashboard_outlined,
          label: 'Moderator',
          color: AppTheme.accent,
          onTap: () => _showComingSoon(context, 'Moderator Dashboard'),
        ),
      if (isAdmin)
        _MenuItem(
          icon: Icons.admin_panel_settings_outlined,
          label: 'Admin Panel',
          color: AppTheme.warning,
          onTap: () => Navigator.pushNamed(context, AppConstants.routeAdmin),
        ),
      if (isAdmin)
        _MenuItem(
          icon: Icons.receipt_long_outlined,
          label: 'Audit Log',
          color: AppTheme.danger,
          onTap: () => _showComingSoon(context, 'Audit Log'),
        ),
      _MenuItem(
        icon: Icons.logout,
        label: 'Keluar',
        color: Colors.grey,
        onTap: () => _confirmLogout(context),
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.4,
      children: menus.map((m) => _MenuCard(item: m)).toList(),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature — segera hadir!'),
          behavior: SnackBarBehavior.floating),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar?'),
        content: const Text('Anda akan keluar dari sesi ini.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthProvider>().logout();
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _MenuItem({required this.icon, required this.label,
      required this.color, required this.onTap});
}

class _MenuCard extends StatelessWidget {
  final _MenuItem item;
  const _MenuCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: item.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(item.icon, color: item.color, size: 20),
              ),
              Text(item.label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Security Info ─────────────────────────────────────────────────────────────
class _SecurityInfoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryLight],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: [
        const Icon(Icons.verified_user, color: Colors.white, size: 32),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Sesi Aman', style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
            SizedBox(height: 4),
            Text('Token JWT aktif. Refresh otomatis sebelum expired.',
                style: TextStyle(color: Colors.white70, fontSize: 12)),
          ]),
        ),
      ]),
    );
  }
}
