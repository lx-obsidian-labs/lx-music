import 'package:flutter/material.dart';
import '../models/models.dart';

class MiniPlayer extends StatelessWidget {
  final bool isPlaying;
  final Track? currentTrack;
  final VoidCallback onPlayPause;
  final VoidCallback onSkipPrevious;
  final VoidCallback onSkipNext;
  final Function(Track?) onTrackTap;

  const MiniPlayer({
    super.key,
    required this.isPlaying,
    required this.currentTrack,
    required this.onPlayPause,
    required this.onSkipPrevious,
    required this.onSkipNext,
    required this.onTrackTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedSwitchingLayout(
      duration: const Duration(milliseconds: 200),
      isVisible: currentTrack != null,
      childWhenVisible: _buildMiniPlayer(context, colorScheme, isDark),
      childWhenHidden: const SizedBox.shrink(),
    );
  }

  Widget _buildMiniPlayer(
      BuildContext context, ColorScheme colorScheme, bool isDark) {
    return Container(
      height: 56,
      margin: const EdgeInsets.only(bottom: 80),
      decoration: BoxDecoration(
        color: isDark ? LXColors.surface : LXColors.surfaceLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            // Artwork thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: currentTrack!.artworkPath.isNotEmpty
                  ? Image.network(
                      currentTrack!.artworkPath,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 40,
                        height: 40,
                        color: colorScheme.surfaceVariant,
                        child: const Icon(Icons.music_note,
                            color: Colors.white54, size: 20),
                      ),
                    )
                  : Container(
                      width: 40,
                      height: 40,
                      color: colorScheme.surfaceVariant,
                      child: const Icon(Icons.music_note,
                          color: Colors.white54, size: 20),
                    ),
            ),
            const SizedBox(width: 12),
            // Track info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    currentTrack!.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: isDark ? LXColors.text : LXColors.obsidianLight,
                    ),
                  ),
                  Text(
                    currentTrack!.artistName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      color: isDark ? LXColors.muted : LXColors.mutedLight,
                    ),
                  ),
                ],
              ),
            ),
            // Play/pause button - primary control (48pt minimum tap target)
            IconButton(
              icon: Icon(
                isPlaying ? Icons.pause : Icons.play_arrow,
                size: 24,
                color: colorScheme.primary,
              ),
              onPressed: onPlayPause,
              tooltip: isPlaying ? 'Pause' : 'Play',
              // Accessible name conveyed via tooltip for screen readers
              // Tap target meets 48dp minimum via touch area of entire row
            ),
          ],
        ),
      ),
    );
  }
}

// Helper class for animated show/hide
class AnimatedSwitchingLayout extends StatelessWidget {
  final Duration duration;
  final Widget childWhenVisible;
  final Widget childWhenHidden;
  final bool isVisible;

  const AnimatedSwitchingLayout({
    super.key,
    required this.duration,
    required this.childWhenVisible,
    required this.childWhenHidden,
    required this.isVisible,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return ScaleTransition(scale: animation, child: child);
      },
      child: isVisible ? childWhenVisible : childWhenHidden,
    );
  }
}