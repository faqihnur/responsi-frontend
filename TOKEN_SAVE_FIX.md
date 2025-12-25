# Token Save Fix - Debug Guide

## Perbaikan yang Dilakukan

### 1. **AuthResponse Parser** ✅
**File**: `lib/models/auth_response_model.dart`
- Sebelum: Cari token di `json['data']['token']`
- Sesudah: Cari di `json['token']` ATAU `json['data']['token']`
- Handle 2 format response dari backend

### 2. **AuthService Login** ✅
**File**: `lib/services/auth_service.dart`
- Sebelum: Set `_isLoggedIn = true` tanpa verify token saved
- Sesudah: 
  - Verify token tersimpan SEBELUM set `_isLoggedIn`
  - Check token.isNotEmpty
  - Hanya set `_isLoggedIn = true` jika token confirmed saved

### 3. **Main.dart Logging** ✅
**File**: `lib/main.dart`
- Added: Print statement untuk track initial login status

---

## Console Output Setelah Fix

Saat login, perhatikan output:

```
[AuthResponse] AuthResponse.fromJson - Token: Found (1|5BIc8u...)
[AuthResponse] AuthResponse.fromJson - User: Test User
[AuthService] Login response - success: true, token: Found
[ApiService] Token saved successfully: 1|5BIc8u...
[ApiService] getToken() retrieved: Found (1|5BIc8u...)
[AuthService] After login - Saved token: Found (1|5BIc8u...)
[AuthService] Login SUCCESS! Token confirmed saved and isLoggedIn set to true
```

---

## Testing Steps

### **Step 1: Restart Flutter App**
```bash
cd D:\KULIAH\MOBILE WEB SERVICE PRAKTIKUM\Kelompok_4_Project_UTS\responsi
flutter run -d windows
```

### **Step 2: Login Test**
1. Masuk ke Login Screen
2. Email: `faqih@gmail.com`
3. Password: `password`
4. Click Login

**Watch console untuk:**
```
[✓] AuthResponse parsing token success
[✓] Login response success
[✓] Token saved
[✓] Login SUCCESS!
```

**Expected:**
- Navigasi ke HomeScreen
- Tidak ada error message

### **Step 3: Create Course**
1. Navigate ke Create Course
2. Input:
   - Title: `Test Course`
   - Description: `Test Description`
   - Price: `100000`
3. Click Create

**Watch console untuk:**
```
[✓] Create course - Token check: Found
[✓] Creating course with title: Test Course
[✓] Create course response status: 201
```

**Expected:**
- Course created
- Navigate ke Courses Screen
- Success message

---

## Troubleshooting

### ❌ "Token NOT FOUND" still appears

**Check these:**

1. **Backend returning token correctly?**
   ```bash
   # Test direct login
   POST http://127.0.0.1:8000/api/login
   Body: {"email": "faqih@gmail.com", "password": "password"}
   
   # Check response format:
   # Should have: "token": "1|..."
   # NOT: "data": {"token": "1|..."}
   ```

2. **Check console output carefully**
   - `AuthResponse.fromJson - Token: Found/NOT FOUND`
   - If NOT FOUND → backend not returning token
   - If Found → check "After login - Saved token"

3. **Check SharedPreferences working**
   - "Token saved successfully" message must appear
   - If not → SharedPreferences error

### ❌ "Email atau password salah"

- Verify backend user exists
- Test with correct credentials
- Check backend login endpoint working (test with Postman/curl)

### ❌ "No token found. Please login." when create course

- Harus login first, pastikan success
- Check `_isLoggedIn` flag set to true
- If token saved tapi `_isLoggedIn` false → check code logic

---

## Debug Commands (Flutter Console)

Di Flutter debug console, ketik:

```dart
// Check token
(await ApiService().getToken()).then((t) => print('Token: $t'))

// Check login status
(await ApiService().isLoggedIn()).then((status) => print('Logged in: $status'))
```

---

## Expected Flow

```
Login Screen
    ↓
User input email + password
    ↓
AuthService.login()
    ↓
ApiService.login() → HTTP POST → Backend
    ↓
Backend returns: {"success": true, "token": "1|...", "user": {...}}
    ↓
AuthResponse.fromJson() → Parse token ✓
    ↓
Token saved to SharedPreferences ✓
    ↓
Verify token retrieved ✓
    ↓
_isLoggedIn = true ✓
    ↓
notifyListeners() → Rebuild widgets
    ↓
Navigate to HomeScreen ✓
    ↓
User bisa create course ✓
    ↓
createCourse() → getToken() → Found! ✓
    ↓
Request sent with Authorization: Bearer [token]
    ↓
Backend creates course ✓
```

---

## Success Indicators ✅

1. Console shows:
   - `AuthResponse.fromJson - Token: Found`
   - `Token saved successfully`
   - `Login SUCCESS!`

2. App behavior:
   - Login → HomeScreen (no error)
   - Create Course → Success (course created)

3. Database:
   - Token persisted in SharedPreferences
   - Can create multiple courses after login

---

**Test sekarang dan report hasil!** 🚀
