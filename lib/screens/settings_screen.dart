import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../screens/auth_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _notifications =
          prefs.getBool('lx_notifications_enabled') ?? true);
    }
  }

  Future<void> _setNotifications(bool value) async {
    setState(() => _notifications = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('lx_notifications_enabled', value);
  }

  Future<void> _sendPasswordReset(AppState app, String? email) async {
    if (email == null || email.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No account email is available.')),
      );
      return;
    }
    final sent = await app.resetPassword(email);
    if (!mounted) return;
    final message = sent
        ? 'Password reset email sent to $email.'
        : (app.error ?? 'Could not send password reset email. Please try again.');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final u = app.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Close',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (u != null) ...[
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: LXColors.surface2,
                child: Icon(Icons.person, color: LXColors.muted),
              ),
              title: Text(u.displayName,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(
                  '@${u.username} · ${u.isArtist ? 'Artist / Creator' : 'Listener'}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pop(context),
            ),
            const Divider(height: 1),
          ],
          const Text('Account',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Password'),
            subtitle: const Text('Send a password reset email'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _sendPasswordReset(app, u?.email),
          ),
          ListTile(
            leading: const Icon(Icons.g_mobiledata),
            title: const Text('Sign in with Google'),
            subtitle: const Text('Currently enabled'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text(
                        'Google sign-in is available on the sign-in screen.')),
              );
            },
          ),
          const Divider(height: 1),
          const Text('Profile',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('Edit profile'),
            subtitle: const Text('Use Edit name on your profile screen'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.pop(context),
          ),
          const Divider(height: 1),
          const Text('Notifications',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('New upload notifications'),
            subtitle: const Text(
                'Save your preference on this device. Push alerts are not yet available.'),
            trailing: Switch(
              value: _notifications,
              activeThumbColor: LXColors.electricBlue,
              onChanged: _setNotifications,
            ),
          ),
          const Divider(height: 1),
          const Text('About',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('LX Music'),
            subtitle: const Text('Version 0.1.0+1'),
            onTap: () {
              showDialog(
                context: context,
                builder: (c) => AlertDialog(
                  backgroundColor: LXColors.surface,
                  title: const Text('LX Music'),
                  content: const Text(
                      'LX Music - premium music streaming and creator platform by LX Obsidian Labs.\nVersion 0.1.0+1. Prototype / active development.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(c),
                        child: const Text('OK')),
                  ],
                ),
              );
            },
          ),
          const Divider(height: 1),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    backgroundColor: LXColors.surface,
                    title: const Text('Sign out?'),
                    content: const Text(
                        'You can sign back in anytime. Your uploads and playlists stay saved on this device.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(c, false),
                          child: const Text('Cancel')),
                      ElevatedButton(
                          onPressed: () => Navigator.pop(c, true),
                          child: const Text('Sign out')),
                    ],
                  ),
                );
                if (confirm == true && mounted) {
                  await app.logout();
                  if (!mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const AuthScreen()),
                    (_) => false,
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: LXColors.danger),
              child: const Text('Sign out',
                  style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
