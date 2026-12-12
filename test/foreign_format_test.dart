import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:team3/pages/chat/models/chat_models.dart';

ChatMessage _m(String text) => ChatMessage.fromJson({
  'messageId': 7,
  'chatId': 1,
  'userId': 'u',
  'userName': 'ibrohim',
  'userImage': '',
  'messageText': text,
  'file': null,
  'sendMassageDate': '2026-12-11T10:00:00Z',
});

void main() {
  test('[[note]] → заметка, дар чат пинҳон', () {
    final m = _m('[[note]]{"t":"aaa"}');
    expect(m.isNote, isTrue);
    expect(m.isSignal, isTrue);
    expect(jsonDecode(m.notePayload)['text'], 'aaa');
  });

  test('[[call]] offer → занги даромадаи мо', () {
    final m = _m('[[call]]{"t":"offer","id":"123","v":true,"sdp":"v=0\\r\\n"}');
    expect(m.isCall, isTrue);
    expect(m.callId, '123');
    expect(m.callKind, 'offer');
    expect(m.callLogVideo, isTrue);
    expect(jsonDecode(m.callPayload)['type'], 'offer');
    expect(m.isSignal, isTrue); // дар чат нишон дода намешавад
  });

  test('[[call]] end / номаълум — пинҳон', () {
    expect(_m('[[call]]{"t":"end","id":"123"}').callKind, 'end');
    expect(_m('[[call]]{"t":"ice","id":"123"}').isSignal, isTrue);
    expect(_m('[[xyz]]{}').isSignal, isTrue);
  });

  test('сигнали мо → [[call]] ва бозгашт', () {
    final ours =
        '${ChatMessage.callMark}abc:answer\n${jsonEncode({'sdp': 'S', 'type': 'answer'})}';
    final wire = ChatMessage.toForeignCall(ours)!;
    expect(wire.startsWith('[[call]]'), isTrue);
    final back = _m(wire);
    expect(back.callId, 'abc');
    expect(back.callKind, 'answer');
    expect(jsonDecode(back.callPayload)['sdp'], 'S');
    // fx танҳо барои мо — тарҷума намешавад.
    expect(ChatMessage.toForeignCall('${ChatMessage.callMark}abc:fx:bw'), isNull);
  });

  test('сатри таърихи занг', () {
    final m = _m(ChatMessage.encodeCallLog(video: false, seconds: 75));
    expect(m.isCallLog, isTrue);
    expect(m.callLogSeconds, 75);
  });
}
