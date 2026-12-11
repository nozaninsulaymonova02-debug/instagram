import 'package:team3/shared/helpers/json_reader.dart';

/// Як катак дар тӯри Explore — танҳо он чи барои grid лозим аст.
class ExplorePostModel {
  ExplorePostModel({
    required this.id,
    required this.image,
    required this.imageCount,
  });

  final int id;
  final String image;
  final int imageCount;

  factory ExplorePostModel.fromJson(Map<String, dynamic> json) {
    final images = JsonReader.strings(json, const ['images', 'files']);
    return ExplorePostModel(
      id: JsonReader.integer(json, const ['postId', 'id']),
      image: images.isEmpty ? '' : images.first,
      imageCount: images.length,
    );
  }
}
