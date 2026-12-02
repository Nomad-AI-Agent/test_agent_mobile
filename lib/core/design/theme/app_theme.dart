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
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.primaryContainer,
        contentTextStyle: TextStyle(color: c.surface),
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
