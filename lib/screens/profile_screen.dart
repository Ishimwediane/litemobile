import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_config.dart';
import '../widgets/success_dialog.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onSignOut;
  const ProfileScreen({super.key, this.onSignOut});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameCtrl  = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _formKey   = GlobalKey<FormState>();

  String _oldPhone = '';
  bool _isLoading  = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final localPhone = prefs.getString('current_user_phone') ?? '';

    setState(() {
      _oldPhone = localPhone;
      _phoneCtrl.text = localPhone;
      _nameCtrl.text  = prefs.getString('current_user_name') ?? '';
    });

    try {
      final res = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/profile'),
        headers: ApiConfig.headers(localPhone),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          _nameCtrl.text  = data['name'] ?? '';
          _phoneCtrl.text = data['phone'] ?? '';
          _oldPhone        = data['phone'] ?? '';
        });
      }
    } catch (_) {}
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final newName  = _nameCtrl.text.trim();
    final newPhone = _phoneCtrl.text.trim();

    try {
      final res = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/profile/update'),
        headers: ApiConfig.headers(_oldPhone),
        body: jsonEncode({'phone': newPhone, 'name': newName}),
      );

      if (res.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('current_user_name', newName);
        await prefs.setString('current_user_phone', newPhone);
        _oldPhone = newPhone;

        if (mounted) {
          await showSuccessDialog(
            context,
            title: 'Profile Updated!',
            subtitle: 'Your personal details have been\nsuccessfully saved.',
            buttonLabel: 'Back to Home',
            onAction: () {},
          );
        }
      } else {
        _snack(jsonDecode(res.body)['detail'] ?? 'Failed to save.');
      }
    } catch (_) {
      _snack('Connection error. Is the server running?');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _snack(String msg) {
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
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: const BackButton(color: Color(0xFF0D0D0D)),
        title: const Text(
          'Personal Details',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0D0D0D),
          ),
        ),
        centerTitle: true,
        actions: [
          if (widget.onSignOut != null)
            IconButton(
              icon: const Icon(Icons.logout_rounded,
                  color: Color(0xFFE53935), size: 20),
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('is_logged_in', false);
                await prefs.remove('current_user_phone');
                await prefs.remove('current_user_name');
                widget.onSignOut!();
              },
              tooltip: 'Sign out',
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // ── Subtitle ───────────────────────────────────────
                      const Text(
                        'Your personal information will help our\nservice to reach you easily',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF888888),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // ── Avatar ─────────────────────────────────────────
                      Stack(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFEAF7EE),
                              border: Border.all(
                                color: const Color(0xFF3EB75A)
                                    .withValues(alpha: 0.30),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.person_rounded,
                              size: 52,
                              color: Color(0xFFBBBBBB),
                            ),
                          ),
                          Positioned(
                            bottom: 2,
                            right: 2,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: const BoxDecoration(
                                color: Color(0xFF3EB75A),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.camera_alt_rounded,
                                  size: 15, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // ── Full Name field ────────────────────────────────
                      _ProfileField(
                        controller: _nameCtrl,
                        label: 'Full name',
                        icon: Icons.person_outline_rounded,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter your name'
                            : null,
                      ),
                      const SizedBox(height: 14),

                      // ── Phone field ────────────────────────────────────
                      _ProfileField(
                        controller: _phoneCtrl,
                        label: 'Phone number',
                        icon: Icons.phone_outlined,
                        inputType: TextInputType.phone,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Please enter your phone number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ),
            ),

            // ── Save button (pinned at bottom) ─────────────────────────
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3EB75A),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        const Color(0xFF3EB75A).withValues(alpha: 0.45),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5),
                        )
                      : const Text(
                          'Save',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType inputType;
  final String? Function(String?)? validator;

  const _ProfileField({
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
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
            const TextStyle(color: Color(0xFF888888), fontSize: 13),
        prefixIcon: Icon(icon, size: 20, color: const Color(0xFF888888)),
        filled: true,
        fillColor: const Color(0xFFF7F7F8),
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
          borderSide:
              const BorderSide(color: Color(0xFF3EB75A), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red[700]!, width: 1.4),
        ),
      ),
    );
  }
}
