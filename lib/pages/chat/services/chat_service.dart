// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ҲАМАИ ДАРХОСТҲОИ ЧАТ БА СЕРВЕР.
// getChats, getMessages, createChat, sendMessage (матн/файл),
// deleteMessage («massageId»!), deleteChat, searchUsers.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:team3/pages/chat/models/chat_model.dart';
import 'package:team3/pages/chat/models/chat_user_model.dart';
import 'package:team3/pages/chat/models/message_model.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/helpers/json_reader.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Ҳамаи endpoint-ҳои Chat + ҷустуҷӯи корбар барои чати нав.
class ChatService {
  final ApiClient _api = ApiClient.instance;

  /// GET /Chat/get-chats
  Future<List<ChatModel>> getChats() async {
    final data = await _api.get('/Chat/get-chats');
    final me = TokenStorage.userId;
    return JsonReader.list(data).map((j) => ChatModel.fromJson(j, me)).toList();
  }

  /// GET /Chat/get-chat-by-id?chatId= — паёмҳои чат (кӯҳна → нав).
  Future<List<MessageModel>> getMessages(int chatId) async {
    final data = await _api.get(
      '/Chat/get-chat-by-id',
      query: {'chatId': chatId},
    );
    return JsonReader.list(data).map(MessageModel.fromJson).toList()
      ..sort((a, b) => a.id.compareTo(b.id));
  }

  /// POST /Chat/create-chat?receiverUserId= — `data` = chatId.
  /// Агар чат бо ин корбар аллакай бошад, сервер ҳамон chatId-ро медиҳад.
  Future<int> createChat(String receiverUserId) async {
    final data = await _api.post(
      '/Chat/create-chat',
      query: {'receiverUserId': receiverUserId},
    );
    return data is int ? data : int.tryParse('$data') ?? 0;
  }

  /// PUT /Chat/send-message — form-data: ChatId (ҳатмӣ), MessageText, File.
  Future<void> sendMessage(int chatId, {String? text, ApiFile? file}) =>
      _api.multipart(
        'PUT',
        '/Chat/send-message',
        fields: {'ChatId': chatId, 'MessageText': text},
        files: [?file],
      );

  /// DELETE /Chat/delete-message?massageId= — дар Swagger «massage» (хатои имлоӣ) — айнан ҳамин хел нависед!
  Future<void> deleteMessage(int messageId) =>
      _api.delete('/Chat/delete-message', query: {'massageId': messageId});

  /// DELETE /Chat/delete-chat?chatId=
  Future<void> deleteChat(int chatId) =>
      _api.delete('/Chat/delete-chat', query: {'chatId': chatId});

  /// GET /User/get-users?UserName= — барои оғози чати нав.
  Future<List<ChatUserModel>> searchUsers(String userName) async {
    final data = await _api.get(
      '/User/get-users',
      query: {'UserName': userName, 'PageSize': 20},
    );
    final me = TokenStorage.userId;
    return JsonReader.list(data)
        .map(ChatUserModel.fromJson)
        .where((u) => u.id != me)
        .toList();
  }
}
