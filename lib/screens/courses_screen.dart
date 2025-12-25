import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/colors.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/course_model.dart';
import 'course_detail_screen.dart';
import 'home_screen.dart';
import 'messages_list_screen.dart';
import 'profile_screen.dart';
import 'create_course_screen.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({Key? key}) : super(key: key);

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  final ApiService _apiService = ApiService();

  int _selectedIndex = 1;
  int _selectedCategoryIndex = 0;
  String _searchQuery = '';

  bool _isLoading = false;
  List<Course> _courses = [];

  final List<Map<String, dynamic>> _categories = [
    {'icon': '🎨', 'label': 'Design'},
    {'icon': '📢', 'label': 'Marketing'},
    {'icon': '💼', 'label': 'Business'},
    {'icon': '💰', 'label': 'Finance'},
    {'icon': '💻', 'label': 'Technology'},
  ];

  // ================= INIT =================
  @override
  void initState() {
    super.initState();
    _fetchCourses();
  }

  // ================= FETCH COURSES =================
  Future<void> _fetchCourses() async {
    print("--- MULAI FETCH DATA ---");
    setState(() => _isLoading = true);

    try {
      final data = await _apiService.getCourses();

      print("Status: Berhasil mengambil data");
      print("Jumlah Data: ${data.length}");

      setState(() {
        _courses = data;
        _isLoading = false;
      });
    } catch (e) {
      print("ERROR FETCH DATA: $e");
      setState(() => _isLoading = false);
    }
  }

  // ================= DELETE LOGIC (NEW) =================
  Future<void> _deleteCourse(int courseId) async {
    // 1. Panggil Service
    final authService = context.read<AuthService>();
    
    // Tampilkan loading sebentar (opsional, bisa juga pakai overlay loading)
    setState(() => _isLoading = true);

    final success = await authService.deleteCourse(courseId);

    setState(() => _isLoading = false);

    if (success) {
      // 2. Jika sukses di server, hapus dari list lokal (tanpa refresh API)
      setState(() {
        _courses.removeWhere((item) => item.id == courseId);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Course berhasil dihapus'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      // 3. Jika gagal
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authService.errorMessage.isNotEmpty 
              ? authService.errorMessage 
              : 'Gagal menghapus data'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showDeleteConfirmation(int courseId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Course'),
        content: const Text('Apakah anda yakin ingin menghapus course ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx), // Tutup dialog
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); // Tutup dialog
              _deleteCourse(courseId); // Eksekusi hapus
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final filteredCourses = _courses
        .where((course) =>
            course.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ================= SEARCH =================
            Padding(
              padding: const EdgeInsets.all(20),
              child: TextField(
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Search here',
                  filled: true,
                  fillColor: Colors.grey[100],
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            // ================= CATEGORIES =================
            SizedBox(
              height: 90,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  return _buildCategoryCard(
                    _categories[index]['icon'],
                    _categories[index]['label'],
                    index == _selectedCategoryIndex,
                    () => setState(() {
                      _selectedCategoryIndex = index;
                    }),
                  );
                },
              ),
            ),

            // ================= HEADER =================
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Available Courses',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  // Tombol Tambah di Header
                  IconButton(
                    icon: const Icon(Icons.add_circle,
                        color: AppColors.primaryBlue, size: 28),
                    onPressed: _navigateAndAddCourse,
                  ),
                ],
              ),
            ),

            // ================= COURSE LIST =================
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primaryBlue),
                    )
                  : filteredCourses.isEmpty
                      ? const Center(child: Text('No courses available'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: filteredCourses.length,
                          itemBuilder: (context, index) {
                            return _buildCourseCard(filteredCourses[index]);
                          },
                        ),
            ),
          ],
        ),
      ),

      // ================= FAB =================
      floatingActionButton: Consumer<AuthService>(
        builder: (context, auth, _) {
          if (!auth.isLoggedIn) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            backgroundColor: AppColors.primaryBlue,
            icon: const Icon(Icons.add),
            label: const Text('Create Course'),
            onPressed: _navigateAndAddCourse,
          );
        },
      ),

      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  // Helper untuk navigasi Add Course (dipakai di Header & FAB)
  Future<void> _navigateAndAddCourse() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateCourseScreen()),
    );

    if (result != null && result is Course) {
      print("Menerima data course baru: ${result.title}");
      setState(() {
        // Masukkan data baru ke paling atas
        _courses.insert(0, result);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data berhasil ditambahkan!")),
      );
    }
  }

  // ================= CATEGORY CARD =================
  Widget _buildCategoryCard(
      String icon, String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 90,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primaryBlue.withOpacity(0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primaryBlue : Colors.grey[300]!,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                color: selected ? AppColors.primaryBlue : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= COURSE CARD (UPDATED) =================
  Widget _buildCourseCard(Course course) {
    return GestureDetector(
      onTap: () {
        // Navigasi ke detail (Read Only)
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CourseDetailScreen(
              courseId: course.id,
              title: course.title,
              description: course.description,
              price: course.price,
              userName: course.userName ?? 'Unknown',
              imageUrl: course.imageUrl ?? 'https://via.placeholder.com/100',
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row Judul & Harga
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(course.title,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(course.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              TextStyle(color: Colors.grey[600], fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '\$${course.price}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                ),
              ],
            ),
            
            const Divider(height: 20),

            // Row Action Buttons (Edit & Delete)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // === TOMBOL EDIT ===
                InkWell(
                  onTap: () async {
                    // Navigasi ke CreateCourseScreen dengan membawa data lama (courseToEdit)
                    // Pastikan CreateCourseScreen sudah dimodifikasi seperti langkah sebelumnya
                    final updatedCourse = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CreateCourseScreen(courseToEdit: course),
                      ),
                    );

                    // Jika kembali membawa data update (tipe Course), update list lokal
                    if (updatedCourse != null && updatedCourse is Course) {
                      setState(() {
                        final index = _courses.indexWhere((c) => c.id == updatedCourse.id);
                        if (index != -1) {
                          _courses[index] = updatedCourse;
                        }
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Data berhasil diperbarui')),
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      children: const [
                        Icon(Icons.edit, size: 16, color: Colors.orange),
                        SizedBox(width: 4),
                        Text('Edit', style: TextStyle(color: Colors.orange, fontSize: 12)),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                // === TOMBOL DELETE ===
                InkWell(
                  onTap: () => _showDeleteConfirmation(course.id),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      children: const [
                        Icon(Icons.delete, size: 16, color: Colors.red),
                        SizedBox(width: 4),
                        Text('Hapus', style: TextStyle(color: Colors.red, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  // ================= BOTTOM NAV =================
  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      selectedItemColor: AppColors.primaryBlue,
      unselectedItemColor: Colors.grey,
      onTap: (index) {
        if (index == _selectedIndex) return;
        setState(() => _selectedIndex = index);

        if (index == 0) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        } else if (index == 2) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MessagesListScreen()),
          );
        } else if (index == 3) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const ProfileScreen()),
          );
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(
            icon: Icon(Icons.play_circle), label: 'Courses'),
        BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
      ],
    );
  }
}