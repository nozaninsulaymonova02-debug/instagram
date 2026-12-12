// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ДОХИЛИ ЯК ЧАТ (саҳифаи паёмҳо).
// Аз боло ба поён: _header (аватар, ном, 📞 🎥 ⓘ) → _pinnedBar (паёми pin-шуда)
// → _messagesList (паёмҳо + санаҳо) → _requestBar/_blockedBar → _replyPreview → _composer.
// _composer: 📷 | "Паём..." | 🎤 🖼 😊 ⊕.  ⊕ → _showMore (Сабтшудаҳо, Ҷойгиршавӣ, Расм ...).
// Амалҳо бо паём (реаксия, ҷавоб, forward, нусха, pin, unsend) → _onAction.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Равзанаи як чат:
//  - сарлавҳа: аватар, ном, 📞 занг, 🎥 видео, ⓘ маълумот
//  - паёми pin-шуда дар боло
//  - паёмҳо (матн, сурат, reels, овоз), реаксия, ҷавоб, фиристодан ба..., pin, бекор кардан
//  - поён: 😊 emoji | матн | 🎤 овоз | 🖼 сурат/видео | стикер
//    дар телефон (Android/iOS) дар чап тугмаи 📷 (акси фаврӣ).
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/widgets/snack.dart';
import 'package:team3/pages/chat/services/chat_notifications.dart';
import 'package:team3/pages/chat/services/api_response.dart';
import 'package:team3/pages/chat/services/auth_service.dart';
import 'package:team3/pages/chat/view_models/call_controller.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/services/chat_service.dart';
import 'package:team3/pages/chat/services/media_saver.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/models/chat_theme.dart';
import 'package:team3/pages/chat/views/attach/camera_capture_page.dart';
import 'package:team3/pages/chat/views/call/call_page.dart';
import 'package:team3/pages/chat/views/attach/draw_page.dart';
import 'package:team3/pages/chat/views/attach/location_picker.dart';
import 'package:team3/pages/chat/views/attach/saved_picker.dart';
import 'package:team3/pages/chat/views/instant/instant_camera_page.dart';
import 'package:team3/pages/chat/views/instant/instant_viewer_page.dart';
import 'package:team3/pages/chat/widgets/chat_info_panel.dart';
import 'package:team3/pages/chat/widgets/emoji_picker.dart';
import 'package:team3/pages/chat/widgets/forward_dialog.dart';
import 'package:team3/pages/chat/widgets/message_bubble.dart';
import 'package:team3/pages/chat/widgets/time_ago.dart';
import 'package:team3/pages/chat/widgets/user_avatar.dart';
import 'package:team3/pages/chat/widgets/story_avatar.dart';
import 'package:team3/shared/i18n/app_language.dart';

// ▶ САҲИФАИ ЧАТ (як ҳамсуҳбат).
class ChatRoomView extends StatefulWidget {
  final ChatItem chat;

  /// Дар экрани хурд — тугмаи "ақиб" нишон дода мешавад.
  final bool showBack;

  /// Агар дода шавад — тугмаи "ақиб" инро даъват мекунад (на Navigator.pop).
  /// Барои равзанаи хурди "Паёмҳо" (ChatDock) дар web.
  final VoidCallback? onBack;

  /// Равзанаи хурд: панели ⓘ ҳамчун саҳифаи алоҳида, на дар паҳлӯ.
  final bool compact;

  const ChatRoomView({
    super.key,
    required this.chat,
    this.showBack = true,
    this.onBack,
    this.compact = false,
  });

  @override
  State<ChatRoomView> createState() => _ChatRoomViewState();
}

class _ChatRoomViewState extends State<ChatRoomView>
    with WidgetsBindingObserver {
  final _service = ChatService();
  final _c = ChatController.instance;
  final _input = TextEditingController();
  final _focus = FocusNode();
  final _picker = ImagePicker();
  final _recorder = AudioRecorder();
  Timer? _timer;
  Timer? _recTimer;

  List<ChatMessage> _messages = []; // бе паёмҳои-реаксия (барои нишон додан)
  // ▶ Реаксияҳо аз backend: messageId → { userId → (emoji, id-и паёми реаксия) }.
  Map<int, Map<String, (String, int)>> _serverReactions = {};
  // ▶ Мавзӯи чат аз охирин паёми "🎨theme:" (ё интихоби нав то омадани ҷавоб).
  String? _serverTheme;
  // ▶ Фони чат аз охирин паёми "🖼bg:" (ё интихоби нав то омадани ҷавоб).
  String? _serverBg;
  ChatBackground get _background => ChatBackground.byName(
    _c.backgroundOverride[widget.chat.chatId] ?? _serverBg,
  );
  ChatTheme get _theme =>
      ChatTheme.byName(_c.themeOverride[widget.chat.chatId] ?? _serverTheme);
  bool _loading = true;
  bool _sending = false;
  bool _showInfo = false;
  ChatMessage? _replyTo;

  bool _recording = false;
  Duration _recDuration = Duration.zero;

  // ▶ "МЕНАВИСАД..." ва "ДИДА ШУД" (паёмҳои хизматӣ, нигаред ChatMessage.isSignal).
  List<ChatMessage> _raw = []; // ҳамаи паёмҳо, бо хизматиҳо
  bool _iAmTyping = false;
  int? _typingMsgId;
  Timer? _typingIdle;
  bool _theyTyping = false;
  int? _seenUpTo; // ҳамсуҳбат то ин паём дид
  bool _seenSending = false;
  final Set<int> _deleting = {};
  // Маркери "менависад"-и ҳамсуҳбат кай бори аввал дида шуд (соати дастгоҳ).
  final Map<int, DateTime> _typingFirstSeen = {};

  // ▶ АККАУНТЕ, КИ ИН ЧАТРО КУШОД. chatId барои ҳар ду тараф як аст, бинобар ин
  //   агар аккаунт иваз шавад, ин равзана набояд ба номи аккаунти нав паёмҳоро
  //   "хондашуда" кунад ё "Дида шуд"/"менависад" фиристад.
  String? _owner;
  bool get _isOwner => _owner != null && _owner == _c.myId;

  Future<bool> _ownerStillActive() async {
    final uid = await AuthService().currentUserId();
    _owner ??= uid;
    return uid != null && uid == _owner;
  }

  // ▶ Камера танҳо дар телефон (на web).
  /// Камера танҳо дар телефон (на web, на компютер).
  bool get _hasCamera =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  // ▶ Экрани хеле калон — панели ⓘ дар тарафи рост.
  bool get _wide =>
      !widget.compact && MediaQuery.of(context).size.width >= 1100;

  // ▶ ЧАТ ДАР ЭКРАН АСТ? MainShell саҳифаҳоро дар IndexedStack нигоҳ медорад,
  //   бинобар ин чат дар таби дигар ҳам зинда аст. Танҳо вақте ки корбар онро
  //   воқеан мебинад, паёмҳо "хондашуда" мешаванд (вагарна badge пайдо намешуд).
  bool _onScreen = true;
  bool _appVisible = true;
  bool get _visible => _onScreen && _appVisible;

  // ▶ Тугмаи "ақиб": callback (ChatDock) ё Navigator.
  void _goBack() => widget.onBack != null
      ? widget.onBack!()
      : Navigator.of(context).maybePop();

  // ▶ Ба контроллер мегӯяд, ки ин чат ҳоло дар экран аст (барои огоҳиҳо).
  void _syncActive() {
    final id = widget.chat.chatId;
    if (_visible && _isOwner) {
      _c.activeChatId = id;
      ChatNotifications.clear(id); // огоҳии ин чат аз панел нест мешавад
      if (_c.banner.value?.chat.chatId == id) _c.banner.value = null;
    } else if (_c.activeChatId == id) {
      _c.activeChatId = null;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final s = WidgetsBinding.instance.lifecycleState;
    _appVisible = s == null || _isVisibleState(s);
    _load();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _load());
  }

  static bool _isVisibleState(AppLifecycleState s) =>
      s == AppLifecycleState.resumed || s == AppLifecycleState.inactive;

  // ▶ Таби MainShell иваз шуд (TickerMode хомӯш = саҳифа пинҳон).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final v = TickerMode.valuesOf(context).enabled;
    if (v == _onScreen) return;
    _onScreen = v;
    _syncActive();
    if (v) _load(); // баргашт ба чат → хондашуда
  }

  // ▶ Барнома / таби браузер пинҳон ё боз шуд.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final v = _isVisibleState(state);
    if (v == _appVisible) return;
    _appVisible = v;
    _syncActive();
    if (v) _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_c.activeChatId == widget.chat.chatId) _c.activeChatId = null;
    _typingIdle?.cancel();
    if (_iAmTyping) {
      _iAmTyping = false;
      // бе await: сервис ба mounted вобаста нест. Танҳо агар аккаунт ҳамон бошад.
      _ownerStillActive().then((ok) {
        if (ok) _deleteMyTyping();
      });
    }
    _timer?.cancel();
    _recTimer?.cancel();
    _recorder.dispose();
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  // ▶ ПАЁМҲОРО АЗ СЕРВЕР МЕГИРАД (ва хондашуда қайд мекунад).
  Future<void> _load() async {
    // Аккаунт иваз шуд → ин равзана дигар кор намекунад.
    if (!await _ownerStillActive()) {
      _timer?.cancel();
      return;
    }
    final res = await _service.getMessages(widget.chat.chatId);
    if (!mounted || !_isOwner) return;
    if (res.isSuccess) {
      final list = res.data ?? [];
      // Паёмҳои-реаксия аз кӯҳна ба нав: охиринаш барои ҳар корбар мемонад.
      final reacts = <int, Map<String, (String, int)>>{};
      for (final m in list.reversed) {
        final r = m.reaction;
        if (r == null) continue;
        final byUser = reacts[r.target] ??= {};
        if (r.emoji.isEmpty) {
          byUser.remove(m.userId);
        } else {
          byUser[m.userId] = (r.emoji, m.messageId);
        }
      }
      final themeMsg = list.where((m) => m.isTheme);
      final serverTheme = themeMsg.isEmpty ? null : themeMsg.first.themeName;
      if (serverTheme != null &&
          serverTheme == _c.themeOverride[widget.chat.chatId]) {
        _c.themeOverride.remove(widget.chat.chatId);
      }
      final bgMsg = list.where((m) => m.isBackground);
      final serverBg = bgMsg.isEmpty ? null : bgMsg.first.backgroundName;
      if (serverBg != null &&
          serverBg == _c.backgroundOverride[widget.chat.chatId]) {
        _c.backgroundOverride.remove(widget.chat.chatId);
      }
      final myId = _c.myId;
      ChatMessage? theirTyping;
      ChatMessage? theirLast; // охирин паёми воқеии ҳамсуҳбат
      int seenUpTo = 0;
      int mySeen = 0;
      final instantIds = {
        for (final m in list)
          if (m.isInstant) m.messageId,
      };
      for (final m in list) {
        if (m.userId == myId) {
          final t = m.seenTarget ?? 0;
          if (t > mySeen) mySeen = t;
          continue;
        }
        if (m.isTyping) {
          theirTyping ??= m;
        } else if (m.isSeen) {
          final t = m.seenTarget ?? 0;
          if (t > seenUpTo) seenUpTo = t;
        } else if (!m.isInstant && !instantIds.contains(m.reaction?.target)) {
          theirLast ??= m;
        }
      }
      // "Менависад": маркер аз охирин паёми ӯ навтар ва на зиёда аз 30 сония.
      var typing = false;
      if (theirTyping != null &&
          (theirLast == null || theirTyping.messageId > theirLast.messageId)) {
        final first = _typingFirstSeen.putIfAbsent(
          theirTyping.messageId,
          DateTime.now,
        );
        typing = DateTime.now().difference(first).inSeconds < 30;
      }
      setState(() {
        _raw = list;
        _serverTheme = serverTheme;
        _serverBg = serverBg;
        // Аксҳои фаврӣ дар чат нестанд — онҳо дар "Аксҳои фаврӣ" (⊞).
        _messages = list
            .where((m) => !m.isReaction && !m.isSignal && !m.isInstant)
            .toList();
        _serverReactions = reacts;
        _theyTyping = typing;
        _seenUpTo = seenUpTo == 0 ? null : seenUpTo;
        _loading = false;
      });
      // Маркерҳои кӯҳнаи "менависам"-и ман (масалан, пас аз фиристодан).
      if (!_iAmTyping) _deleteMyTyping();
      _theirLastId = theirLast?.messageId ?? 0;
      _mySeenId = mySeen;
      _syncActive();
      // Хондашуда танҳо он паёмҳое мешаванд, ки дар экран дида шуданд
      // (_checkVisible пас аз сохтани экран ва ҳангоми scroll).
      await _c.onMessagesLoaded(widget.chat.chatId, list, markRead: false);
      WidgetsBinding.instance.addPostFrameCallback((_) => _afterLayout());
    } else {
      setState(() => _loading = false);
    }
  }

  // ▶ Реаксияи ман ба паём (аз backend, вагарна аз дастгоҳ).
  String? _myReaction(int messageId) =>
      _serverReactions[messageId]?[_c.myId]?.$1 ?? _c.reactions[messageId];

  // ▶ Ҳамаи реаксияҳои паём (ман + ҳамсуҳбат) барои нишон додан зери паём.
  String? _reactionsText(int messageId) {
    final set = <String>{
      ...?_serverReactions[messageId]?.values.map((e) => e.$1),
      if (_serverReactions[messageId]?[_c.myId] == null &&
          _c.reactions[messageId] != null)
        _c.reactions[messageId]!,
    };
    return set.isEmpty ? null : set.join(' ');
  }

  // ▶ РЕАКСИЯ → backend (тарафи дигар мебинад). emoji холӣ = бекор кардан.
  Future<void> _sendReaction(int messageId, String emoji) async {
    final old = _serverReactions[messageId]?[_c.myId]?.$2;
    await _c.setReaction(messageId, emoji.isEmpty ? null : emoji);
    if (emoji.isNotEmpty) {
      final res = await _service.sendMessage(
        widget.chat.chatId,
        text: ChatMessage.encodeReaction(messageId, emoji),
      );
      if (!mounted) return;
      if (!res.isSuccess) {
        showSnack(context, res.errorMessage, error: true);
        return;
      }
    }
    // Паёми-реаксияи кӯҳнаро нест мекунем (иваз ё бекор кардан).
    if (old != null) await _service.deleteMessage(old);
    await _load();
  }

  // ---------------- Тадриҷан хондан ----------------
  // Паёми нахонда танҳо вақте "хондашуда" мешавад, ки поёни он дар экран
  // намоён шавад. Чат аз аввалин паёми нахонда кушода мешавад ва ҳангоми
  // scroll ба поён рақами badge яктогӣ кам мешавад.
  final _viewportKey = GlobalKey();
  final Map<int, GlobalKey> _unreadKeys = {};
  bool _jumpedToUnread = false;
  int _theirLastId = 0;
  int _mySeenId = 0;

  // ▶ Бори аввал → ба аввалин паёми нахонда; баъд санҷиши намоён.
  void _afterLayout() {
    if (!mounted) return;
    if (!_jumpedToUnread && _messages.isNotEmpty) {
      _jumpedToUnread = true;
      final seen = _c.seenOf(widget.chat.chatId);
      // _messages аз нав ба кӯҳна → аввалин нахонда = охирин дар ин тартиб.
      ChatMessage? first;
      for (final m in _messages) {
        if (m.userId != _c.myId && m.messageId > seen) first = m;
      }
      final ctx = first == null ? null : _unreadKeys[first.messageId];
      if (ctx?.currentContext != null) {
        // reverse: alignment 1.0 = болои экран.
        Scrollable.ensureVisible(ctx!.currentContext!, alignment: 1.0);
        WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisible());
        return;
      }
    }
    _checkVisible();
  }

  // ▶ Кадом паёмҳои нахонда ҳоло дар экран ҳастанд → то ҳамон хондашуда.
  void _checkVisible() {
    if (!mounted || !_visible || !_isOwner) return;
    final vp = _viewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (vp == null || !vp.hasSize) return;
    final view = vp.localToGlobal(Offset.zero) & vp.size;
    var maxId = 0;
    for (final e in _unreadKeys.entries) {
      final ro = e.value.currentContext?.findRenderObject() as RenderBox?;
      if (ro == null || !ro.attached || !ro.hasSize) continue;
      final r = ro.localToGlobal(Offset.zero) & ro.size;
      // Поёни паём дар экран → паём хонда шуд.
      if (r.bottom <= view.bottom + 1 &&
          r.bottom >= view.top &&
          e.key > maxId) {
        maxId = e.key;
      }
    }
    final chatId = widget.chat.chatId;
    if (maxId > 0) _c.markSeenUpTo(chatId, maxId);
    final seen = _c.seenOf(chatId);
    _unreadKeys.removeWhere((id, _) => id <= seen);
    // Ҳама то охирин паёми ӯ дида шуд → "Дида шуд" ба ҳамсуҳбат.
    if (_theirLastId > _mySeenId && seen >= _theirLastId) {
      _mySeenId = _theirLastId;
      _sendSeen(_theirLastId);
    }
  }

  // ---------------- "Менависад..." / "Дида шуд" ----------------

  // ▶ Матн иваз шуд → маркери "менависам" (як бор), 8 сония хомӯшӣ → нест.
  void _onInputChanged(String v) {
    setState(() {});
    if (v.trim().isEmpty) {
      _stopTyping();
      return;
    }
    _typingIdle?.cancel();
    _typingIdle = Timer(const Duration(seconds: 8), _stopTyping);
    if (_iAmTyping || !_isOwner) return;
    _iAmTyping = true;
    _service.sendMessage(widget.chat.chatId, text: ChatMessage.typingMark).then(
      (res) {
        if (res.isSuccess && res.data != null) _typingMsgId = res.data;
        // Агар дар ин миён фиристод/қатъ кард — фавран нест.
        if (!_iAmTyping) _deleteMyTyping();
      },
    );
  }

  // ▶ Қатъи "менависам" (фиристодан, холӣ кардани майдон, хомӯшӣ).
  Future<void> _stopTyping() async {
    _typingIdle?.cancel();
    if (!_iAmTyping) return;
    _iAmTyping = false;
    await _deleteMyTyping();
  }

  // ▶ Ҳамаи маркерҳои "менависам"-и манро аз сервер нест мекунад.
  Future<void> _deleteMyTyping() async {
    final ids = <int>{
      ?_typingMsgId,
      for (final m in _raw)
        if (m.userId == _c.myId && m.isTyping) m.messageId,
    };
    _typingMsgId = null;
    for (final id in ids) {
      if (_deleting.add(id)) await _service.deleteMessage(id);
    }
  }

  // ▶ "Дида шуд" то паёми [messageId]; маркерҳои кӯҳнаи ман нест мешаванд.
  Future<void> _sendSeen(int messageId) async {
    if (_seenSending) return;
    _seenSending = true;
    try {
      if (!await _ownerStillActive()) return;
      final old = [
        for (final m in _raw)
          if (m.userId == _c.myId && m.isSeen) m.messageId,
      ];
      final res = await _service.sendMessage(
        widget.chat.chatId,
        text: ChatMessage.encodeSeen(messageId),
      );
      if (!res.isSuccess) return;
      for (final id in old) {
        if (_deleting.add(id)) await _service.deleteMessage(id);
      }
    } finally {
      _seenSending = false;
    }
  }

  // ---------------- Фиристодан ----------------

  // ▶ ФИРИСТОДАНИ МАТН (бо reply, агар интихоб шуда бошад).
  Future<void> _sendText() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    final body = _replyTo == null
        ? text
        : ChatMessage.encodeReply(_replyTo!, text);
    setState(() => _sending = true);
    _stopTyping();
    final res = await _service.sendMessage(widget.chat.chatId, text: body);
    if (!mounted) return;
    setState(() => _sending = false);
    if (res.isSuccess) {
      _input.clear();
      setState(() => _replyTo = null);
      await _load();
    } else {
      showSnack(context, res.errorMessage, error: true);
    }
  }

  // ▶ ФИРИСТОДАНИ ФАЙЛ (сурат/видео аз галерея ё камера).
  /// [confirm] — аввал пешнамоиш бо тугмаи ✈ (овоз — бе он, чунки дар
  /// сатри сабт тугмаи фиристодан аллакай ҳаст).
  //   [voiceSeconds] — паёми овозӣ (нишонаи «🎤voice»); видео — «🎬video».
  //   Нишона лозим аст, чунки сервер номи файлро бе васеъшавӣ нигоҳ медорад.
  Future<void> _sendFile(
    XFile file, {
    bool confirm = true,
    int? voiceSeconds,
  }) async {
    final bytes = await file.readAsBytes();
    final name = file.name.isNotEmpty ? file.name : 'file';
    if (confirm) {
      if (!mounted) return;
      final ok = await _confirmAttachment(bytes: bytes, fileName: name);
      if (ok != true || !mounted) return;
    }
    setState(() => _sending = true);
    final lower = name.toLowerCase();
    final isVideo = const [
      '.mp4',
      '.mov',
      '.webm',
      '.mkv',
      '.avi',
      '.3gp',
    ].any(lower.endsWith);
    final mark = voiceSeconds != null
        ? ChatMessage.encodeVoice(voiceSeconds)
        : isVideo
        ? ChatMessage.videoMark
        : null;
    final text = _replyTo == null
        ? mark
        : ChatMessage.encodeReply(_replyTo!, mark ?? '');
    final res = await _service.sendFileBytes(
      widget.chat.chatId,
      bytes,
      name,
      text: text,
    );
    if (!mounted) return;
    setState(() {
      _sending = false;
      _replyTo = null;
    });
    if (res.isSuccess) {
      await _load();
    } else {
      showSnack(context, res.errorMessage, error: true);
    }
  }

  // ▶ Тугмаи 🖼: интихоб аз галерея.
  /// 🖼 Сурат ё видео аз галерея.
  Future<void> _pickGallery() async {
    try {
      final f = await _picker.pickMedia();
      if (f != null) await _sendFile(f);
    } catch (e) {
      if (mounted)
        showSnack(
          context,
          tr('Could not pick a file: $e', 'Не удалось выбрать файл: $e'),
          error: true,
        );
    }
  }

  // ▶ Тугмаи 📷: акси фаврӣ (камераи худӣ).
  /// 📷 Акси фаврӣ (танҳо телефон) — экрани камераи худӣ.
  Future<void> _takePhoto() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const InstantCameraPage()));
    await _load();
  }

  // ▶ МЕНЮИ ⊕: Сабтшудаҳо, Ҷойгиршавӣ, Расм кашидан, Камера, Галерея, Emoji.
  /// ⊕ — амалҳои иловагӣ (бо иконкаҳо).
  void _showMore() {
    Widget item(IconData icon, Color color, String text, VoidCallback onTap) =>
        ListTile(
          leading: CircleAvatar(
            radius: 20,
            backgroundColor: ChatColors.tonalButton,
            child: Icon(icon, color: color),
          ),
          title: Text(text),
          onTap: () {
            Navigator.pop(context);
            onTap();
          },
        );
    showModalBottomSheet(
      context: context,
      backgroundColor: ChatColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              item(
                Icons.bookmark_border,
                ChatColors.textPrimary,
                tr('Saved', 'Сохранённое'),
                _sendSaved,
              ),
              item(
                Icons.place_outlined,
                ChatColors.error,
                tr('Location', 'Местоположение'),
                _sendLocation,
              ),
              item(
                Icons.brush_outlined,
                ChatColors.primary,
                tr('Draw', 'Рисовать'),
                _sendDrawing,
              ),
              if (_hasCamera)
                item(
                  Icons.bolt,
                  ChatColors.link,
                  tr('Instant photo', 'Моментальное фото'),
                  _takePhoto,
                ),
              item(
                Icons.photo_camera_outlined,
                ChatColors.textPrimary,
                tr('Take a photo', 'Снять фото'),
                _cameraPhoto,
              ),
              item(
                Icons.photo_library_outlined,
                ChatColors.success,
                tr('Photo or video from gallery', 'Фото или видео из галереи'),
                _pickGallery,
              ),
              item(
                Icons.emoji_emotions_outlined,
                ChatColors.link,
                'Emoji',
                () async {
                  final e = await pickEmoji(context);
                  if (e != null) {
                    _input.text += e;
                    setState(() {});
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ▶ ⊕ → Сурат бо камера.
  Future<void> _cameraPhoto() async {
    if (!_hasCamera) {
      // Web / компютер: саҳифаи камераи худӣ.
      final f = await openCameraCapture(context);
      if (f != null) {
        final name = 'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
        await _sendFile(
          XFile(f.path, name: name, bytes: await f.readAsBytes()),
        );
      }
      return;
    }
    try {
      final f = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (f != null) await _sendFile(f);
    } catch (e) {
      if (mounted)
        showSnack(
          context,
          tr('Could not open the camera: $e', 'Не удалось открыть камеру: $e'),
          error: true,
        );
    }
  }

  // ▶ Пас аз фиристодан: навсозӣ ё нишон додани хато.
  /// Натиҷаи фиристодан: навсозӣ ё хато.
  Future<void> _after(ApiResponse<int> res) async {
    if (!mounted) return;
    setState(() => _sending = false);
    if (res.isSuccess) {
      await _load();
    } else {
      showSnack(context, res.errorMessage, error: true);
    }
  }

  // ▶ ⊕ → Сабтшудаҳо: пости сабтшуда ба чат.
  /// ⊕ → Сабтшудаҳо → пост ба чат.
  Future<void> _sendSaved() async {
    final ref = await pickSavedPost(context);
    if (ref == null || !mounted) return;
    setState(() => _sending = true);
    await _after(await _service.sendShare(widget.chat.chatId, ref));
  }

  // ▶ ⊕ → Ҷойгиршавӣ: GPS → ба чат.
  /// ⊕ → Ҷойгиршавӣ.
  Future<void> _sendLocation() async {
    final loc = await pickCurrentLocation(context);
    if (loc == null || !mounted) return;
    setState(() => _sending = true);
    await _after(
      await _service.sendMessage(
        widget.chat.chatId,
        text: ChatMessage.encodeLocation(loc.$1, loc.$2, loc.$3),
      ),
    );
  }

  // ▶ ⊕ → Расм кашидан: расм (PNG) → ба чат.
  /// ⊕ → Расм кашидан → PNG ба чат.
  Future<void> _sendDrawing() async {
    final png = await openDrawPage(context);
    if (png == null || !mounted) return;
    final ok = await _confirmAttachment(bytes: png, fileName: 'drawing.png');
    if (ok != true || !mounted) return;
    setState(() => _sending = true);
    await _after(
      await _service.sendFileBytes(
        widget.chat.chatId,
        png,
        'drawing_${DateTime.now().millisecondsSinceEpoch}.png',
      ),
    );
  }

  // ---------------- Овоз ----------------

  // ▶ Тугмаи 🎤: сабти овоз сар мешавад.
  Future<void> _startRecording() async {
    if (!await _recorder.hasPermission()) {
      if (mounted) {
        showSnack(
          context,
          kIsWeb
              ? tr(
                  'No microphone access — in the browser 🔒 → Microphone → Allow',
                  'Нет доступа к микрофону — в браузере 🔒 → Микрофон → Разрешить',
                )
              : tr(
                  'No microphone access — allow it in phone settings',
                  'Нет доступа к микрофону — разрешите в настройках телефона',
                ),
          error: true,
        );
      }
      return;
    }
    // Телефон: .m4a (AAC). Web ва компютер: .wav.
    final mobile =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    final encoder = mobile ? AudioEncoder.aacLc : AudioEncoder.wav;
    var path = '';
    if (!kIsWeb) {
      final dir = await getTemporaryDirectory();
      path =
          '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.${mobile ? 'm4a' : 'wav'}';
    }
    try {
      await _recorder.start(RecordConfig(encoder: encoder), path: path);
    } catch (e) {
      if (mounted) {
        showSnack(
          context,
          tr('Microphone failed: $e', 'Микрофон не сработал: $e'),
          error: true,
        );
      }
      return;
    }
    setState(() {
      _recording = true;
      _recDuration = Duration.zero;
    });
    _recTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _recDuration += const Duration(seconds: 1));
    });
  }

  // ▶ Қатъи сабт: фиристодан ё бекор кардан.
  Future<void> _stopRecording({required bool send}) async {
    _recTimer?.cancel();
    final path = await _recorder.stop();
    setState(() => _recording = false);
    if (!send || path == null) return;
    if (_recDuration < const Duration(seconds: 1)) {
      if (mounted) {
        showSnack(
          context,
          tr(
            'Voice message is too short',
            'Голосовое сообщение слишком короткое',
          ),
          error: true,
        );
      }
      return;
    }
    final mobile =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    final name =
        'voice_${DateTime.now().millisecondsSinceEpoch}.${mobile ? 'm4a' : 'wav'}';
    await _sendFile(
      XFile(path, name: name),
      confirm: false,
      voiceSeconds: _recDuration.inSeconds,
    );
  }

  // ---------------- Амалҳо бо паём ----------------

  // ▶ АМАЛҲО БО ПАЁМ: реаксия, ҷавоб, forward, нусха, pin, unsend, акси фаврӣ.
  Future<void> _onAction(ChatMessage m, MessageAction a) async {
    switch (a) {
      case MessageAction.react:
        final current = _myReaction(m.messageId);
        final e = await pickReaction(context, current: current);
        if (e != null) await _sendReaction(m.messageId, e == current ? '' : e);
      case MessageAction.callBack:
        await _call(m.callLogVideo);
      case MessageAction.reactions:
        await _showReactions(m);
      case MessageAction.reply:
        setState(() => _replyTo = m);
        _focus.requestFocus();
      case MessageAction.forward:
        final to = await pickChatsToForward(
          context,
          exceptChatId: widget.chat.chatId,
        );
        if (to == null || to.isEmpty || !mounted) return;
        final ok = await _service.forwardMany(m, [
          for (final x in to) x.chatId,
        ]);
        if (!mounted) return;
        showSnack(
          context,
          ok == 0
              ? tr('Not sent', 'Не отправлено')
              : to.length == 1
              ? tr(
                  'Sent to ${_c.nameFor(to.first)}',
                  'Отправлено: ${_c.nameFor(to.first)}',
                )
              : tr('Sent to $ok chats', 'Отправлено в чаты: $ok'),
          error: ok == 0,
        );
      case MessageAction.copy:
        showSnack(context, tr('Copied', 'Скопировано'));
      case MessageAction.save:
        showSnack(context, tr('Downloading...', 'Загрузка...'));
        final bytes = await _service.downloadFile(m.file!);
        if (!mounted) return;
        if (bytes == null) {
          showSnack(
            context,
            tr('File not available', 'Файл недоступен'),
            error: true,
          );
          return;
        }
        try {
          final msg = await saveMediaBytes(
            Uint8List.fromList(bytes),
            m.file!.split('/').last,
          );
          if (mounted) showSnack(context, msg);
        } catch (e) {
          if (mounted)
            showSnack(
              context,
              tr('Could not save: $e', 'Не удалось сохранить: $e'),
              error: true,
            );
        }
      case MessageAction.pin:
        await _c.pinMessage(widget.chat.chatId, m.messageId);
      case MessageAction.unsend:
        if (await _confirmUnsend() != true || !mounted) return;
        // Фавран аз экран; агар сервер рад кунад — _load бармегардонад.
        setState(
          () => _messages = _messages
              .where((x) => x.messageId != m.messageId)
              .toList(),
        );
        final res = await _service.deleteMessage(m.messageId);
        if (!mounted) return;
        if (res.isSuccess) {
          if (_c.pinnedMessageOf(widget.chat.chatId) == m.messageId) {
            await _c.pinMessage(widget.chat.chatId, null);
          }
          await _load();
        } else {
          showSnack(context, res.errorMessage, error: true);
          await _load();
        }
      case MessageAction.openInstant:
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => InstantViewerPage(
              message: m,
              chat: widget.chat,
              mine: m.userId == _c.myId,
            ),
          ),
        );
        await _load();
    }
  }

  // ▶ ПЕШНАМОИШ ПЕШ АЗ ФИРИСТОДАН: сурат / видео / файл / стикер + тугмаи ✈.
  Future<bool?> _confirmAttachment({
    Uint8List? bytes,
    String fileName = '',
    String? sticker,
  }) {
    final ext = fileName.split('.').last.toLowerCase();
    const images = {'jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp', 'heic'};
    const videos = {'mp4', 'mov', 'webm', 'mkv', 'avi', '3gp'};
    Widget preview;
    if (sticker != null) {
      preview = Text(sticker, style: const TextStyle(fontSize: 96));
    } else if (bytes != null && images.contains(ext)) {
      preview = ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(bytes, fit: BoxFit.contain),
      );
    } else {
      preview = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            videos.contains(ext)
                ? Icons.movie_outlined
                : Icons.insert_drive_file_outlined,
            size: 72,
            color: ChatColors.textSecondary,
          ),
          const SizedBox(height: 8),
          Text(
            fileName,
            textAlign: TextAlign.center,
            style: const TextStyle(color: ChatColors.textSecondary),
          ),
        ],
      );
    }
    return showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        clipBehavior: Clip.antiAlias,
        backgroundColor: ChatColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420, maxHeight: 560),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 4, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        tr(
                          'To ${_c.nameFor(widget.chat)}',
                          'Кому: ${_c.nameFor(widget.chat)}',
                        ),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: tr('Cancel', 'Отмена'),
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx, false),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(child: preview),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _SendButton(
                    size: 48,
                    theme: _theme,
                    onTap: () => Navigator.pop(ctx, true),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ▶ "РЕАКСИЯҲО": кӣ кадом emoji гузошт (ман / ҳамсуҳбат).
  //   Реаксияи худам → пахш = нест кардан.
  Future<void> _showReactions(ChatMessage m) async {
    final id = m.messageId;
    final byUser = <String, String>{
      for (final e in (_serverReactions[id] ?? {}).entries) e.key: e.value.$1,
    };
    final mine = _myReaction(id);
    if (mine != null) byUser[_c.myId] = mine;
    if (byUser.isEmpty) return;
    // Аввал худам, баъд ҳамсуҳбат.
    final users = byUser.keys.toList()
      ..sort((a, b) => a == _c.myId ? -1 : (b == _c.myId ? 1 : 0));

    final remove = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        clipBehavior: Clip.antiAlias,
        backgroundColor: ChatColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 52,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(
                      tr('Reactions', 'Реакции'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: ChatColors.textPrimary,
                      ),
                    ),
                    Positioned(
                      left: 4,
                      child: IconButton(
                        tooltip: tr('Close', 'Закрыть'),
                        icon: const Icon(Icons.close, size: 28),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: ChatColors.divider),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    for (final u in users)
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 4,
                        ),
                        leading: ClipOval(
                          child: UserAvatar(
                            image: u == _c.myId ? '' : widget.chat.other.image,
                            size: 52,
                          ),
                        ),
                        title: Text(
                          u == _c.myId
                              ? (_c.myUserName.isEmpty
                                    ? tr('You', 'Вы')
                                    : _c.myUserName)
                              : widget.chat.other.userName,
                          style: const TextStyle(
                            color: ChatColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: u == _c.myId
                            ? Text(
                                tr('Tap to remove', 'Нажмите, чтобы удалить'),
                                style: TextStyle(
                                  color: ChatColors.textSecondary,
                                ),
                              )
                            : null,
                        trailing: Text(
                          byUser[u]!,
                          style: const TextStyle(fontSize: 22),
                        ),
                        onTap: u == _c.myId
                            ? () => Navigator.pop(ctx, true)
                            : null,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (remove == true && mounted) await _sendReaction(id, '');
  }

  // ▶ ТАСДИҚИ "БЕКОР КАРДАНИ ФИРИСТОДАН" (мисли Instagram).
  Future<bool?> _confirmUnsend() => showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      clipBehavior: Clip.antiAlias,
      backgroundColor: ChatColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: Column(
                children: [
                  Text(
                    tr('Unsend message?', 'Отменить отправку сообщения?'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ChatColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    tr(
                      'This will remove the message for everyone, but people may have already seen it.',
                      'Сообщение будет удалено для всех, но его могли уже увидеть.',
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ChatColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: ChatColors.divider),
            _dialogButton(
              tr('Unsend', 'Отменить отправку'),
              () => Navigator.pop(ctx, true),
              color: ChatColors.error,
              bold: true,
            ),
            const Divider(height: 1, color: ChatColors.divider),
            _dialogButton(
              tr('Cancel', 'Отмена'),
              () => Navigator.pop(ctx, false),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _dialogButton(
    String text,
    VoidCallback onTap, {
    Color color = ChatColors.textPrimary,
    bool bold = false,
  }) => InkWell(
    onTap: onTap,
    child: SizedBox(
      width: double.infinity,
      height: 48,
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    ),
  );

  // ▶ СЕРВЕРИ ЗАНГИ МАҲАЛЛӢ: IP-и компютер (барои телефон дар ҳамон Wi-Fi).
  Future<void> _callServerSettings() async {
    final call = CallController.instance;
    final c = TextEditingController(text: await call.serverHost() ?? '');
    if (!mounted) return;
    final host = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ChatColors.surface,
        title: Text(tr('Call server', 'Сервер звонков')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              call.localServer
                  ? tr('📡 Connected', '📡 Подключено')
                  : tr(
                      'Not connected — calls go through chat',
                      'Не подключено — звонки идут через чат',
                    ),
              style: TextStyle(
                color: call.localServer
                    ? ChatColors.success
                    : ChatColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: c,
              decoration: InputDecoration(
                hintText: tr(
                  'Computer IP, e.g. 192.168.1.5',
                  'IP компьютера, например 192.168.1.5',
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tr(
                'On the computer: dart run tool/call_server.dart',
                'На компьютере: dart run tool/call_server.dart',
              ),
              style: TextStyle(color: ChatColors.hint, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('Cancel', 'Отмена')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, c.text),
            child: Text(tr('Save', 'Сохранить')),
          ),
        ],
      ),
    );
    if (host == null) return;
    await call.setServerHost(host);
    if (mounted) {
      showSnack(
        context,
        call.localServer
            ? tr(
                '📡 Connected to the call server',
                '📡 Подключено к серверу звонков',
              )
            : tr('Could not connect', 'Не удалось подключиться'),
        error: !call.localServer,
      );
    }
  }

  // ▶ Тугмаҳои 📞/🎥: занг ё видеозанг (WebRTC, call_controller.dart).
  Future<void> _call(bool video) async {
    final err = await CallController.instance.start(
      widget.chat,
      withVideo: video,
    );
    if (!mounted) return;
    if (err != null) {
      showSnack(context, err, error: true);
      return;
    }
    await openCallPage(context);
    // Пас аз занг: сабаб (масалан «Ҷавоб надод», «Пайваст нашуд: …»).
    final s = CallController.instance.status;
    if (mounted && s.isNotEmpty && !CallController.instance.busy) {
      showSnack(
        context,
        s,
        error: s.startsWith(tr('Could not connect', 'Не удалось подключиться')),
      );
    }
  }

  // ▶ Тугмаи ⓘ: маълумоти чат (mute, лақаб, блок, нест кардан).
  void _openInfo() {
    if (_wide) {
      setState(() => _showInfo = !_showInfo);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => Scaffold(
          body: SafeArea(
            child: ChatInfoPanel(
              chat: widget.chat,
              currentTheme: _serverTheme,
              currentBackground: _serverBg,
              onClose: () => Navigator.pop(ctx),
              onDeleted: () {
                Navigator.pop(ctx);
                if (widget.showBack) _goBack();
              },
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- UI ----------------

  // ▶ ТАРҲИ ЭКРАН: ҳамаи қисмҳо аз боло ба поён.
  @override
  Widget build(BuildContext context) {
    final room = ListenableBuilder(
      listenable: _c,
      // Фон — барои тамоми чат: сарлавҳа, паёмҳо ва майдони навиштан.
      builder: (context, _) => AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: _background.decoration,
        child: Column(
          children: [
            _themed(_header()),
            _pinnedBar(),
            Expanded(child: _messagesList()),
            if (_c.blocked.contains(widget.chat.chatId))
              _blockedBar()
            else ...[
              // Дархост: тугмаҳои Блок / Нест кардан / Қабул + майдони навиштан.
              // Вақте ман менависам — чат аз "Дархостҳо" ба "Паёмҳо" мегузарад.
              if (_c.isRequest(widget.chat)) _requestBar(),
              _inputArea(),
            ],
          ],
        ),
      ),
    );
    // ▶ Занги хурд (видеои ӯ) дар кунҷи рости болои ҳамин чат.
    final roomWithCall = Stack(
      children: [
        room,
        const Positioned(right: 12, top: 70, child: CallMiniView()),
      ],
    );
    if (!(_wide && _showInfo)) return roomWithCall;
    return Row(
      children: [
        Expanded(child: roomWithCall),
        const VerticalDivider(width: 1, color: ChatColors.divider),
        SizedBox(
          width: 340,
          child: ChatInfoPanel(
            chat: widget.chat,
            currentTheme: _serverTheme,
            currentBackground: _serverBg,
            onClose: () => setState(() => _showInfo = false),
            onDeleted: () => setState(() => _showInfo = false),
          ),
        ),
      ],
    );
  }

  // ▶ САРЛАВҲА: ← аватар, ном | 📞 🎥 ⓘ.
  // ▶ РАНГИ МАВЗӮЪ барои сарлавҳа ва майдони паём (иконкаҳо, тугмаи ✈).
  //   "Классикӣ" ва "Ором" — рангҳои оддӣ (сафед), то иконкаҳо намоён бошанд.
  Color get _accent => _theme == ChatTheme.classic || _theme == ChatTheme.mono
      ? ChatColors.textPrimary
      : _theme.accent;

  Widget _themed(Widget child) => IconTheme.merge(
    data: IconThemeData(color: _accent),
    child: IconButtonTheme(
      data: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: _accent),
      ),
      child: child,
    ),
  );

  Widget _header() {
    final other = widget.chat.other;
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: ChatColors.divider)),
      ),
      child: Row(
        children: [
          if (widget.showBack)
            IconButton(icon: const Icon(Icons.arrow_back), onPressed: _goBack)
          else
            const SizedBox(width: 8),
          StoryAvatar(user: other, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _c.nameFor(widget.chat),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ChatColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  other.userName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ChatColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          // Пахши дароз ба 📞 → танзими сервери занги маҳаллӣ (IP).
          GestureDetector(
            onLongPress: _callServerSettings,
            child: IconButton(
              tooltip: tr(
                'Call (long press — call server)',
                'Звонок (долгое нажатие — сервер звонков)',
              ),
              icon: const Icon(Icons.call_outlined),
              onPressed: () => _call(false),
            ),
          ),
          IconButton(
            tooltip: tr('Video call', 'Видеозвонок'),
            icon: const Icon(Icons.videocam_outlined),
            onPressed: () => _call(true),
          ),
          IconButton(
            tooltip: tr('Details', 'Информация'),
            icon: Icon(_showInfo ? Icons.info : Icons.info_outline),
            onPressed: _openInfo,
          ),
        ],
      ),
    );
  }

  // ▶ ПАЁМИ PIN-ШУДА (болои паёмҳо).
  Widget _pinnedBar() {
    final id = _c.pinnedMessageOf(widget.chat.chatId);
    if (id == null) return const SizedBox.shrink();
    ChatMessage? m;
    for (final x in _messages) {
      if (x.messageId == id) m = x;
    }
    if (m == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: ChatColors.surface,
        border: Border(bottom: BorderSide(color: ChatColors.divider)),
      ),
      child: Row(
        children: [
          const Icon(Icons.push_pin, size: 16, color: ChatColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              m.preview,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: ChatColors.textPrimary),
            ),
          ),
          GestureDetector(
            onTap: () => _c.pinMessage(widget.chat.chatId, null),
            child: const Icon(Icons.close, size: 18, color: ChatColors.hint),
          ),
        ],
      ),
    );
  }

  // ▶ РӮЙХАТИ ПАЁМҲО + ҷудокунандаи сана ("27 НОЯБ., 20:47").
  Widget _messagesList() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_messages.isEmpty && !_theyTyping) {
      return _EmptyChat(user: widget.chat.other);
    }
    final pinnedId = _c.pinnedMessageOf(widget.chat.chatId);
    final byId = {for (final m in _messages) m.messageId: m};
    // "Дида шуд" — зери охирин паём, агар он аз ман бошад ва ҳамсуҳбат дида бошад.
    final last = _messages.isEmpty ? null : _messages.first;
    final seen =
        last != null &&
        last.userId == _c.myId &&
        _seenUpTo != null &&
        _seenUpTo! >= last.messageId;
    // Рӯйхат аз поён ба боло (reverse). Дар охир (яъне дар боло) — профили
    // ҳамсуҳбат. Агар паём кам бошад, профил дар болои экран меистад
    // (SliverFillRemaining ҷои холиро пур мекунад), мисли Instagram.
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n is ScrollUpdateNotification || n is ScrollEndNotification) {
          _checkVisible();
        }
        return false;
      },
      child: KeyedSubtree(
        key: _viewportKey,
        child: _scrollView(seen, pinnedId, byId),
      ),
    );
  }

  Widget _scrollView(bool seen, int? pinnedId, Map<int, ChatMessage> byId) {
    return CustomScrollView(
      reverse: true,
      // Паёмҳои нахонда пешакӣ сохта шаванд, то ба аввалинашон гузарем.
      cacheExtent: 1500,
      slivers: [
        // reverse: аввалин sliver — дар поёни экран.
        if (_theyTyping)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: _TypingBubble(image: widget.chat.other.image),
            ),
          ),
        if (seen)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(12, 0, 16, 4),
              child: Text(
                tr('Seen', 'Просмотрено'),
                textAlign: TextAlign.right,
                style: TextStyle(color: ChatColors.textSecondary, fontSize: 12),
              ),
            ),
          ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            12,
            12,
            12,
            seen || _theyTyping ? 4 : 12,
          ),
          sliver: SliverList.builder(
            itemCount: _messages.length,
            itemBuilder: (_, i) {
              final m = _messages[i];
              // Рӯйхат аз нав ба кӯҳна аст; паёми "пештара" — i + 1.
              final prev = i + 1 < _messages.length ? _messages[i + 1] : null;
              final showDate =
                  prev == null || m.date.difference(prev.date).inMinutes >= 60;
              // Паёми "мавзӯъ иваз шуд" — сатри хурд дар мобайн.
              if (m.isTheme || m.isBackground) {
                final who = m.userId == _c.myId ? tr('You', 'Вы') : m.userName;
                final label = m.isTheme
                    ? ChatTheme.byName(m.themeName).label
                    : ChatBackground.byName(m.backgroundName).label;
                final text = m.isTheme
                    ? tr(
                        '$who changed the theme to «$label»',
                        '$who: тема изменена на «$label»',
                      )
                    : tr(
                        '$who changed the background to «$label»',
                        '$who: фон изменён на «$label»',
                      );
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: ChatColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                );
              }
              final replyId = m.replyTo?.id;
              final bubble = MessageBubble(
                key: ValueKey(m.messageId),
                message: m,
                mine: m.userId == _c.myId,
                myId: _c.myId,
                otherName: _c.nameFor(widget.chat),
                original: replyId == null ? null : byId[replyId],
                reaction: _reactionsText(m.messageId),
                theme: _theme,
                pinned: pinnedId == m.messageId,
                onAction: (a) => _onAction(m, a),
                myReaction: _myReaction(m.messageId),
                onReact: (e) {
                  final current = _myReaction(m.messageId);
                  _sendReaction(m.messageId, e == current ? '' : e);
                },
              );
              // Паёми нахондаи ҳамсуҳбат — бо калид, то намоёниашро санҷем.
              final unread =
                  m.userId != _c.myId &&
                  m.messageId > _c.seenOf(widget.chat.chatId);
              final Widget item = unread
                  ? KeyedSubtree(
                      key: _unreadKeys.putIfAbsent(m.messageId, GlobalKey.new),
                      child: bubble,
                    )
                  : bubble;
              if (!showDate) return item;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      chatDateLabel(m.date),
                      style: const TextStyle(
                        color: ChatColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  item,
                ],
              );
            },
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: _ProfileHeader(user: widget.chat.other),
          ),
        ),
      ],
    );
  }

  // ▶ ДАРХОСТ: тугмаҳои Блок / Нест кардан / Қабул.
  /// Дархост: шахсе, ки шумо ба ӯ обуна нестед, навиштааст.
  Widget _requestBar() {
    final name = widget.chat.other.userName;
    return SafeArea(
      top: false,
      bottom: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: ChatColors.divider)),
        ),
        child: Column(
          children: [
            Text(
              tr(
                '$name wants to send you a message.',
                '$name хочет отправить вам сообщение.',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ChatColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              tr(
                'Reply or tap «Accept» — the chat moves to «Messages».',
                'Ответьте или нажмите «Принять» — чат перейдёт в «Сообщения».',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(color: ChatColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => _c.toggleBlock(widget.chat.chatId),
                    child: Text(
                      tr('Block', 'Заблокировать'),
                      style: TextStyle(color: ChatColors.error),
                    ),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () async {
                      final err = await _c.deleteChat(widget.chat.chatId);
                      if (!mounted) return;
                      if (err != null) {
                        showSnack(context, err, error: true);
                      } else if (widget.showBack) {
                        Navigator.of(context).maybePop();
                      }
                    },
                    child: Text(
                      tr('Delete', 'Удалить'),
                      style: TextStyle(color: ChatColors.error),
                    ),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => _c.acceptRequest(widget.chat.chatId),
                    child: Text(
                      tr('Accept', 'Принять'),
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ▶ Агар блок бошад — ба ҷои майдони навиштан.
  Widget _blockedBar() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              tr('You blocked this account.', 'Вы заблокировали этот аккаунт.'),
              style: TextStyle(color: ChatColors.textSecondary),
            ),
            TextButton(
              onPressed: () => _c.toggleBlock(widget.chat.chatId),
              child: Text(tr('Unblock', 'Разблокировать')),
            ),
          ],
        ),
      ),
    );
  }

  // ▶ ҚИСМИ ПОЁН: reply + майдони навиштан (ё сабти овоз).
  Widget _inputArea() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_replyTo != null) _replyPreview(),
            _recording ? _recordingBar() : _themed(_composer()),
          ],
        ),
      ),
    );
  }

  // ▶ "Ҷавоб ба ..." болои майдони навиштан (× — бекор).
  Widget _replyPreview() {
    final r = _replyTo!;
    final mine = r.userId == _c.myId;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: ChatColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mine
                      ? tr('Replying to yourself', 'Ответ себе')
                      : tr('Replying to ${r.userName}', 'Ответ ${r.userName}'),
                  style: const TextStyle(
                    color: ChatColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Text(
                  r.preview,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ChatColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            onPressed: () => setState(() => _replyTo = null),
          ),
        ],
      ),
    );
  }

  // ▶ МАЙДОНИ НАВИШТАН: 📷 | Паём... | 🎤 🖼 😊 ⊕ | Фиристодан.
  Widget _composer() {
    final hasText = _input.text.trim().isNotEmpty;
    // Телефон: заминаи пур (pill), мисли Instagram. Web: ҳошиядор.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: _hasCamera ? ChatColors.tonalButton : null,
        borderRadius: BorderRadius.circular(28),
        border: _hasCamera ? null : Border.all(color: ChatColors.border),
      ),
      child: Row(
        children: [
          // Дар барнома (телефон, Windows ...) — 📷 камера → акс ба ҳамин чат;
          // танҳо дар web — 😊.
          if (!kIsWeb)
            Padding(
              padding: const EdgeInsets.all(4),
              child: GestureDetector(
                // 📷 → акс (камера) → пешнамоиш → ба ҳамин чат.
                //   «Акси фаврӣ» дар менюи ⊕ аст.
                onTap: _sending ? null : _cameraPhoto,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: ChatColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.photo_camera,
                    color: ChatColors.white,
                    size: 20,
                  ),
                ),
              ),
            )
          else
            IconButton(
              tooltip: 'Emoji',
              icon: const Icon(Icons.emoji_emotions_outlined),
              onPressed: () async {
                final e = await pickEmoji(context);
                if (e != null) {
                  _input.text += e;
                  setState(() {});
                }
              },
            ),
          Expanded(
            child: TextField(
              controller: _input,
              focusNode: _focus,
              minLines: 1,
              maxLines: 5,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendText(),
              onChanged: _onInputChanged,
              style: const TextStyle(color: ChatColors.textPrimary),
              decoration: InputDecoration(
                hintText: _hasCamera
                    ? tr('Message...', 'Сообщение...')
                    : tr('Message...', 'Напишите сообщение...'),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 14,
                ),
              ),
            ),
          ),
          if (_sending)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (hasText)
            Padding(
              padding: const EdgeInsets.all(4),
              child: _SendButton(onTap: _sendText, theme: _theme),
            )
          else ...[
            IconButton(
              tooltip: tr('Voice message', 'Голосовое сообщение'),
              icon: const Icon(Icons.mic_none),
              onPressed: _startRecording,
            ),
            IconButton(
              tooltip: tr('Photo or video', 'Фото или видео'),
              icon: const Icon(Icons.image_outlined),
              onPressed: _pickGallery,
            ),
            IconButton(
              tooltip: tr('Sticker', 'Стикер'),
              icon: const Icon(Icons.sticky_note_2_outlined),
              onPressed: () async {
                // Стикер = як emoji-и калон ҳамчун паёми алоҳида.
                final e = await pickEmoji(context);
                if (e == null || !mounted) return;
                final ok = await _confirmAttachment(sticker: e);
                if (ok != true) return;
                _input.text = e;
                await _sendText();
              },
            ),
            if (_hasCamera)
              IconButton(
                tooltip: tr('More', 'Ещё'),
                icon: const Icon(Icons.add_circle_outline),
                onPressed: _showMore,
              ),
          ],
        ],
      ),
    );
  }

  // ▶ Ҳангоми сабти овоз: нуқтаи сурх, вақт, бекор/фиристодан.
  Widget _recordingBar() {
    final s = _recDuration.inSeconds;
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: ChatColors.primary,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: tr('Cancel', 'Отмена'),
            icon: const Icon(Icons.delete_outline, color: ChatColors.white),
            onPressed: () => _stopRecording(send: false),
          ),
          const _BlinkingDot(),
          const SizedBox(width: 8),
          Text(
            '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}',
            style: const TextStyle(
              color: ChatColors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: tr('Send', 'Отправить'),
            icon: const Icon(Icons.send, color: ChatColors.white),
            onPressed: () => _stopRecording(send: true),
          ),
        ],
      ),
    );
  }
}

// ▶ Нуқтаи сурхи милт-милткунанда (сабти овоз).
class _BlinkingDot extends StatefulWidget {
  const _BlinkingDot();

  @override
  State<_BlinkingDot> createState() => _BlinkingDotState();
}

class _BlinkingDotState extends State<_BlinkingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _a,
    child: Container(
      width: 10,
      height: 10,
      decoration: const BoxDecoration(
        color: ChatColors.error,
        shape: BoxShape.circle,
      ),
    ),
  );
}

// ▶ Чати холӣ: профил + "Аввалин паёмро фиристед".
class _EmptyChat extends StatelessWidget {
  final ChatUser user;
  const _EmptyChat({required this.user});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _ProfileHeader(user: user),
          Text(
            tr('Send the first message 👋', 'Отправьте первое сообщение 👋'),
            style: TextStyle(color: ChatColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ▶ ПРОФИЛИ ҲАМСУҲБАТ дар болои чат: аватар, ном, "username · Instagram",
//   тугмаи "Дидани профил".
class _ProfileHeader extends StatelessWidget {
  final ChatUser user;
  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StoryAvatar(user: user, size: 96),
          const SizedBox(height: 12),
          Text(
            user.displayName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: ChatColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${user.userName} · Instagram',
            style: const TextStyle(
              color: ChatColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            // TODO(Rajabali): вақте саҳифаи профил тайёр шавад — профили user.id.
            onPressed: () => showSnack(
              context,
              tr('Profile @${user.userName}', 'Профиль @${user.userName}'),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: ChatColors.tonalButton,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              tr('View profile', 'Смотреть профиль'),
              style: TextStyle(
                color: ChatColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ▶ "МЕНАВИСАД..." — аватар + ҳубоби хокистарӣ бо се нуқтаи ҷаҳанда.
class _TypingBubble extends StatefulWidget {
  final String image;
  const _TypingBubble({required this.image});

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ClipOval(child: UserAvatar(image: widget.image, size: 28)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: ChatColors.tonalButton,
            borderRadius: BorderRadius.circular(22),
          ),
          child: AnimatedBuilder(
            animation: _a,
            builder: (_, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [for (var i = 0; i < 3; i++) _dot(i)],
            ),
          ),
        ),
      ],
    );
  }

  // Ҳар нуқта бо таъхир боло мешавад ва равшан мегардад.
  Widget _dot(int i) {
    final t = ((_a.value - i * 0.18) % 1.0);
    final k = t < 0.4 ? (t < 0.2 ? t / 0.2 : (0.4 - t) / 0.2) : 0.0;
    return Padding(
      padding: EdgeInsets.only(left: i == 0 ? 0 : 5),
      child: Transform.translate(
        offset: Offset(0, -3 * k),
        child: Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: Color.lerp(ChatColors.hint, ChatColors.textPrimary, k),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

// ▶ ТУГМАИ ФИРИСТОДАН: доира бо самолётча (мисли Telegram), ранги мавзӯи чат.
class _SendButton extends StatelessWidget {
  final VoidCallback onTap;
  final double size;
  final ChatTheme theme;
  const _SendButton({
    required this.onTap,
    this.size = 38,
    this.theme = ChatTheme.classic,
  });

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tr('Send', 'Отправить'),
    child: Material(
      color: ChatColors.transparent,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: theme.bubble(BorderRadius.circular(size / 2)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(
              Icons.send_rounded,
              color: ChatColors.white,
              size: size * 0.5,
            ),
          ),
        ),
      ),
    ),
  );
}
