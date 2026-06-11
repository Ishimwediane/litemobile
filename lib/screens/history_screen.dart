import 'package:flutter/material.dart';
import '../models/analysis_history.dart';
import 'result_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _isLoading = false;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final online = await HistoryStore.instance.fetch();
    if (mounted) {
      setState(() {
        _isOffline = !online;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = HistoryStore.instance.items;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7F8),
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Scan History',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0D0D0D),
          ),
        ),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Clear History'),
                    content: const Text(
                        'Are you sure you want to delete all scan history?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Cancel')),
                      TextButton(
                        onPressed: () async {
                          setState(() => _isLoading = true);
                          await HistoryStore.instance.clear();
                          if (mounted) {
                            setState(() => _isLoading = false);
                            Navigator.pop(ctx);
                          }
                        },
                        child: const Text('Clear',
                            style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
              child: const Text(
                'Clear',
                style:
                    TextStyle(color: Color(0xFFE53935), fontSize: 13),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          if (_isOffline)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFE0B2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.wifi_off_rounded, color: Color(0xFFE65100), size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: const Text(
                      'Offline Mode: Cannot load latest history. Connect to the internet to refresh.',
                      style: TextStyle(
                        color: Color(0xFFE65100),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded, color: Color(0xFFE65100), size: 18),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: _loadHistory,
                    tooltip: 'Retry Connection',
                  ),
                ],
              ),
            ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF3EB75A),
                      strokeWidth: 3,
                    ),
                  )
                : (items.isEmpty ? _buildEmpty() : _buildList(items)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F1FB),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.history_rounded,
                size: 38, color: Color(0xFF3EB75A)),
          ),
          const SizedBox(height: 16),
          const Text(
            'No scans yet',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0D0D0D),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Scan a potato leaf from the Home tab\nto see results here.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Color(0xFF888888), height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<AnalysisHistoryItem> items) {
    // Group by date
    final Map<String, List<AnalysisHistoryItem>> grouped = {};
    for (final item in items) {
      final key = _dateLabel(item.timestamp);
      grouped.putIfAbsent(key, () => []).add(item);
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      children: grouped.entries.expand((entry) {
        return [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              entry.key,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF888888),
                letterSpacing: 0.5,
              ),
            ),
          ),
          ...entry.value.map((item) => _HistoryTile(
                item: item,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ResultDetailScreen(item: item),
                  ),
                ).then((_) => setState(() {})),
              )),
        ];
      }).toList(),
    );
  }

  String _dateLabel(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d     = DateTime(dt.year, dt.month, dt.day);
    if (d == today) return 'Today';
    if (d == today.subtract(const Duration(days: 1))) return 'Yesterday';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

class _HistoryTile extends StatelessWidget {
  final AnalysisHistoryItem item;
  final VoidCallback onTap;

  const _HistoryTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color  = _verdictColor(item);
    final icon   = _verdictIcon(item);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFEEEEEE)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 56,
                height: 56,
                child: Image.memory(item.imageBytes, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 12),

            // Text info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.verdict,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _timeLabel(item.timestamp),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFFAAAAAA),
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Confidence pill
                  if (item.stage2Confidence != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${(item.stage2Confidence! * 100).round()}% confidence',
                        style: TextStyle(
                            fontSize: 10,
                            color: color,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                ],
              ),
            ),

            // Status icon
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded,
                color: Color(0xFFCCCCCC), size: 18),
          ],
        ),
      ),
    );
  }

  Color _verdictColor(AnalysisHistoryItem item) {
    if (item.isRejected) return const Color(0xFF888888);
    if (item.isDiseased) return const Color(0xFFE53935);
    if (item.isHealthy)  return const Color(0xFF3B8C2A);
    return const Color(0xFF3EB75A);
  }

  IconData _verdictIcon(AnalysisHistoryItem item) {
    if (item.isRejected) return Icons.block_rounded;
    if (item.isDiseased) return Icons.warning_rounded;
    if (item.isHealthy)  return Icons.check_circle_rounded;
    return Icons.info_rounded;
  }

  String _timeLabel(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
