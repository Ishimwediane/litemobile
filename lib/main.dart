import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/analysis_history.dart';
import 'screens/home_screen.dart';
import 'screens/detect_screen.dart';
import 'screens/history_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/auth_screen.dart';

// ── Global brand colours (green palette) ──────────────────────────────────────
const kGreen     = Color(0xFF3EB75A);
const kGreenDark = Color(0xFF2E8F45);
const kOrange    = Color(0xFFFF8C00);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HistoryStore.instance.init();
  runApp(const MobiKDApp());
}

class MobiKDApp extends StatelessWidget {
  const MobiKDApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MobiKD',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: kGreen,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'SF Pro Display',
      ),
      home: const RootScreen(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  ROOT — decides: Splash → Auth OR Main shell
// ─────────────────────────────────────────────────────────────────────────────
class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  // Always start on splash. After splash finishes we navigate.
  String _state = 'splash';
  bool _loggedIn = false; // result of auth check — read silently in background

  @override
  void initState() {
    super.initState();
    _preloadAuth(); // fetch auth status but DON'T change _state
  }

  /// Loads auth status quietly so it is ready when the splash finishes.
  Future<void> _preloadAuth() async {
    final prefs = await SharedPreferences.getInstance();
    _loggedIn = prefs.getBool('is_logged_in') ?? false;
    // No setState here — splash is still showing, let it finish first.
  }

  Future<void> _handleSignOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    await prefs.remove('current_user_phone');
    await prefs.remove('current_user_name');
    setState(() => _state = 'auth');
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, anim) =>
          FadeTransition(opacity: anim, child: child),
      child: _buildScreen(),
    );
  }

  Widget _buildScreen() {
    if (_state == 'splash') {
      return SplashScreen(
        key: const ValueKey('splash'),
        onFinished: () {
          // Now we know the auth result — navigate accordingly
          setState(() => _state = _loggedIn ? 'home' : 'auth');
        },
      );
    }

    if (_state == 'home') {
      return MainShell(
        key: const ValueKey('home'),
        onSignOut: _handleSignOut,
      );
    }

    return AuthScreen(
      key: const ValueKey('auth'),
      onLoginSuccess: () => setState(() => _state = 'home'),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  MAIN SHELL — tabs: Home | History | About
// ─────────────────────────────────────────────────────────────────────────────
class MainShell extends StatefulWidget {
  final VoidCallback onSignOut;
  const MainShell({super.key, required this.onSignOut});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const HomeScreen(),
      const DetectScreen(),
      const HistoryScreen(),
      ProfileScreen(onSignOut: widget.onSignOut),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: _buildNavBar(),
    );
  }

  Widget _buildNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFEEEEEE))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: 'Home',
                active: _currentIndex == 0,
                onTap: () => setState(() => _currentIndex = 0),
              ),
              _NavItem(
                icon: Icons.search_rounded,
                label: 'Detect',
                active: _currentIndex == 1,
                onTap: () => setState(() => _currentIndex = 1),
              ),
              _NavItem(
                icon: Icons.history_rounded,
                label: 'History',
                active: _currentIndex == 2,
                onTap: () => setState(() => _currentIndex = 2),
              ),
              _NavItem(
                icon: Icons.person_rounded,
                label: 'Profile',
                active: _currentIndex == 3,
                onTap: () => setState(() => _currentIndex = 3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  NAV ITEM
// ─────────────────────────────────────────────────────────────────────────────
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? kGreen : const Color(0xFFAAAAAA);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 80,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: active
                    ? kGreen.withValues(alpha: 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
