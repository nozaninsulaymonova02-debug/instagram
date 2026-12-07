import 'package:team3/pages/login_register/services/auth_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

class LoginViewModel extends BaseViewModel {
  LoginViewModel({AuthService? service}) : _service = service ?? AuthService();

  final AuthService _service;

  /// Парол нишон дода шавад ё не (тугмаи 👁).
  bool showPassword = false;

  void togglePassword() {
    showPassword = !showPassword;
    update();
  }

  Future<bool> login(String userName, String password) =>
      run(() => _service.login(userName.trim(), password));
}
