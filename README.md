# 📱 Flutter Security App — Terintegrasi Spring Boot

Implementasi Flutter yang terhubung ke backend Spring Boot Security,
menerapkan standar keamanan mobile modern.

---

## 📁 Struktur Proyek

```
lib/
├── main.dart                        ← Entry point + routing dengan route guard
├── core/
│   ├── constants/
│   │   ├── app_constants.dart       ← URL, keys, routes, roles
│   │   └── app_theme.dart           ← Material 3 theme
│   ├── network/
│   │   ├── api_client.dart          ← Dio + JWT Interceptor (auto-refresh)
│   │   └── api_exception.dart       ← Error handling terstruktur
│   └── utils/
│       └── secure_storage.dart      ← Encrypted token storage
├── data/
│   ├── models/
│   │   └── auth_model.dart          ← Request/Response DTOs
│   └── services/
│       └── auth_service.dart        ← API calls ke Spring Boot
├── providers/
│   └── auth_provider.dart           ← State management (ChangeNotifier)
└── presentation/
    ├── screens/
    │   ├── auth/
    │   │   ├── splash_screen.dart   ← Auto-check sesi
    │   │   ├── login_screen.dart    ← Form login + animasi
    │   │   └── register_screen.dart ← Form register + validasi realtime
    │   ├── home/
    │   │   ├── home_screen.dart     ← Dashboard dengan menu RBAC
    │   │   └── profile_screen.dart  ← Info profil + status keamanan
    │   └── admin/
    │       └── admin_screen.dart    ← Manajemen user (admin only)
    └── widgets/
        └── common/
            ├── security_text_field.dart ← Input field standar
            ├── loading_button.dart       ← Button dengan loading state
            └── role_badge.dart           ← Badge visual role
```

---

## 🛡️ Fitur Keamanan Mobile

| Fitur | Implementasi |
|---|---|
| **Token Storage** | `flutter_secure_storage` (Android Keystore / iOS Keychain) |
| **Auto-refresh Token** | Dio Interceptor — cek 60 detik sebelum expire |
| **Retry on 401** | Interceptor otomatis retry request dengan token baru |
| **Force Logout on 401** | Callback ke AuthProvider jika refresh juga gagal |
| **Route Guard** | Redirect ke login jika belum autentikasi |
| **Admin Guard** | Redirect ke 403 jika bukan ROLE_ADMIN |
| **HTTPS Enforcement** | `network_security_config.xml` (Android) |
| **Input Validation** | Client-side + server-side (Spring @Valid) |
| **Password Requirements** | Realtime visual indicator saat register |

---

## 🚀 Cara Menjalankan

### 1. Setup Backend
Pastikan Spring Boot berjalan di port 8080.

### 2. Konfigurasi URL
Edit `lib/core/constants/app_constants.dart`:
```dart
// Emulator Android
static const String baseUrl = 'http://10.0.2.2:8080';

// Device fisik (ganti dengan IP komputer)
static const String baseUrl = 'http://192.168.1.100:8080';

// Production
static const String baseUrl = 'https://api.yourdomain.com';
```

### 3. Install Dependencies
```bash
flutter pub get
```

### 4. Jalankan
```bash
flutter run
```

---

## 🔄 Alur Token JWT di Mobile

```
App Start
   │
   ▼
SplashScreen ──► cek SecureStorage
   │                    │
   │ ada token          │ tidak ada
   ▼                    ▼
GET /api/profile    LoginScreen
   │
   │ 200 OK ──────────► HomeScreen
   │
   │ 401 ──► Interceptor refresh token
                │
                │ berhasil ──► retry request ──► HomeScreen
                │
                │ gagal ──► clearAll() ──► LoginScreen
```

---

## ⚙️ Alur Auto-Refresh Token

```
Request dikirim
   │
   ▼
JwtInterceptor.onRequest()
   │
   ├─ Cek token ada? ──► tidak ada → reject
   │
   ├─ Decode JWT, cek expiry
   │
   ├─ Expire dalam 60 detik?
   │    YES → POST /auth/refresh (Dio baru tanpa interceptor)
   │          → simpan token baru ke SecureStorage
   │          → lanjut request dengan token baru
   │
   └─ NO → tambahkan "Authorization: Bearer <token>" → kirim

Response 401?
   │
   ▼
JwtInterceptor.onError()
   │
   ├─ POST /auth/refresh
   │    berhasil → retry request asli
   │    gagal    → clearAll() → onUnauthorized() → redirect login
```

---

## 📡 Mapping API ke Flutter

| Flutter Service | Spring Boot Endpoint |
|---|---|
| `authService.login()` | `POST /api/auth/login` |
| `authService.register()` | `POST /api/auth/register` |
| `authService.logout()` | `POST /api/auth/logout` |
| `authService.getProfile()` | `GET /api/profile` |
| `authService.getAllUsers()` | `GET /api/admin/users` |
| `authService.toggleUserLock()` | `PATCH /api/admin/users/{id}/toggle-lock` |
| Auto via Interceptor | `POST /api/auth/refresh` |
