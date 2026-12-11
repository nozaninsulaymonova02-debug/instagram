import 'package:team3/pages/settings/models/update_profile_model.dart';
import 'package:team3/pages/settings/services/settings_service.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

class SettingsViewModel extends BaseViewModel {
  SettingsViewModel({SettingsService? service})
    : _service = service ?? SettingsService();

  final SettingsService _service;

  Future<bool> updateProfile(String about, Gender gender) => run(
    () => _service.updateProfile(
      UpdateProfileModel(about: about, gender: gender),
    ),
  );

  Future<bool> updateImage(ApiFile image) =>
      run(() => _service.updateImage(image));

  Future<bool> deleteImage() => run(_service.deleteImage);

  Future<bool> changePassword(
    String oldPassword,
    String password,
    String confirm,
  ) => run(
    () => _service.changePassword(
      oldPassword: oldPassword,
      password: password,
      confirmPassword: confirm,
    ),
  );

  Future<bool> logout() => run(_service.logout);

  Future<bool> deleteAccount() => run(_service.deleteAccount);
}
