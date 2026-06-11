import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_config.dart';

// ── Shared design tokens ──────────────────────────────────────────────────────
const kGreen       = Color(0xFF3EB75A);
const kGreenDark   = Color(0xFF2E8F45);
const kOrange      = Color(0xFFFF8C00);
const kBgLight     = Color(0xFFF2FBF4);
const kTextDark    = Color(0xFF1A1A1A);
const kTextMuted   = Color(0xFF888888);
const kInputFill   = Color(0xFFF5F5F5);
const kBorderFocus = kGreen;

class AuthScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  const AuthScreen({super.key, required this.onLoginSuccess});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isSignUp = false;

  void _switchMode() => setState(() => _isSignUp = !_isSignUp);

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      transitionBuilder: (child, anim) =>
          FadeTransition(opacity: anim, child: child),
      child: _isSignUp
          ? _SignUpPage(
              key: const ValueKey('signup'),
              onSwitch: _switchMode,
              onSuccess: widget.onLoginSuccess,
            )
          : _LoginPage(
              key: const ValueKey('login'),
              onSwitch: _switchMode,
              onSuccess: widget.onLoginSuccess,
            ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  LOGIN PAGE
// ─────────────────────────────────────────────────────────────────────────────
class _LoginPage extends StatefulWidget {
  final VoidCallback onSwitch;
  final VoidCallback onSuccess;
  const _LoginPage({super.key, required this.onSwitch, required this.onSuccess});

  @override
  State<_LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<_LoginPage> {
  final _formKey       = GlobalKey<FormState>();
  final _phoneCtrl     = TextEditingController();
  final _passwordCtrl  = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final res = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/login'),
        headers: ApiConfig.headers(null),
        body: jsonEncode({
          'phone': _phoneCtrl.text.trim(),
          'password': _passwordCtrl.text.trim(),
        }),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_logged_in', true);
        await prefs.setString('current_user_phone', data['phone']);
        await prefs.setString('current_user_name', data['name']);
        widget.onSuccess();
      } else if (res.statusCode == 401) {
        _err('Incorrect password. Please try again.');
      } else if (res.statusCode == 404) {
        _err('Phone number not registered. Please sign up!');
      } else {
        _err(jsonDecode(res.body)['detail'] ?? 'Login failed.');
      }
    } catch (_) {
      // Check if matches the demo credentials (offline login fallback)
      final phone = _phoneCtrl.text.trim();
      final password = _passwordCtrl.text.trim();
      if (phone == '0788123456' && password == 'password123') {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_logged_in', true);
        await prefs.setString('current_user_phone', phone);
        await prefs.setString('current_user_name', 'Demo Farmer (Offline)');
        widget.onSuccess();
        
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text(
            'Offline Login: Authenticated locally with Demo Credentials.',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          backgroundColor: Colors.orange[800],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ));
      } else {
        _err('Connection error. Make sure the server is running.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _err(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontSize: 13)),
      backgroundColor: Colors.red[700],
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              // ── Illustration area ──────────────────────────────────────────
              Center(
                child: SizedBox(
                  height: 200,
                  child: _AuthIllustration(isSignUp: false),
                ),
              ),
              const SizedBox(height: 24),

              // ── Title ──────────────────────────────────────────────────────
              const Text('Login',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: kTextDark,
                  )),
              const SizedBox(height: 4),
              const Text('Welcome back! Please log in to continue.',
                  style: TextStyle(fontSize: 13, color: kTextMuted)),
              const SizedBox(height: 24),

              // ── Form ───────────────────────────────────────────────────────
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _Field(
                      controller: _phoneCtrl,
                      label: 'Phone number',
                      icon: Icons.phone_outlined,
                      inputType: TextInputType.phone,
                      validator: _validatePhone,
                    ),
                    const SizedBox(height: 14),
                    _PasswordField(
                      controller: _passwordCtrl,
                      label: 'Password',
                      obscure: _obscure,
                      onToggle: () => setState(() => _obscure = !_obscure),
                      validator: _validatePassword,
                    ),
                    const SizedBox(height: 28),

                    // ── Log In button ─────────────────────────────────────────
                    _GreenButton(
                      label: 'Log In',
                      loading: _loading,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Switch to Sign Up ─────────────────────────────────────────
              Center(
                child: RichText(
                  text: TextSpan(
                    text: "Don't have an account? ",
                    style: const TextStyle(color: kTextMuted, fontSize: 13),
                    children: [
                      WidgetSpan(
                        child: GestureDetector(
                          onTap: widget.onSwitch,
                          child: const Text(
                            'Sign up',
                            style: TextStyle(
                              color: kGreen,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SIGN UP PAGE
// ─────────────────────────────────────────────────────────────────────────────
class _SignUpPage extends StatefulWidget {
  final VoidCallback onSwitch;
  final VoidCallback onSuccess;
  const _SignUpPage({super.key, required this.onSwitch, required this.onSuccess});

  @override
  State<_SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<_SignUpPage> {
  final _formKey      = GlobalKey<FormState>();
  final _nameCtrl     = TextEditingController();
  final _phoneCtrl    = TextEditingController();
  final _passCtrl     = TextEditingController();
  final _repassCtrl   = TextEditingController();
  bool _obscure1 = true;
  bool _obscure2 = true;
  bool _loading  = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _repassCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final res = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/signup'),
        headers: ApiConfig.headers(null),
        body: jsonEncode({
          'phone': _phoneCtrl.text.trim(),
          'password': _passCtrl.text.trim(),
          'name': _nameCtrl.text.trim().isEmpty
              ? 'Farmer ${_phoneCtrl.text.trim()}'
              : _nameCtrl.text.trim(),
        }),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_logged_in', true);
        await prefs.setString('current_user_phone', data['phone']);
        await prefs.setString('current_user_name', data['name']);
        widget.onSuccess();
      } else {
        _err(jsonDecode(res.body)['detail'] ?? 'Registration failed.');
      }
    } catch (_) {
      _err('Connection error. Make sure the server is running.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _err(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontSize: 13)),
      backgroundColor: Colors.red[700],
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              // ── Illustration ───────────────────────────────────────────────
              Center(
                child: SizedBox(
                  height: 180,
                  child: _AuthIllustration(isSignUp: true),
                ),
              ),
              const SizedBox(height: 20),

              // ── Title ──────────────────────────────────────────────────────
              const Text('Sign up',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: kTextDark,
                  )),
              const SizedBox(height: 4),
              const Text('Create your account to get started.',
                  style: TextStyle(fontSize: 13, color: kTextMuted)),
              const SizedBox(height: 20),

              // ── Form ───────────────────────────────────────────────────────
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _Field(
                      controller: _nameCtrl,
                      label: 'Full Name',
                      icon: Icons.person_outline_rounded,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Please enter your name'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    _Field(
                      controller: _phoneCtrl,
                      label: 'Phone number',
                      icon: Icons.phone_outlined,
                      inputType: TextInputType.phone,
                      validator: _validatePhone,
                    ),
                    const SizedBox(height: 14),
                    _PasswordField(
                      controller: _passCtrl,
                      label: 'Password',
                      obscure: _obscure1,
                      onToggle: () => setState(() => _obscure1 = !_obscure1),
                      validator: _validatePassword,
                    ),
                    const SizedBox(height: 14),
                    _PasswordField(
                      controller: _repassCtrl,
                      label: 'Re-enter password',
                      obscure: _obscure2,
                      onToggle: () => setState(() => _obscure2 = !_obscure2),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Please confirm password';
                        if (v != _passCtrl.text) return 'Passwords do not match';
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),

                    _GreenButton(
                      label: 'Sign Up',
                      loading: _loading,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── Switch to Login ────────────────────────────────────────────
              Center(
                child: RichText(
                  text: TextSpan(
                    text: 'Already have an account? ',
                    style: const TextStyle(color: kTextMuted, fontSize: 13),
                    children: [
                      WidgetSpan(
                        child: GestureDetector(
                          onTap: widget.onSwitch,
                          child: const Text(
                            'Log in',
                            style: TextStyle(
                              color: kGreen,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SHARED WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType inputType;
  final String? Function(String?)? validator;

  const _Field({
    required this.controller,
    required this.label,
    required this.icon,
    this.inputType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: inputType,
      validator: validator,
      decoration: _dec(label, icon),
    );
  }
}

class _PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool obscure;
  final VoidCallback onToggle;
  final String? Function(String?)? validator;

  const _PasswordField({
    required this.controller,
    required this.label,
    required this.obscure,
    required this.onToggle,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator,
      decoration: _dec(label, Icons.lock_outline_rounded).copyWith(
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            size: 18,
            color: kTextMuted,
          ),
          onPressed: onToggle,
        ),
      ),
    );
  }
}

InputDecoration _dec(String label, IconData icon) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: kTextMuted, fontSize: 13),
    prefixIcon: Icon(icon, size: 20, color: kTextMuted),
    filled: true,
    fillColor: kInputFill,
    contentPadding: const EdgeInsets.symmetric(vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: kBorderFocus, width: 1.6),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.red[700]!, width: 1.4),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.red[700]!, width: 1.4),
    ),
  );
}

class _GreenButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback onPressed;

  const _GreenButton({
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: kGreen,
          foregroundColor: Colors.white,
          disabledBackgroundColor: kGreen.withValues(alpha: 0.55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
          shadowColor: Colors.transparent,
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  AUTH ILLUSTRATION  (custom-painted, matching AgriPlant's illustration style)
// ─────────────────────────────────────────────────────────────────────────────

class _AuthIllustration extends StatelessWidget {
  final bool isSignUp;
  const _AuthIllustration({required this.isSignUp});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: isSignUp ? _SignUpIllustrationPainter() : _LoginIllustrationPainter(),
    );
  }
}

/// Login scene: person holding a phone in front of a form card
class _LoginIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final green  = const Color(0xFF3EB75A);
    final orange = const Color(0xFFFF8C00);
    final skin   = const Color(0xFFFFCBA4);
    final grey   = const Color(0xFFEEEEEE);

    // Card background (form card)
    _roundRect(canvas, Rect.fromLTWH(size.width * 0.15, size.height * 0.15,
        size.width * 0.62, size.height * 0.70), 16, grey);

    // Card lines (simulated input fields)
    for (int i = 0; i < 3; i++) {
      final y = size.height * (0.32 + i * 0.15);
      _roundRect(canvas, Rect.fromLTWH(size.width * 0.24, y,
          size.width * 0.44, 10), 5, Colors.white);
    }

    // Green button on card
    _roundRect(canvas, Rect.fromLTWH(size.width * 0.26, size.height * 0.70,
        size.width * 0.40, 16), 8, green);

    // Person body
    _circle(canvas, Offset(size.width * 0.74, size.height * 0.22),
        size.width * 0.08, skin);
    // Body shape
    final bodyPaint = Paint()..color = green;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.66, size.height * 0.34,
            size.width * 0.16, size.height * 0.32),
        const Radius.circular(8),
      ),
      bodyPaint,
    );
    // Arm pointing at card
    _line(canvas, Offset(size.width * 0.66, size.height * 0.46),
        Offset(size.width * 0.50, size.height * 0.52), skin, 6);

    // Leaf accent
    _drawLeaf(canvas, Offset(size.width * 0.18, size.height * 0.12),
        size.width * 0.08, orange);

    // Check icon on top of card
    final cx = size.width * 0.46;
    final cy = size.height * 0.12;
    _circle(canvas, Offset(cx, cy), size.width * 0.06, green);
    final cp = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(cx - 5, cy)
      ..lineTo(cx - 1, cy + 4)
      ..lineTo(cx + 5, cy - 4);
    canvas.drawPath(path, cp);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Sign-up scene: person sitting at a desk with a laptop
class _SignUpIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final green  = const Color(0xFF3EB75A);
    final orange = const Color(0xFFFF8C00);
    final skin   = const Color(0xFFFFCBA4);
    final grey   = const Color(0xFFEEEEEE);

    // Form/screen card
    _roundRect(canvas, Rect.fromLTWH(size.width * 0.18, size.height * 0.10,
        size.width * 0.58, size.height * 0.62), 16, grey);

    // Input fields on card
    for (int i = 0; i < 3; i++) {
      final y = size.height * (0.24 + i * 0.14);
      _roundRect(canvas, Rect.fromLTWH(size.width * 0.27, y,
          size.width * 0.38, 10), 5, Colors.white);
    }

    // Green button
    _roundRect(canvas, Rect.fromLTWH(size.width * 0.28, size.height * 0.64,
        size.width * 0.36, 15), 7, green);

    // Person head
    _circle(canvas, Offset(size.width * 0.80, size.height * 0.22),
        size.width * 0.08, skin);

    // Person body
    final bp = Paint()..color = orange;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.72, size.height * 0.33,
            size.width * 0.16, size.height * 0.26),
        const Radius.circular(8),
      ),
      bp,
    );

    // Arm
    _line(canvas, Offset(size.width * 0.72, size.height * 0.44),
        Offset(size.width * 0.52, size.height * 0.48), skin, 6);

    // Leaf top-left
    _drawLeaf(canvas, Offset(size.width * 0.10, size.height * 0.08),
        size.width * 0.09, green);

    // Leaf bottom-right
    _drawLeaf(canvas, Offset(size.width * 0.84, size.height * 0.78),
        size.width * 0.07, green);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── helpers ──────────────────────────────────────────────────────────────────

void _circle(Canvas c, Offset center, double r, Color color) {
  c.drawCircle(center, r, Paint()..color = color);
}

void _roundRect(Canvas c, Rect rect, double r, Color color) {
  c.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(r)),
      Paint()..color = color);
}

void _line(Canvas c, Offset a, Offset b, Color color, double width) {
  c.drawLine(a, b, Paint()..color = color..strokeWidth = width..strokeCap = StrokeCap.round);
}

void _drawLeaf(Canvas c, Offset tip, double size, Color color) {
  final p = Path();
  p.moveTo(tip.dx, tip.dy - size);
  p.cubicTo(tip.dx + size * 0.7, tip.dy - size * 0.7,
      tip.dx + size * 0.7, tip.dy + size * 0.1, tip.dx, tip.dy + size * 0.2);
  p.cubicTo(tip.dx - size * 0.7, tip.dy + size * 0.1,
      tip.dx - size * 0.7, tip.dy - size * 0.7, tip.dx, tip.dy - size);
  c.drawPath(p, Paint()..color = color);
}

// ── Validators ────────────────────────────────────────────────────────────────

String? _validatePhone(String? v) {
  if (v == null || v.trim().isEmpty) return 'Please enter your phone number';
  final clean = v.replaceAll(RegExp(r'\s+'), '');
  if (!RegExp(r'^\+?[0-9]{8,15}$').hasMatch(clean)) {
    return 'Enter a valid phone number';
  }
  return null;
}

String? _validatePassword(String? v) {
  if (v == null || v.isEmpty) return 'Please enter a password';
  if (v.length < 6) return 'Password must be at least 6 characters';
  return null;
}
