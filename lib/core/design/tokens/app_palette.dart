import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_colors.dart';
import 'package:test_agent_mobile/core/design/app_assets.dart';

/// Theme-aware color tokens mirroring the website's CSS variables
/// (`--surface`, `--primary`, `--text-muted`, ...).
///
/// Read them with `context.colors.<token>` so widgets follow the active
/// light / dark theme.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color surface;
  final Color surfaceContainerLow;
  final Color surfaceContainerLowest;
  final Color surfaceContainerHighest;
  final Color primary;
  final Color primaryContainer;
  final Color primaryFixed;
  final Color onSurface;
  final Color outlineVariant;
  final Color pass;
  final Color passDim;
  final Color fail;
  final Color failDim;
  final Color warn;
  final Color warnDim;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color shadow;

  const AppPalette({
    required this.surface,
    required this.surfaceContainerLow,
    required this.surfaceContainerLowest,
    required this.surfaceContainerHighest,
    required this.primary,
    required this.primaryContainer,
    required this.primaryFixed,
    required this.onSurface,
    required this.outlineVariant,
    required this.pass,
    required this.passDim,
    required this.fail,
    required this.failDim,
    required this.warn,
    required this.warnDim,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.shadow,
  });

  static const AppPalette light = AppPalette(
    surface: AppColorsLight.surface,
    surfaceContainerLow: AppColorsLight.surfaceContainerLow,
    surfaceContainerLowest: AppColorsLight.surfaceContainerLowest,
    surfaceContainerHighest: AppColorsLight.surfaceContainerHighest,
    primary: AppColorsLight.primary,
    primaryContainer: AppColorsLight.primaryContainer,
    primaryFixed: AppColorsLight.primaryFixed,
    onSurface: AppColorsLight.onSurface,
    outlineVariant: AppColorsLight.outlineVariant,
    pass: AppColorsLight.pass,
    passDim: AppColorsLight.passDim,
    fail: AppColorsLight.fail,
    failDim: AppColorsLight.failDim,
    warn: AppColorsLight.warn,
    warnDim: AppColorsLight.warnDim,
    textPrimary: AppColorsLight.textPrimary,
    textSecondary: AppColorsLight.textSecondary,
    textMuted: AppColorsLight.textMuted,
    shadow: Color(0x1A000000),
  );

  static const AppPalette dark = AppPalette(
    surface: AppColorsDark.surface,
    surfaceContainerLow: AppColorsDark.surfaceContainerLow,
    surfaceContainerLowest: AppColorsDark.surfaceContainerLowest,
    surfaceContainerHighest: AppColorsDark.surfaceContainerHighest,
    primary: AppColorsDark.primary,
    primaryContainer: AppColorsDark.primaryContainer,
    primaryFixed: AppColorsDark.primaryFixed,
    onSurface: AppColorsDark.onSurface,
    outlineVariant: AppColorsDark.outlineVariant,
    pass: AppColorsDark.pass,
    passDim: AppColorsDark.passDim,
    fail: AppColorsDark.fail,
    failDim: AppColorsDark.failDim,
    warn: AppColorsDark.warn,
    warnDim: AppColorsDark.warnDim,
    textPrimary: AppColorsDark.textPrimary,
    textSecondary: AppColorsDark.textSecondary,
    textMuted: AppColorsDark.textMuted,
    shadow: Color(0x66000000),
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      surface: l(surface, other.surface),
      surfaceContainerLow: l(surfaceContainerLow, other.surfaceContainerLow),
      surfaceContainerLowest: l(
        surfaceContainerLowest,
        other.surfaceContainerLowest,
      ),
      surfaceContainerHighest: l(
        surfaceContainerHighest,
        other.surfaceContainerHighest,
      ),
      primary: l(primary, other.primary),
      primaryContainer: l(primaryContainer, other.primaryContainer),
      primaryFixed: l(primaryFixed, other.primaryFixed),
      onSurface: l(onSurface, other.onSurface),
      outlineVariant: l(outlineVariant, other.outlineVariant),
      pass: l(pass, other.pass),
      passDim: l(passDim, other.passDim),
      fail: l(fail, other.fail),
      failDim: l(failDim, other.failDim),
      warn: l(warn, other.warn),
      warnDim: l(warnDim, other.warnDim),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textMuted: l(textMuted, other.textMuted),
      shadow: l(shadow, other.shadow),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.dark;

  /// Logo that contrasts with the current background
  /// (`logo_white.png` is the black mark, `logo_dark.png` the white one).
  String get logoAsset => Theme.of(this).brightness == Brightness.dark
      ? Assets.assetsImagesLogoDark
      : Assets.assetsImagesLogoWhite;
}
