# Panduan Lengkap Integrasi Flutter dengan Laravel API

## 📱 Project: AJARI E-Learning Platform

---

## 🎯 Apa Yang Sudah Diintegrasikan

### 1. **Authentication (Login & Register)**
   - ✅ Login dengan email & password via API
   - ✅ Register akun baru via API
   - ✅ Token management dengan SharedPreferences
   - ✅ Auto logout jika token expired (401)
   - ✅ Protected routes (redirect ke login jika belum login)

### 2. **Course Management (CRUD)**
   - ✅ GET /api/courses → List semua course dengan FutureBuilder
   - ✅ POST /api/courses → Create course baru (protected)
   - ✅ PUT /api/courses/{id} → Update course (protected + owner only)
   - ✅ DELETE /api/courses/{id} → Hapus course (protected + owner only)

### 3. **Architecture & Best Practices**
   - ✅ Clean Architecture dengan separation of concerns
   - ✅ Singleton pattern untuk ApiService
   - ✅ ChangeNotifier untuk state management (AuthService)
   - ✅ Provider package untuk dependency injection
   - ✅ Error handling & loading states
   - ✅ Token auto-refresh on 401

---

## 📂 File Structure

```
lib/
├── main.dart                          # Entry point
├── services/
│   ├── api_service.dart              # API calls & token management
│   └── auth_service.dart             # Auth state management
├── models/
│   ├── user_model.dart               # User data
│   ├── course_model.dart             # Course data
│   ├── auth_response_model.dart      # Login/Register response
│   └── course_response_model.dart    # Courses list response
├── screens/
│   ├── splash_screen.dart            # Check login status
│   ├── login_screen.dart             # Login dengan API
│   ├── register_screen.dart          # Register dengan API
│   ├── home_screen.dart              # Home (protected)
│   ├── courses_screen.dart           # List courses dengan FutureBuilder
│   ├── create_course_screen.dart     # Create course dengan API
│   ├── course_detail_screen.dart     # Course detail
│   └── ... (other screens)
├── constants/
│   └── colors.dart
└── widgets/
    └── ... (custom widgets)
```

---

## 🔑 Key Files & Fungsinya

### 1. `services/api_service.dart`
**Fungsi**: Handle semua API calls dan token management

```dart
// Singleton instance
static final ApiService _instance = ApiService._internal();

// Initialization
Future<void> init() async {
  _prefs = await SharedPreferences.getInstance();
}

// Authentication methods
Future<AuthResponse> login(String email, String password)
Future<AuthResponse> register(String name, String email, String password, String passwordConfirmation)
Future<bool> logout()

// Course methods
Future<CourseResponse> getCourses()
Future<Map<String, dynamic>> createCourse({...})
Future<Map<String, dynamic>> updateCourse({...})
Future<Map<String, dynamic>> deleteCourse(int courseId)

// Token management
Future<void> _saveToken(String token)
Future<String?> getToken()
Future<void> _clearToken()
Future<bool> isLoggedIn()
```

### 2. `services/auth_service.dart`
**Fungsi**: Manage authentication state dengan ChangeNotifier

```dart
class AuthService extends ChangeNotifier {
  bool _isLoggedIn = false;
  User? _currentUser;
  bool _isLoading = false;
  String _errorMessage = '';

  // Login dengan notifikasi UI
  Future<bool> login(String email, String password)

  // Register dengan notifikasi UI
  Future<bool> register(String name, String email, String password, String passwordConfirmation)

  // Logout dengan notifikasi UI
  Future<void> logout()
}
```

### 3. `models/auth_response_model.dart`
**Fungsi**: Parse login/register response dari backend

```dart
{
  "success": true,
  "message": "Login successful",
  "data": {
    "token": "1|abcdef123456",
    "user": {
      "id": 1,
      "name": "John Doe",
      "email": "john@example.com"
    }
  }
}
```

### 4. `models/course_model.dart`
**Fungsi**: Parse course data dari backend

```dart
{
  "id": 1,
  "title": "Flutter Basics",
  "description": "Learn Flutter from scratch",
  "price": 29.99,
  "user_id": 1,
  "user": { "name": "Instructor Name" }
}
```

---

## 🚀 Cara Menggunakan

### 1. Login Halaman
**File**: `screens/login_screen.dart`

```dart
void _handleLogin() async {
  final email = _emailController.text.trim();
  final password = _passwordController.text.trim();

  // Get AuthService from context
  final authService = context.read<AuthService>();
  
  // Call login
  final success = await authService.login(email, password);

  if (success) {
    // Navigate ke HomeScreen
    Navigator.of(context).pushReplacement(...);
  } else {
    // Show error message
    _showSnackBar(authService.errorMessage);
  }
}

// UI
CustomButton(
  text: authService.isLoading ? 'LOADING...' : 'LOGIN',
  onPressed: authService.isLoading ? null : _handleLogin,
)
```

**Key Points**:
- ✅ Email & password validation di client
- ✅ Loading state management
- ✅ Error message display
- ✅ Auto navigate jika success

---

### 2. Register Halaman
**File**: `screens/register_screen.dart`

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

  // Get AuthService
  final authService = context.read<AuthService>();

  // Call register
  final success = await authService.register(
    name, 
    email, 
    password, 
    passwordConfirm,
  );

  if (success) {
    // Navigate ke HomeScreen
    Navigator.of(context).pushReplacement(...);
  } else {
    _showSnackBar(authService.errorMessage);
  }
}
```

**Key Points**:
- ✅ Password confirmation validation
- ✅ Length validation (minimum 6 chars)
- ✅ Empty field validation
- ✅ Loading state

---

### 3. List Course dengan FutureBuilder
**File**: `screens/courses_screen.dart`

```dart
class _CoursesScreenState extends State<CoursesScreen> {
  final ApiService _apiService = ApiService();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _apiService.getCourses(),  // Call API
      builder: (context, snapshot) {
        // 1. Loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // 2. Error state
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const Text('Error loading courses'),
                ElevatedButton(
                  onPressed: () => setState(() {}),  // Refresh
                  child: const Text('Try Again'),
                ),
              ],
            ),
          );
        }

        // 3. Empty state
        if (!snapshot.hasData || snapshot.data!.data.isEmpty) {
          return const Center(child: Text('No courses available'));
        }

        // 4. Success state
        final courses = snapshot.data!.data;
        
        // Optional: Filter by search
        final filteredCourses = courses
            .where((course) => course.title
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()))
            .toList();

        return ListView.builder(
          itemCount: filteredCourses.length,
          itemBuilder: (context, index) {
            final course = filteredCourses[index];
            return _buildCourseCard(course);
          },
        );
      },
    );
  }
}
```

**Key Points**:
- ✅ FutureBuilder untuk async data loading
- ✅ 4 states: loading, error, empty, success
- ✅ Refresh button di error state
- ✅ Search/filter functionality
- ✅ Navigate ke detail screen on tap

---

### 4. Create Course dengan API
**File**: `screens/create_course_screen.dart`

```dart
void _handleCreateCourse() async {
  final title = _titleController.text.trim();
  final description = _descriptionController.text.trim();
  final priceText = _priceController.text.trim();

  // Validation
  if (title.isEmpty || description.isEmpty || priceText.isEmpty) {
    _showSnackBar('Semua field harus diisi');
    return;
  }

  double? price;
  try {
    price = double.parse(priceText);
  } catch (e) {
    _showSnackBar('Harga harus berupa angka');
    return;
  }

  // Check login status
  final authService = context.read<AuthService>();
  if (!authService.isLoggedIn) {
    _showSnackBar('Anda harus login terlebih dahulu');
    Navigator.of(context).pushReplacement(...);
    return;
  }

  // Create course
  setState(() => _isLoading = true);
  
  final response = await _apiService.createCourse(
    title: title,
    description: description,
    price: price,
  );

  setState(() => _isLoading = false);

  if (response['success'] == true) {
    _showSnackBar('Course created successfully!', isSuccess: true);
    Navigator.of(context).pushReplacement(...);
  } else {
    _showSnackBar(response['message'] ?? 'Failed to create course');
  }
}

// UI
CustomButton(
  text: _isLoading ? 'CREATING...' : 'CREATE COURSE',
  onPressed: _isLoading ? null : _handleCreateCourse,
  backgroundColor: AppColors.primaryBlue,
)
```

**Key Points**:
- ✅ Complete validation (empty, type, value)
- ✅ Login check sebelum create
- ✅ Loading state management
- ✅ Success/error handling
- ✅ Navigate kembali ke courses list

---

## 🔐 Security Features

### 1. Token Storage
- ✅ Token disimpan di SharedPreferences (secure local storage)
- ✅ Token otomatis dikirim di setiap protected request
- ✅ Token dihapus saat logout

### 2. Protected Routes
```dart
// Di splash_screen.dart
final authService = context.read<AuthService>();

if (authService.isLoggedIn) {
  // Ke HomeScreen
} else {
  // Ke LoginScreen
}
```

### 3. Auto Logout on 401
```dart
// Di ApiService
if (response.statusCode == 401) {
  await logout();  // Clear token
  throw UnauthorizedException('Token expired');
}
```

### 4. Bearer Token Header
```dart
headers: {
  'Authorization': 'Bearer $token',
  'Content-Type': 'application/json',
}
```

---

## 🧪 Testing Checklist

- [ ] Test login dengan email & password yang valid
- [ ] Test login dengan email & password yang invalid
- [ ] Test register akun baru
- [ ] Test tidak bisa access home jika belum login
- [ ] Test logout dari home
- [ ] Test list courses muncul dengan data dari API
- [ ] Test create course berhasil (hanya jika login)
- [ ] Test create course gagal tanpa login
- [ ] Test search & filter courses
- [ ] Test navigate ke course detail
- [ ] Test error handling (network error, server error)
- [ ] Test loading states di setiap screen

---

## 🐛 Common Issues & Solutions

### Issue 1: API Connection Error
```
E/flutter: SocketException: Connection refused
```

**Solution**:
- Pastikan Laravel server running: `php artisan serve`
- Gunakan base URL yang benar untuk emulator: `http://10.0.2.2:8000`
- Check CORS configuration di Laravel

### Issue 2: Token Not Sent
```
Response: "Unauthorized"
```

**Solution**:
- Pastikan token sudah tersimpan di SharedPreferences
- Pastikan format header benar: `Authorization: Bearer TOKEN`
- Check token expiration di backend

### Issue 3: FutureBuilder Not Updating
```
Courses list tidak refresh setelah create
```

**Solution**:
- Call `setState(() {})` setelah create berhasil
- Atau gunakan `.then()` di Navigator.pop

### Issue 4: Model Parsing Error
```
NoSuchMethodError: 'user' (null)
```

**Solution**:
- Check response format dari backend
- Handle null values di model dengan `??` operator
- Validate JSON structure di Postman terlebih dahulu

---

## 📚 API Endpoints Reference

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | /api/login | - | Login user |
| POST | /api/register | - | Register user |
| GET | /api/courses | - | List all courses |
| GET | /api/courses/{id} | - | Get course detail |
| POST | /api/courses | ✅ | Create course |
| PUT | /api/courses/{id} | ✅ | Update course |
| DELETE | /api/courses/{id} | ✅ | Delete course |

---

## 🎓 Next Steps untuk Development Lanjutan

1. **Update Course Form**
   - Buat `edit_course_screen.dart`
   - Add edit button di course detail

2. **Delete Course dengan Confirmation**
   - Add delete button dengan AlertDialog
   - Confirm sebelum hapus

3. **User Profile & Settings**
   - Get user data dari SharedPreferences
   - Update profile
   - Change password

4. **Advanced Features**
   - Pagination di courses list
   - Filter by category
   - Sort by price/rating
   - Bookmark courses
   - Ratings & reviews

5. **Performance Optimization**
   - Caching courses data
   - Lazy loading images
   - Pagination API calls

6. **Testing**
   - Unit tests untuk ApiService
   - Widget tests untuk login/register
   - Integration tests

---

**Dibuat untuk: Kelompok 4 UTS Mobile Web Service**  
**Base URL: `http://10.0.2.2:8000/api` (Android Emulator)**  
**Teknologi: Flutter + Laravel Sanctum**
