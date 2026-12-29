import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'auth_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;
  bool _showSkip = true;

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
      color: Color(0x8B5CF6),
    ),
    OnboardingPage(
      title: 'Build Your Profile',
      body: 'Create your artist identity, showcase your tracks, grow followers, and connect with listeners who love your sound.',
      icon: Icons.person_outline,
      color: Color(0xFFEC4899),
    ),
  ];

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

  void _finishOnboarding() {
    // Store that onboarding was shown
    if (context.mounted) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AuthScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _controller,
              children: _pages.map((page) => page).toList(),
              onPageChanged: (index) {
                setState(() => _currentPage = index);
              },
            ),
          ),
          const SizedBox(height: 24),
          _buildDotIndicator(),
          const SizedBox(height: 32),
          _buildActionButtons(),
        ],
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
        if (_currentPage > 0)
          TextButton(
            onPressed: () {
              _controller.jumpToPage(0);
              setState(() => _currentPage = 0);
            },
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
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // Each page will be built with its content
    return Container();
  }
}