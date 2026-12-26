import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/theme/songnest_theme.dart';
import '../features/diagnostics/diagnostics_screen.dart';
import '../features/discovery/album_detail_screen.dart';
import '../features/discovery/artist_detail_screen.dart';
import '../features/home/home_screen.dart';
import '../features/library/library_screen.dart';
import '../features/liked/liked_screen.dart';
import '../features/lyrics/full_screen_lyrics_screen.dart';
import '../features/lyrics/lyrics_panel.dart';
import '../features/now_playing/mini_player.dart';
import '../features/now_playing/now_playing_sheet.dart';
import '../features/player/player_controller.dart';
import '../features/playlists/add_to_playlist_sheet.dart';
import '../features/playlists/playlist_detail_screen.dart';
import '../features/playlists/spotify_import_sheet.dart';
import '../features/search/search_controller.dart';
import '../features/search/search_screen.dart';
import '../features/settings/settings_sheet.dart';
import '../features/updates/updates_screen.dart';
import '../features/widgets/widget_studio_screen.dart';
import '../shared/widgets/glass_container.dart';
import '../shared/widgets/playful_motion.dart';
import 'navigation_controller.dart';
import 'providers.dart';
import 'toast_host.dart';

/// Main mobile shell matching `web/src/App.tsx`:
/// - Frosted `MobileHeader` (with live Search pill on Search tab)
/// - Edge-swipe-back (left 20px)
/// - Animated page transitions
/// - Frosted ambient `#bottom-stack` with blurred album cover glow,
///   `MiniPlayer`, `MobileSeekBar`, and 4-tab `MobileNav`
/// - Draggable 2-detent `NowPlayingSheet`, slide-in `SettingsSheet`, `ToastHost`
/// - `PopScope` Android hardware back priority chain
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  double? _edgeDragStartX;
  double _edgeDragLastX = 0;
  DateTime? _edgeDragStartTime;

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() {
      if (!mounted) return;
      ref
          .read(searchControllerProvider.notifier)
          .setFocused(_searchFocus.hasFocus);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onEdgeDragStart(DragStartDetails details) {
    if (details.globalPosition.dx <= 20 &&
        ref.read(navigationProvider).canGoBack) {
      _edgeDragStartX = details.globalPosition.dx;
      _edgeDragLastX = details.globalPosition.dx;
      _edgeDragStartTime = DateTime.now();
    } else {
      _edgeDragStartX = null;
    }
  }

  void _onEdgeDragUpdate(DragUpdateDetails details) {
    if (_edgeDragStartX == null) return;
    _edgeDragLastX = details.globalPosition.dx;
  }

  void _onEdgeDragEnd(DragEndDetails details) {
    final startX = _edgeDragStartX;
    final startTime = _edgeDragStartTime;
    _edgeDragStartX = null;
    _edgeDragStartTime = null;
    if (startX == null || startTime == null) return;
    final width = MediaQuery.sizeOf(context).width;
    final dx = _edgeDragLastX - startX;
    final elapsedMs =
        DateTime.now().difference(startTime).inMilliseconds.clamp(1, 60000);
    final velocityPxPerMs = dx / elapsedMs;
    if (dx > width * 0.4 || velocityPxPerMs > 0.5) {
      ref.read(navigationProvider.notifier).back();
    }
  }

  String _titleFor(AppPage page, NavigationState nav) => switch (page) {
        AppPage.home => 'Home',
        AppPage.search => 'Search',
        AppPage.library => 'Your Library',
        AppPage.liked => 'Liked Songs',
        AppPage.playlistDetail =>
            nav.activeCuratedPlaylist?.title ?? 'Playlist',
        AppPage.artistDetail => nav.activeArtist?.name ?? 'Artist',
        AppPage.albumDetail => nav.activeAlbum?.title ?? 'Album',
        AppPage.lyrics => 'Lyrics',
        AppPage.diagnostics => 'Diagnostics',
        AppPage.update => 'App updates',
        AppPage.widgets => 'Home Screen Widgets',
      };

  @override
  Widget build(BuildContext context) {
    final nav = ref.watch(navigationProvider);
    final navCtrl = ref.read(navigationProvider.notifier);
    final player = ref.watch(playerProvider);
    final playerCtrl = ref.read(playerProvider.notifier);
    final searchState = ref.watch(searchControllerProvider);
    final health = ref.watch(serverHealthProvider);
    final c = context.colors;
    final topPad = MediaQuery.paddingOf(context).top;
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final reduceMotion = context.reduceMotion;

    if (_searchCtrl.text != searchState.query) {
      _searchCtrl.value = TextEditingValue(
        text: searchState.query,
        selection: TextSelection.collapsed(offset: searchState.query.length),
      );
    }

    final activeTrack = player.currentTrack;
    const headerHeight = 56.0;
    final bottomStackHeight = activeTrack != null ? 132.0 : 66.0;
    final isFullBleedDetail = nav.currentPage == AppPage.playlistDetail ||
        nav.currentPage == AppPage.albumDetail ||
        nav.currentPage == AppPage.artistDetail;
    final topInset = isFullBleedDetail ? topPad : (topPad + headerHeight + 8);
    final bottomInset = bottomPad + bottomStackHeight + 16;

    final washColor = c.artworkTint ?? c.primary;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final handled = navCtrl.handleBackPress();
        if (!handled) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: c.background,
        body: Stack(
          children: [
            // Rich 3-Color Noir ambient top wash (Crimson + Champagne Gold into Obsidian)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 270,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        washColor.withValues(alpha: 0.30),
                        c.accent.withValues(alpha: 0.10),
                        c.background.withValues(alpha: 0.0),
                      ],
                      stops: const [0.0, 0.42, 1.0],
                    ),
                  ),
                ),
              ),
            ),

            // Main scrollable body with edge-swipe-back
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragStart: _onEdgeDragStart,
                onHorizontalDragUpdate: _onEdgeDragUpdate,
                onHorizontalDragEnd: _onEdgeDragEnd,
                child: AnimatedSwitcher(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  transitionBuilder: (child, anim) {
                    if (reduceMotion) {
                      return FadeTransition(opacity: anim, child: child);
                    }
                    return FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.04, 0),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(
                          parent: anim,
                          curve: Curves.easeOutCubic,
                        )),
                        child: child,
                      ),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey(nav.currentPage),
                    child: _buildPage(
                      page: nav.currentPage,
                      health: health,
                      player: player,
                      playerCtrl: playerCtrl,
                      topInset: topInset,
                      bottomInset: bottomInset,
                    ),
                  ),
                ),
              ),
            ),

            // Fixed solid Noir MobileHeader (hidden on full-bleed Sliver detail pages)
            if (!isFullBleedDetail)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: GlassContainer(
                  opacity: 0.90,
                  border: Border(
                    bottom: BorderSide(
                      color: c.border.withValues(alpha: 0.55),
                      width: 1.0,
                    ),
                  ),
                  padding: EdgeInsets.only(
                    top: topPad,
                    left: 12,
                    right: 12,
                  ),
                  child: SizedBox(
                    height: headerHeight,
                    child: nav.currentPage == AppPage.search
                        ? _buildSearchBar(context)
                        : Row(
                            children: [
                              if (nav.currentPage != AppPage.home)
                                IconButton(
                                  onPressed: () => nav.canGoBack
                                      ? navCtrl.back()
                                      : navCtrl.go(AppPage.home),
                                  tooltip: 'Back',
                                  icon: Icon(
                                    LucideIcons.chevronLeft,
                                    color: c.foreground,
                                  ),
                                )
                              else
                                GestureDetector(
                                  onTap: navCtrl.openSettings,
                                  child: Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [c.primary, c.accent],
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      LucideIcons.music2,
                                      size: 16,
                                      color: c.primaryForeground,
                                    ),
                                  ),
                                ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _titleFor(nav.currentPage, nav),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.6,
                                    color: c.foreground,
                                  ),
                                ),
                              ),
                              if (nav.currentPage == AppPage.library)
                                IconButton(
                                  onPressed: () => _openCreateSheet(context),
                                  tooltip: 'Create or import',
                                  icon: Icon(
                                    LucideIcons.plus,
                                    size: 22,
                                    color: c.accent,
                                  ),
                                ),
                              if (nav.currentPage == AppPage.home)
                                IconButton(
                                  onPressed: () {
                                    navCtrl.go(AppPage.search);
                                    Future.microtask(_searchFocus.requestFocus);
                                  },
                                  tooltip: 'Search',
                                  icon: Icon(
                                    LucideIcons.search,
                                    size: 20,
                                    color: c.foreground,
                                  ),
                                ),
                              IconButton(
                                onPressed: navCtrl.openSettings,
                                tooltip: 'Settings',
                                icon: Icon(
                                  LucideIcons.settings,
                                  size: 20,
                                  color: c.mutedForeground,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),

            // Spotify-style gradient bottom dock: floating MiniPlayer + clean 4-tab Nav
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      c.background.withValues(alpha: 0.0),
                      c.background.withValues(alpha: 0.92),
                      c.background,
                    ],
                    stops: const [0.0, 0.36, 1.0],
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.only(top: 10, bottom: bottomPad),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (activeTrack != null)
                        MiniPlayer(
                          onOpen: () => navCtrl.openNowPlaying(),
                        ),
                      _MobileNav(
                        current: nav.currentPage,
                        onNavigate: (page) {
                          if (page != AppPage.search) {
                            _searchFocus.unfocus();
                          }
                          navCtrl.go(page);
                        },
                        onOpenCreate: () {
                          _searchFocus.unfocus();
                          _openCreateSheet(context);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Draggable NowPlayingSheet overlay
            if (nav.nowPlayingOpen)
              NowPlayingSheet(
                onClose: navCtrl.closeNowPlaying,
                lyricsBuilder: (track) => LyricsPanel(
                  track: track,
                  large: true,
                  edgeFade: false,
                  maxHeight: 288,
                ),
              ),

            // Full-Screen Lyrics overlay
            if (nav.fullScreenLyricsOpen)
              Positioned.fill(
                child: FullScreenLyricsScreen(
                  onClose: navCtrl.closeFullScreenLyrics,
                ),
              ),

            // Slide-in SettingsSheet
            if (nav.settingsOpen)
              Positioned.fill(
                child: SettingsSheet(
                  onClose: navCtrl.closeSettings,
                  onOpenDiagnostics: () => navCtrl.go(AppPage.diagnostics),
                  onOpenUpdates: () => navCtrl.go(AppPage.update),
                  onOpenWidgets: () => navCtrl.go(AppPage.widgets),
                ),
              ),

            // Floating ToastHost
            ToastHost(bottomOffset: activeTrack != null ? 148 : 88),
          ],
        ),
      ),
    );
  }

  Future<void> _openCreateSheet(BuildContext context) async {
    final c = context.colors;
    final navCtrl = ref.read(navigationProvider.notifier);
    HapticFeedback.selectionClick();

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: c.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 14),
                _CreateActionRow(
                  icon: LucideIcons.listPlus,
                  title: 'Playlist',
                  subtitle: 'Build a custom offline playlist',
                  onTap: () async {
                    Navigator.pop(sheetCtx);
                    final id = await showCreatePlaylistDialog(context, ref);
                    if (id != null && id > 0) navCtrl.openLocalPlaylist(id);
                  },
                ),
                _CreateActionRow(
                  icon: LucideIcons.link2,
                  title: 'Import from Spotify',
                  subtitle: 'Paste a public Spotify link or CSV (up to 5,000 tracks)',
                  onTap: () async {
                    Navigator.pop(sheetCtx);
                    final id = await showSpotifyImportSheet(context, ref);
                    if (id != null && id > 0) navCtrl.openLocalPlaylist(id);
                  },
                ),
                _CreateActionRow(
                  icon: Icons.favorite_rounded,
                  title: 'Liked Songs',
                  subtitle: 'Jump straight to your saved favourites',
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    navCtrl.go(AppPage.liked);
                  },
                ),
                _CreateActionRow(
                  icon: LucideIcons.layoutGrid,
                  title: 'Widget Studio',
                  subtitle: 'Customize Android home screen widgets',
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    navCtrl.go(AppPage.widgets);
                  },
                ),
                _CreateActionRow(
                  icon: LucideIcons.settings,
                  title: 'Settings & Diagnostics',
                  subtitle: 'Themes, storage, equalizer & engine',
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    navCtrl.openSettings();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final c = context.colors;
    final searchCtrl = ref.read(searchControllerProvider.notifier);
    final query = ref.watch(searchControllerProvider.select((s) => s.query));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barBg = isDark ? const Color(0xFFFFFFFF) : c.foreground;
    final barFg = isDark ? const Color(0xFF0D0D12) : c.background;

    return Center(
      child: Container(
        height: 44,
        padding: const EdgeInsets.only(left: 14, right: 6),
        decoration: BoxDecoration(
          color: barBg,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              LucideIcons.search,
              size: 19,
              color: c.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                focusNode: _searchFocus,
                textInputAction: TextInputAction.search,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: barFg,
                ),
                cursorColor: c.primary,
                decoration: InputDecoration(
                  hintText: 'What do you want to listen to?',
                  hintStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: barFg.withValues(alpha: 0.62),
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: searchCtrl.setQuery,
                onSubmitted: (_) {
                  _searchFocus.unfocus();
                  searchCtrl.runSearch();
                },
              ),
            ),
            if (query.isNotEmpty)
              IconButton(
                onPressed: () {
                  _searchCtrl.clear();
                  searchCtrl.clear();
                },
                tooltip: 'Clear search',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  LucideIcons.x,
                  size: 17,
                  color: barFg,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage({
    required AppPage page,
    required ServerBootState health,
    required PlayerState player,
    required PlayerController playerCtrl,
    required double topInset,
    required double bottomInset,
  }) {
    final activeId = player.currentTrack?.id;
    switch (page) {
      case AppPage.home:
        return HomeScreen(
          topInset: topInset,
          bottomInset: bottomInset,
          activeTrackId: activeId,
          playing: player.playing,
          resolvingDz: player.resolvingDz,
          onPlayHit: (hit) =>
              unawaited(playerCtrl.playDz(hit.dz, hint: hit.toSong())),
          onPlaySong: playerCtrl.playSong,
          onPlayTracks: playerCtrl.playTrackList,
          onAddToQueue: playerCtrl.addToQueue,
        );
      case AppPage.playlistDetail:
        final nav = ref.watch(navigationProvider);
        return PlaylistDetailScreen(
          localPlaylistId: nav.activeLocalPlaylistId,
          curatedPlaylist: nav.activeCuratedPlaylist,
          topInset: topInset,
          bottomInset: bottomInset,
          activeTrackId: activeId,
          playing: player.playing,
          resolvingDz: player.resolvingDz,
          onPlayTracks: playerCtrl.playTrackList,
          onPlaySong: playerCtrl.playSong,
          onAddToQueue: playerCtrl.addToQueue,
        );
      case AppPage.artistDetail:
        final nav = ref.watch(navigationProvider);
        if (nav.activeArtist != null) {
          return ArtistDetailScreen(
            artist: nav.activeArtist!,
            topInset: topInset,
            bottomInset: bottomInset,
            activeTrackId: activeId,
            playing: player.playing,
            resolvingDz: player.resolvingDz,
            onPlayTracks: playerCtrl.playTrackList,
            onPlaySong: playerCtrl.playSong,
            onAddToQueue: playerCtrl.addToQueue,
          );
        }
        return HomeScreen(
          topInset: topInset,
          bottomInset: bottomInset,
          activeTrackId: activeId,
          playing: player.playing,
          resolvingDz: player.resolvingDz,
          onPlayHit: (hit) =>
              unawaited(playerCtrl.playDz(hit.dz, hint: hit.toSong())),
          onPlaySong: playerCtrl.playSong,
          onPlayTracks: playerCtrl.playTrackList,
          onAddToQueue: playerCtrl.addToQueue,
        );
      case AppPage.albumDetail:
        final nav = ref.watch(navigationProvider);
        if (nav.activeAlbum != null) {
          return AlbumDetailScreen(
            album: nav.activeAlbum!,
            topInset: topInset,
            bottomInset: bottomInset,
            activeTrackId: activeId,
            playing: player.playing,
            resolvingDz: player.resolvingDz,
            onPlayTracks: playerCtrl.playTrackList,
            onPlaySong: playerCtrl.playSong,
            onAddToQueue: playerCtrl.addToQueue,
          );
        }
        return HomeScreen(
          topInset: topInset,
          bottomInset: bottomInset,
          activeTrackId: activeId,
          playing: player.playing,
          resolvingDz: player.resolvingDz,
          onPlayHit: (hit) =>
              unawaited(playerCtrl.playDz(hit.dz, hint: hit.toSong())),
          onPlaySong: playerCtrl.playSong,
          onPlayTracks: playerCtrl.playTrackList,
          onAddToQueue: playerCtrl.addToQueue,
        );
      case AppPage.search:
        return SearchScreen(
          topInset: topInset,
          bottomInset: bottomInset,
          activeTrackId: activeId,
          playing: player.playing,
          resolvingDz: player.resolvingDz,
          onPlayHit: (hit) =>
              unawaited(playerCtrl.playDz(hit.dz, hint: hit.toSong())),
          onAddToQueue: playerCtrl.addToQueue,
        );
      case AppPage.library:
        return LibraryScreen(
          topInset: topInset,
          bottomInset: bottomInset,
          activeTrackId: activeId,
          playing: player.playing,
          onPlaySong: playerCtrl.playSong,
          onAddToQueue: playerCtrl.addToQueue,
        );
      case AppPage.liked:
        return LikedScreen(
          topInset: topInset,
          bottomInset: bottomInset,
          activeTrackId: activeId,
          playing: player.playing,
          resolvingDz: player.resolvingDz,
          onPlaySong: playerCtrl.playSong,
          onAddToQueue: playerCtrl.addToQueue,
        );
      case AppPage.lyrics:
        return FullScreenLyricsScreen(
          onClose: () => ref.read(navigationProvider.notifier).back(),
        );
      case AppPage.diagnostics:
        return DiagnosticsScreen(
          topInset: topInset,
          bottomInset: bottomInset,
        );
      case AppPage.update:
        return UpdatesScreen(
          topInset: topInset,
          bottomInset: bottomInset,
        );
      case AppPage.widgets:
        return WidgetStudioScreen(
          topInset: topInset,
          bottomInset: bottomInset,
        );
    }
  }
}

class _MobileNav extends StatelessWidget {
  const _MobileNav({
    required this.current,
    required this.onNavigate,
    required this.onOpenCreate,
  });

  final AppPage current;
  final ValueChanged<AppPage> onNavigate;
  final VoidCallback onOpenCreate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavTabItem(
            icon: LucideIcons.house,
            label: 'Home',
            active: current == AppPage.home,
            onTap: () => onNavigate(AppPage.home),
          ),
          _NavTabItem(
            icon: LucideIcons.search,
            label: 'Search',
            active: current == AppPage.search,
            onTap: () => onNavigate(AppPage.search),
          ),
          _NavTabItem(
            icon: LucideIcons.library,
            label: 'Library',
            active: current == AppPage.library || current == AppPage.liked,
            onTap: () => onNavigate(AppPage.library),
          ),
          _NavTabItem(
            icon: LucideIcons.plus,
            label: 'Create',
            active: false,
            onTap: onOpenCreate,
          ),
        ],
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return BouncyTap(
      onTap: onTap,
      haptic: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 23,
              color: active ? c.foreground : c.mutedForeground,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                color: active ? c.foreground : c.mutedForeground,
              ),
            ),
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: active ? 16 : 0,
              height: 2.5,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [c.primary, c.accent]),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateActionRow extends StatelessWidget {
  const _CreateActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: c.muted,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 20, color: c.foreground),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w700,
          color: c.foreground,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12.5,
          color: c.mutedForeground,
        ),
      ),
    );
  }
}
