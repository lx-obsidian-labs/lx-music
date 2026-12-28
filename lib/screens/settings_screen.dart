import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _haptics = true;
  bool _showExplicit = true;
  bool _wifiOnlyArtwork = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _haptics = p.getBool('settings_haptics') ?? true;
      _showExplicit = p.getBool('settings_explicit') ?? true;
      _wifiOnlyArtwork = p.getBool('settings_wifi_artwork') ?? false;
      _loaded = true;
    });
  }

  Future<void> _save(String key, bool value) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(key, value);
  }

  Widget _section(String title, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(left: 4, bottom: 9), child: Text(title.toUpperCase(), style: const TextStyle(color: LXColors.muted, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.4))),
      Container(decoration: BoxDecoration(color: LXColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: LXColors.border)), child: Column(children: children)),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: !_loaded
        ? const Center(child: CircularProgressIndicator())
        : ListView(padding: const EdgeInsets.all(18), children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF182B54), Color(0xFF111722)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(22), border: Border.all(color: LXColors.electricBlue.withValues(alpha: .35))),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(PhosphorIcons.slidersHorizontal(PhosphorIconsStyle.fill), color: Color(0xFF8CAEFF), size: 27),
              SizedBox(height: 12),
              Text('Make LX Music yours', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
              SizedBox(height: 5),
              Text('Tune your listening experience and manage app preferences.', style: TextStyle(color: LXColors.muted, height: 1.45)),
            ]),
          ),
          const SizedBox(height: 22),
          _section('Experience', [
            SwitchListTile.adaptive(value: _haptics, activeColor: LXColors.electricBlue, secondary: const Icon(PhosphorIcons.vibrate()), title: const Text('Haptic feedback'), subtitle: const Text('Saved on this device; haptic integration is not connected yet.', style: TextStyle(color: LXColors.muted, fontSize: 12)), onChanged: (v) { setState(() => _haptics = v); _save('settings_haptics', v); }),
            const Divider(height: 1, indent: 16, endIndent: 16),
            SwitchListTile.adaptive(value: _showExplicit, activeColor: LXColors.electricBlue, secondary: const Icon(PhosphorIcons.warningCircle()), title: const Text('Show explicit-content labels'), subtitle: const Text('Saved on this device; content filtering is not connected yet.', style: TextStyle(color: LXColors.muted, fontSize: 12)), onChanged: (v) { setState(() => _showExplicit = v); _save('settings_explicit', v); }),
            const Divider(height: 1, indent: 16, endIndent: 16),
            SwitchListTile.adaptive(value: _wifiOnlyArtwork, activeColor: LXColors.electricBlue, secondary: const Icon(PhosphorIcons.image()), title: const Text('Load artwork on Wi-Fi only'), subtitle: const Text('Saved preference; network-aware artwork loading is not yet connected.', style: TextStyle(color: LXColors.muted, fontSize: 12)), onChanged: (v) { setState(() => _wifiOnlyArtwork = v); _save('settings_wifi_artwork', v); }),
          ]),
          _section('About', [
            const ListTile(leading: Icon(PhosphorIcons.musicNotesPlus(), color: LXColors.electricBlue), title: Text('LX Music'), subtitle: Text('Version 0.1.0 · Developed by LX Obsidian Labs', style: TextStyle(color: LXColors.muted, fontSize: 12))),
            const Divider(height: 1, indent: 16, endIndent: 16),
            const ListTile(leading: Icon(PhosphorIcons.shieldCheck(), color: LXColors.electricBlue), title: Text('Your music, your rights'), subtitle: Text('Only upload music you own or are licensed to distribute.', style: TextStyle(color: LXColors.muted, fontSize: 12))),
          ]),
          const Center(child: Text('OBSIDIAN SOUND. UNLIMITED EXPRESSION.', style: TextStyle(color: LXColors.muted, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w700))),
        ]),
    );
  }
}
