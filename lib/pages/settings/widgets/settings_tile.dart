import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';

/// Сатри танзимот: икона · сарлавҳа (+ тавсиф) · қимат · «>».
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.title,
    this.icon,
    this.subtitle,
    this.value,
    this.onTap,
    this.trailing,
    this.chevron = true,
    this.color,
  });

  final String title;
  final IconData? icon;
  final String? subtitle;
  final String? value;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool chevron;
  final Color? color;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.l, vertical: 14),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 26, color: color ?? AppColors.textPrimary),
            const SizedBox(width: AppSizes.l),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 16,
                    color: color ?? AppColors.textPrimary,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: AppTextStyles.secondary.copyWith(fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
          if (value != null) ...[
            const SizedBox(width: AppSizes.s),
            Text(value!, style: AppTextStyles.secondary),
          ],
          if (trailing != null) ...[
            const SizedBox(width: AppSizes.s),
            trailing!,
          ] else if (chevron && onTap != null) ...[
            const SizedBox(width: AppSizes.xs),
            Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ],
      ),
    ),
  );
}

/// Сарлавҳаи хокистарии гурӯҳ («Ваш аккаунт», «Кто может видеть ваш контент»).
class SettingsHeader extends StatelessWidget {
  const SettingsHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSizes.l,
      AppSizes.l,
      AppSizes.l,
      AppSizes.xs,
    ),
    child: Text(
      text,
      style: AppTextStyles.secondary.copyWith(fontWeight: FontWeight.w600),
    ),
  );
}

/// Хати ғафси хокистарӣ байни гурӯҳҳо.
class SettingsGap extends StatelessWidget {
  const SettingsGap({super.key});

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: 8, child: ColoredBox(color: AppColors.inputFill));
}

/// Матни хурди тавзеҳ дар поёни гурӯҳ.
class SettingsFooter extends StatelessWidget {
  const SettingsFooter(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSizes.l,
      AppSizes.xs,
      AppSizes.l,
      AppSizes.l,
    ),
    child: Text(text, style: AppTextStyles.caption.copyWith(fontSize: 13)),
  );
}

/// Switch-и сиёҳ, мисли Instagram.
class InstaSwitch extends StatelessWidget {
  const InstaSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Switch(
    value: value,
    onChanged: onChanged,
    activeThumbColor: AppColors.background,
    activeTrackColor: AppColors.textPrimary,
    inactiveThumbColor: AppColors.textSecondary,
    inactiveTrackColor: AppColors.inputFill,
    trackOutlineColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? AppColors.textPrimary
          : AppColors.textSecondary,
    ),
  );
}

/// Доираи интихоб (radio) — сиёҳ.
class RadioMark extends StatelessWidget {
  const RadioMark({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Icon(
    selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
    size: 26,
    color: selected ? AppColors.textPrimary : AppColors.divider,
  );
}

/// Майдони «Поиск» бо заминаи хокистарӣ.
class SettingsSearchField extends StatelessWidget {
  const SettingsSearchField({super.key, required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSizes.l,
      AppSizes.s,
      AppSizes.l,
      AppSizes.s,
    ),
    child: TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Поиск',
        prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
        filled: true,
        fillColor: AppColors.inputFill,
        isDense: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.m),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.m),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.m),
          borderSide: BorderSide.none,
        ),
      ),
    ),
  );
}

/// Тасдиқ: «Выйти?», «Удалить?». Бармегардонад `true`, агар розӣ шуд.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  String? message,
  required String action,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.background,
      title: Text(
        title,
        textAlign: TextAlign.center,
        style: AppTextStyles.title,
      ),
      content: message == null
          ? null
          : Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.secondary,
            ),
      actionsAlignment: MainAxisAlignment.center,
      actionsOverflowDirection: VerticalDirection.down,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(
            action,
            style: AppTextStyles.link.copyWith(color: AppColors.error),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(
            'Отмена',
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    ),
  );
  return result ?? false;
}

void showSettingsToast(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
