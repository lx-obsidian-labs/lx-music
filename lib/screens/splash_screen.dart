import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'onboarding_screen.dart';
import '../theme.dart';
import '../state/app_state.dart';
import 'auth_screen.dart';
import 'home_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}
class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1600), _continueFromSplash);
  }

  Future<void> _continueFromSplash() async {
    final app = context.read<AppState>();
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool('lx_onboarding_complete') ?? false;
    if (!mounted) return;
    final Widget next = app.currentUser != null
        ? const HomeShell()
        : (seen ? const AuthScreen() : const OnboardingScreen());
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => next));
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D0A12), Color(0xFF1E1C26)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 104, height: 104,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                gradient: const LinearGradient(
                  colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: const [BoxShadow(color: Color(0x333B82F6), blurRadius: 40, offset: Offset(0, 20))],
              ),
              child: const Center(
                child: Icon(Icons.music_note_rounded, color: Colors.white, size: 56),
              ),
            ),
            const SizedBox(height: 32),
            const Text('LX Music', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900, letterSpacing: -0.8, color: Colors.white)),
            const SizedBox(height: 12),
            Text('Premium sound. Real creators.', style: const TextStyle(color: LXColors.muted, fontSize: 16)),
            const SizedBox(height: 6),
            const Text('LX Music by LX Obsidian Labs', style: TextStyle(color: LXColors.textMuted, fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 32),
            const Text('Developed and powered by LX Obsidian Labs.', style: TextStyle(color: LXColors.textMuted, fontSize: 12)),
          ]),
        ),
      ),
    );
  }
}