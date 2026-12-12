// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: САҲИФАИ САБТИ НОМ (Register).
// Майдонҳо: email, номи пурра, номи корбар, парол, такрори парол.
// Пас аз муваффақият → худкор ворид шуда, ба Home меравад.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/login_register/models/register_model.dart';
import 'package:team3/pages/login_register/view_models/register_view_model.dart';
import 'package:team3/pages/login_register/widgets/auth_field.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/validators.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Сабти ном мисли Instagram. Пас аз муваффақият худкор ворид мешавад.
class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _userName = TextEditingController();
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    for (final c in [_userName, _fullName, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  // ▶ Тугмаи «Сабти ном»: санҷиш → register → Home.
  Future<void> _submit(RegisterViewModel vm) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final userName = _userName.text.trim();
    final fullName = _fullName.text.trim();
    final ok = await vm.register(
      RegisterModel(
        userName: userName,
        // fullName дар сервер ҳатмист — агар холӣ бошад, username мефиристем.
        fullName: fullName.isEmpty ? userName : fullName,
        email: _email.text.trim(),
        password: _password.text,
        confirmPassword: _confirm.text,
      ),
    );
    if (ok && mounted) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.shell, (_) => false);
    }
  }

  @override
  // ▶ ТАРҲИ САҲИФА.
  Widget build(BuildContext context) {
    return ViewModelBuilder<RegisterViewModel>(
      create: RegisterViewModel.new,
      builder: (context, vm) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(backgroundColor: AppColors.background, elevation: 0),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Instagram',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.logo.copyWith(fontSize: 44),
                      ),
                      const SizedBox(height: AppSizes.s),
                      Text(
                        tr(
                          'Sign up to see photos and videos from your friends.',
                          'Зарегистрируйтесь, чтобы видеть фото и видео друзей.',
                        ),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.secondary,
                      ),
                      const SizedBox(height: AppSizes.xl),
                      AuthField(
                        controller: _email,
                        hint: 'Email',
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.email,
                      ),
                      AuthField(
                        controller: _fullName,
                        hint: tr('Full name', 'Полное имя'),
                      ),
                      AuthField(
                        controller: _userName,
                        hint: tr('Username', 'Имя пользователя'),
                        validator: _userNameRule,
                      ),
                      AuthField(
                        controller: _password,
                        hint: tr('Password', 'Пароль'),
                        obscure: !vm.showPassword,
                        onToggle: vm.togglePassword,
                        validator: _passwordRule,
                      ),
                      AuthField(
                        controller: _confirm,
                        hint: tr('Confirm password', 'Повторите пароль'),
                        obscure: !vm.showPassword,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(vm),
                        validator: (v) => v == _password.text
                            ? null
                            : tr(
                                'Passwords do not match',
                                'Пароли не совпадают',
                              ),
                      ),
                      AuthError(vm.error),
                      const SizedBox(height: AppSizes.s),
                      AuthButton(
                        text: tr('Sign up', 'Зарегистрироваться'),
                        loading: vm.isLoading,
                        onPressed: () => _submit(vm),
                      ),
                      const SizedBox(height: AppSizes.l),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            tr('Have an account?', 'Уже есть аккаунт?'),
                            style: AppTextStyles.secondary,
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              tr('Log in', 'Войти'),
                              style: AppTextStyles.link,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ▶ Номи корбар: холӣ набошад ва бе фосила.
String? _userNameRule(String? v) {
  final empty = Validators.required(v);
  if (empty != null) return empty;
  return v!.trim().contains(' ')
      ? tr('No spaces allowed', 'Без пробелов')
      : null;
}

/// Сервер дарозии паролро намесанҷад — мо ҳадди ақал 8 аломат мехоҳем.
// ▶ Парол: ҳадди ақал 8 аломат.
String? _passwordRule(String? v) {
  final empty = Validators.required(v);
  if (empty != null) return empty;
  return v!.length < 8
      ? tr('At least 8 characters', 'Не менее 8 символов')
      : null;
}
