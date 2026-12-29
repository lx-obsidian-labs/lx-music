import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'theme.dart';
import 'state/app_state.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (error, stackTrace) {
    debugPrint('LX Music Firebase initialization failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
  final state = AppState();
  try {
    await state.init().timeout(const Duration(seconds: 12));
  } catch (error, stackTrace) {
    debugPrint('LX Music startup initialization failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
  runApp(LXMusicApp(state: state));
}

class LXMusicApp extends StatelessWidget {
  final AppState state;
  const LXMusicApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: state,
      child: MaterialApp(
        title: 'LX Music',
        debugShowCheckedModeBanner: false,
        theme: lxTheme(),
        home: const SplashScreen(),
      ),
    );
  }
}
