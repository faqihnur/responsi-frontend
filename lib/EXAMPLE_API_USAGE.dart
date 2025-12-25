// // EXAMPLE: Contoh Penggunaan ApiService dan AuthService
// // File ini adalah referensi, tidak perlu di-import di app

// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'services/api_service.dart';
// import 'services/auth_service.dart';


// /// ============================================================
// /// CONTOH 1: LOGIN dengan ApiService
// /// ============================================================
// class LoginExample {
//   static Future<void> handleLogin(
//     BuildContext context,
//     String email,
//     String password,
//   ) async {
//     final authService = context.read<AuthService>();
    
//     // 1. Call login (async)
//     final success = await authService.login(email, password);
    
//     // 2. Check hasil
//     if (success) {
//       print('✅ Login berhasil!');
//       print('User: ${authService.currentUser?.name}');
      
//       // 3. Navigate ke HomeScreen
//       Navigator.of(context).pushReplacement(
//         MaterialPageRoute(builder: (context) => const HomeScreen()),
//       );
//     } else {
//       print('❌ Login gagal: ${authService.errorMessage}');
      
//       // 4. Show error message
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(authService.errorMessage)),
//       );
//     }
//   }
// }

// /// ============================================================
// /// CONTOH 2: REGISTER dengan ApiService
// /// ============================================================
// class RegisterExample {
//   static Future<void> handleRegister(
//     BuildContext context,
//     String name,
//     String email,
//     String password,
//     String passwordConfirmation,
//   ) async {
//     final authService = context.read<AuthService>();
    
//     // 1. Call register
//     final success = await authService.register(
//       name,
//       email,
//       password,
//       passwordConfirmation,
//     );
    
//     // 2. Check hasil
//     if (success) {
//       print('✅ Register berhasil!');
//       print('User: ${authService.currentUser?.email}');
      
//       // 3. Auto login & navigate
//       Navigator.of(context).pushReplacement(
//         MaterialPageRoute(builder: (context) => const HomeScreen()),
//       );
//     } else {
//       print('❌ Register gagal: ${authService.errorMessage}');
//     }
//   }
// }

// /// ============================================================
// /// CONTOH 3: GET COURSES dengan FutureBuilder
// /// ============================================================
// class CourseListExample extends StatefulWidget {
//   const CourseListExample({Key? key}) : super(key: key);

//   @override
//   State<CourseListExample> createState() => _CourseListExampleState();
// }

// class _CourseListExampleState extends State<CourseListExample> {
//   final ApiService _apiService = ApiService();

//   @override
//   Widget build(BuildContext context) {
//     return FutureBuilder(
//       future: _apiService.getCourses(),
//       builder: (context, snapshot) {
//         // 1. Check connection state
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Center(
//             child: CircularProgressIndicator(),
//           );
//         }

//         // 2. Check error
//         if (snapshot.hasError) {
//           return Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const Icon(Icons.error_outline, size: 48, color: Colors.red),
//                 const SizedBox(height: 16),
//                 const Text('Error loading courses'),
//                 const SizedBox(height: 16),
//                 ElevatedButton(
//                   onPressed: () {
//                     // 3. Refresh dengan setState
//                     setState(() {});
//                   },
//                   child: const Text('Retry'),
//                 ),
//               ],
//             ),
//           );
//         }

//         // 4. Check empty data
//         if (!snapshot.hasData || snapshot.data!.data.isEmpty) {
//           return const Center(
//             child: Text('No courses available'),
//           );
//         }

//         // 5. Success - build list
//         final courses = snapshot.data!.data;
        
//         return ListView.builder(
//           itemCount: courses.length,
//           itemBuilder: (context, index) {
//             final course = courses[index];
//             return ListTile(
//               title: Text(course.title),
//               subtitle: Text('${course.userName} - \$${course.price}'),
//               trailing: const Icon(Icons.arrow_forward),
//               onTap: () {
//                 // Navigate to detail
//               },
//             );
//           },
//         );
//       },
//     );
//   }
// }

// /// ============================================================
// /// CONTOH 4: CREATE COURSE dengan ApiService
// /// ============================================================
// class CreateCourseExample extends StatefulWidget {
//   const CreateCourseExample({Key? key}) : super(key: key);

//   @override
//   State<CreateCourseExample> createState() => _CreateCourseExampleState();
// }

// class _CreateCourseExampleState extends State<CreateCourseExample> {
//   final _titleController = TextEditingController();
//   final _descriptionController = TextEditingController();
//   final _priceController = TextEditingController();
//   final ApiService _apiService = ApiService();
//   bool _isLoading = false;

//   Future<void> _handleCreateCourse() async {
//     // 1. Get values
//     final title = _titleController.text.trim();
//     final description = _descriptionController.text.trim();
//     final priceText = _priceController.text.trim();

//     // 2. Validate
//     if (title.isEmpty || description.isEmpty || priceText.isEmpty) {
//       _showSnackBar('All fields required');
//       return;
//     }

//     double price;
//     try {
//       price = double.parse(priceText);
//     } catch (e) {
//       _showSnackBar('Invalid price format');
//       return;
//     }

//     // 3. Check login
//     final authService = context.read<AuthService>();
//     if (!authService.isLoggedIn) {
//       _showSnackBar('Please login first');
//       return;
//     }

//     // 4. Show loading
//     setState(() => _isLoading = true);

//     try {
//       // 5. Call API
//       final response = await _apiService.createCourse(
//         title: title,
//         description: description,
//         price: price,
//       );

//       // 6. Check response
//       if (response['success'] == true) {
//         _showSnackBar('✅ Course created!', isSuccess: true);
        
//         // 7. Clear form & navigate
//         _titleController.clear();
//         _descriptionController.clear();
//         _priceController.clear();
        
//         if (!mounted) return;
//         Navigator.pop(context, true); // Return true to refresh list
//       } else {
//         _showSnackBar('❌ ${response['message']}');
//       }
//     } catch (e) {
//       _showSnackBar('Error: $e');
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   void _showSnackBar(String msg, {bool isSuccess = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(msg),
//         backgroundColor: isSuccess ? Colors.green : Colors.red,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Create Course')),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             // Title input
//             TextField(
//               controller: _titleController,
//               decoration: const InputDecoration(
//                 labelText: 'Title',
//                 border: OutlineInputBorder(),
//               ),
//             ),
//             const SizedBox(height: 20),
            
//             // Description input
//             TextField(
//               controller: _descriptionController,
//               decoration: const InputDecoration(
//                 labelText: 'Description',
//                 border: OutlineInputBorder(),
//               ),
//               maxLines: 4,
//             ),
//             const SizedBox(height: 20),
            
//             // Price input
//             TextField(
//               controller: _priceController,
//               keyboardType: TextInputType.number,
//               decoration: const InputDecoration(
//                 labelText: 'Price',
//                 prefixText: '\$ ',
//                 border: OutlineInputBorder(),
//               ),
//             ),
//             const SizedBox(height: 30),
            
//             // Submit button
//             ElevatedButton(
//               onPressed: _isLoading ? null : _handleCreateCourse,
//               child: Text(_isLoading ? 'Creating...' : 'Create Course'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _titleController.dispose();
//     _descriptionController.dispose();
//     _priceController.dispose();
//     super.dispose();
//   }
// }

// /// ============================================================
// /// CONTOH 5: PROTECTED ROUTE DENGAN AUTH CHECK
// /// ============================================================
// class ProtectedHomeScreen extends StatelessWidget {
//   const ProtectedHomeScreen({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<AuthService>(
//       builder: (context, authService, _) {
//         // 1. Check if logged in
//         if (!authService.isLoggedIn) {
//           // 2. Redirect ke login
//           return const LoginScreen();
//         }

//         // 3. Show home content
//         return Scaffold(
//           appBar: AppBar(
//             title: Text('Welcome ${authService.currentUser?.name}'),
//             actions: [
//               // Logout button
//               IconButton(
//                 icon: const Icon(Icons.logout),
//                 onPressed: () async {
//                   await authService.logout();
//                   if (!context.mounted) return;
//                   Navigator.of(context).pushReplacement(
//                     MaterialPageRoute(
//                       builder: (context) => const LoginScreen(),
//                     ),
//                   );
//                 },
//               ),
//             ],
//           ),
//           body: const Center(
//             child: Text('You are logged in!'),
//           ),
//         );
//       },
//     );
//   }
// }

// /// ============================================================
// /// CONTOH 6: LOGOUT
// /// ============================================================
// class LogoutExample {
//   static Future<void> handleLogout(BuildContext context) async {
//     final authService = context.read<AuthService>();
    
//     // 1. Call logout
//     await authService.logout();
    
//     // 2. Check state
//     if (!authService.isLoggedIn) {
//       print('✅ Logout berhasil!');
      
//       // 3. Navigate ke login
//       if (!context.mounted) return;
//       Navigator.of(context).pushReplacement(
//         MaterialPageRoute(builder: (context) => const LoginScreen()),
//       );
//     }
//   }
// }

// /// ============================================================
// /// CONTOH 7: UPDATE COURSE
// /// ============================================================
// class UpdateCourseExample {
//   static Future<void> updateCourse(
//     int courseId,
//     String title,
//     String description,
//     double price,
//   ) async {
//     final apiService = ApiService();
    
//     // 1. Call update
//     final response = await apiService.updateCourse(
//       courseId: courseId,
//       title: title,
//       description: description,
//       price: price,
//     );
    
//     // 2. Check response
//     if (response['success'] == true) {
//       print('✅ Course updated!');
//     } else {
//       print('❌ Update failed: ${response['message']}');
//     }
//   }
// }

// /// ============================================================
// /// CONTOH 8: DELETE COURSE
// /// ============================================================
// class DeleteCourseExample {
//   static Future<void> deleteCourse(int courseId) async {
//     final apiService = ApiService();
    
//     // 1. Call delete
//     final response = await apiService.deleteCourse(courseId);
    
//     // 2. Check response
//     if (response['success'] == true) {
//       print('✅ Course deleted!');
//     } else {
//       print('❌ Delete failed: ${response['message']}');
//     }
//   }
// }

// /// ============================================================
// /// CONTOH 9: CHECK LOGIN STATUS
// /// ============================================================
// class CheckLoginExample {
//   static Future<void> checkStatus() async {
//     final apiService = ApiService();
    
//     // 1. Check if has token
//     final isLoggedIn = await apiService.isLoggedIn();
    
//     // 2. Check result
//     if (isLoggedIn) {
//       print('✅ User sudah login');
      
//       // 3. Get user ID
//       final userId = await apiService.getUserId();
//       print('User ID: $userId');
//     } else {
//       print('❌ User belum login');
//     }
//   }
// }

// /// ============================================================
// /// CONTOH 10: ERROR HANDLING PATTERN
// /// ============================================================
// class ErrorHandlingExample {
//   static Future<void> safeApiCall(
//     BuildContext context,
//     Future Function() apiCall,
//   ) async {
//     try {
//       // 1. Call API
//       await apiCall();
      
//       print('✅ Success!');
//     } catch (e) {
//       // 2. Handle error
//       if (e.toString().contains('401')) {
//         // Auto logout
//         final authService = context.read<AuthService>();
//         await authService.logout();
        
//         if (!context.mounted) return;
//         Navigator.of(context).pushReplacement(
//           MaterialPageRoute(builder: (context) => const LoginScreen()),
//         );
//       } else if (e.toString().contains('Connection')) {
//         // Network error
//         print('❌ Network error');
//       } else {
//         // Other error
//         print('❌ Error: $e');
//       }
//     }
//   }
// }

// // Placeholder untuk screens yang tidak ada di file ini
// class HomeScreen extends StatelessWidget {
//   const HomeScreen({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return const Scaffold(body: Center(child: Text('Home')));
//   }
// }

// class LoginScreen extends StatelessWidget {
//   const LoginScreen({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return const Scaffold(body: Center(child: Text('Login')));
//   }
// }

// /// ============================================================
// /// NOTES:
// /// ============================================================
// /// 
// /// 1. ApiService adalah SINGLETON
// ///    - Akses dengan: ApiService()
// ///    - Semua method adalah async
// /// 
// /// 2. AuthService adalah ChangeNotifier
// ///    - Akses dengan: context.read<AuthService>()
// ///    - Rebuild UI dengan: Consumer<AuthService>()
// ///    - Notify listeners otomatis saat state berubah
// /// 
// /// 3. Token Management
// ///    - Token auto-save saat login
// ///    - Token auto-clear saat logout
// ///    - Token otomatis dikirim di header setiap protected request
// /// 
// /// 4. Error Handling
// ///    - 401 → Auto logout
// ///    - Network error → Show SnackBar
// ///    - Validation error → Show form error
// /// 
// /// 5. Loading States
// ///    - Use _isLoading flag untuk UI loading state
// ///    - authService.isLoading sudah auto-managed
// ///    - FutureBuilder auto-handle loading state
// /// 
// /// 6. Navigation
// ///    - Protected routes → Check authService.isLoggedIn
// ///    - After login → Navigate ke HomeScreen
// ///    - After logout → Navigate ke LoginScreen
// ///    - Use pushReplacement untuk prevent back navigation
// ///
// /// ============================================================
