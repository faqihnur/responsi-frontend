// models/course_response_model.dart
import 'course_model.dart';

class CourseResponse {
  final bool success;
  final String message;
  final List<Course> data;

  CourseResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory CourseResponse.fromJson(Map<String, dynamic> json) {
    List<Course> courseList = [];
    
    try {
      if (json['data'] is List) {
        courseList = (json['data'] as List)
            .map((item) => Course.fromJson(item as Map<String, dynamic>))
            .toList();
      } else if (json is List) {
        // Handle jika response langsung array
        courseList = (json as List)
            .map((item) => Course.fromJson(item as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      print('Error parsing courses: $e');
    }

    return CourseResponse(
      success: json['success'] as bool? ?? true,
      message: json['message'] as String? ?? 'Courses loaded',
      data: courseList,
    );
  }
}
