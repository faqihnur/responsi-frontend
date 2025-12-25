# ⚡ PRE-DEMO CHECKLIST (5 Menit)

## ✅ Code Ready?

- [x] ApiService created dengan singleton pattern
- [x] AuthService created dengan ChangeNotifier
- [x] Models created untuk type safety
- [x] Login screen integrated dengan API
- [x] Register screen integrated dengan API
- [x] Courses screen integrated dengan FutureBuilder
- [x] Create course screen implemented
- [x] Protected routes implemented
- [x] Error handling implemented
- [x] Token management implemented

---

## ✅ Dependencies Ready?

```bash
flutter pub get
```

Check `pubspec.yaml`:
- [x] http: ^1.1.0
- [x] shared_preferences: ^2.2.0
- [x] provider: ^6.0.0

---

## ✅ Backend Ready?

```bash
cd /path/to/laravel
php artisan serve
# Should output: Started Laravel development server: http://127.0.0.1:8000
```

Check:
- [x] Laravel API running on http://localhost:8000
- [x] Database migrated & seeded
- [x] Test user exists for login
- [x] Courses table has data
- [x] CORS configured

---

## ✅ Base URL Correct?

**File**: `lib/services/api_service.dart`

```dart
static const String _baseUrl = 'http://10.0.2.2:8000/api';
```

- [x] For Android Emulator: `http://10.0.2.2:8000/api`
- [x] For iOS Simulator: `http://localhost:8000/api`
- [x] For Real Device: `http://YOUR_IP:8000/api`

---

## ✅ Test Login

1. Open app
2. Should see Splash Screen (2 detik)
3. Should navigate to Onboarding/Login
4. Input valid email & password
5. Click LOGIN
6. Check for:
   - [ ] Loading indicator shows
   - [ ] Token saved to SharedPreferences
   - [ ] Navigate to Home Screen
   - [ ] User name displayed

---

## ✅ Test Courses List

1. On Home Screen
2. Navigate to Courses tab
3. Check for:
   - [ ] Loading indicator shows
   - [ ] Courses load from API
   - [ ] List displays with title, price, instructor
   - [ ] Search/filter works
   - [ ] Tap course navigates to detail

---

## ✅ Test Create Course

1. On Courses Screen
2. Click "Create Course" button
3. Fill form:
   - Title: "Test Course"
   - Description: "Test description"
   - Price: "29.99"
4. Click "CREATE COURSE"
5. Check for:
   - [ ] Loading indicator shows
   - [ ] Success message
   - [ ] Navigate back to Courses
   - [ ] New course appears in list

---

## ✅ Test Logout

1. On Home Screen
2. Click Logout button
3. Check for:
   - [ ] Token cleared
   - [ ] Navigate to Login Screen
   - [ ] Cannot navigate back to Home

---

## ✅ Test Error Handling

### Invalid Login
1. Input wrong email/password
2. Check: Error message shows

### Network Error
1. Stop Laravel server
2. Try login
3. Check: Error message shows

### Unauthorized (401)
1. Modify token in SharedPreferences
2. Try list courses
3. Check: Auto logout & redirect to login

---

## 🚀 Run Commands

**Install dependencies:**
```bash
cd /path/to/responsi
flutter pub get
```

**Run app:**
```bash
flutter run
```

**Run Laravel:**
```bash
cd /path/to/laravel
php artisan serve
```

---

## 📞 Important URLs

| Component | URL |
|-----------|-----|
| Laravel API | http://localhost:8000 |
| API Endpoint | http://localhost:8000/api |
| App Base URL | http://10.0.2.2:8000/api |

---

## 🔑 Test Credentials

```
Email: test@example.com
Password: password123
```

**Create if not exists:**
```bash
php artisan tinker
>>> App\Models\User::create([
  'name' => 'Test User',
  'email' => 'test@example.com',
  'password' => bcrypt('password123'),
]);
```

---

## 📱 Demo Flow (2 Menit)

1. **Start App** (Splash → Login)
2. **Login** (email/password → Home)
3. **Show Home** (greeting, user info)
4. **Go to Courses** (show list from API)
5. **Create Course** (form → success)
6. **Logout** (clear token, back to login)

---

## ⚠️ If Error During Demo

| Error | Fix |
|-------|-----|
| API Connection Error | Check Laravel running |
| Token Issue | Clear app data & login again |
| Courses Empty | Check database has data |
| UI Not Updating | Tap refresh button |
| Model Error | Check API response format |

---

## ✅ Final Checklist

- [ ] App compiles without errors
- [ ] All screens accessible
- [ ] Login works with valid credentials
- [ ] Token saved & sent in requests
- [ ] Courses load from API
- [ ] Create course works
- [ ] Logout clears token
- [ ] Protected routes work
- [ ] Error messages show correctly
- [ ] Loading indicators show

---

**IF ALL CHECKED = READY FOR DEMO! ✅**

Good luck! 🚀
