import 'package:team3/shared/i18n/app_language.dart';

/// Санҷиши майдонҳои форма (`TextFormField.validator`).
class Validators {
  Validators._();

  static String? required(String? value) =>
      (value == null || value.trim().isEmpty)
      ? tr('Fill in this field', 'Заполните это поле')
      : null;

  static String? email(String? value) {
    final empty = required(value);
    if (empty != null) return empty;
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value!.trim());
    return ok ? null : tr('Invalid email', 'Неверный email');
  }

  static String? password(String? value) {
    final empty = required(value);
    if (empty != null) return empty;
    return value!.length < 4
        ? tr('At least 4 characters', 'Не менее 4 символов')
        : null;
  }
}
