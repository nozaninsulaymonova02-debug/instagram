import 'package:team3/pages/profile/models/highlight_model.dart';
import 'package:team3/pages/profile/models/profile_post_model.dart';
import 'package:team3/pages/profile/services/profile_service.dart';
import 'package:team3/pages/profile/services/profile_storage.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

/// «Объявление»: публикация → цель → бюджет и длительность → сабт.
class PromoteViewModel extends BaseViewModel {
  PromoteViewModel({ProfileService? service, ProfileStorage? storage})
    : _service = service ?? ProfileService(),
      _storage = storage ?? ProfileStorage();

  final ProfileService _service;
  final ProfileStorage _storage;

  static const goals = [
    'More profile visits',
    'More messages',
    'More website visits',
  ];

  List<ProfilePostModel> posts = [];
  ProfilePostModel? post;
  String goal = goals.first;
  int budget = 5;
  int days = 7;

  int get total => budget * days;

  /// Тахминан чанд нафар мебинанд (≈ 250–700 нафар барои ҳар доллар).
  String get reach => '${total * 250}–${total * 700}';

  Future<void> load() => run(() async {
    posts = await _service.getMyPosts();
  });

  void choosePost(ProfilePostModel value) {
    post = value;
    update();
  }

  void clearPost() {
    post = null;
    update();
  }

  void setGoal(String value) {
    goal = value;
    update();
  }

  void setBudget(double value) {
    budget = value.round();
    update();
  }

  void setDays(double value) {
    days = value.round();
    update();
  }

  Future<void> save() async {
    final p = post;
    if (p == null) return;
    await _storage.addPromotion(
      PromotionModel(
        postId: p.id,
        image: p.image,
        goal: goal,
        budget: budget,
        days: days,
        createdAt: DateTime.now(),
      ),
    );
  }
}
