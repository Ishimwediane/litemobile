import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/analyzer_service.dart';
import '../widgets/upload_zone.dart';
import '../widgets/result_card.dart';
import '../widgets/image_source_sheet.dart';

class DetectScreen extends StatefulWidget {
  const DetectScreen({super.key});

  @override
  State<DetectScreen> createState() => _DetectScreenState();
}

class _DetectScreenState extends State<DetectScreen>
    with SingleTickerProviderStateMixin {
  Uint8List? _imageBytes;
  bool _isLoading = false;
  AnalysisResult? _result;
  final ImagePicker _picker = ImagePicker();
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFromGallery() async {
    final XFile? image =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 90);
    if (image != null) _setImage(await image.readAsBytes());
  }

  Future<void> _pickFromCamera() async {
    final XFile? image =
        await _picker.pickImage(source: ImageSource.camera, imageQuality: 90);
    if (image != null) _setImage(await image.readAsBytes());
  }

  void _setImage(Uint8List bytes) {
    setState(() {
      _imageBytes = bytes;
      _result = null;
    });
    _fadeCtrl.reset();
  }

  void _showSourceSheet() {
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

  Future<void> _analyze() async {
    if (_imageBytes == null) {
      _snack('Please upload or take a photo first.');
      return;
    }
    setState(() {
      _isLoading = true;
      _result = null;
    });
    try {
      final result = await AnalyzerService.analyze(imageBytes: _imageBytes!);
      setState(() => _result = result);
      _fadeCtrl.forward();
    } catch (e) {
      _snack('Analysis failed: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontSize: 13)),
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7F8),
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Detect Disease',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0D0D0D),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Instruction banner ─────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3EB75A), Color(0xFF2E8F45)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3EB75A).withValues(alpha: 0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Upload a potato leaf',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white)),
                          const SizedBox(height: 4),
                          Text(
                            'Our AI runs a 2-stage check:\nLeaf validation → Disease detection',
                            style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.85),
                                height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.biotech_rounded,
                          color: Colors.white, size: 30),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── Upload zone ────────────────────────────────────────────
              UploadZone(imageBytes: _imageBytes, onTap: _showSourceSheet),
              const SizedBox(height: 12),

              // ── Camera / Gallery buttons ───────────────────────────────
              Row(
                children: [
                  _SourceBtn(
                    icon: Icons.camera_alt_rounded,
                    label: 'Camera',
                    onTap: _pickFromCamera,
                  ),
                  const SizedBox(width: 10),
                  _SourceBtn(
                    icon: Icons.photo_library_rounded,
                    label: 'Gallery',
                    onTap: _pickFromGallery,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ── Diagnose button ────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _analyze,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3EB75A),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        const Color(0xFF3EB75A).withValues(alpha: 0.45),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.biotech_rounded, size: 20),
                            SizedBox(width: 8),
                            Text('Diagnose Leaf',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700)),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Loading ────────────────────────────────────────────────
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Column(
                      children: [
                        CircularProgressIndicator(
                            color: Color(0xFF3EB75A), strokeWidth: 3),
                        SizedBox(height: 16),
                        Text('Running 2-stage analysis...',
                            style: TextStyle(
                                fontSize: 13, color: Color(0xFF888888))),
                      ],
                    ),
                  ),
                ),

              // ── Result ────────────────────────────────────────────────
              if (_result != null && !_isLoading) ...[
                if (_result!.isOffline)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFE0B2)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.wifi_off_rounded, color: Color(0xFFE65100), size: 20),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Running Offline: Checked locally on your phone. Connect to the internet to save this to your history.',
                            style: TextStyle(
                              color: Color(0xFFE65100),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                FadeTransition(
                  opacity: _fadeAnim,
                  child: ResultCard(result: _result!),
                ),
              ],

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _SourceBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SourceBtn(
      {required this.icon, required this.label, required this.onTap});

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
              Icon(icon, color: const Color(0xFF3EB75A), size: 18),
              const SizedBox(width: 8),
              Text(label,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1A1A1A))),
            ],
          ),
        ),
      ),
    );
  }
}
