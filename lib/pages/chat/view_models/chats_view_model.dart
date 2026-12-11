// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: МАНТИҚИ РӮЙХАТИ ЧАТҲО.
// chats — нав → кӯҳна бо филтри ҷустуҷӯ; load/refresh (ҳар 15 сония);
// deleteChat; searchUsers + openChatWith — барои «Паёми нав».
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'dart:async';

import 'package:team3/pages/chat/models/chat_model.dart';
import 'package:team3/pages/chat/models/chat_user_model.dart';
import 'package:team3/pages/chat/services/chat_service.dart';
import 'package:team3/shared/api/api_exception.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Рӯйхати чатҳо: охирин паём, ҷустуҷӯ, чати нав, нест кардан.
/// Ҳар 15 сония бе loader навсозӣ мешавад.
class ChatsViewModel extends BaseViewModel {
  ChatsViewModel({ChatService? service}) : _service = service ?? ChatService();

  final ChatService _service;
  Timer? _timer;

  List<ChatModel> _chats = [];
  String query = '';

  // ----- «Паёми нав» -----
  List<ChatUserModel> users = [];
  bool searchingUsers = false;
  Timer? _debounce;

  String get myId => TokenStorage.userId;

  /// Чатҳо: аз нав ба кӯҳна (аз рӯи охирин паём), бо филтри ҷустуҷӯ.
  // ▶ РӮЙХАТ: нав → кӯҳна + филтри ҷустуҷӯ.
  List<ChatModel> get chats {
    final list = [..._chats]
      ..sort(
        (a, b) => (b.lastMessage?.id ?? 0).compareTo(a.lastMessage?.id ?? 0),
      );
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return list;
    return list.where((c) => c.userName.toLowerCase().contains(q)).toList();
  }

  // ▶ БОРИ АВВАЛ: чатҳо + таймери 15 сония.
  Future<void> load() async {
    await run(_fetch);
    _timer ??= Timer.periodic(const Duration(seconds: 15), (_) => refresh());
  }

  /// Навсозии ором (бе loader ва бе нишон додани хато).
  // ▶ НАВСОЗИИ ОРОМ (бе loader).
  Future<void> refresh() async {
    try {
      await _fetch();
      update();
    } on ApiException {
      // Дафъаи дигар боз кӯшиш мекунем.
    }
  }

  // ▶ Чатҳо + охирин паёми ҳар чат.
  Future<void> _fetch() async {
    final list = await _service.getChats();
    // get-chats охирин паёмро намедиҳад — барои ҳар чат алоҳида мегирем.
    await Future.wait(
      list.map((c) async {
        try {
          final messages = await _service.getMessages(c.chatId);
          c.lastMessage = messages.isEmpty ? null : messages.last;
        } on ApiException {
          c.lastMessage = null;
        }
      }),
    );
    _chats = list;
  }

  // ▶ Ҷустуҷӯ дар рӯйхат.
  void setQuery(String value) {
    query = value;
    update();
  }

  // ▶ НЕСТ КАРДАНИ ЧАТ.
  Future<void> deleteChat(int chatId) async {
    if (await run(() => _service.deleteChat(chatId))) {
      _chats.removeWhere((c) => c.chatId == chatId);
      update();
    }
  }

  /// Ҷустуҷӯи корбар (бо таъхири 400 мс, то ҳар ҳарф дархост нафиристад).
  // ▶ ҶУСТУҶӮИ КОРБАР барои «Паёми нав».
  void searchUsers(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      searchingUsers = true;
      update();
      try {
        users = await _service.searchUsers(text.trim());
      } on ApiException {
        users = [];
      }
      searchingUsers = false;
      update();
    });
  }

  /// Чат бо корбар месозад (ё мавҷударо медиҳад) ва chatId бармегардонад.
  // ▶ ЧАТ БО КОРБАР: месозад ё мавҷударо медиҳад.
  Future<int?> openChatWith(ChatUserModel user) async {
    var chatId = 0;
    final ok = await run(() async {
      chatId = await _service.createChat(user.id);
    });
    if (!ok || chatId == 0) return null;
    unawaited(refresh());
    return chatId;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _debounce?.cancel();
    super.dispose();
  }
}
