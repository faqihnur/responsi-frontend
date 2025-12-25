# AJARI E-Learning Flutter API Integration Guide

## 📋 Daftar Isi
1. [Setup & Konfigurasi](#setup--konfigurasi)
2. [Arsitektur API](#arsitektur-api)
3. [Authentication Flow](#authentication-flow)
4. [Contoh Implementasi](#contoh-implementasi)
5. [Error Handling](#error-handling)
6. [Testing](#testing)

---

## Setup & Konfigurasi

### 1. Dependencies
Semua dependencies sudah ditambahkan ke `pubspec.yaml`:
```yaml
dependencies:
  http: ^1.1.0
  shared_preferences: ^2.2.0
  provider: ^6.0.0
```

### 2. Inisialisasi
Di `main.dart`, ApiService diinisialisasi sebelum app berjalan:
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiService().init();  // Initialize SharedPreferences
  runApp(const MyApp());
}
```

### 3. Base URL
Android Emulator menggunakan IP `10.0.2.2` untuk localhost:
```dart
static const String _baseUrl = 'http://10.0.2.2:8000/api';
```

---

## Arsitektur API

### Folder Structure
```
lib/
├── services/
│   ├── api_service.dart          # API calls & token management
│   └── auth_service.dart         # Authentication state management
├── models/
│   ├── user_model.dart           # User data model
│   ├── course_model.dart         # Course data model
│   ├── auth_response_model.dart  # Login/Register response
│   └── course_response_model.dart # Courses list response
└── screens/
    ├── login_screen.dart         # Login dengan API
    ├── register_screen.dart      # Register dengan API
    ├── courses_screen.dart       # List courses dengan FutureBuilder
    └── create_course_screen.dart # Create course dengan API
```

### ApiService Methods

#### Authentication
```dart
// Login
Future<AuthResponse> login(String email, String password)

// Register
Future<AuthResponse> register(
  String name, 
  String email, 
  String password,
  String passwordConfirmation,
)

// Logout
Future<bool> logout()

// Check login status
Future<bool> isLoggedIn()
```

#### Courses
```dart
// Get all courses (public)
Future<CourseResponse> getCourses()

// Get course detail (public)
Future<Map<String, dynamic>> getCourseDetail(int courseId)

// Create course (protected)
Future<Map<String, dynamic>> createCourse({
  required String title,
  required String description,
  required double price,
})

// Update course (protected)
Future<Map<String, dynamic>> updateCourse({
  required int courseId,
  required String title,
  required String description,
  required double price,
})

// Delete course (protected)
Future<Map<String, dynamic>> deleteCourse(int courseId)
```

#### Token Management
```dart
// Save token
Future<void> _saveToken(String token)

// Get token
Future<String?> getToken()

// Clear token
Future<void> _clearToken()

// Get user ID
Future<int?> getUserId()
```

---

## Authentication Flow

### 1. Login Flow
```dart
// 1. User submit email & password
final authService = context.read<AuthService>();
final success = await authService.login(email, password);

// 2. AuthService call ApiService.login()
// 3. ApiService send POST request ke /api/login
// 4. Backend return token + user data
// 5. ApiService save token ke SharedPreferences
// 6. AuthService update state & notify listeners
// 7. UI navigate ke HomeScreen
```

### 2. Protected Routes
Di `splash_screen.dart`:
```dart
final authService = context.read<AuthService>();

if (authService.isLoggedIn) {
  // Go to HomeScreen
} else {
  // Go to OnboardingScreen/LoginScreen
}
```

### 3. Token in API Calls
Semua protected endpoint otomatis menambahkan token di header:
```dart
headers: {
  'Authorization': 'Bearer $token',
  'Content-Type': 'application/json',
}
```

### 4. Auto Logout on 401
Jika response status 401, user otomatis di-logout:
```dart
if (response.statusCode == 401) {
  await logout();  // Clear token & redirect to login
  throw UnauthorizedException('Token expired');
}
```

---

## Contoh Implementasi

### Login Screen Integration
```dart
void _handleLogin() async {
  final email = _emailController.text.trim();
  final password = _passwordController.text.trim();

  if (email.isEmpty || password.isEmpty) {
    _showSnackBar('Email dan Password tidak boleh kosong');
    return;
  }

  final authService = context.read<AuthService>();
  final success = await authService.login(email, password);

  if (success) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  } else {
    _showSnackBar(authService.errorMessage);
  }
}
```

### Register Screen Integration
```dart
void _handleRegister() async {
  final name = _nameController.text.trim();
  final email = _emailController.text.trim();
  final password = _passwordController.text.trim();
  final passwordConfirm = _passwordConfirmController.text.trim();

  // Validation
  if (password != passwordConfirm) {
    _showSnackBar('Password tidak cocok');
    return;
  }

  final authService = context.read<AuthService>();
  final success = await authService.register(
    name, 
    email, 
    password, 
    passwordConfirm,
  );

  if (success) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  } else {
    _showSnackBar(authService.errorMessage);
  }
}
```

### List Courses with FutureBuilder
```dart
FutureBuilder(
  future: _apiService.getCourses(),
  builder: (context, snapshot) {
    // Loading state
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // Error state
    if (snapshot.hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 16),
            const Text('Error loading courses'),
            ElevatedButton(
              onPressed: () => setState(() {}),
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    // Success state
    final courses = snapshot.data!.data;
    
    return ListView.builder(
      itemCount: courses.length,
      itemBuilder: (context, index) {
        final course = courses[index];
        return ListTile(
          title: Text(course.title),
          subtitle: Text('Price: \$${course.price}'),
        );
      },
    );
  },
)
```

### Create Course with API
```dart
void _handleCreateCourse() async {
  final title = _titleController.text.trim();
  final description = _descriptionController.text.trim();
  final price = double.parse(_priceController.text.trim());

  // Validation omitted...

  final response = await _apiService.createCourse(
    title: title,
    description: description,
    price: price,
  );

  if (response['success'] == true) {
    _showSnackBar('Course created successfully!', isSuccess: true);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const CoursesScreen()),
    );
  } else {
    _showSnackBar(response['message'] ?? 'Failed to create course');
  }
}
```

---

## Error Handling

### Custom Exception
```dart
class UnauthorizedException implements Exception {
  final String message;
  UnauthorizedException(this.message);

  @override
  String toString() => message;
}
```

### Try-Catch Pattern
```dart
try {
  final response = await _apiService.login(email, password);
  if (response.success) {
    // Success
  } else {
    // API return false success
    _showSnackBar(response.message);
  }
} catch (e) {
  // Network error
  _showSnackBar('Error: ${e.toString()}');
}
```

### Response Format
Semua response dari backend mengikuti format:
```json
{
  "success": true/false,
  "message": "...",
  "data": { ... }
}
```

---

## Testing API

### Cara Test dengan Postman/Insomnia

#### 1. Login
```
POST http://localhost:8000/api/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123"
}
```

Response:
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "token": "1|abcdef...",
    "user": {
      "id": 1,
      "name": "John Doe",
      "email": "user@example.com"
    }
  }
}
```

#### 2. Get Courses (Public)
```
GET http://localhost:8000/api/courses
Content-Type: application/json
```

#### 3. Create Course (Protected)
```
POST http://localhost:8000/api/courses
Content-Type: application/json
Authorization: Bearer TOKEN_HERE

{
  "title": "Flutter Basics",
  "description": "Learn Flutter from scratch",
  "price": 29.99
}
```

#### 4. Update Course (Protected)
```
PUT http://localhost:8000/api/courses/1
Content-Type: application/json
Authorization: Bearer TOKEN_HERE

{
  "title": "Advanced Flutter",
  "description": "Advanced Flutter patterns",
  "price": 49.99
}
```

#### 5. Delete Course (Protected)
```
DELETE http://localhost:8000/api/courses/1
Authorization: Bearer TOKEN_HERE
```

---

## Checklist Integrasi

- ✅ Dependencies di `pubspec.yaml` (http, shared_preferences, provider)
- ✅ ApiService dengan singleton pattern
- ✅ AuthService dengan ChangeNotifier
- ✅ Token management di SharedPreferences
- ✅ Login screen dengan API
- ✅ Register screen dengan API
- ✅ Courses list dengan FutureBuilder
- ✅ Create course dengan API
- ✅ Protected routes (redirect to login if no token)
- ✅ Auto logout on 401
- ✅ Error handling dengan SnackBar
- ✅ Loading state management

---

## Next Steps (Optional)

1. **Add Update Course Form**
   - Update button di CourseDetailScreen
   - Call `_apiService.updateCourse()`

2. **Add Delete Confirmation**
   - Delete button dengan AlertDialog
   - Call `_apiService.deleteCourse()`

3. **User Profile**
   - Get user data dari SharedPreferences
   - Show di ProfileScreen

4. **Search & Filter**
   - Filter courses by category
   - Client-side search (sudah ada di CoursesScreen)

5. **Pagination**
   - Backend support pagination
   - Load more button di CoursesScreen

6. **Image Upload**
   - Upload course image ke backend
   - Use multipart/form-data

---

**Dibuat untuk: Kelompok 4 UTS Mobile Web Service**
**Base URL (Android Emulator): http://10.0.2.2:8000/api**
