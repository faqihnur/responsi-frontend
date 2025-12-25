// services/api_service.dart
import 'dart:convert';
import 'dart:async';
import 'dart:io' show Platform;

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_response_model.dart';
import '../models/course_model.dart';

class ApiService {
  // ===================== BASE URL =====================
  static const String _baseUrlAndroidEmulator = 'http://10.0.2.2:8000/api';
  static const String _baseUrlDesktop = 'http://127.0.0.1:8000/api';

  static String get _baseUrl {
    if (Platform.isAndroid) {
      return _baseUrlAndroidEmulator;
    } else {
      return _baseUrlDesktop;
    }
  }

  // ===================== CONSTANTS =====================
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';
  static const Duration _timeoutDuration = Duration(seconds: 10);

  SharedPreferences? _prefs;

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  Future<void> _ensurePrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // ===================== AUTH =====================

  /// LOGIN
  Future<AuthResponse> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/login'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'email': email,
              'password': password,
            }),
          )
          .timeout(_timeoutDuration);

      final jsonResponse = jsonDecode(response.body);
      final authResponse = AuthResponse.fromJson(jsonResponse);

      if (authResponse.success && authResponse.token != null) {
        await _saveToken(authResponse.token!);
        if (authResponse.user != null) {
          await _saveUser(authResponse.user!);
        }
      }

      return authResponse;
    } catch (e) {
      return AuthResponse(success: false, message: e.toString());
    }
  }

  /// REGISTER  ✅ FIX UTAMA
  Future<AuthResponse> register(
    String name,
    String email,
    String password,
    String passwordConfirmation,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/register'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'title': name,
              'email': email,
              'password': password,
              'password_confirmation': passwordConfirmation,
            }),
          )
          .timeout(_timeoutDuration);

      final jsonResponse = jsonDecode(response.body);
      final authResponse = AuthResponse.fromJson(jsonResponse);

      if (authResponse.success && authResponse.token != null) {
        await _saveToken(authResponse.token!);
        if (authResponse.user != null) {
          await _saveUser(authResponse.user!);
        }
      }

      return authResponse;
    } catch (e) {
      return AuthResponse(success: false, message: e.toString());
    }
  }

  /// LOGOUT
  Future<bool> logout() async {
    await _clearToken();
    await _clearUser();
    return true;
  }

  // ===================== COURSES =====================

  /// GET COURSES
  Future<List<Course>> getCourses() async {
    try {
      final token = await getToken();
      if (token == null) {
        throw UnauthorizedException('Token not found');
      }

      final response = await http
          .get(
            Uri.parse('$_baseUrl/courses'),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(_timeoutDuration);

      final List<dynamic> jsonList = jsonDecode(response.body);

      return jsonList
          .map((e) => Course.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// CREATE COURSE
  Future<bool> createCourse({
    required String title,
    required String description,
    required double price,
  }) async {
    try {
      final token = await getToken();
      if (token == null) {
        throw UnauthorizedException('No token found');
      }

      final response = await http
          .post(
            Uri.parse('$_baseUrl/courses'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'title': title,
              'description': description,
              'price': price,
            }),
          )
          .timeout(_timeoutDuration);

      final json = jsonDecode(response.body);
      return json['success'] == true || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  // ===================== TOKEN =====================

  Future<void> _saveToken(String token) async {
    await _ensurePrefs();
    await _prefs!.setString(_tokenKey, token);
  }

  Future<String?> getToken() async {
    await _ensurePrefs();
    return _prefs!.getString(_tokenKey);
  }

  Future<void> _clearToken() async {
    await _ensurePrefs();
    await _prefs!.remove(_tokenKey);
  }

  // ===================== USER =====================

  Future<void> _saveUser(dynamic user) async {
    await _ensurePrefs();
    await _prefs!.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<void> _clearUser() async {
    await _ensurePrefs();
    await _prefs!.remove(_userKey);
  }
}

// ===================== EXCEPTION =====================
class UnauthorizedException implements Exception {
  final String message;
  UnauthorizedException(this.message);
  @override
  String toString() => message;
}
