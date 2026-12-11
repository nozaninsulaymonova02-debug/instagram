import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';

/// Як сатр дар bottom sheet.
class SheetItem<T> {
  const SheetItem({
    required this.value,
    required this.title,
    this.icon,
    this.danger = false,
  });

  final T value;
  final String title;
  final IconData? icon;
  final bool danger;
}

/// Bottom sheet-и сафед бо «дастак» ва сарлавҳа — мисли «Создать» дар Instagram.
Future<T?> showInstaSheet<T>(
  BuildContext context, {
  String? title,
  required List<SheetItem<T>> items,
}) => showModalBottomSheet<T>(
  context: context,
  backgroundColor: AppColors.background,
  showDragHandle: false,
  // Баландӣ аз рӯи мундариҷа, вале на зиёда аз 85% экран — дигар «overflow» нест.
  isScrollControlled: true,
  constraints: BoxConstraints(
    maxHeight: MediaQuery.sizeOf(context).height * 0.85,
  ),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.xl)),
  ),
  builder: (context) => SafeArea(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSizes.m),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textSecondary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          if (title != null) ...[
            const SizedBox(height: AppSizes.l),
            Text(title, style: AppTextStyles.title),
            const SizedBox(height: AppSizes.m),
            const Divider(),
          ] else
            const SizedBox(height: AppSizes.s),
          for (final item in items) ...[
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSizes.xl,
              ),
              leading: item.icon == null
                  ? null
                  : Icon(
                      item.icon,
                      size: AppSizes.icon,
                      color: item.danger
                          ? AppColors.error
                          : AppColors.textPrimary,
                    ),
              title: Text(
                item.title,
                style: AppTextStyles.body.copyWith(
                  fontSize: 16,
                  color: item.danger ? AppColors.error : AppColors.textPrimary,
                ),
              ),
              onTap: () => Navigator.pop(context, item.value),
            ),
            if (title != null)
              const Divider(indent: 72, endIndent: AppSizes.xl),
          ],
          const SizedBox(height: AppSizes.l),
        ],
      ),
    ),
  ),
);

/// Паёми хурди поён (SnackBar).
void showToast(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
