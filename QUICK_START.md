# ⚡ QUICK START - Flutter API Integration

## 🚀 Setup (5 Menit)

### Step 1: Install Dependencies
```bash
flutter pub get
```

Dependencies sudah ada di `pubspec.yaml`:
- `http: ^1.1.0` - HTTP requests
- `shared_preferences: ^2.2.0` - Token storage
- `provider: ^6.0.0` - State management

### Step 2: Jalankan App
```bash
flutter run
```

**Note**: Pastikan Laravel API sudah running di `http://localhost:8000`

---

## 📋 File Structure yang Penting

```
services/
  ├── api_service.dart        ← API calls, token management
  └── auth_service.dart       ← Authentication state (ChangeNotifier)

models/
  ├── user_model.dart         ← Parse user data
  ├── course_model.dart       ← Parse course data
  └── *_response_model.dart   ← Parse API responses

screens/
  ├── login_screen.dart       ← Login dengan API
  ├── register_screen.dart    ← Register dengan API
  ├── courses_screen.dart     ← List courses (FutureBuilder)
  └── create_course_screen.dart ← Create course
```

---

## 🔥 Main Features

### 1️⃣ Login dengan API
**File**: `screens/login_screen.dart`

```dart
final authService = context.read<AuthService>();
final success = await authService.login(email, password);

if (success) {
  Navigator.of(context).pushReplacement(
    MaterialPageRoute(builder: (context) => const HomeScreen()),
  );
}
```

### 2️⃣ Register dengan API
**File**: `screens/register_screen.dart`

```dart
final success = await authService.register(
  name, email, password, passwordConfirm,
);
```

### 3️⃣ List Courses dari API
**File**: `screens/courses_screen.dart`

```dart
FutureBuilder(
  future: _apiService.getCourses(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return CircularProgressIndicator();
    }
    final courses = snapshot.data!.data;
    return ListView.builder(...);
  },
)
```

### 4️⃣ Create Course dengan API
**File**: `screens/create_course_screen.dart`

```dart
final response = await _apiService.createCourse(
  title: title,
  description: description,
  price: price,
);
```

---

## 🔐 Security

- ✅ Token disimpan di `SharedPreferences`
- ✅ Token otomatis dikirim di header: `Authorization: Bearer {token}`
- ✅ Auto logout jika token expired (401)
- ✅ Protected routes (redirect ke login jika belum login)

---

## 🎯 Base URL

**Android Emulator:**
```
http://10.0.2.2:8000/api
```

**Real Device/Emulator Web:**
```
http://192.168.X.X:8000/api  (IP local network)
```

---

## 🧪 Test API Dengan Postman

### Login
```
POST http://localhost:8000/api/login
{
  "email": "test@example.com",
  "password": "password123"
}
```

### Get Courses
```
GET http://localhost:8000/api/courses
```

### Create Course (Protected)
```
POST http://localhost:8000/api/courses
Authorization: Bearer YOUR_TOKEN_HERE
{
  "title": "Flutter Basics",
  "description": "Learn Flutter",
  "price": 29.99
}
```

---

## ✅ Checklist Pre-Demo

- [ ] Laravel API sudah running: `php artisan serve`
- [ ] Database sudah migrasi & seed data
- [ ] Flutter dependencies terinstall: `flutter pub get`
- [ ] Test login dengan valid email/password
- [ ] Test register akun baru
- [ ] Test courses list muncul dengan data dari API
- [ ] Test create course (hanya jika login)
- [ ] Test logout
- [ ] Test tidak bisa masuk home tanpa login
- [ ] Test error handling (invalid email, network error)

---

## 📞 Troubleshooting

### API Connection Error
```
SocketException: Connection refused
```
→ Check: Laravel server running? Base URL correct? Firewall?

### Token Not Working
```
Response: Unauthorized (401)
```
→ Check: Token tersimpan? Header format correct? Token expired?

### Courses List Not Loading
```
FutureBuilder stuck on loading
```
→ Check: API endpoint correct? CORS enabled? Check server logs

### Model Parsing Error
```
NoSuchMethodError
```
→ Check: Response JSON format correct? Match with model fields?

---

## 🎬 Demo Flow untuk UTS

1. **Splash Screen** → Check login status
2. **Login Page** → Input email/password → Call API
3. **Home Screen** → Protected route (auto redirect jika belum login)
4. **Courses Screen** → List dari API dengan FutureBuilder
5. **Create Course** → Form → API call → Kembali ke list
6. **Profile** → Show user data dari login
7. **Logout** → Clear token → Back to login

---

## 📖 Documentation Files

1. **API_INTEGRATION_GUIDE.md** - Dokumentasi lengkap semua API
2. **INTEGRATION_COMPLETE.md** - Detail implementation dengan kode
3. **QUICK_START.md** - File ini, quick reference

---

## 🎓 Tips Coding

- Use `context.read<AuthService>()` untuk read auth state
- Use `Consumer<AuthService>()` untuk rebuild UI saat auth berubah
- Always validate input sebelum API call
- Handle loading state dengan `isLoading` flag
- Show error dengan SnackBar
- Use FutureBuilder untuk async operations

---

**Ready to Demo? Good luck! 🚀**
