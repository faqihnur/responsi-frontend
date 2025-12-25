// services/auth_service.dart
import 'dart:convert'; // [BARU] Untuk jsonEncode & jsonDecode
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // [BARU] Untuk http request

import 'api_service.dart';
import 'sqlite_service.dart';
import '../models/user_model.dart';
import '../models/auth_response_model.dart';
import '../models/course_model.dart'; // [BARU] Pastikan path ini benar sesuai struktur foldermu

class AuthService extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final SQLiteService _sqliteService = SQLiteService();

  bool _isLoggedIn = false;
  bool _isLoading = false;
  User? _currentUser;
  String _errorMessage = '';
  final String _baseUrl = 'http://127.0.0.1:8000/api';

  // ===================== GETTERS =====================
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  User? get currentUser => _currentUser;
  String get errorMessage => _errorMessage;

  // ===================== INIT =====================
  Future<void> checkLoginStatus() async {
    final token = await _apiService.getToken();
    _isLoggedIn = token != null;
    notifyListeners();
  }

  // ===================== LOGIN =====================
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      final AuthResponse response =
          await _apiService.login(email, password);

      if (!response.success || response.user == null) {
        throw Exception(response.message ?? 'Login gagal');
      }

      _currentUser = response.user;
      _isLoggedIn = true;

      await _sqliteService.saveUser(
        name: _currentUser!.name,
        email: _currentUser!.email,
        password: password,
        token: await _apiService.getToken(),
      );

      _errorMessage = '';
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ===================== REGISTER =====================
  Future<bool> register(
    String name,
    String email,
    String password,
    String passwordConfirmation,
  ) async {
    _setLoading(true);
    try {
      final AuthResponse response = await _apiService.register(
        name,
        email,
        password,
        passwordConfirmation,
      );

      if (!response.success || response.user == null) {
        throw Exception(response.message ?? 'Register gagal');
      }

      _currentUser = response.user;
      _isLoggedIn = true;

      await _sqliteService.saveUser(
        name: _currentUser!.name,
        email: _currentUser!.email,
        password: password,
        token: await _apiService.getToken(),
      );

      _errorMessage = '';
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ===================== LOGOUT =====================
  Future<void> logout() async {
    _setLoading(true);
    try {
      await _apiService.logout();
      _isLoggedIn = false;
      _currentUser = null;
      _errorMessage = '';
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // ===================== CREATE COURSE (UPDATED) =====================
  Future<Course?> createCourse({
    required String title,
    required String description,
    required double price,
  }) async {
    try {
      // 1. Ambil Token dari penyimpanan
      final token = await _apiService.getToken();
      if (token == null) {
        throw Exception("Token tidak ditemukan, silakan login ulang.");
      }

      // 2. Buat Headers Manual (karena kita pakai http langsung disini)
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

      // 3. Request ke API
      final response = await http.post(
        Uri.parse('$_baseUrl/courses'), 
        headers: headers,
        body: jsonEncode({
          'title': title,
          'description': description,
          'price': price,
        }),
      );

      // 4. Cek Response
      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        print("DEBUG RESPONSE SERVICE: $responseBody");
        
        // Ambil data dan convert ke Model Course
        final newCourseData = responseBody['data'];
        
        // Pastikan parsing aman
        if (newCourseData == null) return null;

        return Course.fromJson(newCourseData); 
      } else {
        // Handle error message dari backend
        final body = jsonDecode(response.body);
        _errorMessage = body['message'] ?? 'Gagal membuat course';
        notifyListeners();
        return null; 
      }
    } catch (e) {
      print("ERROR CREATE COURSE: $e");
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // ===================== HELPER =====================
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // ===================== UPDATE COURSE =====================
  Future<Course?> updateCourse({
    required int id,
    required String title,
    required String description,
    required double price,
  }) async {
    try {
      final token = await _apiService.getToken();
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      // Perhatikan method PUT dan URL /$id
      final response = await http.put(
        Uri.parse('$_baseUrl/courses/$id'),
        headers: headers,
        body: jsonEncode({
          'title': title,
          'description': description,
          'price': price,
        }),
      );

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        return Course.fromJson(responseBody['data']);
      } else {
        final body = jsonDecode(response.body);
        _errorMessage = body['message'] ?? 'Gagal update course';
        notifyListeners();
        return null;
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // ===================== DELETE COURSE =====================
  Future<bool> deleteCourse(int id) async {
    try {
      final token = await _apiService.getToken();
      final headers = {
        'Authorization': 'Bearer $token',
      };

      final response = await http.delete(
        Uri.parse('$_baseUrl/courses/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        final body = jsonDecode(response.body);
        _errorMessage = body['message'] ?? 'Gagal menghapus course';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
