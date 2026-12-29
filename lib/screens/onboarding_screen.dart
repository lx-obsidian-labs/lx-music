import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme.dart';
import 'auth_screen.dart';
import 'home_shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      title: 'Discover New Music',
      body: 'Swipe through a vertical feed of hand-picked tracks from independent creators worldwide. Every song is scanned and ready to play.',
      icon: Icons.dashboard_outlined,
      color: Color(0xFF3B82F6),
    ),
    OnboardingPage(
      title: 'Upload Your Sound',
      body: 'Share your own music with the world. Record, add metadata and rights declaration, then scan to publish to the catalog and your artist profile.',
      icon: Icons.upload_outlined,
      color: Color(0xFF8B5CF6),
    ),
    OnboardingPage(
      title: 'Build Your Profile',
      body: 'Create your artist identity, showcase your tracks, grow followers, and connect with listeners who love your sound.',
      icon: Icons.person_outline,
      color: Color(0xFFEC4899),
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('lx_onboarding_complete', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AuthScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                children: _pages,
                onPageChanged: (index) => setState(() => _currentPage = index),
              ),
            ),
            const SizedBox(height: 24),
            _buildDotIndicator(),
            const SizedBox(height: 32),
            _buildActionButtons(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDotIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (index) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _currentPage == index
                ? LXColors.electricBlue
                : LXColors.muted,
          ),
        );
      }),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton(
          onPressed: _finishOnboarding,
          child: const Text('Skip'),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: _nextPage,
          style: ElevatedButton.styleFrom(
            backgroundColor: LXColors.electricBlue,
            foregroundColor: Colors.white,
            minimumSize: const Size(88, 44),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          ),
          child: _currentPage < _pages.length - 1
              ? const Text('Next')
              : _currentPage == 0
              ? const Text('Start as Guest')
              : const Text('Get Started'),
        ),
      ],
    );
  }
}

class OnboardingPage extends StatelessWidget {
  final String title;
  final String body;
  final IconData icon;
  final Color color;
  const OnboardingPage({
    super.key,
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0B0B0F), Color(0xFF171B2C), Color(0xFF101016)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 156,
            height: 156,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(44),
              gradient: LinearGradient(colors: [color, const Color(0xFF7C3AED)]),
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.28), blurRadius: 42, offset: const Offset(0, 18))],
            ),
            child: Icon(icon, color: Colors.white, size: 76),
          ),
          const SizedBox(height: 48),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              height: 1.15,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(color: LXColors.muted, fontSize: 15, height: 1.65),
          ),
          const SizedBox(height: 36),
          const Text(
            'LX MUSIC  •  LX OBSIDIAN LABS',
            style: TextStyle(color: LXColors.textMuted, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}