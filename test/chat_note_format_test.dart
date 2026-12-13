import 'package:flutter_test/flutter_test.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/models/note_data.dart';

ChatMessage _msg(String text) => ChatMessage(
  messageId: 1,
  chatId: 1,
  userId: 'friend',
  userName: 'friend',
  userImage: '',
  text: text,
  file: null,
  date: DateTime.now(),
);

void main() {
  test('Заметкаи барномаи дигар [[note]]{"t":...} заметка аст, на матн', () {
    final m = _msg('[[note]]{"t":"aaa"}');
    expect(m.isNote, isTrue);
    expect(m.isSignal, isTrue); // дар чат ҳамчун ҳубоб нишон дода намешавад
    final n = NoteData.fromJson(m.notePayload)!;
    expect(n.text, 'aaa');
    expect(n.isEmpty, isFalse);
    expect(n.isExpired, isFalse);
  });

  test('Заметкаи худи мо 📝note: ҳамчунон кор мекунад', () {
    final m = _msg('📝note:{"text":"salom","color":1}');
    expect(m.isNote, isTrue);
    expect(NoteData.fromJson(m.notePayload)!.text, 'salom');
  });

  test('Паёми оддӣ заметка нест', () {
    expect(_msg('салом').isNote, isFalse);
  });
}
