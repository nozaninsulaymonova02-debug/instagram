import 'package:flutter/painting.dart';
import 'package:team3/shared/design/app_colors.dart';

/// Ҳамаи услубҳои матн. `TextStyle(...)`-и нав дар саҳифаҳо насозед — `copyWith` кунед.
class AppTextStyles {
  AppTextStyles._();

  /// Логотип: шрифти GrandHotel (assets/fonts).
  static TextStyle get logo => TextStyle(
    fontFamily: 'GrandHotel',
    fontSize: 32,
    height: 1.1,
    color: AppColors.textPrimary,
  );
  static TextStyle get title => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static TextStyle get username => TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static TextStyle get body =>
      TextStyle(fontSize: 14, color: AppColors.textPrimary);
  static TextStyle get secondary =>
      TextStyle(fontSize: 14, color: AppColors.textSecondary);

  /// Вақт, location — 12, хокистарӣ.
  static TextStyle get small =>
      TextStyle(fontSize: 12, color: AppColors.textSecondary);
  static TextStyle get caption =>
      TextStyle(fontSize: 12, color: AppColors.textSecondary);
  static TextStyle get count => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.onDark,
  );
  static const TextStyle link = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );
  static const TextStyle onDark = TextStyle(
    fontSize: 14,
    color: AppColors.onDark,
  );
}
