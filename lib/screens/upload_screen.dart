import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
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
  File? artwork;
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

  Future<void> pickArtwork() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1400,
      maxHeight: 1400,
      imageQuality: 88,
    );
    if (picked == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final artworkDir = Directory(p.join(dir.path, 'lx_music_artwork'));
    await artworkDir.create(recursive: true);
    final extension = p.extension(picked.path).isEmpty ? '.jpg' : p.extension(picked.path);
    final saved = await File(picked.path).copy(
      p.join(artworkDir.path, 'cover_${DateTime.now().microsecondsSinceEpoch}$extension'),
    );
    if (!mounted) return;
    setState(() => artwork = saved);
  }

  Future<void> pick() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'm4a', 'aac', 'wav', 'flac', 'ogg'],
    );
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
      artworkPath: artwork?.path,
    );
    if (!mounted) return;
    setState(() => busy = false);
    if (err != null) {
      setState(() { msg = err; ok = false; });
    } else {
      setState(() {
        msg = 'Local file checks passed. Your track has been saved to this device’s LX Music catalog. It is not uploaded to a shared streaming service.';
        ok = true;
        file = null;
        artwork = null;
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
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Upload original music', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          const Text(
            'LX Music accepts only music you own or are licensed to distribute. Every upload is scanned before publishing.',
            style: TextStyle(color: LXColors.muted),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: busy ? null : pick,
            icon: const Icon(Icons.audio_file_outlined),
            label: Text(fileName ?? 'Select audio file (mp3/m4a/wav/flac/aac/ogg)'),
          ),
          if (fileName != null && fileSize != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Selected: $fileName (${_formatBytes(fileSize!)})', style: const TextStyle(color: LXColors.muted, fontSize: 12)),
            ),
          const SizedBox(height: 12),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: LXColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: LXColors.border)),
            child: Row(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 68, height: 68,
                  child: artwork == null
                      ? Container(color: LXColors.surface3, child: const Icon(Icons.image_outlined, color: LXColors.muted, size: 28))
                      : Image.file(artwork!, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Cover artwork', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(artwork == null ? 'Add a square image to make your track stand out.' : 'Artwork selected and saved privately on this device.',
                  style: const TextStyle(color: LXColors.muted, fontSize: 11, height: 1.35)),
              ])),
              IconButton.filledTonal(
                tooltip: artwork == null ? 'Choose cover artwork' : 'Change cover artwork',
                onPressed: busy ? null : pickArtwork,
                icon: Icon(artwork == null ? Icons.add_photo_alternate_rounded : Icons.edit_rounded),
              ),
            ]),
          ),
          const SizedBox(height: 12),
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
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: (ok ? LXColors.success : LXColors.danger).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: (ok ? LXColors.success : LXColors.danger).withValues(alpha: 0.35)),
              ),
              child: Text(msg!, style: TextStyle(color: ok ? LXColors.success : LXColors.danger)),
            ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: busy ? null : submit,
            icon: busy
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.verified_outlined),
            label: Text(busy ? 'Scanning & publishing...' : 'Scan & publish'),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: LXColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: LXColors.border)),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('What the scan checks', style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 8),
              Text('• File format/signature and size limits\n• SHA-256 fingerprint and internal duplicate check\n• Ownership declaration required before publish\n• Basic corruption/silence heuristic', style: TextStyle(color: LXColors.muted, height: 1.5, fontSize: 12)),
              SizedBox(height: 8),
              Text('Scan reduces risk but does not prove copyright ownership.', style: TextStyle(color: LXColors.muted, fontSize: 12, fontStyle: FontStyle.italic)),
            ]),
          ),
          const SizedBox(height: 16),
          const Text('Developed and powered by LX Obsidian Labs.', style: TextStyle(color: LXColors.muted, fontSize: 12), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
