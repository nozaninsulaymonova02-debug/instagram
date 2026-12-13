// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ҲАМАИ даъватҳои backend барои чат дар ҳамин ҷо.
// Саҳифаҳо API-ро бевосита даъват намекунанд — танҳо ChatService.
// Қисмҳо: мубодила (пост/reels) → файлҳо → чатҳо ва паёмҳо → корбарон ва обунаҳо.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
import 'package:dio/dio.dart';

import 'package:team3/pages/chat/services/api_client.dart';
import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/pages/chat/services/api_response.dart';
import 'package:team3/pages/chat/services/chat_api.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/models/reel_details.dart';
import 'package:team3/pages/chat/models/shared_content.dart';
import 'package:team3/pages/chat/models/story_item.dart';
import 'package:team3/shared/i18n/app_language.dart';

class ChatService {
  final _api = ApiClient.instance;

  // Кэш барои пост/ҳикояҳо, то ҳар бор аз нав бор нашаванд.
  // null = нест шудааст / дастрас нест.
  static final Map<String, SharedContent?> _sharedCache = {};

  // ▶ ПОСТ/REELS/ҲИКОЯИ МУБОДИЛАШУДА: аз сервер мегирад (бо кэш). null = нест шудааст.
  /// Пост / reels / ҳикояи мубодилашуда. null — агар нест шуда бошад.
  Future<SharedContent?> getShared(SharedRef ref) async {
    final key = '${ref.type.name}:${ref.id}';
    if (_sharedCache.containsKey(key)) return _sharedCache[key];
    SharedContent? result;
    if (ref.type == SharedType.story) {
      final res = await _api.get<dynamic>(
        ChatShareApi.storyById,
        query: {'id': ref.id},
      );
      if (res.isSuccess && res.data is Map) {
        result = SharedContent.fromStory(
          (res.data as Map).cast<String, dynamic>(),
        );
      }
    } else {
      final res = await _api.get<dynamic>(
        ChatShareApi.postById,
        query: {'id': ref.id},
      );
      if (res.isSuccess && res.data is Map) {
        result = SharedContent.fromPost(
          (res.data as Map).cast<String, dynamic>(),
        );
      }
    }
    if (result != null && result.file.isEmpty) result = null;
    _sharedCache[key] = result;
    return result;
  }

  // ---------------- REELS-и калон дар чат ----------------
  // (Endpoint-ҳои Post: дар ин ҷо танҳо барои плеери reels дар чат.)

  // ▶ МАЪЛУМОТИ ПУРРАИ ПОСТ: лайк, шарҳҳо, сабт.
  Future<ReelDetails?> getReelDetails(int postId) async {
    final res = await _api.get<dynamic>(
      ChatShareApi.postById,
      query: {'id': postId},
    );
    if (!res.isSuccess || res.data is! Map) return null;
    return ReelDetails.fromJson(
      (res.data as Map).cast<String, dynamic>(),
      postId,
    );
  }

  // ▶ ЛАЙК / БЕКОР КАРДАНИ ЛАЙК (сервер худаш иваз мекунад).
  Future<ApiResponse<dynamic>> likePost(int postId) =>
      _api.post<dynamic>('/Post/like-post', query: {'postId': postId});

  // ▶ САБТ КАРДАН (bookmark).
  Future<ApiResponse<dynamic>> favoritePost(int postId) =>
      _api.post<dynamic>('/Post/add-post-favorite', body: {'postId': postId});

  // ▶ ДИДАНИ ПОСТ (+1 тамошо).
  Future<ApiResponse<dynamic>> viewPost(int postId) =>
      _api.post<dynamic>('/Post/view-post', query: {'postId': postId});

  // ▶ ШАРҲИ НАВ.
  Future<ApiResponse<dynamic>> addComment(int postId, String text) =>
      _api.post<dynamic>(
        '/Post/add-comment',
        body: {'comment': text, 'postId': postId},
      );

  // ▶ НОМ ВА АКСИ КОРБАР аз рӯи id (сервер дар шарҳҳо userName = null медиҳад).
  static final Map<String, ({String name, String image})> _briefCache = {};

  Future<({String name, String image})?> getUserBrief(String userId) async {
    if (userId.isEmpty) return null;
    final hit = _briefCache[userId];
    if (hit != null) return hit;
    final res = await _api.get<dynamic>(
      '/UserProfile/get-user-profile-by-id',
      query: {'id': userId},
    );
    if (!res.isSuccess || res.data is! Map) return null;
    final d = res.data as Map;
    final brief = (
      name: (d['userName'] ?? '').toString(),
      image: (d['image'] ?? '').toString(),
    );
    if (brief.name.isNotEmpty) _briefCache[userId] = brief;
    return brief;
  }

  // ▶ НЕСТ КАРДАНИ ШАРҲ.
  Future<ApiResponse<dynamic>> deleteComment(int commentId) => _api
      .delete<dynamic>('/Post/delete-comment', query: {'commentId': commentId});

  // ▶ Пост/reels/ҳикояро ба чат мефиристад (тугмаи ✈).
  /// Пост / reels / ҳикояро ба чат мефиристад.
  Future<ApiResponse<int>> sendShare(
    int chatId,
    SharedRef ref, [
    String text = '',
  ]) => sendMessage(chatId, text: ChatMessage.encodeShare(ref, text));

  // ▶ Постҳои сабтшуда (⊕ → Сабтшудаҳо).
  /// Постҳои сабтшуда (барои ⊕ → Сабтшудаҳо).
  Future<ApiResponse<List<dynamic>>> getFavorites({int page = 1}) => _api.get(
    ChatShareApi.favorites,
    query: {'PageNumber': page, 'PageSize': 30},
    parse: (d) => d as List,
  );

  // ▶ Обуна шудан ба корбар.
  Future<ApiResponse<dynamic>> follow(String userId) =>
      _api.post(ChatShareApi.follow, query: {'followingUserId': userId});

  // ▶ Бекор кардани обуна.
  Future<ApiResponse<dynamic>> unfollow(String userId) =>
      _api.delete(ChatShareApi.unfollow, query: {'followingUserId': userId});

  // ▶ Оё ман ба ин корбар обуна ҳастам? (барои тугмаи «Обуна шудан» дар reels)
  Future<bool> isFollowing(String userId) async {
    final res = await _api.get<dynamic>(
      '/UserProfile/get-is-follow-user-profile-by-id',
      query: {'followingUserId': userId},
    );
    final d = res.data;
    if (d is bool) return d;
    if (d is Map) return d['isSubscriber'] == true || d['isFollow'] == true;
    return '$d'.toLowerCase() == 'true';
  }

  // ▶ REPOST: reels/постро ба ҳикояи худ (/Story/AddStories?PostId=…).
  //   Сервер расм талаб мекунад — файли худи пост фиристода мешавад.
  Future<ApiResponse<dynamic>> repostToStory(int postId, String file) async {
    final bytes = await _fileBytes(ApiEndpoints.file(file));
    return _api.postForm<dynamic>(
      '/Story/AddStories?PostId=$postId',
      FormData.fromMap({
        if (bytes != null)
          'Image': MultipartFile.fromBytes(bytes, filename: file),
      }),
    );
  }

  // Файли сервер → байтҳо (бо ҳамон Dio, бе токен лозим нест).
  Future<List<int>?> _fileBytes(String url) async {
    try {
      final r = await Dio().get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      return r.data;
    } catch (_) {
      return null;
    }
  }

  // ▶ Рӯйхати корбарон (барои тавсияҳо).
  /// Ҳамаи корбарон (барои тавсияҳо).
  Future<ApiResponse<List<ChatUser>>> getUsersPage({int page = 1}) => _api.get(
    ChatUsersApi.users,
    query: {'PageNumber': page, 'PageSize': 30},
    parse: (d) => (d as List)
        .map((e) => ChatUser.fromUserSearch(e as Map<String, dynamic>))
        .toList(),
  );

  // ▶ Фиристодани файл (сурат, овоз, видео, расм).
  /// Файл аз bytes (сурат, овоз, видео). Барои web ва телефон якхела кор мекунад.
  Future<ApiResponse<int>> sendFileBytes(
    int chatId,
    List<int> bytes,
    String fileName, {
    String? text,
  }) => sendMessage(
    chatId,
    text: text,
    file: MultipartFile.fromBytes(bytes, filename: fileName),
  );

  // ▶ Файлро аз сервер мегирад (барои "Фиристодан ба чати дигар").
  /// Файли паёмро боргирӣ мекунад (барои "Фиристодан ба дигар чат").
  /// Агар файл нест шуда бошад (404) — null.
  Future<List<int>?> downloadFile(String fileName) async {
    try {
      final res = await _api.dio.get<List<int>>(
        ApiEndpoints.file(fileName),
        options: Options(responseType: ResponseType.bytes),
      );
      return res.statusCode == 200 ? res.data : null;
    } catch (_) {
      return null;
    }
  }

  // ▶ ФИРИСТОДАН БА ЧАТИ ДИГАР (forward).
  /// Паёмро ба чати дигар мефиристад (матн ва/ё файл).
  /// Бо аломати "⏩fwd" — болои ҳубоб "Паёми фиристодашуда" навишта мешавад.
  /// [bytes] — файли аллакай боргиришуда (барои фиристодан ба чанд чат).
  Future<ApiResponse<int>> forward(
    ChatMessage m,
    int toChatId, {
    List<int>? bytes,
  }) async {
    final text = ChatMessage.encodeForward(m.body);
    if (!m.hasFile) return sendMessage(toChatId, text: text);
    final data = bytes ?? await downloadFile(m.file!);
    if (data == null) {
      return ApiResponse.failure(
        tr('File is no longer available', 'Файл больше недоступен'),
        404,
      );
    }
    return sendFileBytes(toChatId, data, m.file!, text: text);
  }

  // ▶ FORWARD БА ЧАНД ЧАТ: файл як бор боргирӣ мешавад. → шумораи муваффақ.
  Future<int> forwardMany(ChatMessage m, List<int> chatIds) async {
    List<int>? bytes;
    if (m.hasFile) {
      bytes = await downloadFile(m.file!);
      if (bytes == null) return 0;
    }
    var ok = 0;
    for (final id in chatIds) {
      if ((await forward(m, id, bytes: bytes)).isSuccess) ok++;
    }
    return ok;
  }

  // ▶ РӮЙХАТИ ЧАТҲО (/Chat/get-chats).
  Future<ApiResponse<List<ChatItem>>> getChats(String myId) => _api.get(
    ChatApi.chats,
    parse: (d) => (d as List)
        .map((e) => ChatItem.fromJson(e as Map<String, dynamic>, myId))
        .toList(),
  );

  // ▶ ПАЁМҲОИ ЯК ЧАТ (нав → кӯҳна).
  /// Паёмҳо — аз нав ба кӯҳна (newest first).
  Future<ApiResponse<List<ChatMessage>>> getMessages(int chatId) => _api.get(
    ChatApi.chatById,
    query: {'chatId': chatId},
    parse: (d) {
      final list = (d as List)
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .toList();
      list.sort((a, b) => b.messageId.compareTo(a.messageId));
      return list;
    },
  );

  // ▶ ЧАТИ НАВ (агар бошад — ID-и мавҷуда).
  /// Чат месозад ё ID-и чати мавҷударо бармегардонад.
  Future<ApiResponse<int>> createChat(String receiverUserId) => _api.post(
    ChatApi.createChat,
    query: {'receiverUserId': receiverUserId},
    parse: (d) => d as int,
  );

  // ▶ ФИРИСТОДАНИ ПАЁМ (матн ва/ё файл).
  Future<ApiResponse<int>> sendMessage(
    int chatId, {
    String? text,
    MultipartFile? file,
  }) => _api.putForm(
    ChatApi.sendMessage,
    FormData.fromMap({
      'ChatId': chatId,
      if (text != null && text.isNotEmpty) 'MessageText': text,
      'File': ?file,
    }),
    parse: (d) => d as int,
  );

  // ▶ Нест кардани паём (unsend).
  Future<ApiResponse<dynamic>> deleteMessage(int messageId) =>
      _api.delete(ChatApi.deleteMessage, query: {'massageId': messageId});

  // ▶ Нест кардани чат.
  Future<ApiResponse<dynamic>> deleteChat(int chatId) =>
      _api.delete(ChatApi.deleteChat, query: {'chatId': chatId});

  // ▶ Обунаҳои ман (ман ба онҳо обуна).
  /// Обунаҳои ман (барои "Паёми нав" бе ҷустуҷӯ).
  Future<ApiResponse<List<ChatUser>>> getSubscriptions(String myId) => _api.get(
    ChatUsersApi.subscriptions,
    query: {'UserId': myId},
    parse: (d) => (d as List)
        .map((e) => ChatUser.fromSubscription(e as Map<String, dynamic>))
        .toList(),
  );

  // ▶ Обуначиёни ман (онҳо ба ман обуна).
  /// Обуначиёни ман.
  Future<ApiResponse<List<ChatUser>>> getSubscribers(String myId) => _api.get(
    ChatFollowApi.subscribers,
    query: {'UserId': myId},
    parse: (d) => (d as List)
        .map((e) => ChatUser.fromSubscription(e as Map<String, dynamic>))
        .toList(),
  );

  // ▶ ДӮСТОН = обунаи мутақобил.
  /// Дӯстон = обуначиёни мутақобил (ман ба ӯ ва ӯ ба ман обуна).
  Future<List<ChatUser>> getFriends(String myId) async {
    final results = await Future.wait([
      getSubscriptions(myId),
      getSubscribers(myId),
    ]);
    final following = results[0].data ?? [];
    final followerIds = (results[1].data ?? []).map((u) => u.id).toSet();
    return following.where((u) => followerIds.contains(u.id)).toList();
  }

  // ▶ Ҷустуҷӯи корбар аз рӯи логин.
  /// Ҷустуҷӯи ҳар корбар аз рӯи логин.
  Future<ApiResponse<List<ChatUser>>> searchUsers(String query) => _api.get(
    ChatUsersApi.users,
    query: {'UserName': query, 'PageNumber': 1, 'PageSize': 30},
    parse: (d) => (d as List)
        .map((e) => ChatUser.fromUserSearch(e as Map<String, dynamic>))
        .toList(),
  );

  // ▶ СТОРИСҲОИ ФАЪОЛ (24 соат), гурӯҳбандӣ аз рӯи userId.
  Future<Map<String, List<StoryItem>>> getActiveStories() async {
    final res = await _api.get<dynamic>(ChatStoryApi.stories);
    final map = <String, List<StoryItem>>{};
    if (!res.isSuccess) return map;
    for (final st in StoryItem.parseStories(res.data)) {
      if (st.isActive) (map[st.userId] ??= []).add(st);
    }
    for (final l in map.values) {
      l.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }
    return map;
  }

  // ▶ "Дидам" — ба backend (муаллифи сторис шумораи дидаҳоро мебинад).
  Future<ApiResponse<dynamic>> addStoryView(int storyId) =>
      _api.post(ChatStoryApi.addView, query: {'StoryId': storyId});
}
