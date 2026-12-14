import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:team3/pages/home_page/models/post_details_model.dart';
import 'package:team3/pages/home_page/services/post_details_service.dart';
import 'package:team3/pages/home_page/view_models/post_details_view_model.dart';
import 'package:team3/pages/home_page/widgets/comments_sheet.dart';

class _Service extends PostDetailsService {
  @override
  Future<PostDetailsModel> getPost(int id) async => PostDetailsModel.fromJson({
    'postId': id,
    'userId': 'owner',
    'userName': 'shop',
    'images': ['x.jpg'],
    'comments': [
      {'postCommentId': 1, 'userId': 'a', 'userName': 'tasker', 'comment': 'Price?'},
      {'postCommentId': 2, 'userId': 'o', 'userName': 'shop', 'comment': '@tasker Hello!'},
      {'postCommentId': 3, 'userId': 'b', 'userName': 'faruk', 'comment': 'Nice'},
    ],
  });
}

class _Nested extends PostDetailsService {
  @override
  Future<PostDetailsModel> getPost(int id) async => PostDetailsModel.fromJson({
    'postId': id,
    'userId': 'owner',
    'userName': 'shop',
    'images': ['x.jpg'],
    'comments': [
      {'postCommentId': 1, 'userId': 'a', 'userName': 'tasker', 'comment': 'Price?'},
      {'postCommentId': 2, 'userId': 'o', 'userName': 'shop', 'comment': '@tasker Hello'},
      {'postCommentId': 3, 'userId': 'c', 'userName': 'cat', 'comment': '@shop thanks'},
      {'postCommentId': 4, 'userId': 'a', 'userName': 'tasker', 'comment': '@cat ok'},
      {'postCommentId': 5, 'userId': 'z', 'userName': '', 'comment': 'first'},
      {'postCommentId': 6, 'userId': 'y', 'userName': 'me', 'comment': '@ da'},
    ],
  });
}

void main() {
  testWidgets('Шарҳҳо: ҷавоб (@ном) зери шарҳ меояд, «Author» ва кушодан/пӯшидан', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: CommentsSheet(
          postId: 1,
          userName: 'shop',
          createViewModel: () => PostDetailsViewModel(1, service: _Service()),
        ),
      ),
    ));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    // Ҷавоб ҳоло пинҳон, тугмаи «View all replies (1)» ҳаст.
    expect(find.text('Price?'), findsOneWidget);
    expect(find.text('@tasker Hello!'), findsNothing);
    expect(find.text('View all replies (1)'), findsOneWidget);

    await tester.tap(find.text('View all replies (1)'));
    await tester.pump();
    expect(find.text('@tasker Hello!'), findsOneWidget);
    expect(find.text('• Author'), findsOneWidget);
    expect(find.text('Hide replies'), findsOneWidget);

    await tester.tap(find.text('Hide replies'));
    await tester.pump();
    expect(find.text('@tasker Hello!'), findsNothing);
  });

  testWidgets('Ҷавоб ба ҷавоб — бевосита зери ҳамон ҷавоб; «@ da» ҷавоб нест', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: CommentsSheet(
          postId: 1,
          userName: 'shop',
          createViewModel: () => PostDetailsViewModel(1, service: _Nested()),
        ),
      ),
    ));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // 3 ҷавоб дар як риштаи «tasker»: shop → cat → tasker.
    expect(find.text('View all replies (3)'), findsOneWidget);
    await tester.tap(find.text('View all replies (3)'));
    await tester.pump();

    double y(String t) => tester.getTopLeft(find.text(t)).dy;
    expect(y('@tasker Hello'), lessThan(y('@shop thanks')));
    expect(y('@shop thanks'), lessThan(y('@cat ok')));

    // «@ da» ва шарҳи бе ном — шарҳҳои оддӣ (асосӣ), на ҷавоб.
    expect(find.text('@ da'), findsOneWidget);
    expect(find.text('first'), findsOneWidget);
    expect(find.text('View all replies (1)'), findsNothing);
  });
}
