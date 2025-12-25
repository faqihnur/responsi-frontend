# Token Not Found Fix - Debugging Guide

## Problem
Error: "no token found. please login" ketika mencoba create course padahal user sudah login.

## Root Cause
Token tidak tersimpan di SharedPreferences setelah login, atau tersimpan tapi tidak dapat diakses ketika create course.

## Solution Applied

### 1. **Enhanced Logging** 📝
Ditambahkan logging di beberapa tempat untuk tracking token:

```dart
// auth_service.dart - Login method
print('Login successful. Token saved: $savedToken');
print('Login error: $_errorMessage');

// api_service.dart - Token management
print('Token saved successfully: ${token.substring(0, 10)}...');
print('getToken() retrieved: Found/NOT FOUND');
print('Create course - Token check: Found/NOT FOUND');
```

### 2. **Token Persistence Verification**
- Token sekarang di-check setelah login
- Jika null, error message lebih jelas
- Null safety ditingkatkan dengan `.isEmpty` check

### 3. **Better Error Handling**
```dart
if (token == null || token.isEmpty) {
  throw UnauthorizedException('No token found. Please login.');
}
```

## How to Test

### Step 1: Check Console Output
Saat login, lihat console untuk log messages:
```
[✓] Token saved successfully: 1|5BIc8u...
[✓] Login successful. Token saved: 1|5BIc8u...
```

Saat create course:
```
[✓] Create course - Token check: Found
[✓] Creating course with title: REVERSE ENGINEERING
[✓] Create course response status: 201
```

### Step 2: Jika "Token NOT FOUND"
Berarti token tidak tersimpan. Check:

1. **Backend login endpoint returning token?**
   ```bash
   # Test dengan curl/Postman
   POST http://127.0.0.1:8000/api/login
   Body: {"email": "test@test.com", "password": "password"}
   
   # Response harus punya token field:
   {
     "success": true,
     "token": "1|5BIc8uwauZ2dsMcVn838pYJj2KlC3cTeq79kAbEH0c0897c4",
     "user": {...}
   }
   ```

2. **AuthResponse model parsing token correctly?**
   Check: `lib/models/auth_response_model.dart`
   ```dart
   class AuthResponse {
     final bool success;
     final String? token;  // Harus ada field ini
     final User? user;
     final String message;
   }
   ```

3. **SharedPreferences initialized?**
   Check console untuk:
   ```
   ApiService initialized. Base URL: http://127.0.0.1:8000/api
   ```

## Flow Chart

```
Login Screen
    ↓
AuthService.login()
    ↓
ApiService.login() → Calls /api/login → Returns response + token
    ↓
Token saved to SharedPreferences ✓
    ↓
Create Course Screen
    ↓
ApiService.createCourse()
    ↓
getToken() → Reads from SharedPreferences
    ↓
If token found → Send request with Bearer token
If token NOT found → Error "no token found"
```

## Checklist untuk Troubleshooting

- [ ] Backend returning token in login response?
- [ ] AuthResponse parsing token correctly?
- [ ] ApiService initialized before app runs?
- [ ] SharedPreferences working properly?
- [ ] Token not being cleared somewhere?
- [ ] Check console logs untuk exact error

## Console Commands untuk Manual Test

```bash
# Di Flutter console, bisa manual test token:
import 'package:shared_preferences/shared_preferences.dart';
final prefs = await SharedPreferences.getInstance();
final token = prefs.getString('auth_token');
print('Token: $token');
```

## Next Steps

1. Run app
2. Login dengan valid credentials
3. Check console untuk log messages
4. If token found → Try create course
5. If token NOT found → Check backend login response

Hasil debug output akan membantu identify exact problem! 🔍
