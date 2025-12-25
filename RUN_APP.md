# 🚀 RUN APP - Step by Step

## 📋 Prerequisites

Sebelum jalankan app, pastikan sudah punya:

- [x] Flutter installed
- [x] Android Studio atau Xcode
- [x] Android Emulator atau iOS Simulator
- [x] Laravel project dengan API
- [x] Database sudah migrate
- [x] Test user exists

---

## 1️⃣ Setup Laravel Backend

### Step 1: Navigate ke Laravel project
```bash
cd /path/to/your/laravel/project
```

### Step 2: Install dependencies
```bash
composer install
```

### Step 3: Setup .env file
```bash
cp .env.example .env
php artisan key:generate
```

### Step 4: Setup database
```bash
# Create database & run migrations
php artisan migrate

# Seed test data
php artisan db:seed
```

### Step 5: Create test user (jika belum ada)
```bash
php artisan tinker
>>> App\Models\User::create([
  'name' => 'Test User',
  'email' => 'test@example.com',
  'password' => bcrypt('password123'),
]);
>>> exit
```

### Step 6: Start Laravel server
```bash
php artisan serve
# Output: Started Laravel development server: http://127.0.0.1:8000
```

✅ **Backend ready!** Server running di `http://localhost:8000`

---

## 2️⃣ Setup Flutter Project

### Step 1: Navigate ke Flutter project
```bash
cd /path/to/responsi
```

### Step 2: Install dependencies
```bash
flutter pub get
```

✅ **Dependencies installed!**

### Step 3: Verify setup
```bash
flutter doctor
# Semua harus ada ✓
```

---

## 3️⃣ Start Emulator

### Android Emulator
```bash
# List available emulators
emulator -list-avds

# Start emulator (ganti "emulator_name" dengan nama emulator)
emulator -avd emulator_name
# atau gunakan Android Studio: Tools → Device Manager → Play button
```

### iOS Simulator
```bash
# Open iOS Simulator
open -a Simulator
```

✅ **Emulator running!**

---

## 4️⃣ Run Flutter App

### Terminal 1: Start Laravel
```bash
cd /path/to/laravel
php artisan serve
# Keep running
```

### Terminal 2: Start Flutter
```bash
cd /path/to/responsi
flutter run
```

**Output:**
```
Launching lib/main.dart on Android SDK built for x86 in debug mode...
...
I/flutter: Registering service 'flutter/embedding'
...
D/FlutterActivity: FlutterActivity created
...
```

✅ **App running!**

---

## 5️⃣ Test Login

### Splash Screen
- Wait 2-3 seconds
- Should navigate to Onboarding/Login

### Login Screen
1. Input email: `test@example.com`
2. Input password: `password123`
3. Tap "LOGIN"
4. Should show loading indicator
5. Should navigate to Home Screen

✅ **Login successful!**

---

## 6️⃣ Test Courses

### Home Screen
- Should show greeting with username
- Show logout button

### Courses Tab
- Navigate to Courses tab
- Should show loading indicator
- Courses list should load from API
- Tap course to see detail

✅ **Courses loading from API!**

---

## 7️⃣ Test Create Course

### Create Course Screen
1. Click "Create Course" button (or floating action button)
2. Fill form:
   - Title: "My New Course"
   - Description: "This is a test course"
   - Price: "29.99"
3. Click "CREATE COURSE"
4. Should show loading
5. Should show success message
6. Should navigate back to Courses
7. New course should appear in list

✅ **Create course working!**

---

## 8️⃣ Test Logout

### Home Screen
1. Click Logout button
2. Should clear token
3. Should navigate to Login
4. Cannot navigate back to Home

✅ **Logout working!**

---

## 🐛 Troubleshooting

### Error: SocketException - Connection refused
```
→ Check: Is Laravel server running?
→ Fix: php artisan serve
```

### Error: no emulator running
```
→ Check: Is emulator started?
→ Fix: emulator -avd emulator_name
```

### Error: Packages not found
```
→ Fix: flutter pub get
→ Fix: flutter clean && flutter pub get
```

### App stuck on splash screen
```
→ Check: Is Laravel API reachable?
→ Check: Is base URL correct?
→ Fix: See base URL di lib/services/api_service.dart
```

### Courses list not loading
```
→ Check: Does database have courses data?
→ Fix: php artisan db:seed
```

---

## ✅ All Green Checklist

- [ ] Flutter app berjalan tanpa error
- [ ] Splash screen muncul & auto navigate
- [ ] Login works dengan test account
- [ ] Token tersimpan & dikirim
- [ ] Home screen accessible hanya jika login
- [ ] Courses list load dari API
- [ ] Create course works
- [ ] Logout clears token & redirect
- [ ] Error handling works

---

## 🔗 Quick Links

| Component | URL |
|-----------|-----|
| Laravel API | http://localhost:8000 |
| Courses Endpoint | http://localhost:8000/api/courses |
| Flutter Base URL | http://10.0.2.2:8000/api |

---

## 📞 Common Ports

| Service | Port | URL |
|---------|------|-----|
| Laravel | 8000 | http://localhost:8000 |
| MySQL | 3306 | localhost:3306 |
| Emulator | varies | localhost:ports |

---

## 🎯 Demo Ready?

Jika semua checklist ✅, Anda sudah ready untuk demo UTS!

---

## 🆘 Still Having Issues?

1. Check [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
2. Check Laravel logs
3. Check Flutter logs: `flutter logs`
4. Try `flutter clean && flutter run`
5. Restart emulator
6. Restart Laravel server

---

**App running successfully! 🎉**

**Good luck with your demo! 🚀**

---

## Pro Tips

1. **Keep both terminals running** - Laravel + Flutter
2. **Monitor logs** - `flutter logs` untuk debug
3. **Use Postman** - Test API before troubleshoot Flutter
4. **Check network** - Emulator harus bisa akses localhost
5. **Save work** - Commit sebelum demo

---

**Ready to demo? Go ahead! 💪**
