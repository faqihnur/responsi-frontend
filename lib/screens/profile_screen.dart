// screens/profile_screen.dart
import 'package:flutter/material.dart';
import '../constants/colors.dart';
import 'home_screen.dart';
import 'courses_screen.dart';
import 'messages_list_screen.dart';

// --- BARU: Impor halaman-halaman baru ---
import 'my_profile_detail_screen.dart';
import 'elements_screen.dart';
import 'color_skins_screen.dart';
import 'onboarding_screen.dart'; // Impor untuk logout

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _selectedIndex = 3; // Set default index to Profile (index 3)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () {
            // Kembali ke halaman sebelumnya (mungkin home?)
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
                  (route) => false,
            );
          },
        ),
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // My Profile Button
              _buildMenuButton(
                icon: Icons.person_outline,
                text: 'MY PROFILE',
                onPressed: () {
                  // --- BARU: Navigasi ke MyProfileDetailScreen ---
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const MyProfileDetailScreen()),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Elements Button
              _buildMenuButton(
                icon: Icons.grid_on_outlined,
                text: 'ELEMENTS',
                onPressed: () {
                  // --- BARU: Navigasi ke ElementsScreen ---
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const ElementsScreen()),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Color Skins Button
              _buildMenuButton(
                icon: Icons.palette_outlined,
                text: 'COLOR SKINS',
                onPressed: () {
                  // --- BARU: Navigasi ke ColorSkinsScreen ---
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const ColorSkinsScreen()),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Logout Button
              _buildMenuButton(
                icon: Icons.logout_outlined,
                text: 'LOGOUT',
                onPressed: () {
                  // --- BARU: Logika Logout (sesuai Source 5) ---
                  // Navigasi ke OnboardingScreen dan hapus semua halaman sebelumnya
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const OnboardingScreen()),
                        (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildMenuButton({
    required IconData icon,
    required String text,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        color: AppColors.primaryBlue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            )
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(width: 16),
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });

          // Navigasi ke halaman yang sesuai berdasarkan indeks
          if (index == 0) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
                  (route) => false,
            );
          } else if (index == 1) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => CoursesScreen()),
                  (route) => false,
            );
          } else if (index == 2) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => MessagesListScreen()),
                  (route) => false,
            );
          }
          // Jika index == 3 (Profile), tidak perlu navigasi karena sudah di sini
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primaryBlue,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.play_circle_outline),
            activeIcon: Icon(Icons.play_circle),
            label: 'Courses',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}