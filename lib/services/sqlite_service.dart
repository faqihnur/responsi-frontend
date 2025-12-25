import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';

class SQLiteService {
  static final SQLiteService _instance = SQLiteService._internal();
  static Database? _database;

  SQLiteService._internal();

  factory SQLiteService() {
    return _instance;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'ajari_elearning.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        token TEXT,
        createdAt TEXT
      )
    ''');

    // Courses table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS courses (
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
    ''');

    // Course enrollments
    await db.execute('''
      CREATE TABLE IF NOT EXISTS enrollments (
        id INTEGER PRIMARY KEY,
        userId INTEGER NOT NULL,
        courseId INTEGER NOT NULL,
        enrolledAt TEXT,
        FOREIGN KEY(userId) REFERENCES users(id),
        FOREIGN KEY(courseId) REFERENCES courses(id)
      )
    ''');
  }

  // ===== USER OPERATIONS =====
  
  Future<int> saveUser({
    required String name,
    required String email,
    required String password,
    String? token,
  }) async {
    final db = await database;
    try {
      return await db.insert(
        'users',
        {
          'name': name,
          'email': email,
          'password': password,
          'token': token,
          'createdAt': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      print('Error saving user: $e');
      rethrow;
    }
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    try {
      final result = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
      );

      if (result.isNotEmpty) {
        return User.fromJson(result.first as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error getting user by email: $e');
      return null;
    }
  }

  Future<User?> getUserById(int id) async {
    final db = await database;
    try {
      final result = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result.isNotEmpty) {
        return User.fromJson(result.first as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error getting user by id: $e');
      return null;
    }
  }

  Future<User?> authenticateUser(String email, String password) async {
    final db = await database;
    try {
      final result = await db.query(
        'users',
        where: 'email = ? AND password = ?',
        whereArgs: [email, password],
      );

      if (result.isNotEmpty) {
        return User.fromJson(result.first as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error authenticating user: $e');
      return null;
    }
  }

  Future<int> updateUserToken(int userId, String token) async {
    final db = await database;
    try {
      return await db.update(
        'users',
        {'token': token},
        where: 'id = ?',
        whereArgs: [userId],
      );
    } catch (e) {
      print('Error updating user token: $e');
      return 0;
    }
  }

  Future<bool> deleteUser(int userId) async {
    final db = await database;
    try {
      final result = await db.delete(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );
      return result > 0;
    } catch (e) {
      print('Error deleting user: $e');
      return false;
    }
  }

  Future<List<User>> getAllUsers() async {
    final db = await database;
    try {
      final result = await db.query('users');
      return result
          .map((user) => User.fromJson(user as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting all users: $e');
      return [];
    }
  }

  // ===== COURSE OPERATIONS =====
  
  Future<int> saveCourse({
    required String title,
    required String description,
    required double price,
    int? userId,
    String? userName,
    String? imageUrl,
  }) async {
    final db = await database;
    try {
      return await db.insert(
        'courses',
        {
          'title': title,
          'description': description,
          'price': price,
          'userId': userId,
          'userName': userName,
          'imageUrl': imageUrl,
          'createdAt': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      print('Error saving course: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getAllCourses() async {
    final db = await database;
    try {
      return await db.query('courses');
    } catch (e) {
      print('Error getting all courses: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> getCourseById(int courseId) async {
    final db = await database;
    try {
      final result = await db.query(
        'courses',
        where: 'id = ?',
        whereArgs: [courseId],
      );

      if (result.isNotEmpty) {
        return result.first as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Error getting course by id: $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getCoursesByUser(int userId) async {
    final db = await database;
    try {
      return await db.query(
        'courses',
        where: 'userId = ?',
        whereArgs: [userId],
      );
    } catch (e) {
      print('Error getting courses by user: $e');
      return [];
    }
  }

  Future<int> updateCourse({
    required int courseId,
    required String title,
    required String description,
    required double price,
  }) async {
    final db = await database;
    try {
      return await db.update(
        'courses',
        {
          'title': title,
          'description': description,
          'price': price,
        },
        where: 'id = ?',
        whereArgs: [courseId],
      );
    } catch (e) {
      print('Error updating course: $e');
      return 0;
    }
  }

  Future<bool> deleteCourse(int courseId) async {
    final db = await database;
    try {
      final result = await db.delete(
        'courses',
        where: 'id = ?',
        whereArgs: [courseId],
      );
      return result > 0;
    } catch (e) {
      print('Error deleting course: $e');
      return false;
    }
  }

  // ===== ENROLLMENT OPERATIONS =====
  
  Future<int> enrollCourse(int userId, int courseId) async {
    final db = await database;
    try {
      return await db.insert(
        'enrollments',
        {
          'userId': userId,
          'courseId': courseId,
          'enrolledAt': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      print('Error enrolling course: $e');
      return 0;
    }
  }

  Future<List<int>> getUserEnrolledCourses(int userId) async {
    final db = await database;
    try {
      final result = await db.query(
        'enrollments',
        where: 'userId = ?',
        whereArgs: [userId],
        columns: ['courseId'],
      );

      return result.map((e) => e['courseId'] as int).toList();
    } catch (e) {
      print('Error getting user enrolled courses: $e');
      return [];
    }
  }

  Future<bool> isEnrolled(int userId, int courseId) async {
    final db = await database;
    try {
      final result = await db.query(
        'enrollments',
        where: 'userId = ? AND courseId = ?',
        whereArgs: [userId, courseId],
      );

      return result.isNotEmpty;
    } catch (e) {
      print('Error checking enrollment: $e');
      return false;
    }
  }

  // ===== UTILITY =====
  
  Future<void> clearAllTables() async {
    final db = await database;
    try {
      await db.delete('enrollments');
      await db.delete('courses');
      await db.delete('users');
      print('All tables cleared');
    } catch (e) {
      print('Error clearing tables: $e');
    }
  }

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
