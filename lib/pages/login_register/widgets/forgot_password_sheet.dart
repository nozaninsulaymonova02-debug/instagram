// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ВАРАҚИ ПОЁН «Паролро фаромӯш кардед?».
// showForgotPasswordSheet() — мекушояд; дохилаш: email → код + пароли нав → «Парол иваз шуд».
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/pages/login_register/view_models/forgot_password_view_model.dart';
import 'package:team3/pages/login_register/widgets/auth_field.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/validators.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Варақи поён: «Паролро фаромӯш кардед?» (email → код → пароли нав).
// ▶ ВАРАҚРО МЕКУШОЯД.
Future<void> showForgotPasswordSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusLarge),
      ),
    ),
    builder: (_) => const _ForgotPasswordSheet(),
  );
}

class _ForgotPasswordSheet extends StatefulWidget {
  const _ForgotPasswordSheet();

  @override
  State<_ForgotPasswordSheet> createState() => _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends State<_ForgotPasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _show = false;

  @override
  void dispose() {
    for (final c in [_email, _code, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  // ▶ Тугма: қадами 1 → код, қадами 2 → пароли нав.
  Future<void> _submit(ForgotPasswordViewModel vm) async {
    if (!_formKey.currentState!.validate()) return;
    if (!vm.codeSent) {
      await vm.sendCode(_email.text);
    } else {
      await vm.reset(
        code: _code.text,
        password: _password.text,
        confirmPassword: _confirm.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ForgotPasswordViewModel>(
      create: ForgotPasswordViewModel.new,
      builder: (context, vm) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSizes.xl,
          AppSizes.l,
          AppSizes.xl,
          AppSizes.xl + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.l),
              Icon(
                vm.done ? Icons.check_circle_outline : Icons.lock_outline,
                size: 64,
                color: vm.done ? AppColors.success : AppColors.textPrimary,
              ),
              const SizedBox(height: AppSizes.m),
              Text(
                vm.done
                    ? tr('Password changed', 'Пароль изменён')
                    : vm.codeSent
                    ? tr('New password', 'Новый пароль')
                    : tr('Trouble logging in?', 'Не удаётся войти?'),
                textAlign: TextAlign.center,
                style: AppTextStyles.title.copyWith(fontSize: 18),
              ),
              const SizedBox(height: AppSizes.s),
              Text(
                vm.done
                    ? tr(
                        'Now log in with your new password.',
                        'Теперь войдите с новым паролем.',
                      )
                    : vm.codeSent
                    ? tr(
                        'Enter the code sent to ${vm.email} and your new password.',
                        'Введите код, отправленный на ${vm.email}, и новый пароль.',
                      )
                    : tr(
                        'Enter your email — we will send you a recovery code.',
                        'Введите email — мы отправим вам код восстановления.',
                      ),
                textAlign: TextAlign.center,
                style: AppTextStyles.secondary,
              ),
              const SizedBox(height: AppSizes.l),
              if (vm.done)
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(tr('Back to login', 'Ко входу')),
                )
              else ...[
                if (!vm.codeSent)
                  AuthField(
                    controller: _email,
                    hint: 'Email',
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(vm),
                  )
                else ...[
                  AuthField(
                    controller: _code,
                    hint: tr('Code from email', 'Код из письма'),
                    validator: Validators.required,
                  ),
                  AuthField(
                    controller: _password,
                    hint: tr('New password', 'Новый пароль'),
                    obscure: !_show,
                    onToggle: () => setState(() => _show = !_show),
                    validator: _passwordRule,
                  ),
                  AuthField(
                    controller: _confirm,
                    hint: tr('Confirm password', 'Повторите пароль'),
                    obscure: !_show,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(vm),
                    validator: (v) => v == _password.text
                        ? null
                        : tr('Passwords do not match', 'Пароли не совпадают'),
                  ),
                ],
                AuthError(vm.error),
                const SizedBox(height: AppSizes.s),
                AuthButton(
                  text: vm.codeSent
                      ? tr('Change password', 'Сменить пароль')
                      : tr('Send code', 'Отправить код'),
                  loading: vm.isLoading,
                  onPressed: () => _submit(vm),
                ),
                if (vm.codeSent)
                  TextButton(
                    onPressed: vm.back,
                    child: Text(tr('Use another email', 'Другой email')),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Парол: ҳадди ақал 8 аломат (сервер дарозиро намесанҷад).
// ▶ Парол: ҳадди ақал 8 аломат.
String? _passwordRule(String? v) {
  final empty = Validators.required(v);
  if (empty != null) return empty;
  return v!.length < 8
      ? tr('At least 8 characters', 'Не менее 8 символов')
      : null;
}
