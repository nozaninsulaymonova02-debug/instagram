import 'package:team3/shared/helpers/json_reader.dart';

/// Як катак дар grid-и профил.
class ProfilePostModel {
  ProfilePostModel({required this.id, required this.image});

  final int id;
  final String image;

  factory ProfilePostModel.fromJson(Map<String, dynamic> json) {
    final images = JsonReader.strings(json, const ['images', 'files']);
    return ProfilePostModel(
      id: JsonReader.integer(json, const ['postId', 'id']),
      image: images.isEmpty ? '' : images.first,
    );
  }
}
