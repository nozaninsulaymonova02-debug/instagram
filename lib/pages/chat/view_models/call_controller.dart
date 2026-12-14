// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ЗАНГ ВА ВИДЕОЗАНГ (WebRTC, package flutter_webrtc).
// Сервер API-и занг надорад, бинобар ин «пайвастшавӣ» (signaling) тавассути
// паёмҳои пинҳони чат мегузарад (ChatMessage.callMark):
//   ман занг мезанам → «offer» (SDP) → ӯ қабул мекунад → «answer» (SDP)
//   → видео/овоз рост байни ду дастгоҳ (P2P) меравад, на тавассути сервер.
// Ҳар 3 сония паёмҳои нав санҷида мешаванд (занги даромада, ҷавоб, тамом).
// Пас аз занг дар чат сатри «📞 Видеозанг · 2:15» мемонад.
// Маҳдудият: занг танҳо вақте меояд, ки барномаи тарафи дигар кушода бошад.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/services/chat_service.dart';
import 'package:team3/pages/chat/services/call_background.dart';
import 'package:team3/pages/chat/models/call_effect.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/shared/helpers/story_age.dart';

// ▶ ҲОЛАТИ ЗАНГ.
enum CallState {
  idle, // занг нест
  outgoing, // ман занг задам, интизори ҷавоб
  incoming, // ба ман занг мезананд
  connecting, // қабул шуд, пайваст мешавад
  active, // гап мезанем
}

class CallController extends ChangeNotifier {
  CallController._();
  static final CallController instance = CallController._();

  final _service = ChatService();
  final _c = ChatController.instance;

  CallState state = CallState.idle;
  ChatItem? chat; // бо кӣ
  bool video = false;
  String _callId = '';
  bool _iAmCaller = false;

  /// Матни ҳолат барои экран («Занг мезанад…», «Ҷавоб надод» ва ғ.).
  String status = '';

  // WebRTC
  RTCPeerConnection? _pc;
  MediaStream? _local;
  final localRenderer = RTCVideoRenderer();
  final remoteRenderer = RTCVideoRenderer();
  bool _renderersReady = false;
  bool hasRemoteVideo = false;

  bool micOff = false;
  bool camOff = false;
  bool speakerOn = true;

  /// Экрани занг хурд шуд (тасвир болои чат дар кунҷ).
  bool minimized = false;

  /// Эффекти ман (болои видеои ман) ва эффекти ӯ (болои видеои ӯ).
  CallEffect myEffect = CallEffect.none;
  CallEffect peerEffect = CallEffect.none;
  int _lastFxId = -1;

  // ▶ ЭФФЕКТ: худам фавран мебинам, ба ӯ — сигнали «fx».
  Future<void> setEffect(CallEffect fx) async {
    if (fx == myEffect || !busy) return;
    myEffect = fx;
    notifyListeners();
    await _signal('${ChatMessage.callMark}$_callId:fx:${fx.name}', track: true);
  }

  /// Фони ман (дар худи видео — ҳамсуҳбат бе сигнал мебинад).
  CallBackground myBackground = CallBackground.none;
  bool get backgroundSupported => CallBackgroundService.supported;

  // ▶ ФОН: ба кадрҳои камера дар Android татбиқ мешавад.
  Future<bool> setBackground(CallBackground bg) async {
    final tracks = _local?.getVideoTracks() ?? const <MediaStreamTrack>[];
    if (bg == myBackground || tracks.isEmpty) return false;
    final ok = await CallBackgroundService.apply(tracks.first.id!, bg);
    if (ok) {
      myBackground = bg;
      notifyListeners();
    }
    return ok;
  }

  DateTime? startedAt;
  Timer? _poll;
  Timer? _ringTimeout;
  Timer? _ticker;

  // Паёми offer-и даромада (то қабул).
  ChatMessage? _incomingOffer;
  // Занг-ҳое, ки аллакай дида шуданд (дубора занг намезананд).
  final Set<String> _handled = {};
  // id-и паёмҳои пинҳони ман дар ҳамин занг (пас нест мешаванд).
  final List<int> _mySignalIds = [];

  static const _ice = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
      {'urls': 'stun:stun1.l.google.com:19302'},
    ],
    'sdpSemantics': 'unified-plan',
  };

  bool get busy => state != CallState.idle;

  /// Давомнокӣ «2:15».
  String get durationText {
    final s = startedAt;
    if (s == null) return '';
    final d = DateTime.now().difference(s);
    final mm = d.inMinutes.toString();
    final ss = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  // ▶ ОҒОЗИ ГӮШ ДОДАН: ҳар 3 сония занги даромадаро месанҷад.
  //   (ChatNavIcon / ChatBadgeIcon даъват мекунанд — онҳо ҳамеша дар экран.)
  void startListening() {
    _poll ??= Timer.periodic(Duration(seconds: 3), (_) => _check());
    _connectWs();
  }

  Future<void> _renderers() async {
    if (_renderersReady) return;
    await localRenderer.initialize();
    await remoteRenderer.initialize();
    _renderersReady = true;
  }

  String _newId() =>
      '${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}'
      '${Random().nextInt(1 << 20).toRadixString(36)}';

  // ▶ ПАЁМИ ПИНҲОН мефиристад ва id-ашро нигоҳ медорад.
  //   [track] — SDP (offer/answer): пас аз занг нест карда мешавад.
  //   «end»/«decline» мемонанд, то тарафи дигар онро бинад (дар чат пинҳонанд).
  //   Сервери маҳаллӣ пайваст бошад → тавассути он (фавран, бе паём дар чат).
  Future<bool> _signal(String text, {bool track = false}) async {
    // offer/answer/end/decline — дар формати умумӣ «[[call]]{…}» (ду барнома мефаҳманд).
    text = ChatMessage.toForeignCall(text) ?? text;
    final c = chat;
    if (c == null) return false;
    final ws = _ws;
    if (_wsReady && ws != null) {
      ws.sink.add(jsonEncode({'t': 'signal', 'to': c.other.id, 'text': text}));
      return true;
    }
    return _sendViaChat(text, track: track);
  }

  // ▶ Роҳи пештара: паёми пинҳон дар чат.
  Future<bool> _sendViaChat(String text, {bool track = false}) async {
    text = ChatMessage.toForeignCall(text) ?? text;
    final c = chat;
    if (c == null) return false;
    final res = await _service.sendMessage(c.chatId, text: text);
    if (track && res.isSuccess && res.data is int) _mySignalIds.add(res.data!);
    return res.isSuccess;
  }

  // ▶ МАН ЗАНГ МЕЗАНАМ.
  Future<String?> start(ChatItem to, {required bool withVideo}) async {
    if (busy) return tr('A call is already in progress', 'Звонок уже идёт');
    chat = to;
    video = withVideo;
    _iAmCaller = true;
    _callId = _newId();
    _handled.add(_callId);
    minimized = false;
    state = CallState.outgoing;
    status = tr('Calling…', 'Вызов…');
    notifyListeners();
    try {
      await _setupPeer();
      final offer = await _pc!.createOffer({
        'offerToReceiveAudio': true,
        'offerToReceiveVideo': withVideo,
      });
      await _pc!.setLocalDescription(offer);
      final sdp = await _gatheredSdp();
      final ok = await _signal(
        '${ChatMessage.callMark}$_callId:offer:${withVideo ? 'v' : 'a'}\n'
        '${jsonEncode(sdp)}',
        track: true,
      );
      if (!ok) {
        await _cleanup(log: false);
        return tr('Call failed', 'Не удалось позвонить');
      }
      // 45 сония ҷавоб надод → тамом.
      _ringTimeout = Timer(Duration(seconds: 45), () {
        if (state == CallState.outgoing)
          hangUp(reason: tr('No answer', 'Нет ответа'));
      });
      _fastPoll();
      return null;
    } catch (e) {
      await _cleanup(log: false);
      return tr(
        'Could not open camera/microphone: $e',
        'Не удалось открыть камеру/микрофон: $e',
      );
    }
  }

  // ▶ ҚАБУЛ КАРДАНИ ЗАНГИ ДАРОМАДА.
  Future<void> accept() async {
    final offer = _incomingOffer;
    if (state != CallState.incoming || offer == null) return;
    state = CallState.connecting;
    status = tr('Connecting…', 'Соединение…');
    notifyListeners();
    try {
      await _setupPeer();
      final remote = jsonDecode(offer.callPayload) as Map<String, dynamic>;
      await _pc!.setRemoteDescription(
        RTCSessionDescription(remote['sdp'], remote['type']),
      );
      final answer = await _pc!.createAnswer({});
      await _pc!.setLocalDescription(answer);
      final sdp = await _gatheredSdp();
      await _signal(
        '${ChatMessage.callMark}$_callId:answer\n${jsonEncode(sdp)}',
        track: true,
      );
      _fastPoll();
    } catch (e) {
      // Сабаби дақиқ дар экран (масалан: «Permission denied», SDP нодуруст).
      await hangUp(
        reason: tr('Could not connect: $e', 'Не удалось подключиться: $e'),
      );
    }
  }

  // ▶ РАД КАРДАН.
  Future<void> decline() async {
    if (state != CallState.incoming) return;
    await _signal('${ChatMessage.callMark}$_callId:decline');
    await _cleanup(log: false, deleteSignals: true);
  }

  // ▶ ТАМОМ КАРДАН (ҳар ду тараф).
  Future<void> hangUp({String? reason}) async {
    if (!busy) return;
    final wasActive = startedAt != null;
    status = reason ?? tr('Call ended', 'Звонок завершён');
    await _signal('${ChatMessage.callMark}$_callId:end');
    await _cleanup(log: _iAmCaller || wasActive, deleteSignals: true);
  }

  // ▶ Микрофон / камера / камераи пеш-ақиб / баландгӯяк.
  void toggleMic() {
    micOff = !micOff;
    for (final t in _local?.getAudioTracks() ?? const <MediaStreamTrack>[]) {
      t.enabled = !micOff;
    }
    notifyListeners();
  }

  void toggleCam() {
    camOff = !camOff;
    for (final t in _local?.getVideoTracks() ?? const <MediaStreamTrack>[]) {
      t.enabled = !camOff;
    }
    notifyListeners();
  }

  Future<void> switchCamera() async {
    final tracks = _local?.getVideoTracks() ?? const <MediaStreamTrack>[];
    if (tracks.isEmpty) return;
    try {
      await Helper.switchCamera(tracks.first);
    } catch (_) {
      // Дар компютер одатан як камера аст.
    }
  }

  Future<void> toggleSpeaker() async {
    speakerOn = !speakerOn;
    try {
      await Helper.setSpeakerphoneOn(speakerOn);
    } catch (_) {
      // Дар web/компютер лозим нест.
    }
    notifyListeners();
  }

  void setMinimized(bool v) {
    minimized = v;
    notifyListeners();
  }

  // ---------------- WebRTC ----------------

  // ▶ Камера/микрофон + RTCPeerConnection.
  Future<void> _setupPeer() async {
    await _renderers();
    _local = await navigator.mediaDevices.getUserMedia({
      'audio': true,
      'video': video
          ? {'facingMode': 'user', 'width': 640, 'height': 480}
          : false,
    });
    localRenderer.srcObject = _local;
    _pc = await createPeerConnection(_ice);
    for (final t in _local!.getTracks()) {
      await _pc!.addTrack(t, _local!);
    }
    _pc!.onTrack = (e) {
      if (e.streams.isNotEmpty) {
        remoteRenderer.srcObject = e.streams.first;
        hasRemoteVideo = e.streams.first.getVideoTracks().isNotEmpty;
        notifyListeners();
      }
    };
    _pc!.onConnectionState = (s) {
      if (s == RTCPeerConnectionState.RTCPeerConnectionStateConnected) {
        _onConnected();
      } else if (s == RTCPeerConnectionState.RTCPeerConnectionStateFailed) {
        hangUp(reason: tr('Connection lost', 'Соединение прервано'));
      }
    };
    _pc!.onIceConnectionState = (s) {
      if (s == RTCIceConnectionState.RTCIceConnectionStateConnected ||
          s == RTCIceConnectionState.RTCIceConnectionStateCompleted) {
        _onConnected();
      }
    };
    if (!video) {
      try {
        await Helper.setSpeakerphoneOn(false);
        speakerOn = false;
      } catch (_) {}
    }
  }

  void _onConnected() {
    if (state == CallState.active) return;
    // Таърих: «Занги овозӣ сар шуд» (танҳо зангзананда менависад).
    if (_iAmCaller) {
      // track — пас аз занг нест мешавад (барномаи дигар онро намефаҳмад).
      _sendViaChat(
        '${ChatMessage.callMark}$_callId:start:${video ? 'v' : 'a'}',
        track: true,
      );
    }
    _ringTimeout?.cancel();
    state = CallState.active;
    status = '';
    startedAt = DateTime.now();
    _ticker?.cancel();
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => notifyListeners(),
    );
    notifyListeners();
  }

  // ▶ SDP пас аз ҷамъ шудани ICE (то 3 сония) — як паём, бе trickle.
  Future<Map<String, dynamic>> _gatheredSdp() async {
    final pc = _pc!;
    final done = Completer<void>();
    pc.onIceGatheringState = (s) {
      if (s == RTCIceGatheringState.RTCIceGatheringStateComplete &&
          !done.isCompleted) {
        done.complete();
      }
    };
    if (pc.iceGatheringState ==
        RTCIceGatheringState.RTCIceGatheringStateComplete) {
      if (!done.isCompleted) done.complete();
    }
    await done.future.timeout(const Duration(seconds: 3), onTimeout: () {});
    final d = await pc.getLocalDescription();
    return {'sdp': d?.sdp, 'type': d?.type};
  }

  // ---------------- Signaling (паёмҳои чат) ----------------

  // Ҳангоми занг — ҳар 1.5 сония чати ҳамон одам санҷида мешавад.
  Timer? _fast;
  void _fastPoll() {
    _fast?.cancel();
    _fast = Timer.periodic(
      const Duration(milliseconds: 1500),
      (_) => _checkChat(),
    );
  }

  // ▶ Занги даромада: чатҳои охирин (то 8) санҷида мешаванд.
  bool _checking = false;
  Future<void> _check() async {
    if (_checking || busy || _c.myId.isEmpty) return;
    _checking = true;
    try {
      final chats = _c.chats.take(8).toList();
      for (final ch in chats) {
        final res = await _service.getMessages(ch.chatId);
        if (!res.isSuccess) continue;
        for (final m in res.data ?? const <ChatMessage>[]) {
          if (!m.isCall || m.userId == _c.myId) continue;
          if (m.callKind != 'offer' || _handled.contains(m.callId)) continue;
          _handled.add(m.callId);
          // Танҳо зангҳои нав (то 45 сония).
          // (вақти сервер бе минтақа бошад ҳам дуруст ҳисоб мешавад)
          if (serverAge(m.date).inSeconds > 45) continue;
          // Оё он занг аллакай тамом шудааст?
          final ended = (res.data ?? const <ChatMessage>[]).any(
            (x) =>
                x.isCall &&
                x.callId == m.callId &&
                (x.callKind == 'end' || x.callKind == 'decline'),
          );
          if (ended) continue;
          _incoming(ch, m);
          return;
        }
      }
    } finally {
      _checking = false;
    }
  }

  void _incoming(ChatItem from, ChatMessage offer) {
    chat = from;
    _callId = offer.callId;
    video = offer.callParts.length > 2 && offer.callParts[2] == 'v';
    _iAmCaller = false;
    _incomingOffer = offer;
    minimized = false;
    state = CallState.incoming;
    status = video ? tr('Video call…', 'Видеозвонок…') : tr('Call…', 'Звонок…');
    notifyListeners();
    // Агар 45 сония қабул нашавад — пинҳон.
    _ringTimeout = Timer(const Duration(seconds: 45), () {
      if (state == CallState.incoming) _cleanup(log: false);
    });
    _fastPoll();
  }

  // ▶ Чати ҳамин занг: answer / end / decline.
  bool _busyCheck = false;
  Future<void> _checkChat() async {
    final c = chat;
    if (c == null || _busyCheck || !busy) return;
    _busyCheck = true;
    try {
      final res = await _service.getMessages(c.chatId);
      if (!res.isSuccess) return;
      for (final m in res.data ?? const <ChatMessage>[]) {
        if (!m.isCall || m.callId != _callId || m.userId == _c.myId) continue;
        if (await _onPeerSignal(m)) return;
      }
    } catch (_) {
      // Дафъаи дигар.
    } finally {
      _busyCheck = false;
    }
  }

  // ▶ СИГНАЛИ ҲАМСУҲБАТ (аз чат ё аз сервери маҳаллӣ): answer / decline / end.
  //   true → занг тамом шуд.
  Future<bool> _onPeerSignal(ChatMessage m) async {
    switch (m.callKind) {
      case 'answer':
        if (_iAmCaller && state == CallState.outgoing) {
          state = CallState.connecting;
          status = tr('Connecting…', 'Соединение…');
          notifyListeners();
          final remote = jsonDecode(m.callPayload) as Map<String, dynamic>;
          await _pc?.setRemoteDescription(
            RTCSessionDescription(remote['sdp'], remote['type']),
          );
        }
      case 'fx':
        // Аз чат ҳамаи «fx»-ҳо меоянд — танҳо навтаринро (id калонтар).
        if (m.messageId != 0 && m.messageId <= _lastFxId) return false;
        if (m.messageId != 0) _lastFxId = m.messageId;
        final fx = CallEffect.byName(
          m.callParts.length > 2 ? m.callParts[2] : '',
        );
        if (fx != peerEffect) {
          peerEffect = fx;
          notifyListeners();
        }
      case 'decline':
        if (!busy) return true;
        status = tr('Declined', 'Отклонено');
        await _cleanup(log: true, deleteSignals: true);
        return true;
      case 'end':
        if (!busy) return true;
        status = tr('Call ended', 'Звонок завершён');
        await _cleanup(deleteSignals: true);
        return true;
    }
    return false;
  }

  // =================== СЕРВЕРИ ЗАНГИ МАҲАЛЛӢ ===================
  // tool/call_server.dart (WebSocket, порт 8090). Агар пайваст бошад, сигналҳо
  // фавран ва бе паём дар чат мераванд; агар не — роҳи пештара (чат).

  static const _hostKey = 'call_server_host';
  WebSocketChannel? _ws;
  bool _wsReady = false;
  Timer? _wsRetry;

  /// Ба сервери маҳаллӣ пайваст аст? (дар экран: «📡 маҳаллӣ»)
  bool get localServer => _wsReady;

  /// Суроғаи сервер: web → ҳамон компютер; телефон → IP аз танзимот.
  Future<String?> serverHost() async {
    final p = await SharedPreferences.getInstance();
    final saved = p.getString(_hostKey) ?? '';
    if (saved.isNotEmpty) return saved;
    if (kIsWeb) return Uri.base.host.isEmpty ? 'localhost' : Uri.base.host;
    return null;
  }

  // ▶ IP-и компютер барои телефон (холӣ → хомӯш).
  Future<void> setServerHost(String host) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_hostKey, host.trim());
    _closeWs();
    await _connectWs();
  }

  void _closeWs() {
    _wsRetry?.cancel();
    _ws?.sink.close();
    _ws = null;
    _wsReady = false;
  }

  // ▶ ПАЙВАСТ ба ws://<host>:8090 + «hello» (кӣ ҳастам).
  Future<void> _connectWs() async {
    if (_ws != null || _c.myId.isEmpty) return;
    final host = await serverHost();
    if (host == null || host.isEmpty) return;
    final h = host.contains(':') ? host : '$host:8090';
    try {
      final ch = WebSocketChannel.connect(Uri.parse('ws://$h'));
      _ws = ch;
      await ch.ready;
      ch.sink.add(jsonEncode({'t': 'hello', 'id': _c.myId}));
      _wsReady = true;
      notifyListeners();
      ch.stream.listen(
        _onWs,
        onDone: _wsLost,
        onError: (_) => _wsLost(),
        cancelOnError: true,
      );
    } catch (_) {
      _wsLost();
    }
  }

  // Пайваст канда шуд → баъд аз 5 сония боз.
  void _wsLost() {
    _ws = null;
    if (_wsReady) {
      _wsReady = false;
      notifyListeners();
    }
    _wsRetry?.cancel();
    _wsRetry = Timer(const Duration(seconds: 5), _connectWs);
  }

  // ▶ ПАЁМ АЗ СЕРВЕР: сигнали ҳамсуҳбат ё «ӯ офлайн аст».
  Future<void> _onWs(dynamic raw) async {
    Map<String, dynamic> j;
    try {
      j = jsonDecode('$raw') as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final text = '${j['text'] ?? ''}';
    if (j['t'] == 'offline') {
      // Ӯ ба сервер пайваст нест → тавассути чат (роҳи пештара).
      await _sendViaChat(
        text,
        track:
            text.contains(':offer:') ||
            text.contains(':answer') ||
            text.contains('"t":"offer"') ||
            text.contains('"t":"answer"'),
      );
      return;
    }
    if (j['t'] != 'signal') return;
    final from = '${j['from']}';
    final m = ChatMessage(
      messageId: 0,
      chatId: chat?.chatId ?? 0,
      userId: from,
      userName: '',
      userImage: '',
      text: ChatMessage.normalizeText(text, 0),
      file: null,
      date: DateTime.now(),
    );
    if (!m.isCall) return;
    if (m.callKind == 'offer') {
      if (busy || _handled.contains(m.callId)) return;
      _handled.add(m.callId);
      final ch = await _chatWithUser(from);
      if (ch != null) _incoming(ch, m);
      return;
    }
    if (busy && m.callId == _callId) await _onPeerSignal(m);
  }

  // ▶ Чат бо корбар (аз рӯйхат ё create-chat — сервер мавҷударо медиҳад).
  Future<ChatItem?> _chatWithUser(String userId) async {
    for (final c in _c.chats) {
      if (c.other.id == userId) return c;
    }
    await _c.refresh();
    for (final c in _c.chats) {
      if (c.other.id == userId) return c;
    }
    return null;
  }

  // ▶ ТОЗА КАРДАН: камера, пайваст, таймерҳо; сатри «📞 …» дар чат.
  Future<void> _cleanup({bool log = true, bool deleteSignals = false}) async {
    _fast?.cancel();
    _ringTimeout?.cancel();
    _ticker?.cancel();
    final secs = startedAt == null
        ? 0
        : DateTime.now().difference(startedAt!).inSeconds;
    final c = chat;
    final signals = List<int>.of(_mySignalIds);
    _mySignalIds.clear();
    try {
      if (myBackground != CallBackground.none) {
        for (final t
            in _local?.getVideoTracks() ?? const <MediaStreamTrack>[]) {
          await CallBackgroundService.apply(t.id!, CallBackground.none);
        }
      }
      for (final t in _local?.getTracks() ?? const <MediaStreamTrack>[]) {
        await t.stop();
      }
      await _local?.dispose();
      await _pc?.close();
    } catch (_) {}
    _local = null;
    _pc = null;
    if (_renderersReady) {
      localRenderer.srcObject = null;
      remoteRenderer.srcObject = null;
    }
    hasRemoteVideo = false;
    micOff = false;
    camOff = false;
    myEffect = CallEffect.none;
    myBackground = CallBackground.none;
    peerEffect = CallEffect.none;
    _lastFxId = -1;
    _incomingOffer = null;
    startedAt = null;
    state = CallState.idle;
    minimized = false;
    notifyListeners();
    if (c == null) return;
    // Сатри таърих: танҳо зангзананда менависад (то ду бор нашавад).
    if (log && _iAmCaller) {
      await _service.sendMessage(
        c.chatId,
        text: ChatMessage.encodeCallLog(video: video, seconds: secs),
      );
    }
    // SDP-ҳои калон дар чат намемонанд.
    if (deleteSignals) {
      for (final s in signals) {
        await _service.deleteMessage(s);
      }
    }
    _c.reloadChat(c.chatId);
  }
}
