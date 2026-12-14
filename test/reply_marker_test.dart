import 'package:flutter_test/flutter_test.dart';
import 'package:team3/shared/helpers/reply_marker.dart';

void main() {
  test('marker round-trip keeps text and parent id', () {
    final raw = ReplyMarker.attach('@ali salom', 1234);
    expect(ReplyMarker.parentOf(raw), 1234);
    expect(ReplyMarker.strip(raw), '@ali salom');
  });

  test('text without marker has no parent', () {
    expect(ReplyMarker.parentOf('@ali salom'), isNull);
    expect(ReplyMarker.strip('hello'), 'hello');
  });

  test('nameless comment: marker goes first and is invisible', () {
    final raw = ReplyMarker.attach('salom', 55);
    expect(ReplyMarker.parentOf(raw), 55);
    expect(ReplyMarker.strip(raw), 'salom');
  });
}
