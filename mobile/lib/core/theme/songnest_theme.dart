import 'package:flutter/material.dart';

/// Selectable visual color palettes for Songnest Android.
/// Defaults to Pure Platinum `noir` (Spotify-inspired obsidian monochrome with
/// desaturated artwork washes), alongside classic & vibrant palettes.
enum SongnestPalette {
  noir(
    storageKey: 'noir',
    label: 'Spotify Dark',
    swatchPrimary: Color(0xFF1ED760),
    swatchAccent: Color(0xFF121212),
  ),
  sunsetCoral(
    storageKey: 'sunset_coral',
    label: 'Sunset Coral',
    swatchPrimary: Color(0xFFFF6B4A),
    swatchAccent: Color(0xFFFFB84D),
  ),
  mintWave(
    storageKey: 'mint_wave',
    label: 'Mint Wave',
    swatchPrimary: Color(0xFF2EE6A6),
    swatchAccent: Color(0xFF38BDF8),
  ),
  berryPop(
    storageKey: 'berry_pop',
    label: 'Berry Pop',
    swatchPrimary: Color(0xFFF43F8E),
    swatchAccent: Color(0xFFA855F7),
  ),
  matchaCream(
    storageKey: 'matcha_cream',
    label: 'Matcha Cream',
    swatchPrimary: Color(0xFF84CC16),
    swatchAccent: Color(0xFFF59E0B),
  ),
  classic(
    storageKey: 'classic',
    label: 'Classic',
    swatchPrimary: Color(0xFF1B1A20),
    swatchAccent: Color(0xFF9795A2),
  );

  const SongnestPalette({
    required this.storageKey,
    required this.label,
    required this.swatchPrimary,
    required this.swatchAccent,
  });

  final String storageKey;
  final String label;
  final Color swatchPrimary;
  final Color swatchAccent;

  static SongnestPalette fromStorage(String? raw) {
    for (final p in values) {
      if (p.storageKey == raw) return p;
    }
    return SongnestPalette.noir;
  }
}

/// Songnest design tokens supporting Pure Platinum Noir + Classic OKLCH +
/// vibrant palettes + desaturated Noir artwork wash + playful motion flag.
@immutable
class SongnestColors extends ThemeExtension<SongnestColors> {
  const SongnestColors({
    required this.background,
    required this.card,
    required this.foreground,
    required this.muted,
    required this.mutedForeground,
    required this.border,
    required this.primary,
    required this.primaryForeground,
    required this.accent,
    required this.destructive,
    required this.destructiveForeground,
    required this.glassTint,
    required this.subtleFill,
    this.artworkTint,
    this.playfulMotion = true,
  });

  final Color background;
  final Color card;
  final Color foreground;
  final Color muted;
  final Color mutedForeground;
  final Color border;
  final Color primary;
  final Color primaryForeground;
  final Color accent;
  final Color destructive;
  final Color destructiveForeground;
  final Color glassTint;
  final Color subtleFill;

  /// Subtle desaturated cover-art wash for Noir hero headers & floating mini
  /// player without overpowering Pure Platinum primary controls.
  final Color? artworkTint;
  final bool playfulMotion;

  static const SongnestColors noirDark = SongnestColors(
    background: Color(0xFF000000),
    card: Color(0xFF141414),
    foreground: Color(0xFFFFFFFF),
    muted: Color(0xFF1F1F1F),
    mutedForeground: Color(0xFF9E9E9E),
    border: Color(0xFF2C2C2C),
    primary: Color(0xFF1ED760),
    primaryForeground: Color(0xFF000000),
    accent: Color(0xFF1DB954),
    destructive: Color(0xFFE91429),
    destructiveForeground: Color(0xFFFFFFFF),
    glassTint: Color(0xEB000000),
    subtleFill: Color(0x14FFFFFF),
  );

  static const SongnestColors noirLight = SongnestColors(
    background: Color(0xFFF6F6F6),
    card: Color(0xFFFFFFFF),
    foreground: Color(0xFF121212),
    muted: Color(0xFFE8E8E8),
    mutedForeground: Color(0xFF5E5E5E),
    border: Color(0xFFD6D6D6),
    primary: Color(0xFF169C46),
    primaryForeground: Color(0xFFFFFFFF),
    accent: Color(0xFF1DB954),
    destructive: Color(0xFFE91429),
    destructiveForeground: Color(0xFFFFFFFF),
    glassTint: Color(0xEBF6F6F6),
    subtleFill: Color(0x12121212),
  );

  static const SongnestColors light = SongnestColors(
    background: Color(0xFFFAF9F7),
    card: Color(0xFFFFFFFF),
    foreground: Color(0xFF16151B),
    muted: Color(0xFFECEAE4),
    mutedForeground: Color(0xFF62606E),
    border: Color(0xFFC5C2BA),
    primary: Color(0xFF1B1A20),
    primaryForeground: Color(0xFFFAFAFA),
    accent: Color(0xFF565564),
    destructive: Color(0xFFD93829),
    destructiveForeground: Color(0xFFFAFAFA),
    glassTint: Color(0xCCFAF9F7),
    subtleFill: Color(0x141B1A20),
  );

  static const SongnestColors dark = SongnestColors(
    background: Color(0xFF0A0A0E),
    card: Color(0xFF191820),
    foreground: Color(0xFFF6F5F2),
    muted: Color(0xFF282732),
    mutedForeground: Color(0xFFA7A5B5),
    border: Color(0xFF454354),
    primary: Color(0xFFF4F3F0),
    primaryForeground: Color(0xFF17161C),
    accent: Color(0xFFC5C3D4),
    destructive: Color(0xFFE5484D),
    destructiveForeground: Color(0xFFFAFAFA),
    glassTint: Color(0xCC0A0A0E),
    subtleFill: Color(0x1AF4F3F0),
  );

  static const SongnestColors amoled = SongnestColors(
    background: Color(0xFF000000),
    card: Color(0xFF09090C),
    foreground: Color(0xFFF6F5F2),
    muted: Color(0xFF121217),
    mutedForeground: Color(0xFF9795A2),
    border: Color(0xFF1E1E26),
    primary: Color(0xFFF6F5F2),
    primaryForeground: Color(0xFF000000),
    accent: Color(0xFFB5B3C0),
    destructive: Color(0xFFE5484D),
    destructiveForeground: Color(0xFFFFFFFF),
    glassTint: Color(0xCC000000),
    subtleFill: Color(0x14FFFFFF),
  );

  static SongnestColors forPalette(
    SongnestPalette palette,
    Brightness brightness, {
    Color? dynamicPrimary,
    Color? dynamicAccent,
    bool playfulMotion = true,
    bool amoledMode = false,
  }) {
    final isDark = brightness == Brightness.dark;
    SongnestColors base = switch (palette) {
      SongnestPalette.noir => isDark ? (amoledMode ? amoled : noirDark) : noirLight,
      SongnestPalette.classic => isDark ? (amoledMode ? amoled : dark) : light,
      SongnestPalette.sunsetCoral => isDark
          ? const SongnestColors(
              background: Color(0xFF130D16),
              card: Color(0xFF221829),
              foreground: Color(0xFFFFF7F2),
              muted: Color(0xFF32233B),
              mutedForeground: Color(0xFFC7B5CC),
              border: Color(0xFF563F61),
              primary: Color(0xFFFF6B4A),
              primaryForeground: Color(0xFF1B0B08),
              accent: Color(0xFFFFB84D),
              destructive: Color(0xFFE5484D),
              destructiveForeground: Color(0xFFFFFFFF),
              glassTint: Color(0xCC130D16),
              subtleFill: Color(0x20FF8A65),
            )
          : const SongnestColors(
              background: Color(0xFFFFF7F2),
              card: Color(0xFFFFFFFF),
              foreground: Color(0xFF231624),
              muted: Color(0xFFFBE6DC),
              mutedForeground: Color(0xFF6B5364),
              border: Color(0xFFE2BEAE),
              primary: Color(0xFFE85232),
              primaryForeground: Color(0xFFFFFFFF),
              accent: Color(0xFFF59E0B),
              destructive: Color(0xFFD93829),
              destructiveForeground: Color(0xFFFFFFFF),
              glassTint: Color(0xD4FFF7F2),
              subtleFill: Color(0x1CE85232),
            ),
      SongnestPalette.mintWave => isDark
          ? const SongnestColors(
              background: Color(0xFF0A1316),
              card: Color(0xFF15252C),
              foreground: Color(0xFFF0FDF9),
              muted: Color(0xFF213842),
              mutedForeground: Color(0xFFA5C5CE),
              border: Color(0xFF395B68),
              primary: Color(0xFF2EE6A6),
              primaryForeground: Color(0xFF062018),
              accent: Color(0xFF38BDF8),
              destructive: Color(0xFFE5484D),
              destructiveForeground: Color(0xFFFFFFFF),
              glassTint: Color(0xCC0A1316),
              subtleFill: Color(0x1E2EE6A6),
            )
          : const SongnestColors(
              background: Color(0xFFF2FBF8),
              card: Color(0xFFFFFFFF),
              foreground: Color(0xFF0E2228),
              muted: Color(0xFFD9F2EB),
              mutedForeground: Color(0xFF45666F),
              border: Color(0xFFA9D6CA),
              primary: Color(0xFF0E9F72),
              primaryForeground: Color(0xFFFFFFFF),
              accent: Color(0xFF0284C7),
              destructive: Color(0xFFD93829),
              destructiveForeground: Color(0xFFFFFFFF),
              glassTint: Color(0xD4F2FBF8),
              subtleFill: Color(0x1A0E9F72),
            ),
      SongnestPalette.berryPop => isDark
          ? const SongnestColors(
              background: Color(0xFF110E1B),
              card: Color(0xFF1F1930),
              foreground: Color(0xFFFDF4FF),
              muted: Color(0xFF31274A),
              mutedForeground: Color(0xFFC4B7DE),
              border: Color(0xFF534575),
              primary: Color(0xFFF43F8E),
              primaryForeground: Color(0xFFFFFFFF),
              accent: Color(0xFFA855F7),
              destructive: Color(0xFFE5484D),
              destructiveForeground: Color(0xFFFFFFFF),
              glassTint: Color(0xCC110E1B),
              subtleFill: Color(0x20F43F8E),
            )
          : const SongnestColors(
              background: Color(0xFFFDF4F9),
              card: Color(0xFFFFFFFF),
              foreground: Color(0xFF221329),
              muted: Color(0xFFF6DCEC),
              mutedForeground: Color(0xFF6B4E74),
              border: Color(0xFFDFB4CF),
              primary: Color(0xFFDB2777),
              primaryForeground: Color(0xFFFFFFFF),
              accent: Color(0xFF9333EA),
              destructive: Color(0xFFD93829),
              destructiveForeground: Color(0xFFFFFFFF),
              glassTint: Color(0xD4FDF4F9),
              subtleFill: Color(0x1ADB2777),
            ),
      SongnestPalette.matchaCream => isDark
          ? const SongnestColors(
              background: Color(0xFF111510),
              card: Color(0xFF1E261B),
              foreground: Color(0xFFF8FAEE),
              muted: Color(0xFF2E3A29),
              mutedForeground: Color(0xFFB7C6AE),
              border: Color(0xFF4D5F46),
              primary: Color(0xFF9AE038),
              primaryForeground: Color(0xFF141E08),
              accent: Color(0xFFF59E0B),
              destructive: Color(0xFFE5484D),
              destructiveForeground: Color(0xFFFFFFFF),
              glassTint: Color(0xCC111510),
              subtleFill: Color(0x1E9AE038),
            )
          : const SongnestColors(
              background: Color(0xFFFAF6EC),
              card: Color(0xFFFFFFFF),
              foreground: Color(0xFF1E261A),
              muted: Color(0xFFE7ECD6),
              mutedForeground: Color(0xFF55634C),
              border: Color(0xFFC5CEB0),
              primary: Color(0xFF5D9C12),
              primaryForeground: Color(0xFFFFFFFF),
              accent: Color(0xFFD97706),
              destructive: Color(0xFFD93829),
              destructiveForeground: Color(0xFFFFFFFF),
              glassTint: Color(0xD4FAF6EC),
              subtleFill: Color(0x1A5D9C12),
            ),
    };

    if (isDark && amoledMode && palette != SongnestPalette.classic) {
      base = base.copyWith(
        background: const Color(0xFF000000),
        card: const Color(0xFF09090C),
        muted: const Color(0xFF121217),
        border: const Color(0xFF1E1E26),
        glassTint: const Color(0xCC000000),
      );
    }

    if (dynamicPrimary != null) {
      if (palette == SongnestPalette.noir) {
        // Authentic Spotify Dark keeps #1ED760 Green primary intact while
        // extracting rich cover-art background tint for Now Playing & Mini Player.
        base = base.copyWith(
          artworkTint: _noirArtworkWash(dynamicPrimary, isDark: isDark),
        );
      } else {
        final adjusted = _ensureReadable(dynamicPrimary, isDark: isDark);
        final onPrimary = adjusted.computeLuminance() > 0.45
            ? const Color(0xFF141318)
            : const Color(0xFFFFFFFF);
        base = base.copyWith(
          primary: adjusted,
          primaryForeground: onPrimary,
          accent: dynamicAccent != null
              ? _ensureReadable(dynamicAccent, isDark: isDark)
              : base.accent,
          artworkTint: _noirArtworkWash(dynamicPrimary, isDark: isDark),
        );
      }
    }

    return base.copyWith(playfulMotion: playfulMotion);
  }

  static Color _noirArtworkWash(Color c, {required bool isDark}) {
    final hsl = HSLColor.fromColor(c);
    final sat = (hsl.saturation * 0.72).clamp(0.28, 0.65);
    final light = isDark
        ? hsl.lightness.clamp(0.20, 0.34)
        : hsl.lightness.clamp(0.70, 0.84);
    return hsl.withSaturation(sat).withLightness(light).toColor();
  }

  static Color _ensureReadable(Color c, {required bool isDark}) {
    final hsl = HSLColor.fromColor(c);
    final lightness = isDark
        ? hsl.lightness.clamp(0.56, 0.74)
        : hsl.lightness.clamp(0.34, 0.50);
    final saturation = hsl.saturation.clamp(0.45, 0.90);
    return hsl.withLightness(lightness).withSaturation(saturation).toColor();
  }

  @override
  SongnestColors copyWith({
    Color? background,
    Color? card,
    Color? foreground,
    Color? muted,
    Color? mutedForeground,
    Color? border,
    Color? primary,
    Color? primaryForeground,
    Color? accent,
    Color? destructive,
    Color? destructiveForeground,
    Color? glassTint,
    Color? subtleFill,
    Color? artworkTint,
    bool? playfulMotion,
  }) {
    return SongnestColors(
      background: background ?? this.background,
      card: card ?? this.card,
      foreground: foreground ?? this.foreground,
      muted: muted ?? this.muted,
      mutedForeground: mutedForeground ?? this.mutedForeground,
      border: border ?? this.border,
      primary: primary ?? this.primary,
      primaryForeground: primaryForeground ?? this.primaryForeground,
      accent: accent ?? this.accent,
      destructive: destructive ?? this.destructive,
      destructiveForeground:
          destructiveForeground ?? this.destructiveForeground,
      glassTint: glassTint ?? this.glassTint,
      subtleFill: subtleFill ?? this.subtleFill,
      artworkTint: artworkTint ?? this.artworkTint,
      playfulMotion: playfulMotion ?? this.playfulMotion,
    );
  }

  @override
  SongnestColors lerp(ThemeExtension<SongnestColors>? other, double t) {
    if (other is! SongnestColors) return this;
    return SongnestColors(
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      foreground: Color.lerp(foreground, other.foreground, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      mutedForeground: Color.lerp(mutedForeground, other.mutedForeground, t)!,
      border: Color.lerp(border, other.border, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryForeground:
          Color.lerp(primaryForeground, other.primaryForeground, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      destructive: Color.lerp(destructive, other.destructive, t)!,
      destructiveForeground:
          Color.lerp(destructiveForeground, other.destructiveForeground, t)!,
      glassTint: Color.lerp(glassTint, other.glassTint, t)!,
      subtleFill: Color.lerp(subtleFill, other.subtleFill, t)!,
      artworkTint: Color.lerp(artworkTint, other.artworkTint, t),
      playfulMotion: t < 0.5 ? playfulMotion : other.playfulMotion,
    );
  }
}

class SongnestTheme {
  static ThemeData light({
    SongnestPalette palette = SongnestPalette.noir,
    Color? dynamicPrimary,
    Color? dynamicAccent,
    bool playfulMotion = true,
  }) =>
      _build(
        Brightness.light,
        SongnestColors.forPalette(
          palette,
          Brightness.light,
          dynamicPrimary: dynamicPrimary,
          dynamicAccent: dynamicAccent,
          playfulMotion: playfulMotion,
        ),
      );

  static ThemeData dark({
    SongnestPalette palette = SongnestPalette.noir,
    Color? dynamicPrimary,
    Color? dynamicAccent,
    bool playfulMotion = true,
    bool amoled = false,
  }) =>
      _build(
        Brightness.dark,
        SongnestColors.forPalette(
          palette,
          Brightness.dark,
          dynamicPrimary: dynamicPrimary,
          dynamicAccent: dynamicAccent,
          playfulMotion: playfulMotion,
          amoledMode: amoled,
        ),
      );

  static ThemeData _build(Brightness brightness, SongnestColors c) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.primaryForeground,
      secondary: c.accent,
      onSecondary: c.primaryForeground,
      error: c.destructive,
      onError: c.destructiveForeground,
      surface: c.card,
      onSurface: c.foreground,
      outline: c.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      cardColor: c.card,
      dividerColor: c.border,
      splashFactory: InkSparkle.splashFactory,
      extensions: [c],
      textTheme: Typography.material2021().black.apply(
            bodyColor: c.foreground,
            displayColor: c.foreground,
          ).copyWith(
            bodyLarge: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: c.foreground,
            ),
            bodyMedium: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              color: c.foreground,
            ),
            titleMedium: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: c.foreground,
            ),
            titleLarge: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: c.foreground,
            ),
            labelLarge: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: c.foreground,
            ),
          ),
      dividerTheme: DividerThemeData(
        color: c.border.withValues(alpha: 0.65),
        thickness: 1.3,
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: c.border.withValues(alpha: 0.85), width: 1.7),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: ChipThemeData(
        side: BorderSide(color: c.border.withValues(alpha: 0.8), width: 1.6),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: c.foreground,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: c.foreground,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.card.withValues(alpha: 0.85),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide(
            color: c.border.withValues(alpha: 0.85),
            width: 1.8,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide(
            color: c.border.withValues(alpha: 0.85),
            width: 1.8,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide(
            color: c.primary,
            width: 2.2,
          ),
        ),
      ),
    );
  }
}

extension SongnestThemeX on BuildContext {
  SongnestColors get colors =>
      Theme.of(this).extension<SongnestColors>() ?? SongnestColors.dark;

  bool get reduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;

  bool get playfulMotion => colors.playfulMotion && !reduceMotion;
}
