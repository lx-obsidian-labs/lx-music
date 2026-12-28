import 'dart:io';
import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../theme.dart';

/// Artwork resolver shared by feed, search, library and player surfaces.
/// Local device artwork is queried from Android's media store; uploaded
/// artwork is loaded from its persisted app-private path or a remote URL.
class TrackArtwork extends StatelessWidget {
  final String? artworkPath;
  final String trackId;
  final double radius;
  final bool compact;

  const TrackArtwork({
    super.key,
    required this.trackId,
    this.artworkPath,
    this.radius = 16,
    this.compact = false,
  });

  Widget _fallback() => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF244B9B), Color(0xFF17233D), Color(0xFF10131D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Icon(
            Icons.graphic_eq_rounded,
            size: compact ? 25 : 54,
            color: const Color(0xFFB9CFFF),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final path = artworkPath?.trim() ?? '';
    final localId = trackId.startsWith('local_')
        ? int.tryParse(trackId.substring(6))
        : null;

    Widget image;
    if (path.startsWith('https://') || path.startsWith('http://')) {
      image = Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    } else if (path.isNotEmpty) {
      image = Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    } else if (localId != null) {
      image = QueryArtworkWidget(
        id: localId,
        type: ArtworkType.AUDIO,
        artworkFit: BoxFit.cover,
        artworkBorder: BorderRadius.zero,
        nullArtworkWidget: _fallback(),
        errorBuilder: (_, __, ___) => _fallback(),
      );
    } else {
      image = _fallback();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox.expand(child: image),
    );
  }
}
