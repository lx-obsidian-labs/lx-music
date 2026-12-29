import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme.dart';

class UploadScreen extends StatefulWidget {
  final VoidCallback onPublished;
  const UploadScreen({super.key, required this.onPublished});
  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  File? file;
  String? fileName;
  int? fileSize;
  final title = TextEditingController();
  final artist = TextEditingController();
  final genre = TextEditingController();
  final desc = TextEditingController();
  final rights = TextEditingController();
  bool owns = false;
  bool busy = false;
  String? msg;
  bool ok = false;
  bool _artistPrefilled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_artistPrefilled) {
      final user = context.read<AppState>().currentUser;
      if (user != null && artist.text.isEmpty) {
        artist.text = user.displayName;
      }
      _artistPrefilled = true;
    }
  }

  @override
  void dispose() {
    title.dispose();
    artist.dispose();
    genre.dispose();
    desc.dispose();
    rights.dispose();
    super.dispose();
  }

  Future<void> pick() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'm4a', 'aac', 'wav', 'flac', 'ogg'],
    );
    if (!mounted) return;
    if (res != null && res.files.single.path != null) {
      final f = File(res.files.single.path!);
      final size = await f.length();
      setState(() {
        file = f;
        fileName = res.files.single.name;
        fileSize = size;
        msg = null;
      });
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> submit() async {
    final name = title.text.trim();
    final artistName = artist.text.trim();
    final rightsText = rights.text.trim();
    if (file == null) { setState(() => msg = 'Select an audio file to upload.'); return; }
    if (name.isEmpty) { setState(() => msg = 'Song title is required.'); return; }
    if (artistName.isEmpty) { setState(() => msg = 'Artist name is required.'); return; }
    if (rightsText.length < 10) { setState(() => msg = 'Add a clear ownership/rights statement (at least 10 characters).'); return; }
    if (!owns) { setState(() => msg = 'Confirm you own this music or have rights to distribute it before uploading.'); return; }

    setState(() { busy = true; msg = null; ok = false; });
    final err = await context.read<AppState>().uploadTrack(
      file: file!,
      title: name,
      artistName: artistName,
      genre: genre.text,
      description: desc.text,
      ownershipDeclared: owns,
      rightsStatement: rightsText,
    );
    if (!mounted) return;
    setState(() => busy = false);
    if (err != null) {
      setState(() { msg = err; ok = false; });
    } else {
      setState(() {
        msg = 'Scan passed and your track was published. It is tagged to your artist profile and visible in the feed.';
        ok = true;
        file = null;
        fileName = null;
        fileSize = null;
        title.clear();
        genre.clear();
        desc.clear();
        rights.clear();
        owns = false;
      });
      widget.onPublished();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload studio')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Upload original music', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          const Text(
            'LX Music accepts only music you own or are licensed to distribute. Every upload is scanned before publishing.',
            style: TextStyle(color: LXColors.muted),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: busy ? null : pick,
            icon: const Icon(Icons.audio_file_outlined),
            label: Text(
              fileName ?? 'Select audio file (mp3/m4a/wav/flac/aac/ogg)',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (fileName != null && fileSize != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Selected: $fileName (${_formatBytes(fileSize!)})', style: const TextStyle(color: LXColors.muted, fontSize: 12)),
            ),
          const SizedBox(height: 20),
          TextField(
            controller: title,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Song title *'),
            enabled: !busy,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: artist,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Artist name *',
              helperText: 'Tagged to your artist profile for attribution.',
            ),
            enabled: !busy,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: genre,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Genre (optional)'),
            enabled: !busy,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: desc,
            decoration: const InputDecoration(labelText: 'Description (optional)'),
            maxLines: 2,
            enabled: !busy,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: rights,
            decoration: const InputDecoration(
              labelText: 'Ownership/rights statement *',
              hintText: 'Example: I created this track and own the rights to distribute it.',
            ),
            maxLines: 2,
            enabled: !busy,
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            value: owns,
            onChanged: busy ? null : (v) => setState(() => owns = v ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: const Text('I confirm I own this music or hold the rights to distribute it.'),
            subtitle: const Text('Copyrighted or infringing uploads are not allowed.', style: TextStyle(color: LXColors.muted, fontSize: 12)),
          ),
          if (msg != null)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: (ok ? LXColors.success : LXColors.danger).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: (ok ? LXColors.success : LXColors.danger).withValues(alpha: 0.35)),
              ),
              child: Text(msg!, style: TextStyle(color: ok ? LXColors.success : LXColors.danger)),
            ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: busy ? null : submit,
            icon: busy
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.verified_outlined),
            label: Text(busy ? 'Scanning & publishing...' : 'Scan & publish'),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: LXColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: LXColors.border)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('What the scan checks', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('• File format/signature and size limits', style: const TextStyle(color: LXColors.muted, height: 1.5, fontSize: 12)),
              Text('• SHA-256 fingerprint and duplicate-catalog check', style: const TextStyle(color: LXColors.muted, height: 1.5, fontSize: 12)),
              Text('• Ownership declaration gate', style: const TextStyle(color: LXColors.muted, height: 1.5, fontSize: 12)),
              Text('• Corruption/silence heuristic', style: const TextStyle(color: LXColors.muted, height: 1.5, fontSize: 12)),
              const SizedBox(height: 8),
              const Text('Scan reduces risk but does not prove copyright ownership.', style: TextStyle(color: LXColors.muted, fontSize: 12, fontStyle: FontStyle.italic)),
            ]),
          ),
          const SizedBox(height: 20),
          const Text('Developed and powered by LX Obsidian Labs.', style: TextStyle(color: LXColors.muted, fontSize: 12), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}