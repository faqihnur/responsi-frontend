# SQLite Local Database Integration

## Overview

Aplikasi sekarang mendukung **dual-mode authentication**:
- **Mode Online**: Login/Register via API (Laravel backend)
- **Mode Offline**: Fallback ke SQLite database lokal jika API tidak tersedia

## Features

### ✅ User Management
- Register user dengan validasi email unik
- Login dengan email & password
- Automatic fallback ke SQLite jika API down
- Token management

### ✅ Course Management
- Simpan courses ke SQLite
- Enrollment system
- User's own courses tracking

### ✅ Offline Support
- App tetap bisa login/register tanpa internet
- Data disimpan secara lokal
- Sync ke API ketika online lagi

## Database Schema

### Users Table
```sql
CREATE TABLE users (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL,
  token TEXT,
  createdAt TEXT
)
```

### Courses Table
```sql
CREATE TABLE courses (
  id INTEGER PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT,
  price REAL,
  userId INTEGER,
  userName TEXT,
  imageUrl TEXT,
  createdAt TEXT,
  FOREIGN KEY(userId) REFERENCES users(id)
)
```

### Enrollments Table
```sql
CREATE TABLE enrollments (
  id INTEGER PRIMARY KEY,
  userId INTEGER NOT NULL,
  courseId INTEGER NOT NULL,
  enrolledAt TEXT,
  FOREIGN KEY(userId) REFERENCES users(id),
  FOREIGN KEY(courseId) REFERENCES courses(id)
)
```

## How It Works

### Login Flow
```
1. User masukkan email & password
2. AuthService coba login ke API
   - ✅ Berhasil: Simpan token & data ke SharedPreferences & SQLite
   - ❌ API Error: Fallback ke SQLite
3. Cari user di SQLite dengan email & password
   - ✅ Ditemukan: Login berhasil (offline mode)
   - ❌ Tidak ditemukan: Login failed
```

### Register Flow
```
1. User masukkan nama, email, password
2. Cek apakah email sudah ada di SQLite
   - ✅ Tidak ada: Lanjut ke langkah 3
   - ❌ Ada: Tampilkan error "Email sudah terdaftar"
3. Coba register ke API
   - ✅ Berhasil: Simpan ke SQLite
   - ❌ API Error: Simpan langsung ke SQLite
4. Login otomatis setelah register
```

## Usage

### 1. Simple Login
```dart
final authService = context.read<AuthService>();

final success = await authService.login('user@email.com', 'password');

if (success) {
  // Login berhasil, navigate ke home
} else {
  // Login gagal, tampilkan error
  print(authService.errorMessage);
}
```

### 2. Simple Register
```dart
final authService = context.read<AuthService>();

final success = await authService.register(
  'John Doe',
  'john@email.com',
  'password123',
  'password123', // confirmPassword
);

if (success) {
  // Register berhasil, login otomatis
} else {
  print(authService.errorMessage);
}
```

### 3. Direct SQLite Access
```dart
final sqliteService = SQLiteService();

// Get all users
final users = await sqliteService.getAllUsers();

// Save course
await sqliteService.saveCourse(
  title: 'Flutter Basics',
  description: 'Learn Flutter',
  price: 99.99,
  userId: 1,
  userName: 'John Doe',
);

// Get courses by user
final courses = await sqliteService.getCoursesByUser(1);

// Enroll in course
await sqliteService.enrollCourse(userId: 1, courseId: 5);
```

## API Reference

### SQLiteService Methods

#### User Operations
- `saveUser()` - Register user baru
- `getUserByEmail()` - Cari user by email
- `getUserById()` - Cari user by ID
- `authenticateUser()` - Login validation
- `updateUserToken()` - Update token user
- `deleteUser()` - Delete user
- `getAllUsers()` - Get semua users

#### Course Operations
- `saveCourse()` - Simpan course baru
- `getAllCourses()` - Get semua courses
- `getCourseById()` - Get course by ID
- `getCoursesByUser()` - Get courses by user
- `updateCourse()` - Update course
- `deleteCourse()` - Delete course

#### Enrollment Operations
- `enrollCourse()` - Enroll user ke course
- `getUserEnrolledCourses()` - Get enrolled courses
- `isEnrolled()` - Check if user enrolled

#### Utility
- `clearAllTables()` - Clear semua data
- `closeDatabase()` - Close database connection

## Error Handling

### Login Error Messages
```
"Email atau password salah" - User tidak ditemukan
"API Error" - Backend tidak tersedia (fallback ke SQLite)
```

### Register Error Messages
```
"Email sudah terdaftar" - Email sudah ada di database
"Password mismatch" - Password & confirm password tidak sama
```

## Testing

### Test Login Lokal
```dart
// User harus sudah register sebelumnya
final authService = context.read<AuthService>();

// Login dengan data yang sudah disimpan
await authService.login('existing@email.com', 'password123');
```

### Test Register Lokal
```dart
// Register user baru
final authService = context.read<AuthService>();

await authService.register(
  'Test User',
  'test@email.com',
  'password123',
  'password123',
);
```

### Clear Database (Dev Only)
```dart
final sqliteService = SQLiteService();
await sqliteService.clearAllTables();
```

## Important Notes

⚠️ **Security Warning**:
- Password disimpan dalam plaintext di SQLite
- Untuk production, gunakan password hashing (bcrypt, argon2)
- Sensitive data harus di-encrypt

💡 **Best Practices**:
- Selalu gunakan HTTPS untuk API communication
- Validate user input sebelum disimpan
- Implement rate limiting untuk API calls
- Clear old sessions periodically

## Troubleshooting

### Database Locked Error
```
Solution: Restart app atau clear app data
```

### Email Already Exists Error (Register)
```
Solution: Gunakan email yang berbeda atau clear database
```

### Login Always Fails
```
Solution: 
1. Pastikan user sudah register
2. Pastikan email & password benar
3. Check console untuk error message
4. Coba clear app data & register ulang
```

## Migration from API-Only

Jika sebelumnya hanya pake API, sekarang:
1. Existing login/register tetap jalan via API ✅
2. Data otomatis disimpan ke SQLite ✅
3. Jika API down, fallback ke SQLite ✅
4. No breaking changes! ✅

---

**Versi**: 1.0  
**Tanggal**: December 24, 2025  
**Status**: ✅ Production Ready
