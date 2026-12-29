import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'home_shell.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool artist = false;
  final email = TextEditingController();
  final username = TextEditingController();
  final name = TextEditingController();
  final password = TextEditingController();
  String? msg;
  bool busy = false;
  bool googleBusy = false;
  bool obscure = true;

  @override
  void dispose() {
    email.dispose();
    username.dispose();
    name.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final emailText = email.text.trim();
    final passText = password.text;
    final nameText = name.text.trim();
    final userText = username.text.trim();

    if (emailText.isEmpty || !emailText.contains('@')) {
      setState(() => msg = 'Enter a valid email address.');
      return;
    }
    if (passText.length < 8) {
      setState(() => msg = 'Password must be at least 8 characters.');
      return;
    }
    if (!isLogin) {
      if (nameText.isEmpty) { setState(() => msg = 'Display / artist name is required.'); return; }
      if (userText.length < 3) { setState(() => msg = 'Username must be at least 3 characters.'); return; }
    }

    setState(() { busy = true; msg = null; });
    final app = context.read<AppState>();
    bool ok;
    if (isLogin) {
      ok = await app.login(emailText, passText);
    } else {
      ok = await app.register(emailText, userText, passText, nameText, artist);
    }
    if (!mounted) return;
    setState(() => busy = false);
    if (ok) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeShell()));
    } else {
      setState(() => msg = app.error ?? (isLogin ? 'Could not sign in. Check your details.' : 'Could not create account. Try a different email or username.'));
    }
  }

  Future<void> resetPassword() async {
    final emailText = email.text.trim();
    if (emailText.isEmpty || !emailText.contains('@')) {
      setState(() => msg = 'Enter your email first, then tap Forgot password.');
      return;
    }
    setState(() { busy = true; msg = null; });
    final app = context.read<AppState>();
    final sent = await app.resetPassword(emailText);
    if (!mounted) return;
    setState(() {
      busy = false;
      msg = sent ? 'Password reset email sent to $emailText.' : (app.error ?? 'Could not send password reset email.');
    });
  }

  Future<void> signInWithGoogle() async {
    if (busy || googleBusy) return;
    setState(() { googleBusy = true; msg = null; });
    final error = await context.read<AppState>().signInWithGoogle();
    if (!mounted) return;
    setState(() => googleBusy = false);
    if (error != null) {
      setState(() => msg = error);
    } else {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeShell()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: const LinearGradient(colors: [LXColors.electricBlue, LXColors.electricIndigo])),
                    child: const Icon(Icons.graphic_eq_rounded, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  const Text('LX Music', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  const Text('by LX Obsidian Labs', style: TextStyle(color: LXColors.muted, fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text(
                    isLogin ? 'Sign in to listen, upload, and follow creators.' : 'Create your account. Own your sound.',
                    style: const TextStyle(color: LXColors.muted),
                  ),
                  const SizedBox(height: 28),
                  if (!isLogin) ...[
                    TextField(controller: name, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'Display / Artist name *'), enabled: !busy),
                    const SizedBox(height: 12),
                    TextField(controller: username, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'Username *'), enabled: !busy),
                    const SizedBox(height: 12),
                  ],
                  TextField(controller: email, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'Email *'), keyboardType: TextInputType.emailAddress, enabled: !busy),
                  const SizedBox(height: 12),
                  TextField(
                    controller: password,
                    decoration: InputDecoration(
                      labelText: 'Password (min 8 chars) *',
                      suffixIcon: IconButton(
                        tooltip: obscure ? 'Show password' : 'Hide password',
                        icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        onPressed: () => setState(() => obscure = !obscure),
                      ),
                    ),
                    obscureText: obscure,
                    enabled: !busy,
                    onSubmitted: (_) => busy ? null : submit(),
                  ),
                  if (!isLogin) ...[
                    const SizedBox(height: 8),
                    SwitchListTile(
                      value: artist,
                      onChanged: busy ? null : (v) => setState(() => artist = v),
                      title: const Text('I am an artist / creator'),
                      subtitle: const Text('Creates an artist profile for uploads and followers.', style: TextStyle(color: LXColors.muted, fontSize: 12)),
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: LXColors.electricBlue,
                    ),
                  ],
                  if (msg != null)
                    Padding(padding: const EdgeInsets.only(top: 8), child: Text(msg!, style: const TextStyle(color: LXColors.danger))),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: (busy || googleBusy) ? null : submit,
                    child: busy
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text(isLogin ? 'Sign in' : 'Create account'),
                  ),
                  if (isLogin)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: (busy || googleBusy) ? null : resetPassword,
                        child: const Text('Forgot password?'),
                      ),
                    ),
                  OutlinedButton(
                    onPressed: (busy || googleBusy) ? null : signInWithGoogle,
                    child: googleBusy
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.g_mobiledata, size: 28),
                              SizedBox(width: 8),
                              Text('Continue with Google', style: TextStyle(fontSize: 16)),
                            ],
                          ),
                  ),
                  const Divider(height: 24, color: LXColors.border),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: busy ? null : () => setState(() { isLogin = !isLogin; msg = null; }),
                    child: Text(isLogin ? "New here? Create an account" : "Already have an account? Sign in"),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'By continuing you agree to upload only music you own or have rights to distribute. Developed and powered by LX Obsidian Labs.',
                    style: TextStyle(color: LXColors.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}


