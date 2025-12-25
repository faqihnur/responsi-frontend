# PROMPT: FIX BACKEND DATABASE & API ISSUES

## Situasi Saat Ini
- Flutter app sudah berjalan
- Backend API serving, tapi ada error database
- Error: `SQLSTATE[HY000]: General error: 1 no such table: user_auths`
- Token tidak tersimpan → User tidak bisa create course

## ROOT CAUSE
Backend masih akses table `user_auths`, seharusnya `users`

---

## PROMPT UNTUK BACKEND FIX

### **STEP 1: Identify Migration Issue**

**File to Check**: `UTS/backend_api/database/migrations/`

**Task**: 
1. Buka semua file migration yang ada
2. Cari migration file yang paling awal (biasanya `2014_10_12_000000_create_users_table.php`)
3. **Cari line**: `Schema::create('user_auths', ...)` atau `Schema::create('users', ...)`

**Expected**: 
```php
Schema::create('users', function (Blueprint $table) {
    $table->id();
    $table->string('name');
    $table->string('email')->unique();
    $table->timestamp('email_verified_at')->nullable();
    $table->string('password');
    $table->rememberToken();
    $table->timestamps();
});
```

**If Found**: `Schema::create('user_auths', ...)`
- **Fix**: Ubah ke `Schema::create('users', ...)`

---

### **STEP 2: Check User Model**

**File to Check**: `UTS/backend_api/app/Models/User.php`

**Look for**:
```php
class User extends Authenticatable
{
    protected $table = 'user_auths'; // ← WRONG!
```

**Fix**:
```php
class User extends Authenticatable
{
    protected $table = 'users'; // ← CORRECT
```

**If no $table property**: 
- Default Eloquent uses model name (lowercase plural) = `users` ✓ (no fix needed)

---

### **STEP 3: Reset Database**

**Run Commands**:
```bash
cd UTS/backend_api

# Option 1: Fresh migration (RECOMMENDED - clear + migrate)
php artisan migrate:fresh

# Option 2: Rollback + Migrate
php artisan migrate:rollback
php artisan migrate
```

**Expected Output**:
```
Migrating: 2014_10_12_000000_create_users_table
Migrating: 2014_10_12_100000_create_password_resets_table
...
Migration table seeded successfully.
```

---

### **STEP 4: Verify Database Created Correctly**

**Option A: Using Artisan Tinker**
```bash
php artisan tinker
```

Then in Tinker:
```php
>>> DB::select('PRAGMA table_info(users)');
# Harus return columns: id, name, email, password, remember_token, created_at, updated_at

>>> DB::table('users')->get();
# Harus return empty array atau existing users (notok error)

>>> exit
```

**Option B: Check SQLite File Directly**
```bash
# Install SQLite CLI jika belum:
# windows: download dari https://www.sqlite.org/download.html
# atau gunakan GUI tool seperti DB Browser for SQLite

sqlite3 database/database.sqlite
.tables
# Harus show: users (bukan user_auths)

.schema users
# Harus show column definitions

.exit
```

---

### **STEP 5: Verify Auth Controllers**

**File to Check**: `UTS/backend_api/app/Http/Controllers/AuthController.php`

**Ensure register method**:
```php
public function register(Request $request)
{
    $validated = $request->validate([
        'name' => 'required|string|max:255',
        'email' => 'required|email|unique:users',  // ← "users" table
        'password' => 'required|confirmed|min:6',
    ]);

    $user = User::create([
        'name' => $validated['name'],
        'email' => $validated['email'],
        'password' => Hash::make($validated['password']),
    ]);

    $token = $user->createToken('auth_token')->plainTextToken;

    return response()->json([
        'success' => true,
        'token' => $token,
        'user' => $user,
        'message' => 'User registered successfully'
    ]);
}
```

**Ensure login method**:
```php
public function login(Request $request)
{
    $validated = $request->validate([
        'email' => 'required|email',
        'password' => 'required',
    ]);

    if (!Auth::attempt($validated)) {
        return response()->json([
            'success' => false,
            'message' => 'Invalid credentials'
        ], 401);
    }

    $user = User::where('email', $validated['email'])->first();
    $token = $user->createToken('auth_token')->plainTextToken;

    return response()->json([
        'success' => true,
        'token' => $token,
        'user' => $user,
        'message' => 'Login successful'
    ]);
}
```

---

### **STEP 6: Clear Caches**

```bash
php artisan cache:clear
php artisan config:clear
php artisan route:cache
php artisan view:clear
```

---

### **STEP 7: Restart Backend Server**

```bash
# Jika server masih running:
# Press Ctrl+C to stop

# Jalankan lagi:
php artisan serve

# Expected output:
#   INFO  Server running on [http://127.0.0.1:8000]
```

---

## TEST BACKEND - SETELAH FIX

### **Test 1: Register User**
```bash
# Using curl (Windows CMD/PowerShell)
curl -X POST http://127.0.0.1:8000/api/register ^
  -H "Content-Type: application/json" ^
  -d "{\"name\":\"Test User\",\"email\":\"test@example.com\",\"password\":\"password\",\"password_confirmation\":\"password\"}"

# Expected Response:
{
  "success": true,
  "token": "1|5BIc8uwauZ2dsMcVn838pYJj2KlC3cTeq79kAbEH0c0897c4",
  "user": {
    "id": 1,
    "name": "Test User",
    "email": "test@example.com",
    "created_at": "2025-12-24T...",
    "updated_at": "2025-12-24T..."
  },
  "message": "User registered successfully"
}
```

### **Test 2: Login**
```bash
curl -X POST http://127.0.0.1:8000/api/login ^
  -H "Content-Type: application/json" ^
  -d "{\"email\":\"test@example.com\",\"password\":\"password\"}"

# Expected Response: (same as register)
{
  "success": true,
  "token": "1|...",
  "user": {...}
}
```

### **Test 3: Create Course (with token)**
```bash
curl -X POST http://127.0.0.1:8000/api/courses ^
  -H "Content-Type: application/json" ^
  -H "Authorization: Bearer 1|5BIc8uwauZ2dsMcVn838pYJj2KlC3cTeq79kAbEH0c0897c4" ^
  -d "{\"title\":\"Flutter Basics\",\"description\":\"Learn Flutter\",\"price\":100000}"

# Expected Response:
{
  "success": true,
  "message": "Course created successfully",
  "data": {
    "id": 1,
    "title": "Flutter Basics",
    "description": "Learn Flutter",
    "price": 100000,
    "user_id": 1,
    "created_at": "2025-12-24T...",
    "updated_at": "2025-12-24T..."
  }
}
```

---

## CHECKLIST ✅

- [ ] Migration file menggunakan `Schema::create('users', ...)`
- [ ] User model tidak override `$table` ke `user_auths`
- [ ] Jalankan `php artisan migrate:fresh`
- [ ] Database file ada table `users` (verified dengan tinker/sqlite3)
- [ ] AuthController register & login return token
- [ ] Clear cache dengan `php artisan cache:clear`
- [ ] Restart server dengan `php artisan serve`
- [ ] Test register → get token
- [ ] Test login → get token
- [ ] Test create course with token → success

---

## JIKA MASIH ERROR

**Jika masih error `user_auths`**:
1. Check migration file lagi - pastikan nama table benar
2. Check database file benar-benar di-refresh (tidak ada `user_auths` table)
3. Check User model `protected $table` property

**Jika token tidak return**:
1. Check AuthController response format
2. Verify `$user->createToken()` method exist
3. Check User model implements `HasApiTokens` trait

**Jika dapat 401 pada create course**:
1. Verify token in Authorization header adalah valid
2. Check middleware 'auth:sanctum' di route
3. Check User model middleware setup

---

## RESOURCES

- Laravel Documentation: https://laravel.com/docs/10/migrations
- Laravel Sanctum: https://laravel.com/docs/10/sanctum
- Database Tinker: `php artisan tinker` - interactive shell untuk test database
- SQLite3 CLI: https://www.sqlite.org/cli.html

---

**Report back setelah selesai fix!** 🚀
