import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userName = 'Farmer';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _userName = prefs.getString('current_user_name') ?? 'Farmer';
      });
    }
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F8),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────────────────────────
              _buildHeader(),
              const SizedBox(height: 20),

              // ── Hero banner ──────────────────────────────────────────────
              _buildHeroBanner(),
              const SizedBox(height: 24),

              // ── Section title ────────────────────────────────────────────
              const Text(
                'Potato Diseases Guide',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0D0D0D),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Learn to identify common potato leaf conditions',
                style: TextStyle(fontSize: 12, color: Color(0xFF888888)),
              ),
              const SizedBox(height: 14),

              // ── Disease cards ─────────────────────────────────────────────
              _DiseaseCard(
                title: 'Early Blight',
                tag: 'Fungal',
                tagColor: const Color(0xFFE67E22),
                tagBg: const Color(0xFFFEF3E2),
                icon: Icons.coronavirus_outlined,
                iconColor: const Color(0xFFE67E22),
                description:
                    'Caused by Alternaria solani. Dark brown spots with concentric rings appear on older leaves first. Spreads upward during warm, humid conditions.',
                tips: [
                  'Apply copper-based fungicide',
                  'Remove infected lower leaves',
                  'Ensure good air circulation',
                ],
                tipColor: const Color(0xFFE67E22),
              ),
              const SizedBox(height: 14),

              _DiseaseCard(
                title: 'Late Blight',
                tag: 'Urgent',
                tagColor: const Color(0xFFE53935),
                tagBg: const Color(0xFFFDECEC),
                icon: Icons.warning_amber_rounded,
                iconColor: const Color(0xFFE53935),
                description:
                    'Caused by Phytophthora infestans. Water-soaked lesions appear on leaves and quickly turn dark brown. Extremely destructive — can destroy an entire crop rapidly.',
                tips: [
                  'Apply fungicide immediately',
                  'Remove and destroy infected material',
                  'Avoid overhead watering',
                ],
                tipColor: const Color(0xFFE53935),
              ),
              const SizedBox(height: 14),

              _DiseaseCard(
                title: 'Healthy Potato',
                tag: 'Normal',
                tagColor: const Color(0xFF3EB75A),
                tagBg: const Color(0xFFEAF7EE),
                icon: Icons.eco_rounded,
                iconColor: const Color(0xFF3EB75A),
                description:
                    'A healthy potato plant has vibrant green leaves with no spots, lesions, or discoloration. Proper watering and nutrient management keeps plants disease-free.',
                tips: [
                  'Monitor every 3–5 days',
                  'Maintain proper soil nutrition',
                  'Rotate crops each season',
                ],
                tipColor: const Color(0xFF3EB75A),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$_greeting,',
              style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF777777),
                  fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Text(
                  _userName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0D0D0D),
                  ),
                ),
                const SizedBox(width: 6),
                const Text('👋', style: TextStyle(fontSize: 20)),
              ],
            ),
          ],
        ),
        // Logo badge
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFF3EB75A).withValues(alpha: 0.10),
            shape: BoxShape.circle,
            border: Border.all(
                color: const Color(0xFF3EB75A).withValues(alpha: 0.30)),
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/mobilogo.png',
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.eco_rounded,
                color: Color(0xFF3EB75A),
                size: 22,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3EB75A), Color(0xFF2E8F45)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3EB75A).withValues(alpha: 0.30),
            blurRadius: 16,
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
                const Text(
                  'AI Leaf Diagnosis',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Snap a photo of your potato leaf and get instant disease detection powered by AI.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.85),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Go to Detect →',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF3EB75A),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.spa_rounded, color: Colors.white, size: 36),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _DiseaseCard extends StatelessWidget {
  final String title;
  final String tag;
  final Color tagColor;
  final Color tagBg;
  final IconData icon;
  final Color iconColor;
  final String description;
  final List<String> tips;
  final Color tipColor;

  const _DiseaseCard({
    required this.title,
    required this.tag,
    required this.tagColor,
    required this.tagBg,
    required this.icon,
    required this.iconColor,
    required this.description,
    required this.tips,
    required this.tipColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Card header ──────────────────────────────────────────────────
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: tagBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0D0D0D),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: tagBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: tagColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Description ──────────────────────────────────────────────────
          Text(
            description,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF555555),
              height: 1.55,
            ),
          ),
          const SizedBox(height: 12),

          // ── Divider ──────────────────────────────────────────────────────
          Divider(color: Colors.grey.withValues(alpha: 0.15), height: 1),
          const SizedBox(height: 10),

          // ── Tips ─────────────────────────────────────────────────────────
          ...tips.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_outline_rounded,
                        size: 14, color: tipColor),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        t,
                        style: TextStyle(
                          fontSize: 12,
                          color: tipColor.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
