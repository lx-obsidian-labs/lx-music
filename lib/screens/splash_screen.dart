import 'dart:async';
import 'package:flutter/material_ui.dart';
import 'package:provider/provider.dart';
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
    Timer(const Duration(milliseconds: 1200), () {
      final app = context.read<AppState>();
      final next = app.currentUser == null ? const AuthScreen() : const HomeShell();
      if (mounted) Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => next));
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF0B0B0F), Color(0xFF121A33)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 96, height: 96,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(colors: [Color(0xFF2E6BFF), Color(0xFF7A5CFF)]),
                boxShadow: const [BoxShadow(color: Color(0x552E6BFF), blurRadius: 30, offset: Offset(0,10))],
              ),
              child: const Icon(Icons.graphic_eq_rounded, color: Colors.white, size: 52),
            ),
            const SizedBox(height: 24),
            const Text('LX Music', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
            const SizedBox(height: 8),
            const Text('Premium sound. Real creators.', style: TextStyle(color: Color(0xFF9AA0B2), fontSize: 15)),
            const SizedBox(height: 6),
            const Text('LX Music by LX Obsidian Labs', style: TextStyle(color: Color(0xFF8EA2FF), fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 36),
            const Text('Developed and powered by LX Obsidian Labs.', style: TextStyle(color: Color(0xFF7E8598), fontSize: 12)),
          ]),
        ),
      ),
    );
  }
}


