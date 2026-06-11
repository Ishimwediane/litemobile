import 'package:flutter/material.dart';
import '../models/analysis_history.dart';

class ResultDetailScreen extends StatelessWidget {
  final AnalysisHistoryItem item;

  const ResultDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final verdictColor = _verdictColor();
    final verdictIcon  = _verdictIcon();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7F8),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              size: 18, color: Color(0xFF0D0D0D)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Scan Result',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0D0D0D),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image hero
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                width: double.infinity,
                height: 240,
                child: Image.memory(item.imageBytes, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 16),

            // Timestamp
            Text(
              _formatDate(item.timestamp),
              style: const TextStyle(fontSize: 12, color: Color(0xFF888888)),
            ),
            const SizedBox(height: 16),

            // Verdict banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: verdictColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: verdictColor.withValues(alpha: 0.30)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: verdictColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(verdictIcon, color: verdictColor, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.verdict,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: verdictColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        if (item.stage2Confidence != null)
                          Text(
                            '${(item.stage2Confidence! * 100).round()}% confidence',
                            style: TextStyle(
                              fontSize: 12,
                              color: verdictColor.withValues(alpha: 0.80),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Pipeline stages
            _buildSectionTitle('Analysis Pipeline'),
            const SizedBox(height: 8),
            _buildStageRow(
              step: '1',
              title: 'Leaf Validator',
              result: item.stage1Label == 'leaf' ? 'Leaf Detected ✓' : 'Not a Leaf ✗',
              confidence: item.stage1Confidence,
              passed: item.stage1Label == 'leaf',
            ),
            if (item.stage2Label != null) ...[
              const SizedBox(height: 8),
              _buildStageRow(
                step: '2',
                title: 'Disease Detector',
                result: item.verdict,
                confidence: item.stage2Confidence ?? 0,
                passed: item.isHealthy,
              ),
            ],
            const SizedBox(height: 16),

            // Advice card
            _buildSectionTitle('Recommendation'),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFEEEEEE)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.tips_and_updates_rounded,
                      color: Color(0xFF3EB75A), size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _advice(),
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF444444),
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String text) => Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Color(0xFF888888),
          letterSpacing: 0.5,
        ),
      );

  Widget _buildStageRow({
    required String step,
    required String title,
    required String result,
    required double confidence,
    required bool passed,
  }) {
    final color = passed ? const Color(0xFF3B8C2A) : const Color(0xFFE53935);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF3EB75A).withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Text(
              step,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF3EB75A),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0D0D0D),
                    )),
                Text(result,
                    style: TextStyle(fontSize: 12, color: color)),
              ],
            ),
          ),
          Text(
            '${(confidence * 100).round()}%',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF3EB75A),
            ),
          ),
        ],
      ),
    );
  }

  Color _verdictColor() {
    if (item.isRejected) return const Color(0xFF888888);
    if (item.isDiseased) return const Color(0xFFE53935);
    if (item.isHealthy)  return const Color(0xFF3B8C2A);
    return const Color(0xFF3EB75A);
  }

  IconData _verdictIcon() {
    if (item.isRejected) return Icons.block_rounded;
    if (item.isDiseased) return Icons.warning_rounded;
    if (item.isHealthy)  return Icons.check_circle_rounded;
    return Icons.info_rounded;
  }

  String _advice() {
    switch (item.stage2Label) {
      case 'early_blight':
        return 'Apply copper-based fungicide. Remove infected lower leaves. Ensure good air circulation around plants.';
      case 'late_blight':
        return 'Urgent: Apply fungicide immediately. Remove and destroy all infected plant material. Avoid overhead watering.';
      case 'healthy':
        return 'Your potato plant looks healthy! Continue regular monitoring every 3–5 days.';
      case 'not_potato_leaf':
        return 'This appears to be a leaf from a different plant species, not a potato.';
      default:
        return 'Take a clear, well-lit photo of a potato leaf and try again.';
    }
  }

  String _formatDate(DateTime dt) {
    final months = ['Jan','Feb','Mar','Apr','May','Jun',
                    'Jul','Aug','Sep','Oct','Nov','Dec'];
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}  •  $h:$m';
  }
}
