# Backend Database Fix Required

## Problem
```
SQLSTATE[HY000]: General error: 1 no such table: user_auths
```

Backend masih try access table `user_auths` padahal table yang benar adalah `users`.

## Fix Backend

### 1. Check Migrations
```bash
cd UTS/backend_api
```

Lihat file: `database/migrations/` - cari file yang membuat users table

### 2. Possible Issues:

**A. Migration membuat table `user_auths` bukan `users`**
- Edit migration file
- Ubah: `Schema::create('user_auths', ...)` 
- Ke: `Schema::create('users', ...)`

**B. Model User reference wrong table**
- Edit: `app/Models/User.php`
- Pastikan: `protected $table = 'users';` (jangan 'user_auths')

**C. Migration belum di-run atau di-fresh**
```bash
# Jalankan:
php artisan migrate:fresh
# atau
php artisan migrate
```

### 3. Verify Database Structure

Check SQLite/MySQL ada table `users` dengan columns:
```
id
name
email
password
created_at
updated_at
```

### 4. Clear Caches

```bash
php artisan cache:clear
php artisan config:clear
php artisan route:cache
```

### 5. Restart Backend

```bash
# Stop (Ctrl+C)
# Jalankan lagi:
php artisan serve
```

## Check Backend Working

Test dengan curl/Postman:

```bash
# 1. Register user
POST http://127.0.0.1:8000/api/register
Content-Type: application/json

{
  "name": "Test User",
  "email": "test@test.com",
  "password": "password",
  "password_confirmation": "password"
}

# Response harus:
{
  "success": true,
  "token": "1|...",
  "user": {"id": 1, "name": "Test User", "email": "test@test.com"}
}
```

```bash
# 2. Login
POST http://127.0.0.1:8000/api/login
Content-Type: application/json

{
  "email": "test@test.com",
  "password": "password"
}

# Response harus:
{
  "success": true,
  "token": "1|...",
  "user": {"id": 1, "name": "Test User", "email": "test@test.com"}
}
```

```bash
# 3. Get Courses (with token)
GET http://127.0.0.1:8000/api/courses
Authorization: Bearer [token dari login]

# Response harus array of courses atau:
{
  "success": true,
  "data": [...]
}
```

## Backend Files to Check

1. **Migrations**: `database/migrations/`
   - `*_create_users_table.php` ← periksa ini

2. **Models**: `app/Models/User.php`
   - Check: `protected $table = 'users';`

3. **Controllers**: `app/Http/Controllers/`
   - AuthController - check register & login methods
   - CourseController - check getCourses method

4. **Database**: Check actual database file
   - SQLite: `database/database.sqlite`
   - Run: `php artisan tinker`
     ```php
     >>> DB::select('PRAGMA table_info(users)');
     ```

## Once Backend Fixed

1. Backend sudah return token dengan benar → Token tersimpan
2. Courses endpoint return valid format → Courses load
3. Flutter app bisa create course dengan token

**Report back setelah fix backend!** 🚀
