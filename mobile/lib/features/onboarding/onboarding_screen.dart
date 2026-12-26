import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/songnest_theme.dart';
import '../../shared/widgets/glass_container.dart';
import '../account/account_center_screen.dart';
import '../account/user_profile.dart';

/// 4-step first-launch Onboarding flow with live personalization (name, color
/// palette, custom font) and a fresh-reinstall `.songnest` backup restore button.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onFinished,
  });

  final VoidCallback onFinished;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageCtrl = PageController();
  late final TextEditingController _nameCtrl;
  int _page = 0;
  bool _restoring = false;

  @override
  void initState() {
    super.initState();
    final existing = ref.read(userProfileProvider);
    _nameCtrl = TextEditingController(
      text: existing.hasCustomName ? existing.displayName : '',
    );
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    final entered = _nameCtrl.text.trim();
    if (entered.isNotEmpty) {
      final current = ref.read(userProfileProvider);
      await ref
          .read(userProfileProvider.notifier)
          .updateProfile(current.copyWith(displayName: entered));
    }
    await ref.read(onboardingCompletedProvider.notifier).setCompleted(true);
    widget.onFinished();
  }

  Future<void> _restoreBackup() async {
    setState(() => _restoring = true);
    try {
      final restored = await pickAndSeedSongnestBackup(context, ref);
      if (restored && mounted) {
        widget.onFinished();
      }
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  void _next() {
    HapticFeedback.selectionClick();
    if (_page < 3) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      _complete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final palette = ref.watch(themePaletteProvider);
    final font = ref.watch(fontFamilyProvider);

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar: progress dots + Skip
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 16, 4),
              child: Row(
                children: [
                  const SongnestLogoMark(size: 28),
                  const SizedBox(width: 8),
                  Text(
                    'Songnest',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: c.primary,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _complete,
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: c.mutedForeground,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: PageView(
                controller: _pageCtrl,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  // Slide 1: Welcome + Fresh Reinstall Backup Seed
                  _OnboardingSlide(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: c.primary.withValues(alpha: 0.14),
                          ),
                          child: const SongnestLogoMark(size: 86),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Welcome to Songnest',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.6,
                            color: c.foreground,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Stream, download offline, sing with live synced lyrics, and own your entire music library — with zero login walls.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.5,
                            height: 1.48,
                            color: c.mutedForeground,
                          ),
                        ),
                        const SizedBox(height: 26),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: c.card,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: c.primary.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'Reinstalling or switching phones?',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: c.foreground,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Upload your .songnest backup file to auto-seed your name, playlists, liked songs & themes.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: c.mutedForeground,
                                ),
                              ),
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                onPressed: _restoring ? null : _restoreBackup,
                                style: OutlinedButton.styleFrom(
                                  shape: const StadiumBorder(),
                                  side: BorderSide(color: c.primary, width: 1.5),
                                ),
                                icon: _restoring
                                    ? const SizedBox(
                                        width: 15,
                                        height: 15,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Icon(
                                        Icons.upload_file_rounded,
                                        size: 17,
                                        color: c.primary,
                                      ),
                                label: Text(
                                  'Restore .songnest Backup',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: c.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Slide 2: Personalize Profile, Color Palette & Font
                  _OnboardingSlide(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 12),
                          Text(
                            'Make Songnest Yours',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                              color: c.foreground,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Set your local profile name, pick a color palette, and choose your custom typeface.',
                            style: TextStyle(
                              fontSize: 14,
                              color: c.mutedForeground,
                            ),
                          ),
                          const SizedBox(height: 18),
                          TextField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Your Display Name',
                              hintText: 'e.g. Icedmist',
                              prefixIcon: Icon(Icons.person_rounded),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'COLOR PALETTE',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.8,
                              color: c.mutedForeground,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final p in SongnestPalette.values)
                                ChoiceChip(
                                  selected: palette == p,
                                  onSelected: (_) => ref
                                      .read(themePaletteProvider.notifier)
                                      .setPalette(p),
                                  avatar: Container(
                                    width: 14,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      color: p.swatchPrimary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  label: Text(p.label),
                                ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'CUSTOM FONT',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.8,
                              color: c.mutedForeground,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final f in SongnestFont.values)
                                ChoiceChip(
                                  selected: font == f,
                                  onSelected: (_) => ref
                                      .read(fontFamilyProvider.notifier)
                                      .setFont(f),
                                  label: Text(
                                    f.label,
                                    style: TextStyle(fontFamily: f.fontFamily),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Slide 3: Auto-Pull Playlists Anywhere
                  _OnboardingSlide(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            color: c.primary.withValues(alpha: 0.16),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.sync_rounded,
                            size: 40,
                            color: c.primary,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Auto-Pull Playlists Anywhere',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                            color: c.foreground,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Paste any public playlist link from YouTube Music, YouTube, Spotify, Deezer, Apple Music, or SoundCloud — Songnest pulls every track automatically and lets you 1-tap re-sync updates.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.48,
                            color: c.mutedForeground,
                          ),
                        ),
                        const SizedBox(height: 22),
                        const Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _PlatformPill('YouTube Music', Color(0xFFFF0033)),
                            _PlatformPill('Spotify', Color(0xFF1ED760)),
                            _PlatformPill('Deezer', Color(0xFFA238FF)),
                            _PlatformPill('Apple Music', Color(0xFFFA243C)),
                            _PlatformPill('SoundCloud', Color(0xFFFF5500)),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Slide 4: Branded Shares, Lyrics & Portable Backups
                  _OnboardingSlide(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _FeatureHighlightRow(
                          icon: Icons.lyrics_rounded,
                          title: 'Spotify-Style Synced Lyrics',
                          body:
                              'Full-bleed artwork-colored lyrics with 60fps sync, tap-to-seek, and optional timing controls in Settings.',
                        ),
                        const SizedBox(height: 14),
                        _FeatureHighlightRow(
                          icon: Icons.image_rounded,
                          title: 'Branded PNG Share Cards',
                          body:
                              'Share lyrics snippets, playlists, and your profile card as crisp PNGs stamped with the Songnest logo & watermark.',
                        ),
                        const SizedBox(height: 14),
                        _FeatureHighlightRow(
                          icon: Icons.backup_rounded,
                          title: 'Account Center & .songnest Backups',
                          body:
                              'Export your offline data anytime and seed it back effortlessly after any reinstall.',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Bottom indicator + Next / Start button
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
              child: Row(
                children: [
                  Row(
                    children: [
                      for (var i = 0; i < 4; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.only(right: 6),
                          width: _page == i ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _page == i
                                ? c.primary
                                : c.mutedForeground.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: _next,
                    style: FilledButton.styleFrom(
                      backgroundColor: c.primary,
                      foregroundColor: c.primaryForeground,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 13,
                      ),
                    ),
                    icon: Icon(
                      _page == 3
                          ? Icons.play_arrow_rounded
                          : Icons.arrow_forward_rounded,
                      size: 20,
                    ),
                    label: Text(
                      _page == 3 ? 'Start Listening' : 'Next',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: child,
    );
  }
}

class _PlatformPill extends StatelessWidget {
  const _PlatformPill(this.label, this.color);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: c.foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureHighlightRow extends StatelessWidget {
  const _FeatureHighlightRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border.withValues(alpha: 0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: c.primary.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: c.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: c.foreground,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: c.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
