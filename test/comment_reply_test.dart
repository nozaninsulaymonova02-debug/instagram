import 'package:team3/shared/helpers/reply_marker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team3/pages/reels/models/reel_model.dart';
import 'package:team3/pages/reels/widgets/reel_comments_sheet.dart';

void main() {
  testWidgets('Reels: «Ответить» ба шарҳ — @username дар майдон', (
    tester,
  ) async {
    final reel = ReelModel(
      id: 1,
      userId: 'u1',
      userName: 'author',
      userImage: '',
      content: '',
      video: 'v.mp4',
      likeCount: 0,
      commentCount: 1,
      viewCount: 0,
      isLiked: false,
      isFavorite: false,
      isFollowing: false,
      comments: [
        ReelCommentModel(
          id: 1,
          userName: 'sara',
          userImage: '',
          text: 'Зебо!',
          date: DateTime(2026),
        ),
      ],
    );
    final sent = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReelCommentsSheet(
            reel: reel,
            onSend: (t) async => sent.add(t),
            onLike: (_) async {},
            actions: ReelSheetActions(
              onLike: () {},
              onRepost: () {},
              onShare: () {},
              onSave: () {},
              onFollow: () {},
              onOpenProfile: () {},
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Reply'));
    await tester.pump();
    expect(find.text('@sara '), findsOneWidget);

    await tester.enterText(find.byType(TextField), '@sara ташаккур');
    await tester.tap(find.text('Post'));
    await tester.pump();
    expect(sent.map(ReplyMarker.strip), ['@sara ташаккур']);
    expect(ReplyMarker.parentOf(sent.first), isNotNull);
  });
}
