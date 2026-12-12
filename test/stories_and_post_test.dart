import 'package:shared_preferences/shared_preferences.dart';

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team3/pages/home_page/models/post_details_model.dart';
import 'package:team3/pages/home_page/services/post_details_service.dart';
import 'package:team3/pages/home_page/view_models/post_details_view_model.dart';
import 'package:team3/pages/stories/models/story_model.dart';
import 'package:team3/pages/stories/models/story_user_model.dart';
import 'package:team3/pages/stories/services/story_service.dart';
import 'package:team3/pages/stories/view_models/stories_bar_view_model.dart';
import 'package:team3/pages/stories/view_models/story_viewer_view_model.dart';
import 'package:team3/pages/stories/widgets/story_progress_bars.dart';
import 'package:team3/shared/api/api_file.dart';

// ---------------- Post details ----------------

class FakePostDetailsService extends PostDetailsService {
  List<Map<String, dynamic>> comments = [
    {'postCommentId': 1, 'userId': 'a', 'userName': 'ali', 'comment': 'зебо!'},
  ];
  final List<int> deleted = [];

  @override
  Future<PostDetailsModel> getPost(int id) async => PostDetailsModel.fromJson({
    'postId': id,
    'userId': 'owner',
    'userName': 'owner',
    'images': ['x.jpg'],
    'postLikeCount': 1,
    'comments': comments,
  });

  @override
  Future<void> addComment(int postId, String comment) async {
    comments = [
      ...comments,
      {
        'postCommentId': comments.length + 1,
        'userId': 'me',
        'userName': 'me',
        'comment': comment,
      },
    ];
  }

  @override
  Future<void> deleteComment(int commentId) async => deleted.add(commentId);

  @override
  Future<void> likePost(int postId) async {}

  @override
  Future<void> addFavorite(int postId) async {}
}

// ---------------- Stories ----------------

StoryModel story(int id, {String user = 'u1'}) =>
    StoryModel.fromJson({'id': id, 'fileName': 's$id.jpg', 'userId': user});

class FakeStoryService extends StoryService {
  List<StoryModel> mine = [];
  final List<int> views = [];
  final List<int> deleted = [];

  @override
  Future<List<StoryUserModel>> getStories() async => [
    StoryUserModel.fromJson({'userId': 'u1', 'userName': 'one', 'stories': []}),
    StoryUserModel.fromJson({'userId': 'u2', 'userName': 'two', 'stories': []}),
  ];

  @override
  Future<List<StoryModel>> getMyStories() async => mine;

  @override
  Future<List<StoryModel>> getUserStories(String userId) async => [
    story(1, user: userId),
    story(2, user: userId),
    story(3, user: userId),
  ];

  @override
  Future<void> addView(int storyId) async => views.add(storyId);

  final List<int> likes = [];
  final List<(String, String)> replies = [];

  @override
  Future<void> likeStory(int storyId) async => likes.add(storyId);

  @override
  Future<void> replyToStory(String userId, String text) async =>
      replies.add((userId, text));

  @override
  Future<void> deleteStory(int id) async => deleted.add(id);

  @override
  Future<void> addStory(ApiFile image, {int? postId}) async =>
      mine = [story(99, user: 'me')];
}

void main() {
  test('Post details: бор, шарҳ илова ва нест', () async {
    final service = FakePostDetailsService();
    final vm = PostDetailsViewModel(5, service: service);

    await vm.load();
    expect(vm.post!.id, 5);
    expect(vm.comments.single.text, 'зебо!');

    expect(await vm.addComment('   '), isFalse);
    expect(await vm.addComment('салом'), isTrue);
    expect(vm.comments.length, 2);
    expect(vm.comments.last.text, 'салом');

    await vm.deleteComment(vm.comments.first);
    expect(vm.comments.length, 1);
    expect(service.deleted, [1]);
  });

  test('Post details: like ва double-tap', () async {
    final vm = PostDetailsViewModel(5, service: FakePostDetailsService());
    await vm.load();
    await vm.likeByDoubleTap();
    expect(vm.post!.isLiked, isTrue);
    expect(vm.post!.likeCount, 2);
    await vm.likeByDoubleTap();
    expect(vm.post!.likeCount, 2);
    await vm.toggleLike();
    expect(vm.post!.isLiked, isFalse);
  });

  test('Stories bar: «Your story» ва дидашудаҳо ба охир', () async {
    final service = FakeStoryService();
    final vm = StoriesBarViewModel(service: service);
    await vm.load();
    expect(vm.users.map((u) => u.userId), ['u1', 'u2']);
    expect(vm.hasMyStory, isFalse);

    await vm.markSeen('u1');
    expect(vm.users.map((u) => u.userId), ['u2', 'u1']);

    expect(
      await vm.addStory(
        ApiFile(field: 'Image', fileName: 'a.jpg', bytes: Uint8List(1)),
      ),
      isTrue,
    );
    expect(vm.hasMyStory, isTrue);
  });

  test('Story viewer: пеш/қафо, view як бор, нест кардан', () async {
    final service = FakeStoryService();
    final vm = StoryViewerViewModel('u1', service: service);
    await vm.load();
    expect(vm.current!.id, 1);

    expect(vm.next(), isTrue);
    expect(vm.next(), isTrue);
    expect(vm.next(), isFalse); // охир
    expect(vm.previous(), isTrue);
    expect(vm.next(), isTrue);
    expect(service.views, [1, 2, 3]);

    expect(await vm.deleteCurrent(), isTrue);
    expect(vm.stories.length, 2);
    expect(vm.current!.id, 2);
  });

  testWidgets('Progress bars: гузашта пур, оянда холӣ', (tester) async {
    final progress = AnimationController(vsync: const TestVSync(), value: 0.5);
    await tester.pumpWidget(
      MaterialApp(
        home: StoryProgressBars(count: 3, index: 1, progress: progress),
      ),
    );
    final bars = tester
        .widgetList<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        )
        .map((b) => b.value)
        .toList();
    expect(bars, [1, 0.5, 0]);
    progress.dispose();
  });

  test('Story: ❤ нигоҳ дошта мешавад, emoji ба соҳиби story меравад', () async {
    SharedPreferences.setMockInitialValues({});
    final service = FakeStoryService();
    final vm = StoryViewerViewModel('u1', service: service);
    await vm.load();

    expect(await vm.toggleLike(), isNull);
    expect(vm.isLiked, isTrue);
    expect(service.likes, [1]);

    // Боз кушодан — ❤ ҳанӯз сурх.
    final again = StoryViewerViewModel('u1', service: service);
    await again.load();
    expect(again.isLiked, isTrue);

    expect(await vm.reply('🔥'), isNull);
    expect(service.replies.single.$2, '🔥');
  });

  test(
    'Story: дидашуда баъд аз restart ҳам хокистарӣ, story-и нав — ранга',
    () async {
      SharedPreferences.setMockInitialValues({});
      final service = _FakeWithStories();
      final viewer = StoryViewerViewModel('u1', service: service);
      await viewer.load();
      while (viewer.next()) {}
      await Future<void>.delayed(Duration.zero);

      // «Restart»: ViewModel-и нав, хотира аз дастгоҳ.
      final bar = StoriesBarViewModel(service: service);
      await bar.load();
      final u1 = bar.users.firstWhere((u) => u.userId == 'u1');
      expect(bar.isSeen(u1), isTrue);

      // Story-и нав пайдо шуд — боз ранга.
      service.extra = true;
      await bar.load();
      expect(
        bar.isSeen(bar.users.firstWhere((u) => u.userId == 'u1')),
        isFalse,
      );
    },
  );

  test(
    'Story-ҳои кӯҳна (> 24 соат) халал намерасонанд: дидаҳо хокистарӣ',
    () async {
      SharedPreferences.setMockInitialValues({});
      final service = _FakeWithOldStories();
      final viewer = StoryViewerViewModel('u1', service: service);
      await viewer.load();
      expect(viewer.stories.map((s) => s.id), [1, 2]);
      while (viewer.next()) {}
      await Future<void>.delayed(Duration.zero);

      final bar = StoriesBarViewModel(service: service);
      await bar.load();
      // u2 танҳо story-и кӯҳна дорад — доирааш нест.
      expect(bar.users.map((u) => u.userId), ['u1']);
      expect(bar.isSeen(bar.users.single), isTrue);
    },
  );
}

class _FakeWithOldStories extends FakeStoryService {
  static Map<String, dynamic> _json(int id, String user, Duration age) => {
    'id': id,
    'fileName': 's$id.jpg',
    'userId': user,
    'createAt': DateTime.now().subtract(age).toUtc().toIso8601String(),
  };

  static final _u1 = [
    _json(9, 'u1', const Duration(days: 3)),
    _json(1, 'u1', const Duration(hours: 2)),
    _json(2, 'u1', const Duration(minutes: 5)),
  ];

  @override
  Future<List<StoryUserModel>> getStories() async => [
    StoryUserModel.fromJson({
      'userId': 'u1',
      'userName': 'one',
      'stories': _u1,
    }),
    StoryUserModel.fromJson({
      'userId': 'u2',
      'userName': 'two',
      'stories': [_json(7, 'u2', const Duration(days: 2))],
    }),
  ];

  @override
  Future<List<StoryModel>> getUserStories(String userId) async =>
      _u1.map(StoryModel.fromJson).toList();
}

class _FakeWithStories extends FakeStoryService {
  bool extra = false;

  @override
  Future<List<StoryUserModel>> getStories() async => [
    StoryUserModel.fromJson({
      'userId': 'u1',
      'userName': 'one',
      'stories': [
        for (final id in [1, 2, 3, if (extra) 4])
          {'id': id, 'fileName': 's$id.jpg', 'userId': 'u1'},
      ],
    }),
  ];
}
