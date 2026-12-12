import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/widgets/message_bubble.dart';

void main() {
  Future<(List<String>, List<MessageAction>)> pump(
    WidgetTester tester, {
    required bool mine,
  }) async {
    final reacts = <String>[];
    final actions = <MessageAction>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: MessageBubble(
              message: ChatMessage(
                messageId: 1,
                chatId: 1,
                userId: mine ? 'me' : 'other',
                userName: 'x',
                userImage: '',
                text: 'Салом',
                file: null,
                date: DateTime(2026),
              ),
              mine: mine,
              myId: 'me',
              onAction: actions.add,
              onReact: reacts.add,
            ),
          ),
        ),
      ),
    );
    return (reacts, actions);
  }

  testWidgets('як зарба ба паём: emoji болояш, ❤️ фиристода мешавад', (
    tester,
  ) async {
    final (reacts, _) = await pump(tester, mine: false);
    await tester.tap(find.text('Салом'));
    // Интизори ду зарба тамом шавад.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('😂'), findsOneWidget);
    expect(find.text('Reply'), findsOneWidget);
    // Emoji болои паём аст.
    expect(
      tester.getCenter(find.text('😂')).dy,
      lessThan(tester.getTopLeft(find.text('Салом')).dy),
    );
    await tester.tap(find.text('❤️'));
    await tester.pumpAndSettle();
    expect(reacts, ['❤️']);
  });

  testWidgets('паёми худам: «Бекор кардани фиристодан» дар меню', (
    tester,
  ) async {
    final (_, actions) = await pump(tester, mine: true);
    await tester.longPress(find.text('Салом'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unsend'));
    await tester.pumpAndSettle();
    expect(actions, [MessageAction.unsend]);
  });

  test('заметка бо фосила ё 📝️ ҳам пинҳон аст, на код', () {
    ChatMessage msg(String text) => ChatMessage(
      messageId: 1,
      chatId: 1,
      userId: 'u',
      userName: 'u',
      userImage: '',
      text: text,
      file: null,
      date: DateTime(2026),
    );
    const json = '{"text":"Салом 😊"}';
    for (final raw in ['📝note:$json', ' 📝note:$json', '📝️note:$json']) {
      final m = msg(raw);
      expect(m.isNote, isTrue, reason: raw);
      expect(m.isSignal, isTrue);
      expect(m.notePayload, json);
    }
    expect(msg('Салом').isNote, isFalse);
  });
}
