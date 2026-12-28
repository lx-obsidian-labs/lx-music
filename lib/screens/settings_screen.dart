import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';
import '../services/player_service.dart';
import '../theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Widget _section(String title, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 9),
        child: Text(title.toUpperCase(), style: const TextStyle(
          color: LXColors.muted, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.4,
        )),
      ),
      Container(
        decoration: BoxDecoration(
          color: LXColors.surface, borderRadius: BorderRadius.circular(18),
          border: Border.all(color: LXColors.border),
        ),
        child: Column(children: children),
      ),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF182B54), Color(0xFF111722)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: LXColors.electricBlue.withValues(alpha: .35)),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(PhosphorIcons.slidersHorizontal(PhosphorIconsStyle.fill), color: Color(0xFF8CAEFF), size: 27),
            SizedBox(height: 12),
            Text('Make LX Music yours', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
            SizedBox(height: 5),
            Text('Control how your listening queue behaves.', style: TextStyle(color: LXColors.muted, height: 1.45)),
          ]),
        ),
        const SizedBox(height: 22),
        _section('Playback', [
          SwitchListTile.adaptive(
            value: player.autoplayNext,
            activeColor: LXColors.electricBlue,
            secondary: const Icon(PhosphorIcons.skipForward(), color: LXColors.electricBlue),
            title: const Text('Autoplay next track'),
            subtitle: const Text(
              'Continue to the next item when the current track finishes.',
              style: TextStyle(color: LXColors.muted, fontSize: 12),
            ),
            onChanged: player.setAutoplayNext,
          ),
        ]),
        _section('Privacy & storage', [
          const ListTile(
            leading: Icon(PhosphorIcons.deviceMobile(), color: LXColors.electricBlue),
            title: Text('On-device library'),
            subtitle: Text(
              'Your account, uploads, playlists and local catalog are currently stored on this device. They are not synced to other users.',
              style: TextStyle(color: LXColors.muted, fontSize: 12, height: 1.4),
            ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          const ListTile(
            leading: Icon(PhosphorIcons.shieldCheck(), color: LXColors.electricBlue),
            title: Text('Creator rights'),
            subtitle: Text(
              'Only upload music you own or are licensed to distribute. Automated file checks do not establish copyright ownership.',
              style: TextStyle(color: LXColors.muted, fontSize: 12, height: 1.4),
            ),
          ),
        ]),
        _section('About', [
          const ListTile(
            leading: Icon(PhosphorIcons.musicNotesPlus(), color: LXColors.electricBlue),
            title: Text('LX Music'),
            subtitle: Text('Version 0.1.0 · Developed by LX Obsidian Labs', style: TextStyle(color: LXColors.muted, fontSize: 12)),
          ),
        ]),
        const Center(child: Text(
          'OBSIDIAN SOUND. UNLIMITED EXPRESSION.',
          style: TextStyle(color: LXColors.muted, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w700),
        )),
      ]),
    );
  }
}
