# 📚 AJARI E-Learning - Flutter API Integration Documentation Index

## 🎯 START HERE

Jika Anda baru pertama kali, mulai dari sini:

1. **[QUICK_START.md](QUICK_START.md)** ⭐ **BACA DULU INI**
   - Setup dalam 5 menit
   - Main features overview
   - Base URL configuration
   - Testing dengan Postman

2. **[SUMMARY.md](SUMMARY.md)** 📋
   - Ringkasan keseluruhan project
   - Checklist integrasi
   - Architecture overview
   - Troubleshooting checklist

---

## 📖 Dokumentasi Lengkap

### Untuk Development
- **[API_INTEGRATION_GUIDE.md](API_INTEGRATION_GUIDE.md)**
  - Detailed API methods reference
  - Authentication flow explanation
  - Token management details
  - Testing guide with Postman
  - Next steps untuk features advanced

- **[INTEGRATION_COMPLETE.md](INTEGRATION_COMPLETE.md)**
  - Complete implementation examples
  - Kode snippets untuk setiap fitur
  - State management explanation
  - Security features detail
  - File-by-file breakdown

### Untuk Contoh Kode
- **[EXAMPLE_API_USAGE.dart](lib/EXAMPLE_API_USAGE.dart)**
  - 10 contoh penggunaan ApiService
  - Login, Register, CRUD courses
  - Error handling patterns
  - Protected routes example
  - Notes untuk best practices

### Untuk Troubleshooting
- **[TROUBLESHOOTING.md](TROUBLESHOOTING.md)**
  - 10 common issues & solutions
  - Debug tips & tricks
  - Checklist debugging
  - Pro tips untuk development

---

## 🗂️ File Structure

```
lib/
├── main.dart
├── services/
│   ├── api_service.dart          ⭐ Main API handler
│   └── auth_service.dart         ⭐ Auth state management
├── models/
│   ├── user_model.dart
│   ├── course_model.dart
│   ├── auth_response_model.dart
│   └── course_response_model.dart
└── screens/
    ├── splash_screen.dart        ✅ Check login status
    ├── login_screen.dart         ✅ API integration
    ├── register_screen.dart      ✅ API integration
    ├── courses_screen.dart       ✅ FutureBuilder + API
    └── create_course_screen.dart ✅ Create with API

Documentation/
├── QUICK_START.md                👈 START HERE
├── SUMMARY.md                    Quick overview
├── API_INTEGRATION_GUIDE.md      Complete guide
├── INTEGRATION_COMPLETE.md       With examples
├── TROUBLESHOOTING.md            Common issues
└── README.md (this file)          Navigation
```

---

## 🚀 Quick Navigation

### Ingin...

**Tahu base URL?**
→ [QUICK_START.md - Base URL section](QUICK_START.md#base-url)

**Lihat cara login?**
→ [INTEGRATION_COMPLETE.md - Login Halaman](INTEGRATION_COMPLETE.md#1-login-halaman)

**Lihat cara list courses?**
→ [INTEGRATION_COMPLETE.md - List Course dengan FutureBuilder](INTEGRATION_COMPLETE.md#3-list-course-dengan-futurebuilder)

**Lihat cara create course?**
→ [INTEGRATION_COMPLETE.md - Create Course dengan API](INTEGRATION_COMPLETE.md#4-create-course-dengan-api)

**Test API dengan Postman?**
→ [API_INTEGRATION_GUIDE.md - Testing API](API_INTEGRATION_GUIDE.md#testing-api)

**Ada error?**
→ [TROUBLESHOOTING.md](TROUBLESHOOTING.md)

**Lihat contoh kode?**
→ [EXAMPLE_API_USAGE.dart](lib/EXAMPLE_API_USAGE.dart)

---

## ✅ Implementation Status

### Authentication ✅
- [x] Login dengan API
- [x] Register dengan API
- [x] Token management
- [x] Protected routes
- [x] Auto logout on 401

### Courses CRUD ✅
- [x] GET /api/courses (public)
- [x] POST /api/courses (protected)
- [x] PUT /api/courses/{id} (protected)
- [x] DELETE /api/courses/{id} (protected)

### UI Integration ✅
- [x] Login screen
- [x] Register screen
- [x] Courses list (FutureBuilder)
- [x] Create course form
- [x] Error handling
- [x] Loading states

### Code Quality ✅
- [x] Clean architecture
- [x] Singleton pattern
- [x] State management
- [x] Type safety
- [x] Error handling

---

## 🔑 Key Technologies

| Technology | Fungsi |
|-----------|--------|
| **http** | HTTP requests ke API |
| **shared_preferences** | Local token storage |
| **provider** | State management |
| **FutureBuilder** | Async UI handling |
| **ChangeNotifier** | Auth state reactive |
| **Laravel Sanctum** | Backend API auth |

---

## 🧪 Testing Checklist

Sebelum demo UTS:

- [ ] `flutter pub get` - install dependencies
- [ ] `flutter run` - app jalan
- [ ] Laravel API running di `http://localhost:8000`
- [ ] Test login dengan email/password valid
- [ ] Test register akun baru
- [ ] Test courses list dari API
- [ ] Test create course (hanya jika login)
- [ ] Test logout
- [ ] Test error handling
- [ ] Test protected routes

---

## 🎯 Demo Flow untuk UTS

```
Splash Screen (2 detik)
    ↓
[Check login status]
    ├─ Sudah login → Home Screen
    └─ Belum login → Onboarding → Login Screen

Login Screen
    ↓
[Input email & password]
    ↓
[API call: POST /api/login]
    ├─ Success → Save token → Home Screen
    └─ Error → Show error message

Home Screen (Protected)
    ├─ Show user greeting
    ├─ Show logout button
    └─ Cannot access tanpa login

Courses Screen
    ↓
[API call: GET /api/courses]
    ├─ Loading → Show spinner
    ├─ Error → Show retry button
    ├─ Success → List courses
    └─ Empty → Show "No courses"

Create Course Flow
    ↓
[Input form: title, description, price]
    ↓
[API call: POST /api/courses]
    ├─ Success → Navigate to courses
    └─ Error → Show error message

Logout Flow
    ↓
[Click logout]
    ↓
[Clear token]
    ↓
[Redirect to login]
    ↓
[Cannot go back to home]
```

---

## 📚 Recommended Reading Order

1. **5 menit** - [QUICK_START.md](QUICK_START.md)
2. **10 menit** - [SUMMARY.md](SUMMARY.md)
3. **15 menit** - [API_INTEGRATION_GUIDE.md](API_INTEGRATION_GUIDE.md)
4. **20 menit** - [INTEGRATION_COMPLETE.md](INTEGRATION_COMPLETE.md)
5. **As needed** - [EXAMPLE_API_USAGE.dart](lib/EXAMPLE_API_USAGE.dart)
6. **If error** - [TROUBLESHOOTING.md](TROUBLESHOOTING.md)

**Total: ~1 hour untuk paham semuanya**

---

## 🔗 API Endpoints Reference

| Method | Endpoint | Auth | Status |
|--------|----------|------|--------|
| POST | /api/login | ❌ | ✅ |
| POST | /api/register | ❌ | ✅ |
| GET | /api/courses | ❌ | ✅ |
| GET | /api/courses/{id} | ❌ | ✅ |
| POST | /api/courses | ✅ | ✅ |
| PUT | /api/courses/{id} | ✅ | ✅ |
| DELETE | /api/courses/{id} | ✅ | ✅ |

---

## 🎓 Architecture Overview

```
User Interface (Screens)
        ↕️
Consumer<AuthService> / FutureBuilder
        ↕️
AuthService (ChangeNotifier) / ApiService
        ↕️
SharedPreferences (Token Storage)
        ↕️
HTTP Requests (ApiService)
        ↕️
Laravel API Backend
```

---

## 💡 Important Notes

1. **Base URL untuk Android Emulator**: `http://10.0.2.2:8000/api`
   - Jangan gunakan localhost atau 127.0.0.1

2. **Token Management**:
   - Otomatis disimpan saat login
   - Otomatis dikirim di header: `Authorization: Bearer {token}`
   - Otomatis dihapus saat logout

3. **Protected Routes**:
   - Check `authService.isLoggedIn` sebelum navigate
   - Jika 401, auto logout & redirect

4. **Error Handling**:
   - Validation error → show form error
   - Network error → show snackbar
   - Server error → show snackbar
   - 401 error → auto logout

5. **Loading States**:
   - Disable button saat loading
   - Show progress indicator
   - FutureBuilder handle otomatis

---

## 🆘 Need Help?

1. **Error saat run?**
   → Check [TROUBLESHOOTING.md](TROUBLESHOOTING.md)

2. **Tidak tahu cara pakai ApiService?**
   → Lihat [EXAMPLE_API_USAGE.dart](lib/EXAMPLE_API_USAGE.dart)

3. **Mau detailed explanation?**
   → Baca [INTEGRATION_COMPLETE.md](INTEGRATION_COMPLETE.md)

4. **Butuh quick reference?**
   → Buka [QUICK_START.md](QUICK_START.md)

---

## 📞 Last Words

✅ **Semua sudah integrate dan siap pakai!**

✅ **Kode sudah clean dan production-ready!**

✅ **Dokumentasi sudah lengkap dan detail!**

✅ **Sudah siap untuk demo UTS!**

---

**Good luck! You're all set! 🚀**

**Need something? Check the docs!**

---

**Dibuat untuk: Kelompok 4 UTS Mobile Web Service**
**Platform: Flutter + Laravel Sanctum**
**Base URL: http://10.0.2.2:8000/api**
