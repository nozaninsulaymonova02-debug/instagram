import 'package:team3/pages/stories/models/story_model.dart';
import 'package:team3/shared/helpers/json_reader.dart';

/// Як доира дар сатри stories: корбар + stories-и ӯ.
class StoryUserModel {
  StoryUserModel({
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.stories,
  });

  final String userId;
  final String userName;
  final String userImage;
  final List<StoryModel> stories;

  factory StoryUserModel.fromJson(Map<String, dynamic> json) {
    final stories = JsonReader.list(json['stories'])
        .map(StoryModel.fromJson)
        .toList();
    final first = stories.isEmpty ? null : stories.first;
    final name = JsonReader.string(json, const ['userName', 'name']);
    final image = JsonReader.avatar(json);
    return StoryUserModel(
      userId: JsonReader.string(json, const ['userId', 'id']),
      userName: name.isNotEmpty ? name : (first?.userName ?? ''),
      userImage: image.isNotEmpty ? image : (first?.userAvatar ?? ''),
      stories: stories,
    );
  }

  /// Ҷавоби `/Story/get-stories` ду шакл дошта метавонад:
  /// 1) `[{ userId, userName, stories: [...] }]` — аллакай аз рӯи корбар;
  /// 2) `[{ id, fileName, userId, ... }]` — рӯйхати ҳамвор: худамон аз рӯи `userId` гурӯҳ мекунем.
  static List<StoryUserModel> parseList(dynamic data) {
    final items = JsonReader.list(data);
    if (items.isEmpty) return [];
    if (items.first['stories'] is List) {
      return items
          .map(StoryUserModel.fromJson)
          .where((u) => u.userId.isNotEmpty)
          .toList();
    }

    final grouped = <String, List<StoryModel>>{};
    for (final item in items) {
      final story = StoryModel.fromJson(item);
      if (story.userId.isEmpty) continue;
      grouped.putIfAbsent(story.userId, () => []).add(story);
    }
    return [
      for (final entry in grouped.entries)
        StoryUserModel(
          userId: entry.key,
          userName: entry.value.first.userName,
          userImage: entry.value.first.userAvatar,
          stories: entry.value,
        ),
    ];
  }
}
