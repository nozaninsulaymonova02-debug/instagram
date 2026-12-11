// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: МАНТИҚИ ЯК ЧАТ.
// messages (бе реаксияҳо), partner — ҳамсуҳбат; refresh ҳар 5 сония;
// sendText, sendImage, react (гузоштан/иваз/бекор), unsend (бекор кардани паём).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'dart:async';

import 'package:team3/pages/chat/models/chat_model.dart';
import 'package:team3/pages/chat/models/message_model.dart';
import 'package:team3/pages/chat/services/chat_service.dart';
import 'package:team3/shared/api/api_exception.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Як чат: паёмҳо, фиристодани матн/сурат, реаксия, бекор кардани паём.
/// Ҳар 5 сония паёмҳои нав бе loader гирифта мешаванд.
class ChatRoomViewModel extends BaseViewModel {
  ChatRoomViewModel(this.chatId, {ChatService? service})
    : _service = service ?? ChatService();

  final int chatId;
  final ChatService _service;
  Timer? _timer;

  /// Ҳамсуҳбат (аз `get-chats`, чунки route танҳо chatId медиҳад).
  ChatModel? partner;

  /// Ҳамаи паёмҳо аз сервер (бо реаксияҳо).
  List<MessageModel> _all = [];

  /// Паём ҳоло фиристода мешавад.
  bool sending = false;

  /// Хатои фиристодан (loader-и пурраро нишон намедиҳем).
  String? sendError;

  String get myId => TokenStorage.userId;

  bool isMine(MessageModel m) => m.userId == myId;

  /// Паёмҳое, ки ҳамчун ҳубоб нишон дода мешаванд (кӯҳна → нав).
  // ▶ ПАЁМҲОИ НАМОЁН (бе реаксияҳо).
  List<MessageModel> get messages => _all.where((m) => !m.isReaction).toList();

  /// Реаксияҳо ба паём: userId → (emoji, id-и паёми реаксия).
  // ▶ РЕАКСИЯҲО ба як паём.
  Map<String, (String, int)> reactionsOn(int messageId) {
    final out = <String, (String, int)>{};
    for (final m in _all) {
      if (m.reactionTarget == messageId && m.reactionEmoji.isNotEmpty) {
        out[m.userId] = (m.reactionEmoji, m.id);
      }
    }
    return out;
  }

  // ▶ БОРИ АВВАЛ: паёмҳо + ҳамсуҳбат + таймери 5 сония.
  Future<void> load() async {
    await run(() async {
      _all = await _service.getMessages(chatId);
      await _loadPartner();
    });
    _timer ??= Timer.periodic(const Duration(seconds: 5), (_) => refresh());
  }

  // ▶ Ҳамсуҳбатро аз get-chats меёбад.
  Future<void> _loadPartner() async {
    if (partner != null) return;
    try {
      final chats = await _service.getChats();
      for (final c in chats) {
        if (c.chatId == chatId) partner = c;
      }
    } on ApiException {
      // Сарлавҳа бе ном мемонад — паёмҳо муҳимтаранд.
    }
  }

  /// Навсозии ором.
  // ▶ НАВСОЗИИ ОРОМ (паёмҳои нав).
  Future<void> refresh() async {
    try {
      final list = await _service.getMessages(chatId);
      final changed =
          list.length != _all.length ||
          (list.isNotEmpty && list.last.id != _all.last.id);
      _all = list;
      if (changed) update();
    } on ApiException {
      // Дафъаи дигар.
    }
  }

  // ▶ Ҳар амали фиристодан: loader-и хурд + хато.
  Future<bool> _send(Future<void> Function() action) async {
    sending = true;
    sendError = null;
    update();
    try {
      await action();
      await refresh();
      return true;
    } on ApiException catch (e) {
      sendError = e.message;
      return false;
    } finally {
      sending = false;
      update();
    }
  }

  // ▶ ФИРИСТОДАНИ МАТН.
  Future<bool> sendText(String text) {
    final t = text.trim();
    if (t.isEmpty) return Future.value(false);
    return _send(() => _service.sendMessage(chatId, text: t));
  }

  // ▶ ФИРИСТОДАНИ СУРАТ.
  Future<bool> sendImage(ApiFile file, {String? caption}) => _send(
    () => _service.sendMessage(
      chatId,
      text: (caption ?? '').trim().isEmpty ? null : caption!.trim(),
      file: file,
    ),
  );

  /// Реаксия: ҳамон emoji → бекор; дигар → иваз (кӯҳна нест мешавад).
  // ▶ РЕАКСИЯ: ҳамон emoji → бекор, дигар → иваз.
  Future<void> react(MessageModel m, String emoji) => _send(() async {
    final mine = reactionsOn(m.id)[myId];
    if (mine != null) await _service.deleteMessage(mine.$2);
    if (mine?.$1 != emoji) {
      await _service.sendMessage(
        chatId,
        text: MessageModel.encodeReaction(m.id, emoji),
      );
    }
  });

  /// Бекор кардани паёми худ (бо реаксияҳояш).
  // ▶ БЕКОР КАРДАНИ ПАЁМИ ХУД.
  Future<void> unsend(MessageModel m) => _send(() async {
    await _service.deleteMessage(m.id);
    for (final r in reactionsOn(m.id).entries) {
      if (r.key == myId) await _service.deleteMessage(r.value.$2);
    }
  });

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
