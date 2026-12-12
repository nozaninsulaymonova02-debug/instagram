// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: САҲИФАИ ВУРУД (Login) мисли Instagram.
// Боло: логотип → номи корбар → парол (👁) → «Паролро фаромӯш кардед?»
// → тугмаи «Ворид шудан» → ЁКИ. Поён: «Аккаунт надоред? Сабти ном».
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/login_register/view_models/login_view_model.dart';
import 'package:team3/pages/login_register/widgets/auth_field.dart';
import 'package:team3/pages/login_register/widgets/forgot_password_sheet.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/validators.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Саҳифаи вуруд мисли Instagram:
/// логотип · username · парол (👁) · «Паролро фаромӯш кардед?» · Ворид шудан
/// · ЁКИ · поён: «Аккаунт надоред? Сабти ном».
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _userName = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _userName.dispose();
    _password.dispose();
    super.dispose();
  }

  // ▶ Тугмаи «Ворид шудан»: санҷиши форма → login → Home.
  Future<void> _submit(LoginViewModel vm) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (await vm.login(_userName.text, _password.text) && mounted) {
      // Саҳифаҳои аккаунти пешина (агар «Илова кардани аккаунт» буд) тоза мешаванд.
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.shell, (_) => false);
    }
  }

  @override
  // ▶ ТАРҲИ САҲИФА.
  Widget build(BuildContext context) {
    return ViewModelBuilder<LoginViewModel>(
      create: LoginViewModel.new,
      builder: (context, vm) => Scaffold(
        backgroundColor: AppColors.background,
        // «Илова кардани аккаунт» → тугмаи ← барои баргаштан.
        appBar: Navigator.canPop(context)
            ? AppBar(backgroundColor: AppColors.background, elevation: 0)
            : null,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSizes.xl),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: Form(
                        key: _formKey,
                        child: AutofillGroup(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Instagram',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.logo.copyWith(
                                  fontSize: 44,
                                ),
                              ),
                              const SizedBox(height: AppSizes.xxl),
                              AuthField(
                                controller: _userName,
                                hint: tr('Username', 'Имя пользователя'),
                                validator: Validators.required,
                                autofillHints: const [AutofillHints.username],
                              ),
                              AuthField(
                                controller: _password,
                                hint: tr('Password', 'Пароль'),
                                obscure: !vm.showPassword,
                                onToggle: vm.togglePassword,
                                validator: Validators.required,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _submit(vm),
                                autofillHints: const [AutofillHints.password],
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () =>
                                      showForgotPasswordSheet(context),
                                  child: Text(
                                    tr('Forgot password?', 'Забыли пароль?'),
                                    style: AppTextStyles.link.copyWith(
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                              AuthError(vm.error),
                              const SizedBox(height: AppSizes.s),
                              AuthButton(
                                text: tr('Log in', 'Войти'),
                                loading: vm.isLoading,
                                onPressed: () => _submit(vm),
                              ),
                              const OrDivider(),
                              Text(
                                tr(
                                  'Log in with your username only (email does not work).',
                                  'Входите только по имени пользователя (email не подходит).',
                                ),
                                textAlign: TextAlign.center,
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Divider(height: 1, color: AppColors.divider),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSizes.s),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      tr('Don\'t have an account?', 'Нет аккаунта?'),
                      style: AppTextStyles.secondary,
                    ),
                    TextButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.register),
                      child: Text(
                        tr('Sign up', 'Зарегистрироваться'),
                        style: AppTextStyles.link,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
