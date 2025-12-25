// screens/create_course_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/colors.dart';
import '../services/auth_service.dart';
import '../widgets/custom_button.dart';
import 'login_screen.dart';
import '../models/course_model.dart'; 

class CreateCourseScreen extends StatefulWidget {
  // Parameter opsional: Jika null = Mode Create, Jika ada isi = Mode Edit
  final Course? courseToEdit; 

  const CreateCourseScreen({Key? key, this.courseToEdit}) : super(key: key);

  @override
  State<CreateCourseScreen> createState() => _CreateCourseScreenState();
}

class _CreateCourseScreenState extends State<CreateCourseScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();

  bool _isLoading = false;

  // ================= INIT STATE (BARU) =================
  @override
  void initState() {
    super.initState();
    // Jika sedang mode EDIT, isi form dengan data lama
    if (widget.courseToEdit != null) {
      _titleController.text = widget.courseToEdit!.title;
      _descriptionController.text = widget.courseToEdit!.description;
      _priceController.text = widget.courseToEdit!.price.toString();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  // ================= HANDLE SUBMIT (UPDATED) =================
  Future<void> _handleSubmit() async {
    if (_isLoading) return;

    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final priceText = _priceController.text.trim();

    if (title.isEmpty || description.isEmpty || priceText.isEmpty) {
      _showSnackBar('Semua field harus diisi');
      return;
    }

    final price = double.tryParse(priceText);
    if (price == null || price <= 0) {
      _showSnackBar('Harga harus berupa angka lebih dari 0');
      return;
    }

    final authService = context.read<AuthService>();

    if (!authService.isLoggedIn) {
      _showSnackBar('Silakan login terlebih dahulu');
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }

    setState(() => _isLoading = true);

    Course? result;

    // === LOGIKA PEMILIHAN CREATE / UPDATE ===
    if (widget.courseToEdit == null) {
      // MODE CREATE
      result = await authService.createCourse(
        title: title,
        description: description,
        price: price,
      );
    } else {
      // MODE UPDATE
      // Pastikan fungsi updateCourse sudah ada di AuthService kamu
      result = await authService.updateCourse(
        id: widget.courseToEdit!.id,
        title: title,
        description: description,
        price: price,
      );
    }

    if (!mounted) return;

    // Cek apakah result TIDAK NULL (artinya berhasil)
    if (result != null) {
      final message = widget.courseToEdit == null 
          ? 'Course berhasil dibuat' 
          : 'Course berhasil diupdate';
          
      _showSnackBar(message, isSuccess: true);
      
      // Kirim DATA course balik ke halaman sebelumnya
      Navigator.pop(context, result); 
    
    } else {
      // Jika null, berarti gagal
      _showSnackBar(
        authService.errorMessage.isNotEmpty
            ? authService.errorMessage
            : 'Gagal memproses data',
      );
    }

    setState(() => _isLoading = false);
  }

  void _showSnackBar(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? Colors.green : Colors.red,
      ),
    );
  }

  // ===================== UI =====================
  @override
  Widget build(BuildContext context) {
    // Tentukan Judul berdasarkan Mode
    final isEditMode = widget.courseToEdit != null;
    final pageTitle = isEditMode ? 'Edit Course' : 'Create Course';
    final buttonText = isEditMode ? 'UPDATE COURSE' : 'CREATE COURSE';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          pageTitle, // Judul Dinamis
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel('Course Title'),
              _buildInput(_titleController, 'Enter course title'),

              const SizedBox(height: 20),

              _buildLabel('Description'),
              _buildInput(
                _descriptionController,
                'Enter course description',
                maxLines: 4,
              ),

              const SizedBox(height: 20),

              _buildLabel('Price'),
              _buildInput(
                _priceController,
                'Enter price',
                keyboardType: TextInputType.number,
                prefix: '\$ ',
              ),

              const SizedBox(height: 40),

              CustomButton(
                text: _isLoading ? 'PROCESSING...' : buttonText, // Teks Tombol Dinamis
                onPressed: () {
                  if (!_isLoading) {
                    _handleSubmit();
                  }
                },
                backgroundColor: AppColors.primaryBlue,
              ),

              const SizedBox(height: 12),

              CustomButton(
                text: 'CANCEL',
                onPressed: () => Navigator.pop(context),
                isOutlined: true,
                textColor: AppColors.primaryBlue,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===================== WIDGET HELPERS =====================
  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildInput(
    TextEditingController controller,
    String hint, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? prefix,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        prefixText: prefix,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}