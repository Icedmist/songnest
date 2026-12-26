import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/songnest_theme.dart';
import '../../shared/widgets/marquee.dart';
import '../../shared/widgets/seek_bar.dart';
import '../../shared/widgets/song_artwork.dart';
import '../library/music_data_controller.dart';
import '../player/player_controller.dart';

/// Spotify-style floating Noir mini-player docked above the bottom nav bar.
/// Tints subtly with the active track's desaturated Noir artwork wash, shows a
/// flush 2.5px bottom progress line, quick Like + Play/Pause controls, and
/// supports horizontal swipe left/right to skip next/prev.
class MiniPlayer extends ConsumerStatefulWidget {
  const MiniPlayer({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  ConsumerState<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends ConsumerState<MiniPlayer> {
  double _dragX = 0;

  @override
  Widget build(BuildContext context) {
    final player = ref.watch(playerProvider);
    final track = player.currentTrack;
    if (track == null) return const SizedBox.shrink();

    final ctrl = ref.read(playerProvider.notifier);
    final data = ref.watch(musicDataProvider);
    final dataCtrl = ref.read(musicDataProvider.notifier);
    final liked = data.isLiked(track);
    final c = context.colors;

    final cardTint = Color.alphaBlend(
      (c.artworkTint ?? c.primary).withValues(alpha: 0.28),
      c.muted,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onOpen,
        onHorizontalDragUpdate: (d) {
          setState(
            () => _dragX = (_dragX + d.delta.dx * 0.45).clamp(-96.0, 96.0),
          );
        },
        onHorizontalDragEnd: (d) {
          final vx = d.velocity.pixelsPerSecond.dx;
          if (_dragX < -60 || vx < -500) {
            HapticFeedback.lightImpact();
            ctrl.next(manual: true);
          } else if (_dragX > 60 || vx > 500) {
            HapticFeedback.lightImpact();
            ctrl.prev();
          }
          setState(() => _dragX = 0);
        },
        onHorizontalDragCancel: () => setState(() => _dragX = 0),
        child: Transform.translate(
          offset: Offset(_dragX, 0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              decoration: BoxDecoration(
                color: cardTint,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: c.border.withValues(alpha: 0.85),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.60),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 7, 4, 6),
                    child: Row(
                      children: [
                        SongArtwork(
                          url: track.coverUrl,
                          width: 42,
                          height: 42,
                          borderRadius: 6,
                          iconSize: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              MarqueeText(
                                text: track.title,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.2,
                                  color: c.foreground,
                                ),
                              ),
                              const SizedBox(height: 1),
                              if (player.resolving || player.buffering)
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 11,
                                      height: 11,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 1.8,
                                        color: c.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        player.resolving
                                            ? 'Finding the song…'
                                            : 'Getting the song ready…',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: c.mutedForeground,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              else
                                MarqueeText(
                                  text: track.artist,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: c.mutedForeground,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            dataCtrl.toggleLike(track);
                          },
                          tooltip: liked ? 'Unlike' : 'Like',
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            liked
                                ? Icons.favorite_rounded
                                : LucideIcons.heart,
                            size: 20,
                            color: liked ? c.primary : c.mutedForeground,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            ctrl.toggle();
                          },
                          tooltip: player.playing ? 'Pause' : 'Play',
                          visualDensity: VisualDensity.compact,
                          icon: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: c.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              player.playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 21,
                              color: c.primaryForeground,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const MobileSeekBar(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
