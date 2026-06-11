import 'package:flutter/material.dart';
import '../services/analyzer_service.dart';

class ResultCard extends StatelessWidget {
  final AnalysisResult result;

  const ResultCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final color = _verdictColor();
    final icon  = _verdictIcon();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.06),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(18)),
              border: Border(
                  bottom: BorderSide(
                      color: color.withValues(alpha: 0.15), width: 1)),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    result.verdict,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
                if (result.stage2Confidence != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${(result.stage2Confidence! * 100).round()}%',
                      style: TextStyle(
                          fontSize: 12,
                          color: color,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
          ),

          // Pipeline stages
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StageRow(
                  step: '1',
                  label: 'Leaf Validator',
                  value: result.isLeaf ? 'Leaf ✓' : 'Not a leaf ✗',
                  confidence:
                      '${(result.stage1Confidence * 100).round()}%',
                  passed: result.isLeaf,
                ),
                if (result.stage2Label != null) ...[
                  const SizedBox(height: 8),
                  _StageRow(
                    step: '2',
                    label: 'Disease Detector',
                    value: result.verdict,
                    confidence:
                        '${(result.stage2Confidence! * 100).round()}%',
                    passed: result.isHealthy,
                  ),
                ],
              ],
            ),
          ),

          // Advice
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F7F8),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.tips_and_updates_rounded,
                      size: 15, color: Color(0xFF3EB75A)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      result.advice,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF555555),
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Tags
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Wrap(
              spacing: 7,
              runSpacing: 7,
              children: _tags()
                  .map((t) => _TagChip(label: t))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Color _verdictColor() {
    if (!result.isLeaf) return const Color(0xFF888888);
    if (result.isDiseased) return const Color(0xFFE53935);
    if (result.isHealthy)  return const Color(0xFF3B8C2A);
    return const Color(0xFF3EB75A);
  }

  IconData _verdictIcon() {
    if (!result.isLeaf) return Icons.block_rounded;
    if (result.isDiseased) return Icons.warning_rounded;
    if (result.isHealthy)  return Icons.check_circle_rounded;
    return Icons.info_rounded;
  }

  List<String> _tags() {
    switch (result.stage2Label) {
      case 'early_blight':    return ['early blight', 'fungal', 'treatment needed'];
      case 'late_blight':     return ['late blight', 'urgent', 'Phytophthora'];
      case 'healthy':         return ['healthy', 'no disease', 'monitor'];
      case 'not_potato_leaf': return ['non-potato', 'wrong crop'];
      default:
        return result.isLeaf ? ['leaf detected'] : ['not a leaf', 'rejected'];
    }
  }
}

class _StageRow extends StatelessWidget {
  final String step;
  final String label;
  final String value;
  final String confidence;
  final bool passed;

  const _StageRow({
    required this.step,
    required this.label,
    required this.value,
    required this.confidence,
    required this.passed,
  });

  @override
  Widget build(BuildContext context) {
    final c = passed ? const Color(0xFF3B8C2A) : const Color(0xFFE53935);
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF3EB75A).withValues(alpha: 0.10),
            shape: BoxShape.circle,
          ),
          child: Text(step,
              style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF3EB75A))),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 11, color: Color(0xFF888888))),
              Text(value,
                  style:
                      TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c)),
            ],
          ),
        ),
        Text(confidence,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF3EB75A))),
      ],
    );
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  const _TagChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF3DE),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xFF3B6D11),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
