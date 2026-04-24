import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/analyzer_service.dart';
import '../widgets/upload_zone.dart';
import '../widgets/result_card.dart';
import '../widgets/image_source_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  File? _selectedImage;
  bool _isLoading = false;
  AnalysisResult? _result;
  final TextEditingController _promptController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _promptController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _pickFromGallery() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image != null) _setImage(File(image.path));
  }

  Future<void> _pickFromCamera() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );
    if (image != null) _setImage(File(image.path));
  }

  void _setImage(File file) {
    setState(() {
      _selectedImage = file;
      _result = null;
    });
    _fadeController.reset();
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => ImageSourceSheet(
        onGallery: () {
          Navigator.pop(context);
          _pickFromGallery();
        },
        onCamera: () {
          Navigator.pop(context);
          _pickFromCamera();
        },
      ),
    );
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null) {
      _showSnack('Please upload or take a photo first.');
      return;
    }

    setState(() {
      _isLoading = true;
      _result = null;
    });

    try {
      final result = await AnalyzerService.analyze(
        imageFile: _selectedImage!,
        prompt: _promptController.text.trim().isEmpty
            ? 'Describe what you see in this image in detail.'
            : _promptController.text.trim(),
      );
      setState(() => _result = result);
      _fadeController.forward();
    } catch (e) {
      _showSnack('Analysis failed: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontSize: 13)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F8),
      appBar: _buildAppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero text
              const Text(
                'What do you want\nto analyze?',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0D0D0D),
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Upload an image or take a photo and ask anything.',
                style: TextStyle(fontSize: 14, color: Color(0xFF888888)),
              ),
              const SizedBox(height: 24),

              // Upload zone
              UploadZone(
                selectedImage: _selectedImage,
                onTap: _showImageSourceSheet,
              ),

              const SizedBox(height: 16),

              // Camera / Gallery quick buttons
              Row(
                children: [
                  _QuickButton(
                    icon: Icons.camera_alt_rounded,
                    label: 'Camera',
                    onTap: _pickFromCamera,
                  ),
                  const SizedBox(width: 10),
                  _QuickButton(
                    icon: Icons.photo_library_rounded,
                    label: 'Gallery',
                    onTap: _pickFromGallery,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Prompt input
              _buildPromptInput(),

              const SizedBox(height: 20),

              // Analyze button
              _buildAnalyzeButton(),

              const SizedBox(height: 24),

              // Loading
              if (_isLoading) _buildLoading(),

              // Result
              if (_result != null && !_isLoading)
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: ResultCard(result: _result!),
                ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFF7F7F8),
      elevation: 0,
      scrolledUnderElevation: 0,
      title: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFF185FA5),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(Icons.image_search_rounded,
                color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          const Text(
            'Image Analyzer',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0D0D0D),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromptInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E5E5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome_rounded,
              color: Color(0xFF185FA5), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _promptController,
              maxLines: 3,
              minLines: 1,
              decoration: const InputDecoration(
                hintText: 'Ask anything about the image...\n(optional)',
                hintStyle: TextStyle(
                  fontSize: 13,
                  color: Color(0xFFBBBBBB),
                  height: 1.5,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
              style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
            ),
          ),
          if (_promptController.text.isNotEmpty)
            GestureDetector(
              onTap: () => setState(() => _promptController.clear()),
              child: const Icon(Icons.close_rounded,
                  color: Color(0xFFBBBBBB), size: 18),
            ),
        ],
      ),
    );
  }

  Widget _buildAnalyzeButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _analyzeImage,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF185FA5),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFCCDDEE),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.auto_fix_high_rounded, size: 18),
            SizedBox(width: 8),
            Text(
              'Analyze Image',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32),
      alignment: Alignment.center,
      child: Column(
        children: [
          const SizedBox(
            width: 36,
            height: 36,
            child: CircularProgressIndicator(
              color: Color(0xFF185FA5),
              strokeWidth: 2.5,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Analyzing your image...',
            style: TextStyle(fontSize: 13, color: Color(0xFF888888)),
          ),
        ],
      ),
    );
  }
}

class _QuickButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E5E5)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFF185FA5), size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
