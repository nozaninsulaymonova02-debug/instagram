// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ҚИСМҲОИ УМУМИИ ФОРМАИ ВУРУД/САБТИ НОМ.
// AuthField — майдон (бо 👁 барои парол); AuthError — матни хато;
// AuthButton — тугмаи кабуд бо loader; OrDivider — хати «Ё».
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Майдони формаи login/register мисли Instagram.
/// Агар [onToggle] дода шавад — тугмаи 👁 (нишон/пинҳон кардани парол).
// ▶ МАЙДОНИ ФОРМА (бо 👁 барои парол).
class AuthField extends StatelessWidget {
  const AuthField({
    super.key,
    required this.controller,
    required this.hint,
    this.validator,
    this.obscure = false,
    this.onToggle,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.autofillHints,
  });

  final TextEditingController controller;
  final String hint;
  final String? Function(String?)? validator;
  final bool obscure;
  final VoidCallback? onToggle;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.s),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        validator: validator,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        onFieldSubmitted: onSubmitted,
        autofillHints: autofillHints,
        style: AppTextStyles.body,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.radius),
            borderSide: BorderSide(color: AppColors.divider),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.radius),
            borderSide: BorderSide(color: AppColors.divider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.radius),
            borderSide: BorderSide(color: AppColors.textSecondary),
          ),
          suffixIcon: onToggle == null
              ? null
              : IconButton(
                  tooltip: obscure
                      ? tr('Show', 'Показать')
                      : tr('Hide', 'Скрыть'),
                  icon: Icon(
                    obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: onToggle,
                ),
        ),
      ),
    );
  }
}

/// Хатои сервер дар зери форма.
// ▶ МАТНИ ХАТО дар зери форма.
class AuthError extends StatelessWidget {
  const AuthError(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.s, bottom: AppSizes.xs),
      child: Text(
        message!,
        textAlign: TextAlign.center,
        style: AppTextStyles.secondary.copyWith(color: AppColors.error),
      ),
    );
  }
}

/// Тугмаи асосии кабуд бо loader.
// ▶ ТУГМАИ АСОСӢ бо loader.
class AuthButton extends StatelessWidget {
  const AuthButton({
    super.key,
    required this.text,
    required this.loading,
    required this.onPressed,
  });

  final String text;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.onDark,
              ),
            )
          : Text(text),
    );
  }
}

/// Хати «ЁКИ» байни ду қисм.
// ▶ ХАТИ «Ё».
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.l),
      child: Row(
        children: [
          Expanded(child: Divider(color: AppColors.divider)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.l),
            child: Text(
              tr('OR', 'ИЛИ'),
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(child: Divider(color: AppColors.divider)),
        ],
      ),
    );
  }
}
