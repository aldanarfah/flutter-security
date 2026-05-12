// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/constants/app_theme.dart';
import 'core/network/api_client.dart';
import 'presentation/screens/admin/admin_screen.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/register_screen.dart';
import 'presentation/screens/auth/splash_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/home/profile_screen.dart';
import 'providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientasi ke portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Status bar style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  // Inisialisasi HTTP client
  ApiClient.instance.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        title: 'SecureApp',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,

        // ── Route Guard ──────────────────────────────────────────────────────
        initialRoute: AppConstants.routeLogin,

        onGenerateRoute: (settings) {
          return MaterialPageRoute(
            settings: settings,
            builder: (context) => _routeGuard(context, settings.name ?? '/'),
          );
        },
      ),
    );
  }

  Widget _routeGuard(BuildContext context, String routeName) {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    switch (routeName) {
      case AppConstants.routeSplash:
        return const SplashScreen();
      case AppConstants.routeLogin:
        return const LoginScreen();
      case AppConstants.routeRegister:
        return const RegisterScreen();
      case AppConstants.routeHome:
        return _guardRoute(auth, const HomeScreen());
      case AppConstants.routeProfile:
        return _guardRoute(auth, const ProfileScreen());
      case AppConstants.routeAdmin:
        // SEBELUMNYA ERROR DI SINI: Sekarang kita kirim 'context' ke fungsinya
        return _guardAdminRoute(context, auth, const AdminScreen());
      default:
        return const LoginScreen();
    }
  }

  // Guard: butuh login
  Widget _guardRoute(AuthProvider auth, Widget screen) {
    if (auth.status == AuthStatus.authenticated) return screen;
    return const LoginScreen();
  }

  // Guard: butuh ROLE_ADMIN
  // SEBELUMNYA ERROR DI SINI: Menambahkan BuildContext context ke parameter
  Widget _guardAdminRoute(BuildContext context, AuthProvider auth, Widget screen) {
    if (auth.status == AuthStatus.authenticated && auth.isAdmin) return screen;
    if (auth.status == AuthStatus.authenticated) {
      return Scaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.block, size: 64, color: AppTheme.danger),
            const SizedBox(height: 16),
            const Text('Akses Ditolak',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Anda tidak memiliki izin untuk mengakses halaman ini.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textGrey)),
            const SizedBox(height: 24),
            ElevatedButton(
              // SEBELUMNYA ERROR DI SINI: Diperbaiki menjadi Navigator.pop(context)
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Kembali'),
            ),
          ]),
        ),
      );
    }
    return const LoginScreen();
  }
}