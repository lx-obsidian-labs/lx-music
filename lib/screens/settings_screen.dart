import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../state/app_state.dart';
import '../services/player_service.dart';
import '../theme.dart';
import '../screens/auth_screen.dart';
import '../screens/library_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool? _notifications;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _notifications = prefs.getBool('lx_notifications_enabled') ?? true);
    }
  }

  Future<void> _setNotifications(bool value) async {
    setState(() => _notifications = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('lx_notifications_enabled', value);
  }

  Future<void> _confirmPasswordReset(AppState app, String? email) async {
    if (email == null || email.trim().isEmpty) {
      _snack('No account email is available.');
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: LXColors.surface2,
        title: const Text('Reset password?', style: TextStyle(color: LXColors.text)),
        content: Text('Send a password reset link to $email?', style: const TextStyle(color: LXColors.muted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Send link')),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final sent = await app.resetPassword(email);
    if (!mounted) return;
    _snack(sent ? 'Password reset email sent to $email.' : (app.error ?? 'Could not send password reset email.'));
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final u = app.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (u != null) ...[
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: LXColors.surface2,
                child: Icon(Icons.person, color: LXColors.muted),
              ),
              title: Text(u.displayName, style: const TextStyle(fontWeight: FontWeight.w800, color: LXColors.text)),
              subtitle: Text('@${u.username}  ·  ${u.isArtist ? 'Artist / Creator' : 'Listener'}',
                  style: const TextStyle(color: LXColors.muted)),
            ),
            const Divider(height: 1),
          ],
          const Text('Account', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: LXColors.text)),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Password'),
            subtitle: const Text('Send a password reset email'),
            onTap: () => _confirmPasswordReset(app, u?.email),
          ),
          const Divider(height: 1),
          const Text('Preferences', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: LXColors.text)),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Upload notifications'),
            subtitle: const Text('Save your notification preference on this device'),
            trailing: _notifications == null
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                : Switch(
                    value: _notifications!,
                    activeThumbColor: LXColors.electricBlue,
                    onChanged: _setNotifications,
                  ),
          ),
          const Divider(height: 1),
          const Text('Library', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: LXColors.text)),
          ListTile(
            leading: const Icon(Icons.library_music_outlined),
            title: const Text('Local device music'),
            subtitle: const Text('Scan and play audio stored on this device'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => LibraryScreen(player: PlayerService.instance)),
            ),
          ),
          const Divider(height: 1),
          const Text('About', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: LXColors.text)),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('LX Music'),
            subtitle: const Text('Version 0.1.0+1'),
            onTap: () {
              showDialog(
                context: context,
                builder: (c) => AlertDialog(
                  backgroundColor: LXColors.surface2,
                  title: const Text('LX Music', style: TextStyle(color: LXColors.text)),
                  content: const Text(
                    'LX Music - premium music streaming and creator platform by LX Obsidian Labs.\nVersion 0.1.0+1. Prototype / active development.',
                    style: TextStyle(color: LXColors.muted),
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK')),
                  ],
                ),
              );
            },
          ),
          const Divider(height: 1),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    backgroundColor: LXColors.surface,
                    title: const Text('Sign out?', style: TextStyle(color: LXColors.text)),
                    content: const Text(
                      'You can sign back in anytime. Your uploads and playlists stay saved on this device.',
                      style: TextStyle(color: LXColors.muted),
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                      ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sign out')),
                    ],
                  ),
                );
                if (!mounted || confirm != true) return;
                await app.logout();
                if (!mounted || !context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                  (_) => false,
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: LXColors.danger),
              child: const Text('Sign out', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
