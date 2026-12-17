import 'package:flutter/material_ui.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'state/app_state.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.init();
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
