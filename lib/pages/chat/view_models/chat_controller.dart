// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: "МАҒЗИ" ЧАТ — ҳолати умумӣ барои ҳамаи экранҳо (ChangeNotifier).
// Рӯйхати чатҳо, рақами паёмҳои нахонда (badge), дархостҳо, pin/mute/блок,
// реаксияҳо, лақабҳо, заметка, дӯстони наздик, таърихи аксҳои фаврӣ.
// Ҳар 10–15 сония навсозӣ мешавад (polling). Маълумот аз рӯи userId ҷудо.
// Истифода: ChatController.instance (як нусха барои тамоми барнома).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Ҳолати умумии чатҳо: рӯйхат, охирин паём, шумораи нахондаҳо, pin/mute, заметка.
// Як нусха барои тамоми барнома (ChatController.instance), то badge дар Home
// ва рӯйхати чатҳо ҳамон як рақамро нишон диҳанд.
import 'dart:async';

import 'package:flutter/material.dart';

import 'package:team3/pages/chat/services/auth_service.dart';
import 'package:team3/pages/chat/services/chat_local_store.dart';
import 'package:team3/pages/chat/services/chat_service.dart';
import 'package:team3/pages/chat/services/media_sniffer.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/models/note_data.dart';
import 'package:team3/pages/chat/models/story_item.dart';
import 'package:team3/pages/chat/services/web_notifier.dart';
import 'package:team3/pages/chat/views/note_editor_page.dart';
import 'package:team3/shared/storage/my_note_storage.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/pages/chat/services/chat_notifications.dart';

class ChatController extends ChangeNotifier {
  ChatController._() {
    // Профил «Заметка...»-ро пахш кунад — ҳамин муҳаррири заметка кушода шавад.
    MyNoteStorage.openEditor = openNoteEditor;
  }
  static final ChatController instance = ChatController._();

  final _service = ChatService();
  ChatLocalStore? _store;

  String myId = '';
  String myUserName = '';

  List<ChatItem> _chats = [];
  final Map<int, ChatMessage?> lastMessage = {};
  final Map<int, int> unread = {};
  Map<int, int> _lastSeen = {};
  Set<int> pinned = {};
  Set<int> muted = {};
  Set<int> blocked = {};
  NoteData? _note;

  /// Реаксияҳои ман: messageId → emoji (танҳо дар дастгоҳ).
  Map<int, String> reactions = {};

  /// Лақаб барои ҳамсуҳбат: chatId → ном (танҳо дар дастгоҳ).
  Map<int, String> nicknames = {};

  /// Паёми pin-шуда дар ҳар чат: chatId → messageId.
  Map<int, String> pinnedMessages = {};

  bool loading = false;
  bool loadedOnce = false;
  String? error;

  Timer? _timer;
  int _pollers = 0;
  bool _refreshing = false;

  // ▶ BADGE: шумораи ҳамаи паёмҳои нахонда (бе mute/блок/дархост).
  /// Шумораи паёмҳои нахонда.
  /// Чатҳои "mute", блокшуда ва дархостҳо ҳисоб намешаванд.
  int get totalUnread => unread.entries
      .where(
        (e) =>
            !muted.contains(e.key) &&
            !blocked.contains(e.key) &&
            !_isRequestId(e.key),
      )
      .fold(0, (sum, e) => sum + e.value);

  // ---------------- Дархостҳо ----------------
  // Чат "дархост" аст, агар: ман ба ӯ обуна нестам, ман ҳанӯз паём нафиристодам
  // ва онро қабул накардаам.

  /// userId-ҳое, ки ман ба онҳо обунаам.
  Set<String> _following = {};

  /// chatId → оё ман дар ин чат ягон паём фиристодаам.
  // ▶ СТОРИСҲО: userId → сторисҳои фаъол; ID-ҳои дидашуда (дар дастгоҳ).
  Map<String, List<StoryItem>> stories = {};

  // ▶ МАВЗӮИ ИНТИХОБШУДА то омадани ҷавоби сервер (chatId → ном).
  final Map<int, String> themeOverride = {};

  // ▶ Мавзӯи интихобшударо фавран нишон медиҳад (null — бекор).
  void setThemeOverride(int chatId, String? name) {
    name == null ? themeOverride.remove(chatId) : themeOverride[chatId] = name;
    notifyListeners();
  }

  // ▶ ФОНИ ИНТИХОБШУДА то омадани ҷавоби сервер (chatId → ном).
  final Map<int, String> backgroundOverride = {};

  // ▶ Фони интихобшударо фавран нишон медиҳад (null — бекор).
  void setBackgroundOverride(int chatId, String? name) {
    name == null
        ? backgroundOverride.remove(chatId)
        : backgroundOverride[chatId] = name;
    notifyListeners();
  }

  Set<int> _viewedStories = {};
  DateTime? _storiesAt;

  final Map<int, bool> _iSent = {};
  // Тарафи дигар ба ман ақаллан як паём навиштааст.
  final Map<int, bool> _theySent = {};

  Set<int> _accepted = {};

  // ▶ ДАРХОСТ: ӯ ба ман навишт, вале ман ба ӯ обуна нестам, ҷавоб надодаам ва "Қабул" накардаам.
  //   Чати холӣ (ҳеҷ кас нанавиштааст) дархост нест.
  bool isRequest(ChatItem c) =>
      !_following.contains(c.other.id) &&
      (_theySent[c.chatId] ?? false) &&
      !(_iSent[c.chatId] ?? false) &&
      !_accepted.contains(c.chatId);

  // ▶ Ҳамон санҷиш аз рӯи chatId.
  bool _isRequestId(int chatId) {
    final c = chatById(chatId);
    return c != null && isRequest(c);
  }

  // ▶ Шумораи дархостҳо ("Дархостҳо (N)").
  /// Шумораи дархостҳо (барои "Дархостҳо (2)").
  int get requestCount => _chats.where(isRequest).length;

  // ▶ Рӯйхати дархостҳо.
  List<ChatItem> get requests => _sorted(_chats.where(isRequest).toList());

  // ▶ Тугмаи "Қабул" дар дархост.
  Future<void> acceptRequest(int chatId) async {
    _accepted.add(chatId);
    await _store?.saveAcceptedRequests(_accepted);
    notifyListeners();
  }

  // ▶ Номи чат: лақаб (агар гузошта бошед) ё логин.
  /// Ном бо назардошти лақаб.
  String nameFor(ChatItem chat) =>
      nicknames[chat.chatId] ?? chat.other.displayName;

  // ▶ РЕАКСИЯ ба паём (❤️ ва ғ.) — дар дастгоҳ.
  Future<void> setReaction(int messageId, String? emoji) async {
    if (emoji == null || reactions[messageId] == emoji) {
      reactions.remove(messageId);
    } else {
      reactions[messageId] = emoji;
    }
    await _store?.saveReactions(reactions);
    notifyListeners();
  }

  // ▶ ЛАҚАБ барои ҳамсуҳбат — дар дастгоҳ.
  Future<void> setNickname(int chatId, String? name) async {
    if (name == null || name.trim().isEmpty) {
      nicknames.remove(chatId);
    } else {
      nicknames[chatId] = name.trim();
    }
    await _store?.saveNicknames(nicknames);
    notifyListeners();
  }

  // ▶ БЛОК / аз блок баровардан.
  Future<void> toggleBlock(int chatId) async {
    blocked.contains(chatId) ? blocked.remove(chatId) : blocked.add(chatId);
    await _store?.saveBlocked(blocked);
    notifyListeners();
  }

  // ▶ Паёми pin-шудаи чат (болои чат).
  int? pinnedMessageOf(int chatId) =>
      int.tryParse(pinnedMessages[chatId] ?? '');

  // ▶ Pin кардани паём.
  Future<void> pinMessage(int chatId, int? messageId) async {
    if (messageId == null || pinnedMessageOf(chatId) == messageId) {
      pinnedMessages.remove(chatId);
    } else {
      pinnedMessages[chatId] = '$messageId';
    }
    await _store?.savePinnedMessages(pinnedMessages);
    notifyListeners();
  }

  // ▶ РӮЙХАТИ ЧАТҲО (бе дархостҳо), тартиб: pin → нав.
  /// Чатҳои асосӣ (бе дархостҳо). Pin-шудаҳо дар боло, баъд аз рӯи охирин паём.
  List<ChatItem> get chats =>
      _sorted(_chats.where((c) => !isRequest(c)).toList());

  // ▶ Ҳамаи чатҳо (бо дархостҳо).
  /// Ҳамаи чатҳо (барои "Фиристодан ба...").
  List<ChatItem> get allChats => _sorted([..._chats]);

  // ▶ Тартиб: pin-шудаҳо боло, баъд аз рӯи санаи охирин паём.
  List<ChatItem> _sorted(List<ChatItem> list) {
    list.sort((a, b) {
      final pa = pinned.contains(a.chatId) ? 1 : 0;
      final pb = pinned.contains(b.chatId) ? 1 : 0;
      if (pa != pb) return pb - pa;
      final da = lastMessage[a.chatId]?.date;
      final db = lastMessage[b.chatId]?.date;
      if (da == null && db == null) return b.chatId - a.chatId;
      if (da == null) return 1;
      if (db == null) return -1;
      return db.compareTo(da);
    });
    return list;
  }

  // ▶ НАВСОЗИИ ХУДКОР сар мешавад (ҳар чанд сония).
  /// Ҳар [interval] навсозӣ мекунад. Ҳар виҷете, ки start мекунад, бояд stop ҳам кунад.
  void startPolling({Duration interval = const Duration(seconds: 15)}) {
    _pollers++;
    if (_timer != null) {
      // Саҳифаи нав сохта шуд (масалан, пас аз иваз кардани аккаунт):
      // агар аккаунт дигар бошад — фавран навсозӣ (ном, чатҳо, badge).
      _checkAccount();
      return;
    }
    refresh();
    _timer = Timer.periodic(interval, (_) => refresh());
  }

  // ▶ Навсозии худкор қатъ мешавад.
  void stopPolling() {
    _pollers = (_pollers - 1).clamp(0, 1 << 30);
    if (_pollers == 0) {
      _timer?.cancel();
      _timer = null;
    }
  }

  // ▶ Агар аккаунт иваз шуда бошад — ҳамаи маълумот аз нав (омехта намешавад).
  Future<void> _ensureUser() async {
    final auth = AuthService();
    final id = await auth.currentUserId() ?? '';
    if (id != myId || _store == null) {
      // Корбар иваз шуд (logout/login) — ҳамаро аз нав.
      myId = id;
      myUserName = await auth.currentUserName() ?? '';
      _store = ChatLocalStore(id);
      _chats = [];
      lastMessage.clear();
      unread.clear();
      // Маълумоти аккаунти пешина набояд ба аккаунти нав гузарад.
      _msgCache.clear();
      // Заметкаҳои аккаунти дигар намемонанд; заметкаи нав боз фиристода мешавад.
      friendNotes.clear();
      _noteSent = false;
      _noteSentAt = null;
      _seenOf.clear();
      backgroundOverride.clear();
      themeOverride.clear();
      _lastSeen = await _store!.lastSeen();
      pinned = await _store!.pinned();
      muted = await _store!.muted();
      blocked = await _store!.blocked();
      reactions = await _store!.reactions();
      nicknames = await _store!.nicknames();
      pinnedMessages = await _store!.pinnedMessages();
      _accepted = await _store!.acceptedRequests();
      general = await _store!.generalChats();
      publicAccount = await _store!.isPublicAccount();
      _following = {};
      _iSent.clear();
      _theySent.clear();
      _notifiedUpTo.clear();
      activeChatId = null;
      _note = NoteData.fromJson(await _store!.note());
      MyNoteStorage.current.value = MyNoteStorage.parse(_note?.toJson());
      closeFriends = await _store!.closeFriends();
      _viewedStories = await _store!.viewedStories();
      _viewedInstants = await _store!.viewedInstants();
      _viewedInstantsLoaded = true;
      stories = {};
      _storiesAt = null;
      loadedOnce = false;
    }
  }

  // ▶ НАВСОЗӢ: обунаҳо → чатҳо → охирин паёми ҳар чат → нахондаҳо.
  Future<void> refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    try {
      await _ensureUser();
      if (myId.isEmpty) return;
      if (!loadedOnce) {
        loading = true;
        notifyListeners();
      }

      await loadPrivacy();
      final subs = await _service.getSubscriptions(myId);
      if (subs.isSuccess) {
        _following = (subs.data ?? []).map((u) => u.id).toSet();
      }

      // Сторисҳо — на зиёда аз як бор дар 60 сония.
      if (_storiesAt == null ||
          DateTime.now().difference(_storiesAt!).inSeconds >= 60) {
        _storiesAt = DateTime.now();
        stories = await _service.getActiveStories();
      }

      final res = await _service.getChats(myId);
      if (!res.isSuccess) {
        error = res.errorMessage;
        return;
      }
      error = null;
      _chats = res.data ?? [];

      await Future.wait(_chats.map(_loadChatPreview));
      // Агар дар ҳамин миён аккаунт иваз шуда бошад — натиҷа омехта аст,
      // бори дигар барои аккаунти нав навсозӣ мекунем.
      if ((await AuthService().currentUserId() ?? '') != myId) {
        _rerun = true;
        return;
      }
      loadedOnce = true;
      // Заметкаи зиндаи ман — ба обуначиён/обунаҳо. Ҳар 2 дақиқа санҷида
      // мешавад, то обуначии нав ҳам гирад (ба касе ки дорад — такрор намеравад).
      final now = DateTime.now();
      if (note != null &&
          (!_noteSent ||
              _noteSentAt == null ||
              now.difference(_noteSentAt!) >= const Duration(minutes: 2))) {
        _noteSent = true;
        _noteSentAt = now;
        unawaited(_broadcastNote(note));
      }
    } finally {
      loading = false;
      _refreshing = false;
      notifyListeners();
      if (_rerun) {
        _rerun = false;
        refresh();
      }
    }
  }

  bool _rerun = false;

  // ▶ Аккаунт иваз шуд? → фавран навсозӣ (агар навсозӣ равон бошад — баъд аз он).
  Future<void> _checkAccount() async {
    final id = await AuthService().currentUserId() ?? '';
    if (id == myId) return;
    if (_refreshing) {
      _rerun = true;
    } else {
      refresh();
    }
  }

  // ▶ Охирин паёми як чат (барои рӯйхат).
  Future<void> _loadChatPreview(ChatItem c) async {
    final res = await _service.getMessages(c.chatId);
    if (!res.isSuccess) return;
    _applyMessages(c.chatId, res.data ?? []);
  }

  // ▶ Ҳисоби нахондаҳо барои як чат.
  /// Аз рӯйхати паёмҳо (newest first) охирин паём ва нахондаҳоро ҳисоб мекунад.
  // ▶ Паёмҳои охирини ҳар чат (барои аз нав ҳисоб кардани нахондаҳо).
  final Map<int, List<ChatMessage>> _msgCache = {};
  // ▶ То кадом паём дида шуд (ҳисоби ниҳоӣ, бо маркерҳои сервер).
  final Map<int, int> _seenOf = {};

  /// ID-и охирин паёми дидашуда дар чат.
  int seenOf(int chatId) => _seenOf[chatId] ?? 0;

  // ▶ ТАДРИҶАН ХОНДАН: паёмҳо то [messageId] дар экран дида шуданд →
  //   нахондаҳо ва badge яктогӣ кам мешаванд (3 → 2 → 1 → 0).
  Future<void> markSeenUpTo(int chatId, int messageId) async {
    if (messageId <= (_lastSeen[chatId] ?? 0)) return;
    _lastSeen[chatId] = messageId;
    final cached = _msgCache[chatId];
    if (cached != null) _applyMessages(chatId, cached);
    notifyListeners();
    await _store?.saveLastSeen(_lastSeen);
  }

  // ▶ Файлҳои бе васеъшавӣ: навъро аз муҳтаво мефаҳмад (овоз/видео/сурат),
  //   то дар рӯйхат ва ҳама ҷо «Сурат» нанавишта шавад. Пас → навсозии экран.
  void _sniffUnknown(List<ChatMessage> all) {
    for (final m in all.take(40)) {
      if (!m.kindUncertain) continue;
      MediaSniffer.kindOf(m.file!).then((k) {
        if (k != null && k != MessageKind.image) notifyListeners();
      });
    }
  }

  void _applyMessages(int chatId, List<ChatMessage> all) {
    _msgCache[chatId] = all;
    _readFriendNote(chatId, all);
    _sniffUnknown(all);
    // Паёмҳои хизматӣ ("менависад", "дида шуд") ва аксҳои фаврӣ ҳисоб
    // намешаванд: аксҳои фаврӣ дар чат нестанд, балки дар "Аксҳои фаврӣ".
    // Реаксия ба акси фаврӣ ҳам ба чат намеравад — танҳо дар архиви акс.
    final instantIds = {
      for (final m in all)
        if (m.isInstant) m.messageId,
    };
    final messages = all
        .where(
          (m) =>
              !m.isSignal &&
              !m.isInstant &&
              !instantIds.contains(m.reaction?.target),
        )
        .toList();
    // Реаксия ҳамчун паём ҳисоб намешавад: на дар рӯйхат, на нахонда, на огоҳӣ —
    // он танҳо зери худи паём (хурд, мисли Instagram) намоён аст.
    final activity = messages.where((m) => m.reaction == null);
    lastMessage[chatId] = activity.isEmpty ? null : activity.first;
    if (messages.any((m) => m.userId == myId && !m.isReaction)) {
      _iSent[chatId] = true;
    }
    if (messages.any((m) => m.userId != myId)) _theySent[chatId] = true;
    // То кадом паём ман дидаам — бузургтарини ин се:
    //  1) дар ҳамин дастгоҳ (_lastSeen);
    //  2) маркери "👁seen" аз сервер (аз ҳар дастгоҳ / пас аз иваз кардани аккаунт);
    //  3) охирин паёми худам (агар ман навиштам, пештараҳоро дидаам).
    // Ҳамин тавр пас аз иваз кардани аккаунт паёмҳои нав "нав" мемонанд.
    var seen = _lastSeen[chatId] ?? 0;
    for (final m in all) {
      if (m.userId != myId) continue;
      final id = m.isSeen ? (m.seenTarget ?? 0) : m.messageId;
      if (id > seen) seen = id;
    }
    _seenOf[chatId] = seen;
    unread[chatId] = messages
        .where(
          (m) =>
              m.userId != myId &&
              m.messageId > seen &&
              m.reaction == null &&
              !m.isBackground &&
              !m.isTheme,
        )
        .length;
    _maybeNotify(chatId, messages, seen);
  }

  // ---------------- Огоҳиҳои браузер (web) ----------------

  /// Чате, ки ҳоло дар экран кушода аст (барои он огоҳӣ лозим нест).
  int? activeChatId;

  // chatId → то кадом паём огоҳӣ дода шуд (дар ҳамин сессия).
  final Map<int, int> _notifiedUpTo = {};

  // ▶ ПАЁМ / РЕАКСИЯИ НАВ → огоҳии браузер (агар таб пинҳон ё чати дигар кушода бошад).
  void _maybeNotify(int chatId, List<ChatMessage> messages, int seen) {
    final newest = messages.isEmpty ? 0 : messages.first.messageId;
    final prev = _notifiedUpTo[chatId];
    if (newest > (prev ?? 0)) _notifiedUpTo[chatId] = newest;
    // Бори аввал (пас аз вуруд) — паёмҳои кӯҳна огоҳӣ намедиҳанд.
    if (prev == null && !loadedOnce) return;
    if (muted.contains(chatId) || blocked.contains(chatId)) return;
    final phone = ChatNotifications.supported;
    if (!phone &&
        (!WebNotifier.supported || WebNotifier.permission != 'granted')) {
      return;
    }
    final foreground =
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    if (activeChatId == chatId &&
        (phone ? foreground : WebNotifier.pageVisible)) {
      return;
    }
    final fresh = messages
        .where(
          (m) =>
              m.userId != myId &&
              m.messageId > (prev ?? 0) &&
              m.messageId > seen &&
              m.reaction == null &&
              !m.isBackground &&
              !m.isTheme,
        )
        .toList();
    if (fresh.isEmpty) return;
    final chat = chatById(chatId);
    final name = chat == null ? fresh.first.userName : nameFor(chat);
    final what = activityOf(chatId, fresh.first);
    final body = fresh.length == 1
        ? what
        : tr(
            '${fresh.length} new messages · $what',
            'Новых сообщений: ${fresh.length} · $what',
          );
    if (!phone) {
      WebNotifier.show(name, body, tag: 'chat-$chatId');
    } else if (foreground && chat != null) {
      // Барнома кушода → баннери боло (мисли Instagram).
      banner.value = (chat: chat, title: name, body: body);
    } else {
      ChatNotifications.show(chatId, name, body);
    }
  }

  /// Баннери паёми нав (дар болои экран). null — пинҳон.
  final banner = ValueNotifier<({ChatItem chat, String title, String body})?>(
    null,
  );

  // ▶ Ҳар тағйир → рақами нахондаҳо дар сарлавҳаи таб "(3) …".
  @override
  void notifyListeners() {
    super.notifyListeners();
    WebNotifier.setBadge(totalUnread);
  }

  // ▶ Вақте чат кушода шуд — ҳама хондашуда ҳисоб мешаванд.
  /// Вақте чат кушода мешавад ё паёмҳои нав меоянд.
  /// [markRead] = false — чат дар пасзамина аст (таби дигар / браузер пинҳон):
  /// паёмҳои нав нахонда мемонанд, то badge ва "N паёми нав" нишон дода шаванд.
  Future<void> onMessagesLoaded(
    int chatId,
    List<ChatMessage> messages, {
    bool markRead = true,
  }) async {
    final real = messages.where((m) => !m.isSignal);
    if (markRead && real.isNotEmpty) {
      _lastSeen[chatId] = real.first.messageId;
      await _store?.saveLastSeen(_lastSeen);
    }
    _applyMessages(chatId, messages);
    notifyListeners();
  }

  // ▶ Чати навро фавран ба рӯйхат илова мекунад.
  /// Чати навро ба рӯйхат илова мекунад (баъд аз createChat).
  void addChatIfMissing(ChatItem chat) {
    if (_chats.any((c) => c.chatId == chat.chatId)) return;
    _chats = [chat, ..._chats];
    notifyListeners();
  }

  // ▶ Чатро аз рӯи ID меёбад.
  ChatItem? chatById(int id) {
    for (final c in _chats) {
      if (c.chatId == id) return c;
    }
    return null;
  }

  // ▶ Оё дар чат паёми нахонда ҳаст?
  bool isUnread(int chatId) => (unread[chatId] ?? 0) > 0;

  // ▶ PIN кардани чат (дар рӯйхат боло).
  Future<void> togglePin(int chatId) async {
    pinned.contains(chatId) ? pinned.remove(chatId) : pinned.add(chatId);
    await _store?.savePinned(pinned);
    notifyListeners();
  }

  // ---------------- Категорияҳо (аккаунти кушода) ----------------

  /// Аккаунт кушода → категорияҳо «Ҳама / Асосӣ / Умумӣ / Дархостҳо».
  bool publicAccount = false;

  /// Чатҳое, ки дар «Умумӣ» ҳастанд.
  Set<int> general = {};

  bool isGeneral(ChatItem c) => general.contains(c.chatId);
  List<ChatItem> get primaryChats => chats.where((c) => !isGeneral(c)).toList();
  List<ChatItem> get generalChats => chats.where(isGeneral).toList();

  // ▶ «Ба Умумӣ / Ба Асосӣ гузаронидан».
  Future<void> toggleGeneral(int chatId) async {
    general.contains(chatId) ? general.remove(chatId) : general.add(chatId);
    await _store?.saveGeneralChats(general);
    notifyListeners();
  }

  // ▶ Танзими конфиденсиалиро аз нав мехонад (пас аз тағйир дар Танзимот).
  Future<void> loadPrivacy() async {
    final v = await _store?.isPublicAccount() ?? false;
    if (v != publicAccount) {
      publicAccount = v;
      notifyListeners();
    }
  }

  // ▶ MUTE (хомӯш) кардани чат.
  Future<void> toggleMute(int chatId) async {
    muted.contains(chatId) ? muted.remove(chatId) : muted.add(chatId);
    await _store?.saveMuted(muted);
    notifyListeners();
  }

  // ▶ НЕСТ КАРДАНИ ЧАТ (backend).
  Future<String?> deleteChat(int chatId) async {
    final res = await _service.deleteChat(chatId);
    if (!res.isSuccess) return res.errorMessage;
    _chats.removeWhere((c) => c.chatId == chatId);
    lastMessage.remove(chatId);
    unread.remove(chatId);
    pinned.remove(chatId);
    muted.remove(chatId);
    await _store?.savePinned(pinned);
    await _store?.saveMuted(muted);
    notifyListeners();
    return null;
  }

  // ▶ ЗАМЕТКАИ МАН (агар 24 соат нагузашта бошад).
  /// Заметкаи ман (null — агар нест ё 24 соат гузашт).
  NoteData? get note => (_note == null || _note!.isExpired) ? null : _note;

  // ▶ Сабт/нест кардани заметка + фиристодан ба дӯстон.
  Future<void> saveNote(NoteData? data) async {
    await _ensureUser();
    _note = (data == null || data.isEmpty) ? null : data;
    await _store?.saveNote(_note?.toJson());
    // Профил ҳам заметкаро фавран бинад (болои аватар).
    MyNoteStorage.current.value = MyNoteStorage.parse(_note?.toJson());
    notifyListeners();
    _noteSent = true;
    _noteSentAt = DateTime.now();
    unawaited(_broadcastNote(_note));
  }

  // ▶ АКСИ ПРОФИЛИ МАН (барои аватар дар қатори заметкаҳо).
  String myImage = '';
  String _myImageFor = '';
  Future<void> loadMyImage() async {
    await _ensureUser();
    if (myId.isEmpty || _myImageFor == myId) return;
    _myImageFor = myId;
    final b = await _service.getUserBrief(myId);
    if (b != null && b.image != myImage) {
      myImage = b.image;
      notifyListeners();
    }
  }

  // ▶ ҶАВОБ БА ЗАМЕТКАИ ДӮСТ (мисли Instagram): ба чат бо иқтибоси заметка
  //   «↪ name: 📝 матни заметка» + ҷавоб. true — фиристода шуд.
  Future<bool> replyToNote(ChatItem chat, NoteData n, String text) async {
    final t = text.trim();
    if (t.isEmpty) return false;
    final quote = '📝 ${'${n.sticker ?? ''} ${n.text}'.trim()}'.replaceAll(
      '\n',
      ' ',
    );
    final body = '${ChatMessage.replyMark}${chat.other.userName}: $quote\n$t';
    final res = await _service.sendMessage(chat.chatId, text: body);
    if (res.isSuccess) unawaited(reloadChat(chat.chatId));
    return res.isSuccess;
  }

  // ---------------- Заметкаҳои дӯстон ----------------

  bool _noteSent = false;

  /// userId → (заметка, чат бо ӯ). Аз паёмҳои «📝note:» дар чатҳо.
  final Map<String, ({NoteData note, ChatItem chat})> friendNotes = {};

  /// Заметкаҳои зиндаи дӯстон (нав → кӯҳна).
  List<({NoteData note, ChatItem chat})> get liveFriendNotes {
    final list = friendNotes.values
        .where((e) => !e.note.isExpired && !blocked.contains(e.chat.chatId))
        .toList();
    list.sort((a, b) => b.note.createdAt.compareTo(a.note.createdAt));
    return list;
  }

  // ▶ Аз паёмҳои як чат: навтарин заметкаи ҳамсуҳбат.
  void _readFriendNote(int chatId, List<ChatMessage> all) {
    final chat = chatById(chatId);
    if (chat == null) return;
    for (final m in all) {
      // all — нав → кӯҳна: аввалин заметкаи ӯ навтарин аст.
      if (!m.isNote || m.userId == myId) continue;
      final n = NoteData.fromJson(m.notePayload);
      if (n == null || n.isEmpty || n.isExpired) {
        friendNotes.remove(m.userId);
      } else {
        friendNotes[m.userId] = (note: n, chat: chat);
      }
      return;
    }
  }

  DateTime? _noteSentAt;

  // ▶ ЗАМЕТКАИ МАН → ба чати ҳар дӯст (аудитория: дӯстон ё дӯстони наздик).
  //   Заметкаи кӯҳнаи ман дар ҳамон чат нест карда мешавад.
  //   Аудитория: «Дӯстон» → ОБУНАЧИЁН (подписчики) + ОБУНАҲО (ба кӣ ман обунаам),
  //   то обуначиён заметкаи маро бинанд ва ман заметкаи обуначиёнамро
  //   (заметкаи онҳо ба обунаҳояшон — яъне ба ман ҳам — меравад).
  //   «Дӯстони наздик» → рӯйхат.
  Future<void> _broadcastNote(NoteData? n) async {
    try {
      await _ensureUser();
      List<ChatUser> people;
      if (n?.audience == Audience.closeFriends) {
        people = (await loadFriends())
            .where((u) => closeFriends.contains(u.id))
            .toList();
      } else {
        final res = await Future.wait([
          _service.getSubscribers(myId),
          _service.getSubscriptions(myId),
        ]);
        final seen = <String>{};
        people = [
          for (final r in res)
            for (final u in r.data ?? const <ChatUser>[])
              if (u.id.isNotEmpty && u.id != myId && seen.add(u.id)) u,
        ];
      }
      final text = n == null
          ? ChatMessage.noteMark
          : '${ChatMessage.noteMark}${n.toJson()}';
      for (final u in people.take(60)) {
        int? chatId;
        for (final c in _chats) {
          if (c.other.id == u.id) chatId = c.chatId;
        }
        if (chatId == null) {
          if (n == null) continue; // нест кардан — чати нав лозим нест
          final res = await _service.createChat(u.id);
          if (!res.isSuccess) continue;
          chatId = res.data;
        }
        if (chatId == null) continue;
        // Заметкаҳои кӯҳнаи ман дар ин чат.
        final mine = [
          for (final m in _msgCache[chatId] ?? const <ChatMessage>[])
            if (m.userId == myId && m.isNote) m,
        ];
        // Ҳамин заметка аллакай дар ин чат ҳаст — такрор намефиристем.
        if (mine.isNotEmpty && mine.first.text == text) continue;
        final old = [for (final m in mine) m.messageId];
        await _service.sendMessage(chatId, text: text);
        for (final id in old) {
          await _service.deleteMessage(id);
        }
      }
    } catch (_) {
      // Дафъаи дигар (заметка дар дастгоҳ сабт шудааст).
    }
  }

  // ---------------- Дӯстон ва дӯстони наздик ----------------

  Set<String> closeFriends = {};

  // ▶ ГИРАНДАГОНИ АКСИ ФАВРӢ: ҳамаи онҳое, ки бо ман алоқа доранд —
  //   аввал дӯстони мутақобил, баъд обунаҳо, обуначиён ва ҳамсуҳбатон (чатҳо).
  //   Ҳамин тавр бе обунаи мутақобил ҳам кор мекунад. Блокшудаҳо — не.
  Future<List<ChatUser>> loadFriends() async {
    await _ensureUser();
    final results = await Future.wait([
      _service.getSubscriptions(myId),
      _service.getSubscribers(myId),
    ]);
    final following = results[0].data ?? <ChatUser>[];
    final followers = results[1].data ?? <ChatUser>[];
    final followerIds = followers.map((u) => u.id).toSet();
    final blockedUsers = {
      for (final c in _chats)
        if (blocked.contains(c.chatId)) c.other.id,
    };
    final byId = <String, ChatUser>{};
    void add(ChatUser u) {
      if (u.id.isEmpty || u.id == myId || blockedUsers.contains(u.id)) return;
      byId.putIfAbsent(u.id, () => u);
    }

    following.where((u) => followerIds.contains(u.id)).forEach(add);
    for (final c in _sorted([..._chats])) {
      add(c.other);
    }
    following.forEach(add);
    followers.forEach(add);
    return byId.values.toList();
  }

  // ▶ Сабти рӯйхати дӯстони наздик.
  Future<void> saveCloseFriends(Set<String> ids) async {
    closeFriends = ids;
    await _store?.saveCloseFriends(ids);
    notifyListeners();
  }

  // ▶ Ба кӣ акси фаврӣ меравад: дӯстон ё дӯстони наздик.
  /// Гирандагони акси фаврӣ ё заметка аз рӯи [audience].
  Future<List<ChatUser>> recipients(Audience audience) async {
    final friends = await loadFriends();
    if (audience == Audience.friends) return friends;
    return friends.where((u) => closeFriends.contains(u.id)).toList();
  }

  // ---------------- Аксҳои фаврии дӯстон (як ҷой) ----------------
  // Акс ҳамчун паёми пинҳон ба чат меравад (API-и алоҳида нест), вале дар
  // чат нишон дода намешавад — ҳамаашон дар саҳифаи "Аксҳои фаврӣ" ҷамъ мешаванд.

  Set<int> _viewedInstants = {};
  bool _viewedInstantsLoaded = false;

  // ▶ Аксҳои фаврии дигарон (24 соат), нав → кӯҳна, бо чаташон.
  //   Дидашуда ҳам то 24 соат мемонад (ҳошияи хокистарӣ) — боз дидан мумкин.
  List<({ChatMessage message, ChatItem chat})> get friendInstants {
    final out = <({ChatMessage message, ChatItem chat})>[];
    for (final c in _chats) {
      if (blocked.contains(c.chatId)) continue;
      for (final m in _msgCache[c.chatId] ?? const <ChatMessage>[]) {
        // Акси дидашуда аз рӯйхат нопадид мешавад (дар ҳамин дастгоҳ).
        if (m.isInstant &&
            m.userId != myId &&
            !m.isInstantExpired &&
            !_viewedInstants.contains(m.messageId)) {
          out.add((message: m, chat: c));
        }
      }
    }
    out.sort((a, b) => b.message.date.compareTo(a.message.date));
    return out;
  }

  // ▶ Шумораи аксҳои нодида (рақам дар тугмаи ⊞).
  int get unseenInstants => friendInstants.length;

  bool isInstantViewed(int messageId) => _viewedInstants.contains(messageId);

  // ▶ РЕАКСИЯҲО БА ЯК ПАЁМ (масалан акси фаврӣ): userId → (emoji, id-и паёми реаксия).
  Map<String, (String, int)> reactionsOn(int chatId, int messageId) {
    final out = <String, (String, int)>{};
    // Аз кӯҳна ба нав: охирин реаксияи ҳар корбар мемонад.
    for (final m in (_msgCache[chatId] ?? const <ChatMessage>[]).reversed) {
      final r = m.reaction;
      if (r == null || r.target != messageId) continue;
      if (r.emoji.isEmpty) {
        out.remove(m.userId);
      } else {
        out[m.userId] = (r.emoji, m.messageId);
      }
    }
    return out;
  }

  // ▶ КӢ БА АКСИ ФАВРИИ МАН РЕАКСИЯ ГУЗОШТ: (чат бо ӯ, emoji), нав → кӯҳна.
  List<({ChatItem chat, String emoji})> myInstantReactors(String? file) {
    final out = <({ChatItem chat, String emoji, int id})>[];
    if (file == null || file.isEmpty) return const [];
    for (final c in _chats) {
      for (final m in _msgCache[c.chatId] ?? const <ChatMessage>[]) {
        if (!m.isInstant || m.userId != myId || m.file != file) continue;
        for (final r in reactionsOn(c.chatId, m.messageId).entries) {
          if (r.key == myId) continue;
          out.add((chat: c, emoji: r.value.$1, id: r.value.$2));
        }
      }
    }
    out.sort((a, b) => b.id.compareTo(a.id));
    return [for (final e in out) (chat: e.chat, emoji: e.emoji)];
  }

  // ▶ МАТНИ ФАЪОЛИЯТ барои рӯйхат/огоҳӣ. Реаксия ба акси фаврӣ —
  //   "Ба акси фаврии шумо 😂 гузошт" (на "ба паём").
  String activityOf(int chatId, ChatMessage m) {
    final mine = m.userId == myId;
    final r = m.reaction;
    if (r != null && r.emoji.isNotEmpty) {
      for (final x in _msgCache[chatId] ?? const <ChatMessage>[]) {
        if (x.messageId == r.target && x.isInstant) {
          return mine
              ? tr(
                  'You reacted ${r.emoji} to an instant photo',
                  'Вы отреагировали ${r.emoji} на моментальное фото',
                )
              : tr(
                  'Reacted ${r.emoji} to your instant photo',
                  'Отреагировал(а) ${r.emoji} на ваше моментальное фото',
                );
        }
      }
    }
    return m.activity(mine: mine);
  }

  // ▶ РЕАКСИЯҲО БА АКСИ ФАВРИИ МАН (аз ҳамаи чатҳое, ки ба онҳо рафт):
  //   emoji → шумора. Акс аз рӯи номи файл дар сервер ёфта мешавад.
  Map<String, int> myInstantReactions(String? file) {
    final out = <String, int>{};
    if (file == null || file.isEmpty) return out;
    for (final entry in _msgCache.entries) {
      for (final m in entry.value) {
        if (!m.isInstant || m.userId != myId || m.file != file) continue;
        for (final r in reactionsOn(entry.key, m.messageId).entries) {
          if (r.key == myId) continue;
          out[r.value.$1] = (out[r.value.$1] ?? 0) + 1;
        }
      }
    }
    return out;
  }

  // ▶ Аккаунти ҳозираро месанҷад (пас аз иваз кардани аккаунт): ном, ID,
  //   архив ва ғ. — аз аккаунти нав. Саҳифаҳои акси фаврӣ ҳангоми кушодан.
  Future<void> ensureAccount() async {
    final before = myId;
    await _ensureUser();
    if (before != myId) {
      notifyListeners();
      refresh();
    }
  }

  // ▶ Паёмҳои як чатро аз нав мегирад (бе "хондашуда" кардан).
  Future<void> reloadChat(int chatId) async {
    final res = await _service.getMessages(chatId);
    if (!res.isSuccess) return;
    _applyMessages(chatId, res.data ?? []);
    notifyListeners();
  }

  // ▶ Аксро дидашуда қайд мекунад.
  Future<void> markInstantViewed(int messageId) async {
    await _ensureUser();
    await _loadViewedInstants();
    if (!_viewedInstants.add(messageId)) return;
    notifyListeners();
    await _store?.saveViewedInstants(_viewedInstants);
  }

  Future<void> _loadViewedInstants() async {
    if (_viewedInstantsLoaded || _store == null) return;
    _viewedInstants = await _store!.viewedInstants();
    _viewedInstantsLoaded = true;
  }

  // ---------------- Таърихи аксҳои фаврӣ ----------------

  // ▶ Таърихи аксҳои фаврии ман (⊞).
  Future<List<Map<String, dynamic>>> instantHistory() async {
    await _ensureUser();
    return _store!.instantHistory();
  }

  // ▶ Аксро ба таърих илова мекунад.
  Future<void> addInstantToHistory(Map<String, dynamic> item) async {
    // Аввал аккаунти ҳозираро месанҷем — то акс ба архиви каси дигар наравад.
    await _ensureUser();
    await _store?.addInstant(item);
  }

  // ▶ ҲАЛҚАИ СТОРИС: null — сторис нест; true — нодида (ранга); false — ҳама дида (хокистарӣ).
  bool? storyRing(String userId) {
    final list = (stories[userId] ?? []).where((s) => s.isActive).toList();
    if (list.isEmpty) return null;
    return list.any((s) => !_viewedStories.contains(s.id));
  }

  // ▶ Оё ин сторисро дидаам?
  bool isStoryViewed(int storyId) => _viewedStories.contains(storyId);

  // ▶ Сторисҳои фаъоли корбар (кӯҳна → нав).
  List<StoryItem> storiesOf(String userId) =>
      (stories[userId] ?? []).where((s) => s.isActive).toList();

  // ▶ Сторис дида шуд: дар дастгоҳ + ба backend.
  Future<void> markStoryViewed(StoryItem s) async {
    if (!_viewedStories.add(s.id)) return;
    notifyListeners();
    await _store?.saveViewedStories(_viewedStories);
    await _service.addStoryView(s.id);
  }
}
