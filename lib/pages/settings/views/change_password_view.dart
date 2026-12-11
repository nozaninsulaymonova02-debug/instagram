import 'package:flutter/material.dart';
import 'package:team3/pages/settings/view_models/change_password_view_model.dart';
import 'package:team3/pages/settings/widgets/settings_tile.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/validators.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';

/// «Смена пароля»: текущий · новый · еще раз.
class ChangePasswordView extends StatefulWidget {
  const ChangePasswordView({super.key});

  @override
  State<ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<ChangePasswordView> {
  final _form = GlobalKey<FormState>();
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _hidden = true;

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit(ChangePasswordViewModel vm) async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final ok = await vm.changePassword(_old.text, _new.text, _confirm.text);
    if (!mounted) return;
    if (ok) {
      showSettingsToast(context, 'Пароль изменен');
      Navigator.pop(context);
    }
  }

  InputDecoration _decoration(String label) => InputDecoration(
    labelText: label,
    labelStyle: AppTextStyles.secondary,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSizes.m)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSizes.m),
      borderSide: BorderSide(color: AppColors.divider),
    ),
    suffixIcon: IconButton(
      icon: Icon(
        _hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      ),
      onPressed: () => setState(() => _hidden = !_hidden),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ChangePasswordViewModel>(
      create: ChangePasswordViewModel.new,
      builder: (context, vm) => Scaffold(
        appBar: AppBar(),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(AppSizes.l),
            children: [
              Text(
                'Смена пароля',
                style: AppTextStyles.title.copyWith(fontSize: 24),
              ),
              const SizedBox(height: AppSizes.s),
              Text(
                'Используйте надежный пароль из букв и цифр, который вы не используете на других сайтах.',
                style: AppTextStyles.secondary,
              ),
              const SizedBox(height: AppSizes.xl),
              TextFormField(
                controller: _old,
                obscureText: _hidden,
                validator: Validators.required,
                decoration: _decoration('Текущий пароль'),
              ),
              const SizedBox(height: AppSizes.m),
              TextFormField(
                controller: _new,
                obscureText: _hidden,
                validator: Validators.password,
                decoration: _decoration('Новый пароль'),
              ),
              const SizedBox(height: AppSizes.m),
              TextFormField(
                controller: _confirm,
                obscureText: _hidden,
                validator: (v) => v != _new.text ? 'Пароли не совпадают' : null,
                decoration: _decoration('Введите новый пароль еще раз'),
              ),
              if (vm.error != null) ...[
                const SizedBox(height: AppSizes.m),
                Text(
                  vm.error!,
                  style: AppTextStyles.secondary.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSizes.xl),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.xl),
                  ),
                ),
                onPressed: vm.isLoading ? null : () => _submit(vm),
                child: vm.isLoading
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.onDark,
                        ),
                      )
                    : const Text('Сменить пароль'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
