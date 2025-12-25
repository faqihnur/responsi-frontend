# API Connection Fix - December 24, 2025

## Masalah yang Diperbaiki

Aplikasi menunjukkan halaman putih saat startup karena race condition pada inisialisasi service.

### Root Cause
1. **AuthService initialization race condition**: Constructor dipanggil sebelum ApiService siap
2. **No timeout handling**: HTTP requests tidak punya timeout, bisa hang indefinitely
3. **Missing error handling**: SharedPreferences access tanpa proper null checks

## Perbaikan yang Diterapkan

### 1. **main.dart** - Proper Service Initialization
```dart
// Sebelum: Async operation tanpa menunggu
// Sesudah: Proper initialization sequence
- ApiService().init() with await
- AuthService().checkLoginStatus() with await
- Ensures all services ready before running app
```

### 2. **auth_service.dart** - Removed Async from Constructor
```dart
// Sebelum: Constructor calls async _checkLoginStatus()
AuthService() {
  _checkLoginStatus(); // Problem: async operation without await
}

// Sesudah: Constructor is simple
AuthService();

// Initialization called explicitly from main.dart
await authService.checkLoginStatus();
```

### 3. **api_service.dart** - Added Timeout & Error Handling
- Import `dart:async` untuk TimeoutException
- Changed base URL dari `localhost` ke `127.0.0.1` untuk Windows compatibility
- Tambah 10 second timeout ke semua HTTP requests
- Improved logging dengan print statements
- Better error handling untuk isLoggedIn() method

```dart
// Base URL changed for Windows compatibility
static const String _baseUrlDesktop = 'http://127.0.0.1:8000/api';

// Added timeout handling
.timeout(_timeoutDuration, onTimeout: () {
  throw TimeoutException('Request timeout');
})
```

### 4. **splash_screen.dart** - Added Navigation Error Handling
- Wrapped navigation code dengan try-catch
- Default to OnboardingScreen jika terjadi error
- Ensures app doesn't crash if provider not ready

## Konfigurasi Backend

**Backend harus running di:** `http://127.0.0.1:8000`

Jalankan di folder backend:
```bash
php artisan serve
```

Output akan terlihat seperti:
```
INFO  Server running on [http://127.0.0.1:8000].
```

## Menjalankan Aplikasi

1. **Pastikan backend sudah running**
   ```bash
   cd UTS/backend_api
   php artisan serve
   ```

2. **Run Flutter app**
   ```bash
   cd Kelompok_4_Project_UTS/responsi
   flutter run
   ```

3. **Check console logs**
   - "ApiService initialized. Base URL: http://127.0.0.1:8000/api"
   - "isLoggedIn check result: false/true" (depends on saved token)
   - Any connection errors akan terlihat di console

## Troubleshooting

### "Connection refused" error
- ✅ Backend sudah running di port 8000?
- ✅ Cek dengan: http://127.0.0.1:8000 di browser

### "Timeout error"
- ✅ Backend running tapi slow? Increase timeout di `_timeoutDuration`
- ✅ Check backend logs untuk query yang lambat

### Still showing blank screen
- ✅ Check Android Studio console untuk error messages
- ✅ Run `flutter clean` dan `flutter pub get`
- ✅ Verify backend API is accessible

## API Service Status Check

Untuk verify koneksi ke API:
1. Buka browser: `http://127.0.0.1:8000/api/courses`
2. Harus return JSON response (bisa 401 if not authenticated, tapi bukan connection error)
