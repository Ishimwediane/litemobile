import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinished;
  const SplashScreen({super.key, required this.onFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<double> _scale;
  late Animation<double> _btnFade;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Logo fades + scales in
    _fade = CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.7, curve: Curves.easeIn));
    _scale = Tween<double>(begin: 0.80, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.7, curve: Curves.easeOutBack)),
    );

    // Button fades in after logo settles
    _btnFade = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.65, 1.0, curve: Curves.easeIn),
    );

    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onStart() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFEEF9EE),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              // ── Logo + name (vertically centered in top 75% of screen) ──
              SizedBox(
                height: screenHeight * 0.72,
                child: Center(
                  child: FadeTransition(
                    opacity: _fade,
                    child: ScaleTransition(
                      scale: _scale,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Logo image only
                          Image.asset(
                            'assets/mobilogo.png',
                            width: 200,
                            height: 200,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) =>
                                SizedBox(width: 200, height: 200,
                                    child: CustomPaint(painter: _MLogoFallbackPainter())),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ── "Let's Start" button (bottom of screen) ──────────────────
              FadeTransition(
                opacity: _btnFade,
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _onStart,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3EB75A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Let's Start",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_rounded, size: 20),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Fallback painted logo ────────────────────────────────────────────────────
class _MLogoFallbackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final mPaint = Paint()..color = const Color(0xFFFF8C00);
    final thick  = w * 0.14;
    final top    = h * 0.30;
    final bot    = h * 0.82;
    final mid    = h * 0.58;

    final mPath = Path()
      ..moveTo(w * 0.04, bot)
      ..lineTo(w * 0.04, top)
      ..lineTo(w * 0.04 + thick, top)
      ..lineTo(w * 0.50, mid)
      ..lineTo(w - thick - w * 0.04, top)
      ..lineTo(w - w * 0.04, top)
      ..lineTo(w - w * 0.04, bot)
      ..lineTo(w - thick - w * 0.04, bot)
      ..lineTo(w - thick - w * 0.04, top + thick * 1.6)
      ..lineTo(w * 0.50, mid + thick)
      ..lineTo(w * 0.04 + thick, top + thick * 1.6)
      ..lineTo(w * 0.04 + thick, bot)
      ..close();
    canvas.drawPath(mPath, mPaint);

    final leafPaint = Paint()..color = const Color(0xFF3EB75A);
    final cx   = w * 0.50;
    final base = h * 0.30;
    final leafPath = Path()
      ..moveTo(cx, base - h * 0.22)
      ..cubicTo(cx + w * 0.14, base - h * 0.18,
          cx + w * 0.14, base - h * 0.02, cx, base)
      ..cubicTo(cx - w * 0.14, base - h * 0.02,
          cx - w * 0.14, base - h * 0.18, cx, base - h * 0.22);
    canvas.drawPath(leafPath, leafPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
