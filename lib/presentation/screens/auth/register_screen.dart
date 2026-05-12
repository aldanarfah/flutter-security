// lib/presentation/screens/auth/register_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_theme.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/common/security_text_field.dart';
import '../../widgets/common/loading_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl   = TextEditingController();
  final _emailCtrl      = TextEditingController();
  final _fullNameCtrl   = TextEditingController();
  final _passwordCtrl   = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  // Validasi password sesuai aturan backend
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password tidak boleh kosong';
    if (value.length < 8) return 'Password minimal 8 karakter';
    if (!value.contains(RegExp(r'[A-Z]'))) return 'Harus ada huruf besar';
    if (!value.contains(RegExp(r'[a-z]'))) return 'Harus ada huruf kecil';
    if (!value.contains(RegExp(r'[0-9]'))) return 'Harus ada angka';
    if (!value.contains(RegExp(r'[@$!%*?&]'))) {
      return 'Harus ada karakter spesial (@\$!%*?&)';
    }
    return null;
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final success = await auth.register(
      username: _usernameCtrl.text.trim(),
      email:    _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      fullName: _fullNameCtrl.text.trim(),
    );

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? 'Registrasi gagal'),
          backgroundColor: AppTheme.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _fullNameCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text('Buat Akun Baru',
                    style: Theme.of(context).textTheme.displayLarge),
                const SizedBox(height: 8),
                Text('Isi data di bawah untuk mendaftar.',
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 32),

                SecurityTextField(
                  controller: _fullNameCtrl,
                  label: 'Nama Lengkap',
                  hint: 'Gunawan Santoso',
                  prefixIcon: Icons.badge_outlined,
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'Nama lengkap tidak boleh kosong' : null,
                ),
                const SizedBox(height: 14),
                SecurityTextField(
                  controller: _usernameCtrl,
                  label: 'Username',
                  hint: 'gunawan_123',
                  prefixIcon: Icons.person_outline,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Username tidak boleh kosong';
                    if (v.length < 3) return 'Username minimal 3 karakter';
                    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(v)) {
                      return 'Hanya huruf, angka, dan underscore';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                SecurityTextField(
                  controller: _emailCtrl,
                  label: 'Email',
                  hint: 'gunawan@example.com',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Email tidak boleh kosong';
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) {
                      return 'Format email tidak valid';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                SecurityTextField(
                  controller: _passwordCtrl,
                  label: 'Password',
                  hint: 'Min 8 karakter',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePass,
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePass
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined),
                    onPressed: () => setState(() => _obscurePass = !_obscurePass),
                  ),
                  validator: _validatePassword,
                ),
                const SizedBox(height: 14),
                SecurityTextField(
                  controller: _confirmPassCtrl,
                  label: 'Konfirmasi Password',
                  hint: 'Ulangi password',
                  prefixIcon: Icons.lock_reset,
                  obscureText: _obscureConfirm,
                  suffixIcon: IconButton(
                    icon: Icon(_obscureConfirm
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined),
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                  validator: (v) => v != _passwordCtrl.text
                      ? 'Password tidak cocok' : null,
                ),
                const SizedBox(height: 16),

                // ── Persyaratan Password ─────────────────────────────────────
                _PasswordRequirements(password: _passwordCtrl.text),
                const SizedBox(height: 28),

                LoadingButton(
                  label: 'Daftar Sekarang',
                  isLoading: auth.isLoading,
                  onPressed: _handleRegister,
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PasswordRequirements extends StatelessWidget {
  final String password;
  const _PasswordRequirements({required this.password});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Persyaratan password:',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700)),
          const SizedBox(height: 8),
          _req('Minimal 8 karakter', password.length >= 8),
          _req('Huruf besar (A-Z)', password.contains(RegExp(r'[A-Z]'))),
          _req('Huruf kecil (a-z)', password.contains(RegExp(r'[a-z]'))),
          _req('Angka (0-9)', password.contains(RegExp(r'[0-9]'))),
          _req('Karakter spesial (@\$!%*?&)',
              password.contains(RegExp(r'[@$!%*?&]'))),
        ],
      ),
    );
  }

  Widget _req(String label, bool met) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(children: [
      Icon(met ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 14,
          color: met ? AppTheme.success : Colors.grey.shade400),
      const SizedBox(width: 6),
      Text(label,
          style: TextStyle(
              fontSize: 12,
              color: met ? AppTheme.success : Colors.grey.shade500)),
    ]),
  );
}
