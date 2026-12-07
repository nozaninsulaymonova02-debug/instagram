import 'package:team3/pages/chat/models/message_model.dart';
import 'package:team3/shared/helpers/json_reader.dart';

/// Як сатр дар рӯйхати чатҳо (`/Chat/get-chats`).
class ChatModel {
  ChatModel({
    required this.chatId,
    required this.userId,
    required this.userName,
    required this.userImage,
    this.lastMessage,
  });

  final int chatId;

  /// Ҳамсуҳбат (на ман).
  final String userId;
  final String userName;
  final String userImage;

  /// `get-chats` охирин паёмро намедиҳад — ViewModel онро алоҳида мегирад.
  MessageModel? lastMessage;

  /// Сервер ҳам sender ва ҳам receiver-ро медиҳад; ҳамонеро мегирем, ки ман нестам.
  factory ChatModel.fromJson(Map<String, dynamic> json, String myUserId) {
    final iAmSender = JsonReader.string(json, const ['sendUserId']) == myUserId;
    final side = iAmSender ? 'receive' : 'send';
    return ChatModel(
      chatId: JsonReader.integer(json, const ['chatId', 'id']),
      userId: JsonReader.string(json, ['${side}UserId', 'userId']),
      userName: JsonReader.string(json, ['${side}UserName', 'userName']),
      userImage: JsonReader.string(json, ['${side}UserImage', 'userImage']),
    );
  }
}
