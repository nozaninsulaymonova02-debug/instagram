import 'package:flutter/foundation.dart';
import 'package:team3/pages/profile/models/profile_extras_model.dart';
import 'package:team3/pages/profile/models/profile_model.dart';
import 'package:team3/pages/profile/models/profile_post_model.dart';
import 'package:team3/pages/profile/models/update_profile_model.dart';
import 'package:team3/pages/profile/services/profile_service.dart';
import 'package:team3/pages/profile/services/profile_storage.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// «Редактировать профиль».
/// Ба сервер: расм, биография, пол.
/// Дар телефон (сервер endpoint надорад): имя, имя пользователя, местоимения,
/// ссылки, баннеры, категория, метка ИИ, тартиби grid.
class EditProfileViewModel extends BaseViewModel {
  /// `initial` — профиле, ки аллакай дар экрани профил бор шудааст:
  /// экран фавран кушода мешавад ва аз сервер дубора напурсида мешавад.
  EditProfileViewModel({
    ProfileModel? initial,
    ProfileService? service,
    ProfileStorage? storage,
  }) : profile = initial,
       _service = service ?? ProfileService(),
       _storage = storage ?? ProfileStorage();

  final ProfileService _service;
  final ProfileStorage _storage;

  ProfileModel? profile;
  late Gender gender = profile?.gender == 1 ? Gender.female : Gender.male;
  ProfileExtrasModel extras = const ProfileExtrasModel();
  List<ProfilePostModel> posts = [];

  /// Расми навро фавран нишон медиҳем.
  Uint8List? localImage;
  bool imageDeleted = false;

  /// `true` — профил бояд аз нав бор шавад.
  bool changed = false;

  String get about => profile?.about ?? '';

  /// Вақти кушодани экран — барои `?v=`, то расми нав аз cache-и кӯҳна наояд.
  final int _openedAt = DateTime.now().millisecondsSinceEpoch;

  String get avatar {
    final image = profile?.image ?? '';
    if (image.isEmpty) return image;
    return '$image${image.contains('?') ? '&' : '?'}v=$_openedAt';
  }

  String get name =>
      extras.name.isNotEmpty ? extras.name : (profile?.fullName ?? '');

  String get userName =>
      extras.userName.isNotEmpty ? extras.userName : (profile?.userName ?? '');

  Future<void> load() async {
    extras = await _storage.extras();
    if (profile != null) {
      update();
      return;
    }
    await run(() async {
      profile = await _service.getMyProfile();
      gender = profile?.gender == 1 ? Gender.female : Gender.male;
    });
  }

  // ---------- Сервер ----------

  Future<bool> _save(String about, Gender g) async {
    final ok = await run(() async {
      await _service.updateProfile(
        UpdateProfileModel(about: about.trim(), gender: g),
      );
      // Аз сервер дубора намепурсем: агар он суст бошад, сабти дуруст «хато» менамуд.
      profile = profile?.copyWith(about: about.trim(), gender: g.value);
    });
    if (ok) {
      gender = g;
      changed = true;
    } else {
      debugPrint(
        tr(
          'Could not update profile: $error',
          'Не удалось обновить профиль: $error',
        ),
      );
    }
    update();
    return ok;
  }

  Future<bool> saveAbout(String value) => _save(value, gender);

  Future<bool> setGender(Gender value) => _save(about, value);

  Future<bool> changeImage(ApiFile image) async {
    final ok = await run(() async {
      await _service.updateImage(image);
    });
    if (ok) {
      localImage = image.bytes;
      imageDeleted = false;
      changed = true;
    } else {
      debugPrint(
        tr(
          'Could not update photo: $error',
          'Не удалось обновить фото: $error',
        ),
      );
    }
    update();
    return ok;
  }

  Future<bool> deleteImage() async {
    final ok = await run(() async {
      await _service.deleteImage();
      profile = profile?.copyWith(image: '');
    });
    if (ok) {
      localImage = null;
      imageDeleted = true;
      changed = true;
    } else {
      debugPrint(
        tr('Could not remove photo: $error', 'Не удалось удалить фото: $error'),
      );
    }
    update();
    return ok;
  }

  // ---------- Дар телефон ----------

  Future<void> saveExtras(ProfileExtrasModel value) async {
    extras = value;
    changed = true;
    update();
    await _storage.saveExtras(value);
  }

  Future<void> addLink(String url) async {
    final u = url.trim();
    if (u.isEmpty || extras.links.contains(u)) return;
    await saveExtras(extras.copyWith(links: [...extras.links, u]));
  }

  Future<void> removeLink(String url) => saveExtras(
    extras.copyWith(links: extras.links.where((l) => l != url).toList()),
  );

  /// Барои «Изменить порядок публикаций в сетке».
  Future<void> loadPosts() async {
    if (posts.isNotEmpty) return;
    await run(() async {
      final all = await _service.getMyPosts();
      final order = extras.gridOrder;
      final byId = {for (final p in all) p.id: p};
      posts = [
        for (final id in order)
          if (byId.containsKey(id)) byId[id]!,
        ...all.where((p) => !order.contains(p.id)),
      ];
    });
  }

  void movePost(int from, int to) {
    final item = posts.removeAt(from);
    posts.insert(to, item);
    update();
  }

  Future<void> saveOrder() =>
      saveExtras(extras.copyWith(gridOrder: [for (final p in posts) p.id]));
}
