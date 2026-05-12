// lib/presentation/screens/admin/admin_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_theme.dart';
import '../../../data/services/auth_service.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/common/role_badge.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final AuthService _authService = AuthService.instance;
  List<Map<String, dynamic>> _users = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() { _loading = true; _error = null; });
    try {
      final users = await _authService.getAllUsers();
      setState(() { _users = users; _loading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _toggleLock(String userId, String username) async {
    try {
      await _authService.toggleUserLock(userId);
      await _loadUsers();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status kunci $username diperbarui'),
            backgroundColor: AppTheme.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal: $e'), backgroundColor: AppTheme.danger,
              behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<AuthProvider>().username;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUsers,
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Header ──────────────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryLight],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Manajemen Pengguna',
                    style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 4),
                Text('${_users.length} pengguna terdaftar',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 24,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),

          // ── Daftar User ──────────────────────────────────────────────────────
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? _ErrorView(error: _error!, onRetry: _loadUsers)
                    : RefreshIndicator(
                        onRefresh: _loadUsers,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _users.length,
                          itemBuilder: (context, index) {
                            final user = _users[index];
                            final isSelf = user['username'] == currentUser;
                            return _UserCard(
                              user: user,
                              isSelf: isSelf,
                              onToggleLock: () => _toggleLock(
                                  user['id'], user['username']),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final bool isSelf;
  final VoidCallback onToggleLock;

  const _UserCard({
    required this.user,
    required this.isSelf,
    required this.onToggleLock,
  });

  @override
  Widget build(BuildContext context) {
    final isLocked = !(user['accountNonLocked'] as bool? ?? true);
    final isEnabled = user['enabled'] as bool? ?? true;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: isEnabled
              ? AppTheme.primary.withOpacity(0.1)
              : Colors.grey.shade200,
          child: Text(
            (user['username'] as String? ?? '?')[0].toUpperCase(),
            style: TextStyle(
              color: isEnabled ? AppTheme.primary : Colors.grey,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Row(children: [
          Text(user['username'] ?? '', style: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 15)),
          if (isSelf) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.accent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text('Anda', style: TextStyle(
                  fontSize: 10, color: AppTheme.accent,
                  fontWeight: FontWeight.w700)),
            ),
          ],
        ]),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user['email'] ?? '', style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            Row(children: [
              RoleBadge(role: user['role'] ?? 'ROLE_USER'),
              const SizedBox(width: 6),
              if (isLocked)
                _StatusChip('Terkunci', AppTheme.danger)
              else if (!isEnabled)
                _StatusChip('Nonaktif', Colors.grey)
              else
                _StatusChip('Aktif', AppTheme.success),
            ]),
          ],
        ),
        trailing: isSelf ? null : PopupMenuButton<String>(
          itemBuilder: (_) => [
            PopupMenuItem(
              value: 'lock',
              child: Row(children: [
                Icon(isLocked ? Icons.lock_open : Icons.lock_outline,
                    size: 18, color: isLocked ? AppTheme.success : AppTheme.warning),
                const SizedBox(width: 8),
                Text(isLocked ? 'Buka Kunci' : 'Kunci Akun'),
              ]),
            ),
          ],
          onSelected: (value) {
            if (value == 'lock') onToggleLock();
          },
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusChip(this.label, this.color);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(label, style: TextStyle(
        fontSize: 10, color: color, fontWeight: FontWeight.w600)),
  );
}

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.error_outline, size: 48, color: AppTheme.danger),
      const SizedBox(height: 12),
      Text(error, textAlign: TextAlign.center,
          style: const TextStyle(color: AppTheme.textGrey)),
      const SizedBox(height: 16),
      ElevatedButton(onPressed: onRetry, child: const Text('Coba Lagi')),
    ]),
  );
}
