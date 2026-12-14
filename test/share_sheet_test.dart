import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team3/pages/home_page/models/post_model.dart';
import 'package:team3/pages/home_page/widgets/post_card.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/widgets/share_sheet.dart';

void main() {
  testWidgets('Пахш ба ➤ дар Home варақи мубодиларо мекушояд', (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final post = PostModel(
      id: 1, userId: 'u', userName: 'n', userImage: '', title: '', content: '',
      images: const ['a.jpg'], likeCount: 0, commentCount: 0,
      isLiked: false, isFavorite: false, createdAt: null,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => SingleChildScrollView(
              child: PostCard(
                post: post,
                onLike: () {},
                onDoubleTapLike: () {},
                onSave: () {},
                onOpenComments: () {},
                onOpenUser: () {},
                onShare: () => showShareSheet(context, postId: post.id),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(AppIcons.share));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Share post'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}
