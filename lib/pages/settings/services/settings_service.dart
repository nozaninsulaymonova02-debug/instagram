import 'package:team3/pages/settings/models/update_profile_model.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Тағйир додани профил, парол, расм, logout ва нест кардани аккаунт.
class SettingsService {
  final ApiClient _api = ApiClient.instance;

  /// PUT /UserProfile/update-user-profile — JSON { about, gender }
  Future<void> updateProfile(UpdateProfileModel model) =>
      _api.put('/UserProfile/update-user-profile', body: model.toJson());

  /// PUT /UserProfile/update-user-image-profile — form-data, майдон `imageFile`.
  Future<void> updateImage(ApiFile image) => _api.multipart(
    'PUT',
    '/UserProfile/update-user-image-profile',
    files: [image],
  );

  /// DELETE /UserProfile/delete-user-image-profile
  Future<void> deleteImage() =>
      _api.delete('/UserProfile/delete-user-image-profile');

  /// PUT /Account/ChangePassword — ҳама дар query (на JSON!).
  Future<void> changePassword({
    required String oldPassword,
    required String password,
    required String confirmPassword,
  }) => _api.put(
    '/Account/ChangePassword',
    query: {
      'OldPassword': oldPassword,
      'Password': password,
      'ConfirmPassword': confirmPassword,
    },
  );

  /// DELETE /User/delete-user?userId= — аккаунти худамро нест мекунад!
  Future<void> deleteAccount() async {
    await _api.delete(
      '/User/delete-user',
      query: {'userId': TokenStorage.userId},
    );
    await TokenStorage.clear();
  }

  Future<void> logout() => TokenStorage.clear();
}
