import 'package:flutter_test/flutter_test.dart';
import 'package:team3/pages/chat/models/reel_details.dart';

ReelComment _c(int id, String user, String text) => ReelComment(
  id: id,
  userId: 'u$user',
  userName: user,
  userImage: '',
  text: text,
  date: DateTime(2026, 1, 1, 0, id),
);

void main() {
  test('«@name …» ба шохаи шарҳи name меравад', () {
    final t = CommentThread.build([
      _c(1, 'ali', 'салом'),
      _c(2, 'vali', 'зӯр'),
      _c(3, 'vali', '@ali раҳмат'),
      _c(4, 'ali', '@vali хуш'),
      _c(5, 'sino', '@nobody ?'),
    ]);
    expect(t.map((x) => x.root.id), [1, 2, 5]);
    // ali ба vali ҷавоб дод → ба шохаи охирини vali (ҷавоби 3 дар шохаи 1).
    expect(t[0].replies.map((r) => r.id), [3, 4]);
    expect(t[1].replies, isEmpty);
  });

  test('replyToName', () {
    expect(_c(1, 'a', '@nnn зӯр').replyToName, 'nnn');
    expect(_c(1, 'a', 'бе ном').replyToName, isNull);
  });
}
