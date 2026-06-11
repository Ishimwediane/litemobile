import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  final VoidCallback? onSignOut;

  const AboutScreen({super.key, this.onSignOut});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F7F8),
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Farmer Guide & Info',
          style: TextStyle(
              fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF0D0D0D)),
        ),
        actions: [
          if (onSignOut != null)
            IconButton(
              icon: const Icon(Icons.logout_rounded, color: Color(0xFFE53935)),
              tooltip: 'Sign Out',
              onPressed: onSignOut,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo banner card (Using Blue Brand Colors)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3EB75A), Color(0xFF2E8F45)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3EB75A).withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.20),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.eco_rounded,
                        color: Colors.white, size: 34),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'MobiKD Potato Doctor',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Supporting farmers with instant offline diagnosis',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.90),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // How to scan guide
            _SectionHeader(title: 'How to Take a Good Photo'),
            const SizedBox(height: 12),
            _buildHowToCard(),

            const SizedBox(height: 24),

            // Disease guide card
            _SectionHeader(title: 'Identify Potato Diseases'),
            const SizedBox(height: 12),
            ...[
              (
                'Early Blight (Brown Spots)',
                'Look for dry, brown/black circular spots with concentric rings (like a target) starting on older lower leaves.',
                Icons.warning_amber_rounded,
                const Color(0xFFE57C1E)
              ),
              (
                'Late Blight (Dark Watery Spots)',
                'Look for large dark watery spots that turn black rapidly. Under humid weather, a white cottony mold appears on the underside of leaves.',
                Icons.dangerous_rounded,
                const Color(0xFFE53935)
              ),
              (
                'Healthy Leaf',
                'Clean, uniform green leaves with no dark brown spots, target markings, or white cottony mold.',
                Icons.check_circle_rounded,
                const Color(0xFF3EB75A) // Replaced green color
              ),
            ].map((d) => _DiseaseInfoCard(
                  title: d.$1,
                  description: d.$2,
                  icon: d.$3,
                  color: d.$4,
                )),

            const SizedBox(height: 24),

            // Field Management Tips
            _SectionHeader(title: 'Preventive Farming Practices'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFEEEEEE)),
              ),
              child: const Column(
                children: [
                  _TipRow(
                    title: 'Use Certified Seeds',
                    desc: 'Plant only clean, certified disease-free potato seed tubers.',
                  ),
                  Divider(color: Color(0xFFF5F5F5), height: 20),
                  _TipRow(
                    title: 'Crop Rotation',
                    desc: 'Avoid planting potatoes or tomatoes in the same field for 3 consecutive seasons to break disease cycles.',
                  ),
                  Divider(color: Color(0xFFF5F5F5), height: 20),
                  _TipRow(
                    title: 'Field Sanitation',
                    desc: 'Promptly remove, bury, or burn all infected leaves and residues at the first sign of late blight.',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Extension / Support Contact (Updated to Blue Theme)
            _SectionHeader(title: 'Get Help'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEBF3FC), // Soft blue
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFBCD8F5)), // Blue border
              ),
              child: Row(
                children: [
                  const Icon(Icons.phone_in_talk_rounded,
                      color: Color(0xFF3EB75A), size: 24),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Agriculture Extension Support',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF3EB75A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Call local helpline or consult extension officers for treatment advice.',
                          style: TextStyle(
                            fontSize: 12,
                            color: const Color(0xFF3EB75A).withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
            Center(
              child: Text(
                'MobiKD v1.0.0 • Offline Leaf Diagnostic App',
                style: const TextStyle(fontSize: 11, color: Color(0xFFBBBBBB)),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildHowToCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        children: [
          _StepRow(
            number: '1',
            text: 'Isolate a single leaf and center it in the frame.',
          ),
          const SizedBox(height: 14),
          _StepRow(
            number: '2',
            text: 'Keep the camera steady under natural daylight to avoid blur.',
          ),
          const SizedBox(height: 14),
          _StepRow(
            number: '3',
            text: 'Crop the leaf tightly so background soil/hands are excluded.',
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) => Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Color(0xFF777777),
          letterSpacing: 0.8,
        ),
      );
}

class _StepRow extends StatelessWidget {
  final String number;
  final String text;

  const _StepRow({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFF3EB75A), // Replaced green color
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
                color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
                fontSize: 13, color: Color(0xFF444444), height: 1.4),
          ),
        ),
      ],
    );
  }
}

class _DiseaseInfoCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  const _DiseaseInfoCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF222222)),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                      fontSize: 12, color: Color(0xFF666666), height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TipRow extends StatelessWidget {
  final String title;
  final String desc;

  const _TipRow({required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.check_rounded, color: Color(0xFF3EB75A), size: 18), // Replaced green color
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF333333)),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
