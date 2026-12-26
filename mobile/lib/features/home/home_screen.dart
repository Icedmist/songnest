import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/navigation_controller.dart';
import '../../app/providers.dart';
import '../../core/models/music_models.dart';
import '../../core/storage/prefs_store.dart';
import '../../core/theme/songnest_theme.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/playful_motion.dart';
import '../../shared/widgets/playlist_mosaic.dart';
import '../../shared/widgets/skeleton_card.dart';
import '../../shared/widgets/song_artwork.dart';
import '../../shared/widgets/song_card.dart';
import '../library/download_queue_controller.dart';
import '../library/music_data_controller.dart';
import '../playlists/add_to_playlist_sheet.dart';
import '../playlists/playlists_controller.dart';
import '../playlists/spotify_import_sheet.dart';
import 'downloader_health_banner.dart';

enum _HomeFilter { all, music, playlists, offline }

/// Spotify-inspired Noir Homepage featuring:
/// - Top filter pills (All, Music, Playlists, Offline)
/// - Flush-edge 2-column Quick-Access compact grid (Liked Songs, Downloads, top playlists)
/// - Genre / Mood filter pills
/// - "Jump back in" horizontal shelf (Recently Played)
/// - "Your playlists" shelf with + New & Import Spotify
/// - "Featured playlists" shelf
/// - "Trending now" track list with Play All & Shuffle
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({
    super.key,
    required this.topInset,
    required this.bottomInset,
    required this.onPlayHit,
    required this.onPlaySong,
    required this.onPlayTracks,
    required this.onAddToQueue,
    this.activeTrackId,
    this.playing = false,
    this.resolvingDz,
  });

  final double topInset;
  final double bottomInset;
  final void Function(SearchHit hit) onPlayHit;
  final void Function(Song song) onPlaySong;
  final void Function(List<Song> tracks, {bool shuffle}) onPlayTracks;
  final void Function(Song song) onAddToQueue;
  final String? activeTrackId;
  final bool playing;
  final int? resolvingDz;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  _HomeFilter _filter = _HomeFilter.all;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final data = ref.watch(musicDataProvider);
    final discovery = ref.watch(playlistsProvider);
    final discoveryCtrl = ref.read(playlistsProvider.notifier);
    final health = ref.watch(serverHealthProvider);
    final mode = ref.watch(backendModeProvider);
    final navCtrl = ref.read(navigationProvider.notifier);
    final dlMap = ref.watch(downloadQueueProvider);
    final dataCtrl = ref.read(musicDataProvider.notifier);

    final activeHits = discovery.genreTracks.isNotEmpty
        ? discovery.genreTracks
        : data.suggestions;

    if (data.loading && activeHits.isEmpty && discovery.userPlaylists.isEmpty) {
      return ListView(
        padding: EdgeInsets.fromLTRB(14, widget.topInset, 14, widget.bottomInset),
        children: const [
          SkeletonCard(),
          SizedBox(height: 10),
          SkeletonCard(),
          SizedBox(height: 10),
          SkeletonCard(),
        ],
      );
    }

    final isOfflineNoData = activeHits.isEmpty &&
        discovery.featuredPlaylists.isEmpty &&
        discovery.userPlaylists.isEmpty &&
        discovery.recentlyPlayed.isEmpty &&
        (discovery.homeError != null ||
            data.suggestionsError != null ||
            data.loadError != null ||
            !health.isOnline);

    if (isOfflineNoData) {
      final isCustom = mode == BackendMode.customServer;
      final errDetail = discovery.homeError ??
          data.suggestionsError ??
          data.loadError ??
          health.lastError;
      return Padding(
        padding: EdgeInsets.only(top: widget.topInset, bottom: widget.bottomInset),
        child: OfflineState(
          title: isCustom ? "Can't reach custom server" : "You're offline",
          body: isCustom
              ? 'Your configured server is not responding.'
              : 'Connect to the internet to browse playlists & trending tracks, or listen to your downloaded library.',
          detail: errDetail,
          onRetry: () {
            ref.read(serverHealthProvider.notifier).boot();
            dataCtrl.loadAll();
            discoveryCtrl.loadInitial();
          },
          secondaryLabel:
              isCustom ? 'Switch to On-Device' : 'Open Your Library',
          onSecondary: isCustom
              ? () => ref
                  .read(backendModeProvider.notifier)
                  .setMode(BackendMode.standalone)
              : () => navCtrl.go(AppPage.library),
        ),
      );
    }

    final showMusic = _filter == _HomeFilter.all || _filter == _HomeFilter.music;
    final showPlaylists =
        _filter == _HomeFilter.all || _filter == _HomeFilter.playlists || _filter == _HomeFilter.offline;
    final showOffline = _filter == _HomeFilter.offline;

    // Spotify-style flush-edge 2-col compact tiles (max 6 tiles)
    final quickTiles = <Widget>[
      _SpotifyQuickTile(
        title: 'Liked Songs',
        leading: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF450AF5),
                Color(0xFF8E8EE5),
                Color(0xFFC4EFD9),
              ],
            ),
          ),
          child: const Icon(
            Icons.favorite_rounded,
            size: 22,
            color: Colors.white,
          ),
        ),
        onTap: () => navCtrl.go(AppPage.liked),
      ),
      _SpotifyQuickTile(
        title: 'Downloads',
        leading: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF14833B),
                Color(0xFF1ED760),
              ],
            ),
          ),
          child: const Icon(
            LucideIcons.arrowDownCircle,
            size: 22,
            color: Colors.white,
          ),
        ),
        onTap: () => navCtrl.go(AppPage.library),
      ),
      for (final pl in discovery.userPlaylists.take(4))
        _SpotifyQuickTile(
          title: pl.name,
          leading: PlaylistMosaic(
            covers: pl.covers,
            size: 56,
            borderRadius: 0,
          ),
          onTap: () => navCtrl.openLocalPlaylist(pl.id),
        ),
      if (discovery.userPlaylists.length < 2)
        _SpotifyQuickTile(
          title: 'New Playlist',
          leading: Container(
            width: 56,
            height: 56,
            color: c.muted,
            child: Icon(LucideIcons.plus, size: 22, color: c.foreground),
          ),
          onTap: () async {
            final id = await showCreatePlaylistDialog(context, ref);
            if (id != null && id > 0) navCtrl.openLocalPlaylist(id);
          },
        ),
    ];

    return RefreshIndicator(
      edgeOffset: widget.topInset,
      color: c.primary,
      backgroundColor: c.card,
      onRefresh: () async {
        await Future.wait([
          dataCtrl.loadAll(),
          discoveryCtrl.loadInitial(),
        ]);
      },
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          14,
          widget.topInset + 12,
          14,
          widget.bottomInset,
        ),
        children: [
          const DownloaderHealthBanner(),

          // Authentic Spotify inline top bar: [Avatar] [All] [Music] [Playlists] [Offline] [Settings]
          Row(
            children: [
              GestureDetector(
                onTap: navCtrl.openSettings,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: c.primary,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'S',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: c.primaryForeground,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final item in const [
                        (_HomeFilter.all, 'All'),
                        (_HomeFilter.music, 'Music'),
                        (_HomeFilter.playlists, 'Playlists'),
                        (_HomeFilter.offline, 'Offline'),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _NoirFilterPill(
                            label: item.$2,
                            selected: _filter == item.$1,
                            onTap: () => setState(() => _filter = item.$1),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: navCtrl.openSettings,
                tooltip: 'Settings',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  LucideIcons.settings,
                  size: 19,
                  color: c.mutedForeground,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Quick-Access 2-column Spotify compact grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 3.1,
            children: quickTiles,
          ),

          // Offline mode filtered tracks shortcut
          if (showOffline) ...[
            const SizedBox(height: 22),
            _SpotifySectionHeader(
              title: 'Downloaded music',
              actionLabel: 'See all',
              onAction: () => navCtrl.go(AppPage.library),
            ),
            const SizedBox(height: 8),
            if (data.visibleLibrary.isEmpty)
              const EmptyState(
                icon: LucideIcons.download,
                variant: EmptyStateVariant.inline,
                title: 'No offline downloads yet',
                body: 'Tap ⋯ → Download on any track for instant offline playback.',
              )
            else
              for (final song in data.visibleLibrary.take(10))
                Builder(
                  builder: (context) {
                    final mapKey = 'home-lib-${song.id}';
                    final dl = dlMap[mapKey] ?? DownloadProgressEntry.idle;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: SongCard(
                        key: ValueKey(mapKey),
                        song: song,
                        downloadableDz: null,
                        liked: data.isLiked(song),
                        dl: dl.state,
                        dlProgress: dl.progress,
                        downloaded: true,
                        active: song.id == widget.activeTrackId,
                        playing: widget.playing,
                        swipeLeft: SwipeLeftKind.delete,
                        onToggleLike: () => dataCtrl.toggleLike(song),
                        onDownload: () {},
                        onDelete: () => dataCtrl.deleteSong(song),
                        onSwipeLeft: () => dataCtrl.deleteSong(song),
                        onAddToQueue: () => widget.onAddToQueue(song),
                        onAddToPlaylist: () =>
                            showAddToPlaylistSheet(context, ref, song),
                        onPlay: () => widget.onPlaySong(song),
                      ),
                    );
                  },
                ),
          ],

          // Recently Played ("Jump back in")
          if (showMusic && discovery.recentlyPlayed.isNotEmpty) ...[
            const SizedBox(height: 24),
            const _SpotifySectionHeader(title: 'Jump back in'),
            const SizedBox(height: 12),
            SizedBox(
              height: 186,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: discovery.recentlyPlayed.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final song = discovery.recentlyPlayed[i];
                  return BouncyTap(
                    haptic: true,
                    onTap: () => widget.onPlaySong(song),
                    child: SizedBox(
                      width: 136,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SongArtwork(
                            url: song.coverUrl,
                            width: 136,
                            height: 136,
                            borderRadius: 6,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            song.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: c.foreground,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            song.artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: c.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          // Your Playlists + Spotify Import
          if (showPlaylists) ...[
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _SpotifySectionHeader(
                    title: 'Your playlists',
                    actionLabel: '+ New',
                    onAction: () async {
                      final id = await showCreatePlaylistDialog(context, ref);
                      if (id != null && id > 0) navCtrl.openLocalPlaylist(id);
                    },
                  ),
                ),
                const SizedBox(width: 6),
                TextButton.icon(
                  onPressed: () async {
                    final id = await showSpotifyImportSheet(context, ref);
                    if (id != null && id > 0) navCtrl.openLocalPlaylist(id);
                  },
                  icon: Icon(LucideIcons.link2, size: 14, color: c.primary),
                  label: Text(
                    'Import',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: c.foreground,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: c.muted,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (discovery.userPlaylists.isEmpty)
              BouncyTap(
                haptic: true,
                onTap: () async {
                  final id = await showSpotifyImportSheet(context, ref);
                  if (id != null && id > 0) navCtrl.openLocalPlaylist(id);
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.card,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: c.border.withValues(alpha: 0.65)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: c.muted,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          LucideIcons.listMusic,
                          color: c.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Import a Spotify playlist',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: c.foreground,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Paste any public link or CSV — supports up to 5,000 tracks.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: c.mutedForeground,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        LucideIcons.chevronRight,
                        size: 18,
                        color: c.mutedForeground,
                      ),
                    ],
                  ),
                ),
              )
            else
              SizedBox(
                height: 192,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: discovery.userPlaylists.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, i) {
                    final pl = discovery.userPlaylists[i];
                    return StaggeredPopIn(
                      index: i,
                      child: BouncyTap(
                        haptic: true,
                        onTap: () => navCtrl.openLocalPlaylist(pl.id),
                        child: SizedBox(
                          width: 142,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              PlaylistMosaic(
                                covers: pl.covers,
                                size: 142,
                                borderRadius: 6,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                pl.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: c.foreground,
                                ),
                              ),
                              Text(
                                'Playlist · ${pl.trackCount} ${pl.trackCount == 1 ? 'song' : 'songs'}',
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: c.mutedForeground,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],

          // Featured Curated Playlists carousel
          if (!showOffline &&
              (showPlaylists || showMusic) &&
              discovery.featuredPlaylists.isNotEmpty) ...[
            const SizedBox(height: 24),
            _SpotifySectionHeader(
              title: discovery.selectedGenre.id == 0
                  ? 'Made for you'
                  : '${discovery.selectedGenre.label} mixes',
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 196,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: discovery.featuredPlaylists.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final pl = discovery.featuredPlaylists[i];
                  return StaggeredPopIn(
                    index: i,
                    child: BouncyTap(
                      haptic: true,
                      onTap: () => navCtrl.openCuratedPlaylist(pl),
                      child: SizedBox(
                        width: 146,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              children: [
                                SongArtwork(
                                  url: pl.coverUrl,
                                  width: 146,
                                  height: 146,
                                  borderRadius: 6,
                                ),
                                Positioned(
                                  right: 8,
                                  bottom: 8,
                                  child: Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: c.primary,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.45),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      Icons.play_arrow_rounded,
                                      size: 20,
                                      color: c.primaryForeground,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              pl.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: c.foreground,
                              ),
                            ),
                            Text(
                              '${pl.creator}${pl.trackCount > 0 ? ' · ${pl.trackCount} songs' : ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: c.mutedForeground,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          // Genre / Mood filter pills + Trending Now
          if (showMusic) ...[
            const SizedBox(height: 24),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: kHomeGenres.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final genre = kHomeGenres[idx];
                  final selected = discovery.selectedGenre.id == genre.id;
                  return _NoirFilterPill(
                    label: genre.label,
                    selected: selected,
                    onTap: () => discoveryCtrl.selectGenre(genre),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    discovery.selectedGenre.id == 0
                        ? 'Trending now'
                        : 'Top ${discovery.selectedGenre.label}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: c.foreground,
                    ),
                  ),
                ),
                if (activeHits.isNotEmpty) ...[
                  IconButton(
                    onPressed: () => widget.onPlayTracks(
                      activeHits.map((h) => h.toSong()).toList(),
                      shuffle: true,
                    ),
                    tooltip: 'Shuffle trending',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      LucideIcons.shuffle,
                      size: 18,
                      color: c.mutedForeground,
                    ),
                  ),
                  const SizedBox(width: 4),
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: FilledButton(
                      onPressed: () => widget.onPlayTracks(
                        activeHits.map((h) => h.toSong()).toList(),
                        shuffle: false,
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: c.primary,
                        foregroundColor: c.primaryForeground,
                        shape: const CircleBorder(),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Icon(Icons.play_arrow_rounded, size: 22),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            if (discovery.loadingGenre && activeHits.isEmpty) ...[
              const SkeletonCard(),
              const SizedBox(height: 10),
              const SkeletonCard(),
            ] else if (activeHits.isEmpty)
              const EmptyState(
                icon: LucideIcons.disc3,
                variant: EmptyStateVariant.inline,
                title: 'Nothing trending right now',
                body: 'Pull down to refresh or try another genre.',
              )
            else
              for (final hit in activeHits)
                Builder(
                  builder: (context) {
                    final song = hit.toSong();
                    final mapKey = 'sug-dz:${hit.dz}';
                    final dl = dlMap[mapKey] ?? DownloadProgressEntry.idle;
                    final downloaded = data.isDownloaded(song);
                    final swipe = downloaded
                        ? SwipeLeftKind.like
                        : SwipeLeftKind.download;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: SongCard(
                        key: ValueKey(mapKey),
                        song: song,
                        downloadableDz: hit.dz,
                        liked: data.isLiked(song),
                        dl: dl.state,
                        dlProgress: dl.progress,
                        downloaded: downloaded,
                        active: song.id == widget.activeTrackId,
                        playing: widget.playing,
                        resolving: widget.resolvingDz != null &&
                            widget.resolvingDz == hit.dz,
                        swipeLeft: swipe,
                        onToggleLike: () => dataCtrl.toggleLike(song),
                        onDownload: () => dataCtrl.downloadSong(hit.dz, mapKey),
                        onSwipeLeft: () => swipe == SwipeLeftKind.like
                            ? dataCtrl.toggleLike(song)
                            : dataCtrl.downloadSong(hit.dz, mapKey),
                        onAddToQueue: () => widget.onAddToQueue(song),
                        onAddToPlaylist: () =>
                            showAddToPlaylistSheet(context, ref, song),
                        onPlay: () => widget.onPlayHit(hit),
                      ),
                    );
                  },
                ),
          ],
        ],
      ),
    );
  }
}

class _NoirFilterPill extends StatelessWidget {
  const _NoirFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return BouncyTap(
      haptic: true,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c.primary : c.muted,
          borderRadius: BorderRadius.circular(999),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? c.primaryForeground : c.foreground,
          ),
        ),
      ),
    );
  }
}

class _SpotifyQuickTile extends StatelessWidget {
  const _SpotifyQuickTile({
    required this.title,
    required this.leading,
    required this.onTap,
  });

  final String title;
  final Widget leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return BouncyTap(
      haptic: true,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Container(
          color: c.muted,
          child: Row(
            children: [
              leading,
              const SizedBox(width: 9),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      color: c.foreground,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpotifySectionHeader extends StatelessWidget {
  const _SpotifySectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: c.foreground,
            ),
          ),
        ),
        if (actionLabel != null && onAction != null)
          GestureDetector(
            onTap: onAction,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                actionLabel!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: c.mutedForeground,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
