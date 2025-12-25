# Troubleshooting Guide - API Integration

## 🔴 Common Issues & Solutions

---

## Issue 1: API Connection Error
```
E/flutter: SocketException: Connection refused
E/flutter: Failed to connect to the server
```

### Penyebab:
- Laravel server tidak running
- Base URL salah
- Emulator tidak terhubung dengan host

### Solusi:

**1. Pastikan Laravel Server Running**
```bash
cd /path/to/laravel/project
php artisan serve
# Output: Started Laravel development server: http://127.0.0.1:8000
```

**2. Check Base URL**
Edit `lib/services/api_service.dart`:
```dart
static const String _baseUrl = 'http://10.0.2.2:8000/api';
```

**Untuk Android Emulator**: `http://10.0.2.2:8000/api`
**Untuk iOS Simulator**: `http://localhost:8000/api`
**Untuk Real Device**: `http://YOUR_LOCAL_IP:8000/api`

**3. Check Firewall**
- Pastikan port 8000 tidak diblock firewall
- Try akses dari browser: `http://localhost:8000`

**4. Restart Emulator**
```bash
flutter clean
flutter run
```

---

## Issue 2: Login Return 400 Bad Request
```
Response 400: Bad Request
```

### Penyebab:
- Email atau password tidak dikirim
- Format JSON salah
- Field name salah di backend

### Solusi:

**1. Check Email & Password Input**
```dart
final email = _emailController.text.trim();
final password = _passwordController.text.trim();

print('Email: $email');
print('Password: $password');

if (email.isEmpty || password.isEmpty) {
  showError('Email dan Password tidak boleh kosong');
  return;
}
```

**2. Verify dengan Postman**
```
POST http://localhost:8000/api/login
Headers: Content-Type: application/json
Body: {
  "email": "test@example.com",
  "password": "password123"
}
```

**3. Check Backend Response**
Di backend (Laravel), check route & controller:
```php
Route::post('/login', [AuthController::class, 'login']);
```

---

## Issue 3: Login Return 401 Unauthorized
```
Response 401: Unauthorized
message: "Invalid credentials"
```

### Penyebab:
- Email/password salah
- User belum terdaftar di database
- Password hashing tidak cocok

### Solusi:

**1. Verify User Exists**
Di Laravel database, check apakah user ada:
```bash
php artisan tinker
>>> App\Models\User::all();
```

**2. Create Test User**
```bash
php artisan tinker
>>> App\Models\User::create([
  'name' => 'Test User',
  'email' => 'test@example.com',
  'password' => bcrypt('password123'),
]);
```

**3. Test dengan Benar**
```dart
final email = 'test@example.com';
final password = 'password123';
// Pastikan user ada di database
```

---

## Issue 4: Token Not Being Saved
```
isLoggedIn() always returns false
Courses list showing 401 error
```

### Penyebab:
- SharedPreferences belum di-init
- Token tidak di-save setelah login
- Token key salah

### Solusi:

**1. Initialize SharedPreferences di main.dart**
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiService().init();  // ← PENTING!
  runApp(const MyApp());
}
```

**2. Verify Token Saved**
```dart
// Di login_screen.dart
final success = await authService.login(email, password);
if (success) {
  final token = await ApiService().getToken();
  print('Token saved: $token');  // Check di console
}
```

**3. Check SharedPreferences Key**
Di `api_service.dart`:
```dart
static const String _tokenKey = 'auth_token';
```

---

## Issue 5: FutureBuilder Stuck on Loading
```
FutureBuilder tidak pernah loading selesai
Courses list kosong
```

### Penyebab:
- API call tidak selesai
- Error tidak ditangani
- Server tidak respond

### Solusi:

**1. Add Debug Logging**
```dart
FutureBuilder(
  future: _apiService.getCourses(),
  builder: (context, snapshot) {
    print('ConnectionState: ${snapshot.connectionState}');
    print('HasData: ${snapshot.hasData}');
    print('HasError: ${snapshot.hasError}');
    if (snapshot.hasError) print('Error: ${snapshot.error}');
    
    // ... rest of code
  },
)
```

**2. Test API dengan Postman**
```
GET http://localhost:8000/api/courses
Headers: Accept: application/json
```

**3. Check Server Logs**
```bash
# Di terminal Laravel
php artisan serve
# Look untuk error messages
```

---

## Issue 6: Model Parsing Error
```
NoSuchMethodError: Null check operator used on a null value
FormatException: Unexpected character
```

### Penyebab:
- Response format berbeda dengan expected
- Field null yang tidak di-handle
- JSON structure tidak sesuai

### Solusi:

**1. Verify Response Format**
Di Postman, check response:
```json
{
  "success": true,
  "message": "...",
  "data": { ... }
}
```

**2. Update Model jika Perlu**
```dart
// models/course_model.dart
factory Course.fromJson(Map<String, dynamic> json) {
  return Course(
    id: json['id'] as int,
    title: json['title'] as String? ?? 'Unknown',  // Default value
    description: json['description'] as String? ?? '',
    price: double.tryParse(json['price'].toString()) ?? 0.0,
    userId: json['user_id'] as int? ?? 0,
    userName: json['user']?['name'] as String?,  // Safe navigation
    imageUrl: json['image_url'] as String?,
  );
}
```

**3. Use try-catch saat Parsing**
```dart
try {
  final response = CourseResponse.fromJson(jsonResponse);
  return response;
} catch (e) {
  print('Parsing error: $e');
  return CourseResponse(
    success: false,
    message: 'Error parsing response',
    data: [],
  );
}
```

---

## Issue 7: Token Header Not Sent
```
Response 401 Unauthorized (padahal token ada)
Backend: "Token not provided"
```

### Penyebab:
- Header format salah
- Token tidak di-include
- Token key salah

### Solusi:

**1. Check Header Format**
Di `api_service.dart`:
```dart
headers: {
  'Authorization': 'Bearer $token',  // ← Format: "Bearer {token}"
  'Content-Type': 'application/json',
  'Accept': 'application/json',
}
```

**2. Verify Token Sent**
```dart
final token = await getToken();
print('Token: $token');

// Or add logging di headers
final headers = {
  'Authorization': 'Bearer $token',
};
print('Headers: $headers');
```

**3. Check Backend Expects Bearer**
Di Laravel middleware:
```php
// app/Http/Middleware/Authenticate.php
protected function authenticate($request)
{
    if ($this->auth->guard($guard)->check()) {
        return $this->auth->shouldUse($guard);
    }

    throw new AuthenticationException(
        'Unauthenticated.',
        [$guard]
    );
}
```

---

## Issue 8: CORS Error
```
CrossOriginError: Access to XMLHttpRequest blocked by CORS policy
No 'Access-Control-Allow-Origin' header
```

### Penyebab:
- Backend tidak setup CORS
- Origin tidak di-allow
- Preflight request gagal

### Solusi:

**1. Add CORS di Laravel**
```bash
composer require fruitcake/laravel-cors
php artisan vendor:publish --tag="cors"
```

**2. Setup config/cors.php**
```php
'allowed_origins' => ['*'],  // Allow all during development
'allowed_methods' => ['*'],
'allowed_headers' => ['*'],
'exposed_headers' => ['*'],
'max_age' => 0,
```

**3. Add CORS Middleware**
```php
// app/Http/Kernel.php
protected $middleware = [
    \Fruitcake\Cors\HandleCors::class,
    // ... other middleware
];
```

---

## Issue 9: Courses List Empty (No Data)
```
FutureBuilder success tapi data kosong
ListView tidak menampilkan apapun
```

### Penyebab:
- Database tidak ada data
- Query salah
- Data tidak di-return dengan benar

### Solusi:

**1. Check Database**
```bash
# Di Laravel project
php artisan tinker
>>> App\Models\Course::all();
```

**2. Seed Test Data**
```bash
php artisan db:seed
# Atau create seeder
php artisan make:seeder CourseSeeder
```

**3. Add Debug Response**
```dart
final response = await _apiService.getCourses();
print('Response success: ${response.success}');
print('Data count: ${response.data.length}');
print('Data: ${response.data}');
```

---

## Issue 10: State Not Updating After Action
```
UI tidak refresh setelah login
Courses list tidak update setelah create
```

### Penyebab:
- setState() tidak dipanggil
- ChangeNotifier tidak notify
- Provider tidak rebuild

### Solusi:

**1. Use setState untuk StatefulWidget**
```dart
setState(() {
  // Trigger rebuild
});
```

**2. Use Consumer untuk Provider**
```dart
Consumer<AuthService>(
  builder: (context, authService, _) {
    return Text('Name: ${authService.currentUser?.name}');
  },
)
```

**3. Refresh FutureBuilder**
```dart
// Press refresh button
ElevatedButton(
  onPressed: () {
    setState(() {});  // Trigger FutureBuilder.future again
  },
  child: const Text('Refresh'),
)
```

---

## 🆘 Debug Tips

### 1. Print Logs
```dart
print('DEBUG: $variableName');
// Run: flutter logs
```

### 2. Use DevTools
```bash
flutter pub global activate devtools
devtools
# Open: http://localhost:9100
```

### 3. Check Network
```dart
// Add logging di http.post/get
print('URL: $url');
print('Headers: $headers');
print('Body: $body');
print('Response: ${response.body}');
```

### 4. Use Postman
- Test API endpoints manually
- Verify response format
- Check headers & authentication

### 5. Check Flutter Console
```bash
flutter run
# Look untuk error messages & print statements
```

---

## 📋 Checklist Debugging

Jika ada error, ikuti ini:

1. [ ] Check error message carefully
2. [ ] Search error di Stack Overflow
3. [ ] Test dengan Postman
4. [ ] Check Flutter console logs
5. [ ] Verify database has data
6. [ ] Check API response format
7. [ ] Verify token saved
8. [ ] Check header format
9. [ ] Try `flutter clean && flutter run`
10. [ ] Restart Laravel server

---

## 💡 Pro Tips

1. **Always validate input** sebelum API call
2. **Always check response** sebelum use data
3. **Always show loading** indicator during API call
4. **Always handle error** dengan user-friendly message
5. **Always test** dengan Postman sebelum Flutter
6. **Always print logs** untuk debugging
7. **Always check** base URL untuk env yang berbeda
8. **Always save token** setelah successful login
9. **Always clear token** setelah logout
10. **Always refresh** list setelah create/update/delete

---

**Good luck debugging! If stuck, always check the error message first! 🚀**
