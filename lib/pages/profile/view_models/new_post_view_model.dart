import 'package:team3/pages/profile/services/new_post_service.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

class NewPostViewModel extends BaseViewModel {
  NewPostViewModel({NewPostService? service})
    : _service = service ?? NewPostService();

  final NewPostService _service;

  final List<ApiFile> images = [];

  bool get canShare => images.isNotEmpty && !isLoading;

  void addImage(ApiFile file) {
    images.add(file);
    update();
  }

  void removeImage(ApiFile file) {
    images.remove(file);
    update();
  }

  Future<bool> share({String? title, String? content}) => run(
    () => _service.addPost(images: images, title: title, content: content),
  );

  // TODO(profile): интихоби location.
}
