// models/auth_response_model.dart
import 'user_model.dart';

class AuthResponse {
  final bool success;
  final String message;
  final String? token;
  final User? user;

  AuthResponse({
    required this.success,
    required this.message,
    this.token,
    this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    // ===================== TOKEN =====================
    String? token;

    if (json['token'] != null) {
      token = json['token'] as String?;
    } else if (json['data'] is Map && json['data']['token'] != null) {
      token = json['data']['token'] as String?;
    }

    // ===================== USER =====================
    User? user;

    if (json['user'] is Map) {
      user = User.fromJson(json['user']);
    } else if (json['data'] is Map && json['data']['user'] is Map) {
      user = User.fromJson(json['data']['user']);
    } else if (json['data'] is Map) {
      // Backend kamu kirim user LANGSUNG di data
      user = User.fromJson(json['data']);
    }

    // ===================== DEBUG =====================
    print(
      'AuthResponse.fromJson → Token: '
      '${token != null ? "Found (${token.substring(0, 10)}...)" : "NOT FOUND"}',
    );
    print(
      'AuthResponse.fromJson → User: '
      '${user != null ? user.name : "NOT FOUND"}',
    );

    return AuthResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      token: token,
      user: user,
    );
  }
}
