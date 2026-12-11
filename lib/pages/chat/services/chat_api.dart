// Соҳиб: Sino. Дигарон ин файлро тағйир намедиҳанд.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ҳамаи суроғаҳои (endpoint) Swagger, ки чат истифода мебарад.
// ChatApi — чат/паём; ChatUsersApi — корбарон/обунаҳо;
// ChatFollowApi — обуначиён; ChatShareApi — пост/ҳикоя/сабтшуда/обуна шудан.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Endpoint-ҳои Chat аз Swagger. Методҳоро дар chat_service.dart нависед.

// ▶ ЧАТ ВА ПАЁМҲО: рӯйхат, паёмҳо, сохтан, фиристодан, нест кардан.
class ChatApi {
  /// GET /Chat/get-chats
  /// Рӯйхати чатҳо
  static const String chats = '/Chat/get-chats';

  /// GET /Chat/get-chat-by-id  —  chatId
  /// Паёмҳои як чат
  static const String chatById = '/Chat/get-chat-by-id';

  /// POST /Chat/create-chat  —  receiverUserId
  /// Чати нав
  static const String createChat = '/Chat/create-chat';

  /// PUT /Chat/send-message  —  ChatId, MessageText, File
  /// Фиристодани паём (multipart)
  static const String sendMessage = '/Chat/send-message';

  /// DELETE /Chat/delete-message  —  massageId
  /// Нест кардани паём (дар API "massageId" навишта шудааст)
  static const String deleteMessage = '/Chat/delete-message';

  /// DELETE /Chat/delete-chat  —  chatId
  /// Нест кардани чат
  static const String deleteChat = '/Chat/delete-chat';
}

// ▶ КОРБАРОН: обунаҳои ман ва ҷустуҷӯи корбарон.
/// Барои "Паёми нав": обунаҳо ва ҷустуҷӯи корбарон.
/// (Ин endpoint-ҳо аз они Rajabali/Abubakr ҳастанд, мо танҳо мехонем.)
class ChatUsersApi {
  /// GET ?UserId= → [{ id, userShortInfo: { userId, userName, userPhoto, fullname } }]
  static const String subscriptions =
      '/FollowingRelationShip/get-subscriptions';

  /// GET ?UserName=&PageNumber=&PageSize= → [{ id, avatar, fullName, userName }]
  static const String users = '/User/get-users';
}

// ▶ ОБУНАЧИЁН (касоне, ки ба ман обуна шудаанд).
/// Обуначиён (барои "дӯстон" = обуначиёни мутақобил).
class ChatFollowApi {
  /// GET ?UserId= → [{ id, userShortInfo: { userId, userName, userPhoto, fullname } }]
  static const String subscribers = '/FollowingRelationShip/get-subscribers';
}

// ▶ МУБОДИЛА: пост/ҳикоя аз рӯи ID, сабтшудаҳо, обуна/бекор.
/// Барои нишон додани пост / reels / ҳикояе, ки ба чат фиристода шудааст.
/// (Endpoint-ҳои Nozanin/Abubakr — мо танҳо мехонем.)
class ChatShareApi {
  /// GET ?id= → { postId, userName, userImage, images: [..] , title, content }
  /// Агар пост нест бошад: data = null.
  static const String postById = '/Post/get-post-by-id';

  /// GET ?id= → ҳикоя ё errors: ["Story not found"]
  static const String storyById = '/Story/GetStoryById';

  /// GET ?PageNumber=&PageSize= → постҳои сабтшуда
  static const String favorites = '/UserProfile/get-post-favorites';

  /// POST ?followingUserId= / DELETE ?followingUserId=
  static const String follow =
      '/FollowingRelationShip/add-following-relation-ship';
  static const String unfollow =
      '/FollowingRelationShip/delete-following-relation-ship';
}

// ▶ СТОРИСҲО: барои ҳалқаи сторис дар аватарҳои чат (endpoint-ҳои Nozanin — мо танҳо мехонем).
class ChatStoryApi {
  /// GET → сторисҳои ҳама (24 соат).
  static const String stories = '/Story/get-stories';

  /// POST ?StoryId= → "дидам" (backend).
  static const String addView = '/Story/add-story-view';
}
