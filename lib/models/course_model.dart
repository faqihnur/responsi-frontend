// models/course_model.dart

class Course {
  final int id;
  final String title;
  final String description;
  final double price;
  final int userId;
  final String? userName;
  final String? imageUrl; // Optional untuk tampilan

  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.userId,
    this.userName,
    this.imageUrl,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      price: double.parse(json['price'].toString()),
      userId: json['user_id'] as int,
      userName: json['user']?['name'] as String?,
      imageUrl: json['image_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'price': price,
      'user_id': userId,
    };
  }
}
