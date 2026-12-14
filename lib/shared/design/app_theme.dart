import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';

/// Theme-и умумӣ: сафед ё сиёҳ аз рӯи [AppColors.isDark] (theme-и телефон).
/// Тугма, TextField, AppBar ва BottomNavigationBar худ ба худ ҳамин намудро мегиранд.
class AppTheme {
  AppTheme._();

  /// Theme барои ҳолати телефон: [dark] → сиёҳ, вагарна сафед.
  static ThemeData of({required bool dark}) {
    AppColors.isDark = dark;
    return main;
  }

  static Brightness get _brightness =>
      AppColors.isDark ? Brightness.dark : Brightness.light;

  /// Иконаҳои status bar: дар заминаи сафед — сиёҳ, дар сиёҳ — сафед.
  static Brightness get _icons =>
      AppColors.isDark ? Brightness.light : Brightness.dark;

  static ThemeData get main => ThemeData(
    useMaterial3: true,
    brightness: _brightness,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: _brightness,
      onSurface: AppColors.textPrimary,
      primary: AppColors.primary,
      error: AppColors.error,
      surface: AppColors.background,
    ),
    dividerColor: AppColors.divider,
    dividerTheme: DividerThemeData(
      color: AppColors.divider,
      thickness: 0.5,
      space: 1,
    ),
    iconTheme: IconThemeData(color: AppColors.textPrimary),
    splashFactory: NoSplash.splashFactory,
    highlightColor: AppColors.transparent,
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: AppColors.textSecondary,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textPrimary,
      surfaceTintColor: AppColors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: AppColors.background,
        statusBarIconBrightness: _icons,
        statusBarBrightness: _brightness,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: _icons,
      ),
      iconTheme: IconThemeData(
        color: AppColors.textPrimary,
        size: AppSizes.icon,
      ),
      titleTextStyle: AppTextStyles.title,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: AppColors.background,
      selectedItemColor: AppColors.textPrimary,
      unselectedItemColor: AppColors.textPrimary,
      showSelectedLabels: false,
      showUnselectedLabels: false,
      type: BottomNavigationBarType.fixed,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onDark,
        disabledBackgroundColor: AppColors.primaryDisabled,
        minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
        textStyle: AppTextStyles.button,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radius),
        ),
      ),
    ),
    // «Send», «Follow» ва ғ. (FilledButton): кабуд бо матни сафед, мисли Instagram.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onDark,
        disabledBackgroundColor: AppColors.primaryDisabled,
        disabledForegroundColor: AppColors.onDark.withValues(alpha: 0.7),
        textStyle: AppTextStyles.button,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.l),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radius),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        textStyle: AppTextStyles.link,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.inputFill,
      hintStyle: AppTextStyles.secondary,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSizes.m,
        vertical: AppSizes.m,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radius),
        borderSide: BorderSide(color: AppColors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radius),
        borderSide: BorderSide(color: AppColors.divider),
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.textPrimary,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.transparent,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.transparent,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
