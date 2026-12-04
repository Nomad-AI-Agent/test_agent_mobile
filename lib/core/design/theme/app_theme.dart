import 'package:material_ui/material_ui.dart';
import 'package:test_agent_mobile/core/design/tokens/app_palette.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(AppPalette.light, Brightness.light);
  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette c, Brightness brightness) {
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: c.surface,
      canvasColor: c.surface,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.primary,
        onPrimary: c.surface,
        secondary: c.primaryContainer,
        onSecondary: c.surface,
        surface: c.surface,
        onSurface: c.onSurface,
        surfaceContainerLow: c.surfaceContainerLow,
        surfaceContainerLowest: c.surfaceContainerLowest,
        surfaceContainerHighest: c.surfaceContainerHighest,
        outline: c.outlineVariant,
        outlineVariant: c.outlineVariant,
        error: c.fail,
        onError: c.surface,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.primary,
        selectionColor: c.primary.withValues(alpha: 0.15),
        selectionHandleColor: c.primary,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),
      // Fallback for a raw SnackBar; prefer `AppSnackBar.show` (top banner).
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.surfaceContainerLow,
        contentTextStyle: TextStyle(color: c.textPrimary, fontSize: 14),
        actionTextColor: c.textPrimary,
        elevation: 4,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.outlineVariant.withValues(alpha: 0.6)),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surfaceContainerLow,
      ),
      dialogTheme: DialogThemeData(backgroundColor: c.surfaceContainerLow),
      iconTheme: IconThemeData(color: c.onSurface),
      dividerColor: c.outlineVariant,
      extensions: [c],
    );
  }
}
