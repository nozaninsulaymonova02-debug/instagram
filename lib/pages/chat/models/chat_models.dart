// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: МОДЕЛҲОИ ЧАТ (маълумот аз сервер → объектҳои Dart).
// ChatUser — корбар; ChatItem — як чат; ChatMessage — як паём;
import 'package:team3/shared/i18n/app_language.dart';

// SharedType/SharedRef — пост/reels/ҳикояи мубодилашуда.
// Backend reply/instant/share/location надорад, бинобар ин онҳо дар сатри аввали
// матни паём бо аломатҳо навишта мешаванд: "↪", "⚡instant", "🔗", "📍loc:".
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
import 'dart:convert';

// ▶ КОРБАР (id, логин, ном, сурат).
/// Корбари кӯтоҳ (дар рӯйхати чат ва "Паёми нав").
class ChatUser {
  final String id;
  final String userName;
  final String fullName;
  final String image;

  const ChatUser({
    required this.id,
    required this.userName,
    this.fullName = '',
    this.image = '',
  });

  // ▶ Ном барои нишон додан (ном ё логин).
  String get displayName =>
      fullName.trim().isNotEmpty ? fullName.trim() : userName;

  /// Аз /FollowingRelationShip/get-subscriptions
  factory ChatUser.fromSubscription(Map<String, dynamic> j) {
    final u = (j['userShortInfo'] as Map?)?.cast<String, dynamic>() ?? {};
    return ChatUser(
      id: u['userId']?.toString() ?? '',
      userName: u['userName']?.toString() ?? '',
      fullName: u['fullname']?.toString() ?? '',
      image: u['userPhoto']?.toString() ?? '',
    );
  }

  /// Аз /User/get-users
  factory ChatUser.fromUserSearch(Map<String, dynamic> j) => ChatUser(
    id: j['id']?.toString() ?? '',
    userName: j['userName']?.toString() ?? '',
    fullName: j['fullName']?.toString() ?? '',
    image: j['avatar']?.toString() ?? '',
  );
}

// ▶ ЯК ЧАТ: chatId + ҳамсуҳбат (other).
/// Як чат аз /Chat/get-chats. [other] — тарафи дигар (на ман).
class ChatItem {
  final int chatId;
  final ChatUser other;

  const ChatItem({required this.chatId, required this.other});

  factory ChatItem.fromJson(Map<String, dynamic> j, String myId) {
    final iAmSender = j['sendUserId']?.toString() == myId;
    final p = iAmSender ? 'receive' : 'send';
    return ChatItem(
      chatId: j['chatId'] as int,
      other: ChatUser(
        id: j['${p}UserId']?.toString() ?? '',
        userName: j['${p}UserName']?.toString() ?? '',
        image: j['${p}UserImage']?.toString() ?? '',
      ),
    );
  }
}

// ▶ НАВЪИ ПАЁМ: матн, сурат, видео, овоз, файл.
enum MessageKind {
  text,
  image,
  video,
  voice,
  file;

  // Бо забони интихобшуда (Танзимот → Забон).
  String get label => switch (this) {
    text => tr('Message', 'Сообщение'),
    image => tr('📷 Photo', '📷 Фото'),
    video => tr('🎬 Video', '🎬 Видео'),
    voice => tr('🎤 Voice message', '🎤 Голосовое сообщение'),
    file => tr('📎 File', '📎 Файл'),
  };
}

// ▶ ЯК ПАЁМ аз сервер.
/// Паём аз /Chat/get-chat-by-id
class ChatMessage {
  final int messageId;
  final int chatId;
  final String userId;
  final String userName;
  final String userImage;
  final String text;
  final String? file;
  final DateTime date;

  const ChatMessage({
    required this.messageId,
    required this.chatId,
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.text,
    required this.file,
    required this.date,
  });

  bool get hasFile => file != null && file!.isNotEmpty;

  String get _ext {
    final f = file?.toLowerCase() ?? '';
    final i = f.lastIndexOf('.');
    return i < 0 ? '' : f.substring(i + 1);
  }

  // ▶ Навъи паём аз рӯи васеъшавии файл (.jpg, .mp4, .m4a ...).
  /// Навъи паём аз рӯи васеъшавии файл.
  /// Овоз: .m4a/.aac (телефон), .wav (web), .ogg/.mp3/.opus.
  // Сервер номи файлро ба GUID иваз мекунад (баъзан бе васеъшавӣ), бинобар ин
  // овоз ва видео нишонаи пинҳон доранд: «🎤voice:<сония>», «🎬video».
  static const voiceMark = '🎤voice';
  static const videoMark = '🎬video';

  // ▶ Сатри нишонаро барои паёми овозӣ месозад.
  static String encodeVoice(int seconds) => '$voiceMark:$seconds';

  bool get isVoiceMarked => text.contains(voiceMark);
  bool get isVideoMarked => text.contains(videoMark);

  /// Давомнокии овоз аз нишона (сония), агар бошад.
  int? get voiceSeconds {
    final i = text.indexOf('$voiceMark:');
    if (i < 0) return null;
    final rest = text.substring(i + voiceMark.length + 1).split('\n').first;
    return int.tryParse(rest.trim());
  }

  /// Навъ аз ном маълум нест (бе васеъшавӣ ва бе нишона) → аз муҳтаво месанҷем.
  bool get kindUncertain =>
      hasFile &&
      !kindOverrides.containsKey(file) &&
      !isVoiceMarked &&
      !isVideoMarked &&
      (_ext.isEmpty || _ext.length > 5);

  /// Навъҳое, ки аз муҳтавои файл муайян шуданд (MediaSniffer) — барои ҳама ҷо:
  /// ҳубоб, рӯйхати чатҳо, «Медиа» дар маълумоти чат.
  static final Map<String, MessageKind> kindOverrides = {};

  MessageKind get kind {
    if (!hasFile) return MessageKind.text;
    final known = kindOverrides[file];
    if (known != null) return known;
    if (isVoiceMarked) return MessageKind.voice;
    if (isVideoMarked) return MessageKind.video;
    const images = {'jpg', 'jpeg', 'png', 'gif', 'webp', 'heic', 'bmp'};
    const videos = {'mp4', 'mov', 'webm', 'mkv', 'avi', '3gp'};
    const voices = {'m4a', 'aac', 'wav', 'ogg', 'mp3', 'opus'};
    if (images.contains(_ext)) return MessageKind.image;
    if (videos.contains(_ext)) return MessageKind.video;
    if (voices.contains(_ext)) return MessageKind.voice;
    // Бе васеъшавӣ (GUID) — одатан сурат аст.
    if (_ext.isEmpty || _ext.length > 5) return MessageKind.image;
    return MessageKind.file;
  }

  bool get isImage => kind == MessageKind.image;

  // ---------------- Ҷавоб (reply) ----------------
  // Сервер reply надорад, бинобар ин он дар худи матн навишта мешавад:
  //   "↪ #<messageId> userName: иқтибос" + "\n" + "матни паём"
  // Ҳамин тавр тарафи дигар ҳам reply-ро мебинад. ID барои нишон додани
  // худи паёми аслӣ (сурат/reels) болои ҷавоб истифода мешавад.
  static const replyMark = '↪ ';

  // ▶ ҶАВОБ (reply): матнро бо иқтибос месозад.
  static String encodeReply(ChatMessage to, String text) {
    final quote = to.preview;
    final oneLine = quote.replaceAll('\n', ' ');
    final short = oneLine.length > 60
        ? '${oneLine.substring(0, 60)}…'
        : oneLine;
    return '$replyMark#${to.messageId} ${to.userName}: $short\n$text';
  }

  // ---------------- Мубодила (пост / reels / ҳикоя) ----------------
  // Сатри аввал: "🔗<type>:<id>:<ownerUserName>", баъд матни ихтиёрӣ.
  static const shareMark = '🔗';

  // ▶ МУБОДИЛА: "🔗post:12:user" + матн.
  static String encodeShare(SharedRef ref, [String text = '']) =>
      '$shareMark${ref.type.name}:${ref.id}:${ref.owner}'
      '${text.trim().isEmpty ? '' : '\n${text.trim()}'}';

  // Формати сеюм (бе 🔗): «reel:32» / «post:12» / «share:reel:32» — ҳамон мубодила.
  static final _bareShare = RegExp(
    r'^(?:share:)?(?:reel|post|story):\d+(?::.*)?$',
  );

  bool get isShared =>
      text.startsWith(shareMark) || _bareShare.hasMatch(_firstLine.trim());

  // ▶ Аз матн пост/reels/ҳикояро мехонад.
  SharedRef? get sharedRef {
    if (!isShared) return null;
    final line = text.startsWith(shareMark)
        ? _firstLine.substring(shareMark.length)
        : _firstLine.trim();
    var p = line.split(':');
    // Формати барномаи гурӯҳ: «🔗share:reel:46» → «reel:46».
    if (p.isNotEmpty && p.first == 'share') p = p.sublist(1);
    if (p.length < 2) return null;
    final type = SharedType.values.where((t) => t.name == p[0]);
    final id = int.tryParse(p[1]);
    if (type.isEmpty || id == null) return null;
    return SharedRef(
      type.first,
      id,
      p.length > 2 ? p.sublist(2).join(':') : '',
    );
  }

  // ---------------- Реаксия (ба backend) ----------------
  // Сервер реаксия надорад, бинобар ин реаксия ҳамчун паёми махсус фиристода
  // мешавад: "💟react:<messageId>:<emoji>" (emoji холӣ = бекор кардан).
  // Дар чат ҳамчун ҳубоб нишон дода намешавад — зери паёми аслӣ мемонад.
  // Ҳамин тавр тарафи дигар ҳам реаксияро мебинад.
  static const reactionMark = '💟react:';

  // ▶ РЕАКСИЯ → матни паём.
  static String encodeReaction(int targetId, String emoji) =>
      '$reactionMark$targetId:$emoji';

  bool get isReaction => text.startsWith(reactionMark);

  // ▶ Аз матн: ба кадом паём ва кадом emoji.
  ({int target, String emoji})? get reaction {
    if (!isReaction) return null;
    final rest = text.substring(reactionMark.length);
    final i = rest.indexOf(':');
    if (i < 0) return null;
    final id = int.tryParse(rest.substring(0, i));
    return id == null
        ? null
        : (target: id, emoji: rest.substring(i + 1).trim());
  }

  // ---------------- "Менависад..." ва "Дида шуд" ----------------
  // API ин ҳолатҳоро надорад, бинобар ин паёмҳои махсуси пинҳон фиристода
  // мешаванд (дар чат ва рӯйхат нишон дода намешаванд):
  //  "⌨typing"        — ман менависам; ҳангоми фиристодан/қатъ нест мешавад.
  //  "👁seen:<msgId>" — ман то ҳамин паём дидам; кӯҳнааш нест мешавад.
  static const typingMark = '⌨typing';
  static const seenMark = '👁seen:';

  // ▶ "ДИДА ШУД" → матни паём.
  static String encodeSeen(int messageId) => '$seenMark$messageId';

  // Сервер ё клавиатура метавонад фосила ё "️" (👁️) илова кунад —
  // бе онҳо месанҷем, то маркер ҳеҷ гоҳ ҳамчун ҳубоб нишон дода нашавад.
  String get _plain => text.replaceAll('️', '').trim();

  bool get isTyping => _plain.startsWith(typingMark);
  bool get isSeen => _plain.startsWith(seenMark);

  /// ID-и паёме, ки то он дида шуд.
  int? get seenTarget =>
      isSeen ? int.tryParse(_plain.substring(seenMark.length).trim()) : null;

  /// Паёми хизматии пинҳон (typing / seen).
  bool get isSignal => isTyping || isSeen || isNote || (isCall && !isCallLog);

  // ---------------- ЗАМЕТКА (барои дӯстон) ----------------
  // «📝note:<JSON>» — заметкаи ман ба чати ҳар дӯст (API нест). Дар чат пинҳон;
  // дар қатори заметкаҳои ӯ намоён. Холӣ («📝note:») — заметка нест карда шуд.
  static const noteMark = '📝note:';

  // Мисли typing/seen: сервер ё клавиатура метавонад фосила ё "️" (📝️)
  // илова кунад — бе онҳо месанҷем, то заметка ҳеҷ гоҳ ҳамчун код намонад.
  // Барномаҳои дигар бо ҳамин сервер заметкаро ҳамчун [[note]]{"t":"..."}
  // мефиристанд — онро ҳам заметка мешуморем.
  static const otherNoteMark = '[[note]]';

  bool get isNote =>
      _plain.startsWith(noteMark.replaceAll('️', '')) ||
      _plain.startsWith(otherNoteMark);

  String get notePayload {
    if (_plain.startsWith(otherNoteMark)) {
      return _plain.substring(otherNoteMark.length);
    }
    if (!isNote) return '';
    // Аз матни аслӣ (emoji-ҳои дохили заметка бетағйир мемонанд).
    final start = text.indexOf(':');
    return start < 0 ? '' : text.substring(start + 1).trim();
  }

  // ---------------- ЗАНГ ВА ВИДЕОЗАНГ ----------------
  // Сервер занг надорад — пайвастшавии WebRTC тавассути паёмҳои пинҳон:
  //  «📞call:<id>:offer:<v|a>\n<SDP json>»  — занг мезанам (v — видео);
  //  «📞call:<id>:answer\n<SDP json>»       — қабул кардам;
  //  «📞call:<id>:end» / «📞call:<id>:decline» — тамом / рад;
  //  «📞call:<id>:log:<v|a>:<сония>»         — дар чат: «📞 Занг · 2:15».
  static const callMark = '📞call:';

  bool get isCall => _plain.startsWith(callMark);

  // ▶ Қисмҳои сатри аввал: [id, навъ, ...].
  List<String> get callParts => isCall
      ? _plain.split('\n').first.substring(callMark.length).split(':')
      : const [];

  String get callId => callParts.isEmpty ? '' : callParts[0];
  String get callKind => callParts.length < 2 ? '' : callParts[1];

  /// Сатрҳои таърихи занг дар чат: «start» (сар шуд) ва «log» (тамом/бепосух).
  bool get isCallLog => isCall && (callKind == 'log' || callKind == 'start');
  bool get isCallStart => isCall && callKind == 'start';

  /// Сатри таърих: видео буд?
  bool get callLogVideo => callParts.length > 2 && callParts[2] == 'v';

  /// Сатри таърих: давомнокӣ (сония); 0 — бепосух.
  int get callLogSeconds =>
      callParts.length > 3 ? int.tryParse(callParts[3]) ?? 0 : 0;

  /// Матни баъд аз сатри аввал (SDP).
  String get callPayload => _afterFirstLine;

  // ▶ Матни «📞 Занги видеоӣ · 2:15» / «Занги бепосух».
  String get callLogText {
    final p = callParts;
    final video = p.length > 2 && p[2] == 'v';
    if (isCallStart) {
      return video
          ? tr('🎥 Video call started', '🎥 Видеозвонок начат')
          : tr('📞 Audio call started', '📞 Аудиозвонок начат');
    }
    final secs = p.length > 3 ? int.tryParse(p[3]) ?? 0 : 0;
    final name = video
        ? tr('Video call', 'Видеозвонок')
        : tr('Audio call', 'Аудиозвонок');
    if (secs <= 0) return tr('📞 $name · missed', '📞 $name · пропущен');
    final mm = (secs ~/ 60).toString();
    final ss = (secs % 60).toString().padLeft(2, '0');
    return '📞 $name · $mm:$ss';
  }

  // Маркерҳо бе "️" ва фосила муқоиса мешаванд (браузер/сервер
  // метавонад 🖼 ↔ 🖼️ иваз кунад) — то ҳарду тараф ҳамон фон/мавзӯъро бинанд.
  static String _strip(String s) => s.replaceAll('️', '').trim();
  String get _mark => _strip(text);

  // ---------------- Фони чат ----------------
  // "🖼bg:<ном>" — дар чат ҳамчун сатри системавӣ нишон дода мешавад.
  static const backgroundMark = '🖼bg:';

  // ▶ ФОН → матни паём.
  static String encodeBackground(String name) => '$backgroundMark$name';

  bool get isBackground => _mark.startsWith(_strip(backgroundMark));

  String? get backgroundName => isBackground
      ? _mark.substring(_strip(backgroundMark).length).trim()
      : null;

  // ---------------- Мавзӯи чат ----------------
  // "🎨theme:<ном>" — дар чат ҳамчун сатри системавӣ нишон дода мешавад.
  static const themeMark = '🎨theme:';

  // ▶ МАВЗӮЪ → матни паём.
  static String encodeTheme(String name) => '$themeMark$name';

  bool get isTheme => _mark.startsWith(_strip(themeMark));

  String? get themeName =>
      isTheme ? _mark.substring(_strip(themeMark).length).trim() : null;

  // ---------------- Ҷойгиршавӣ ----------------
  // Сатри аввал: "📍loc:<lat>,<lng>", баъд номи ҷой (ихтиёрӣ).
  static const locationMark = '📍loc:';

  // ▶ ҶОЙГИРШАВӢ: "📍loc:lat,lng" + ном.
  static String encodeLocation(double lat, double lng, [String label = '']) =>
      '$locationMark${lat.toStringAsFixed(6)},${lng.toStringAsFixed(6)}'
      '${label.trim().isEmpty ? '' : '\n${label.trim()}'}';

  bool get isLocation => text.startsWith(locationMark);

  // ▶ Аз матн координатҳоро мехонад.
  (double, double)? get location {
    if (!isLocation) return null;
    final p = _firstLine.substring(locationMark.length).split(',');
    if (p.length != 2) return null;
    final lat = double.tryParse(p[0]);
    final lng = double.tryParse(p[1]);
    return (lat == null || lng == null) ? null : (lat, lng);
  }

  String get _firstLine =>
      text.contains('\n') ? text.substring(0, text.indexOf('\n')) : text;

  String get _afterFirstLine =>
      text.contains('\n') ? text.substring(text.indexOf('\n') + 1) : '';

  // ▶ Оё паём ҷавоб аст?
  bool get isReply => text.startsWith(replyMark) && text.contains('\n');

  // ---------------- Акси фаврӣ (instant) ----------------
  // Сурат + матн бо аломати "⚡instant" дар сатри аввал. 24 соат намоён аст.
  static const instantMark = '⚡instant';
  static const instantLifetime = Duration(hours: 24);

  // ▶ АКСИ ФАВРӢ: "⚡instant" + имзо.
  static String encodeInstant(String caption) =>
      caption.trim().isEmpty ? instantMark : '$instantMark\n${caption.trim()}';

  // Барномаи гурӯҳ: «📸instant:<groupId>:<имзо>» — ҳамон акси фаврӣ.
  bool get isInstant =>
      text.startsWith(instantMark) || text.startsWith('📸instant:');

  String get instantCaption {
    if (text.startsWith('📸instant:')) {
      final rest = text.substring('📸instant:'.length);
      final i = rest.indexOf(':');
      return i < 0 ? '' : rest.substring(i + 1);
    }
    return text.contains('\n') ? text.substring(text.indexOf('\n') + 1) : '';
  }

  DateTime get instantExpiresAt => date.add(instantLifetime);

  // ▶ Акси фаврӣ дигар нест намешавад — ҳамеша боз дидан мумкин
  //   (хоҳиши даста). [instantLifetime] танҳо барои қисмҳои архив
  //   («Охирин 24 соат» / «Пештар») истифода мешавад.
  bool get isInstantExpired => false;

  // ▶ Аз матн маълумоти reply-ро мехонад (ба кадом паём).
  /// Иқтибос: (id-и паёми аслӣ, муаллиф, матн) ё null.
  ({int? id, String user, String quote})? get replyTo {
    if (!isReply) return null;
    var line = _firstLine.substring(replyMark.length);
    int? id;
    if (line.startsWith('#')) {
      final sp = line.indexOf(' ');
      if (sp > 1) {
        id = int.tryParse(line.substring(1, sp));
        line = line.substring(sp + 1);
      }
    }
    final i = line.indexOf(': ');
    return i < 0
        ? (id: id, user: '', quote: line)
        : (id: id, user: line.substring(0, i), quote: line.substring(i + 2));
  }

  // ---------------- Паёми фиристодашуда (forward) ----------------
  // Сатри аввал "⏩fwd", баъд матни паёми аслӣ. Болои ҳубоб: "Паёми фиристодашуда".
  static const forwardMark = '⏩fwd';

  // ▶ FORWARD → матни паём.
  static String encodeForward(String body) =>
      body.isEmpty ? forwardMark : '$forwardMark\n$body';

  bool get isForwarded => text.startsWith(forwardMark);

  // ▶ Матни тозаи паём (бе аломатҳои махсус).
  /// Матни паём бе аломатҳои махсус (reply, instant, share, location, forward).
  String get body {
    final b = _rawBody;
    if (!isVoiceMarked && !isVideoMarked) return b;
    // Нишонаҳои «🎤voice» / «🎬video» дар ҳубоб нишон дода намешаванд.
    return b
        .split('\n')
        .where((l) => !l.startsWith(voiceMark) && !l.startsWith(videoMark))
        .join('\n')
        .trim();
  }

  String get _rawBody {
    if (isForwarded) return _afterFirstLine;
    if (isInstant) return instantCaption;
    if (isReply || isShared || isLocation) return _afterFirstLine;
    return text;
  }

  // ▶ Матни кӯтоҳ барои рӯйхати чатҳо.
  /// Матни кӯтоҳ барои рӯйхати чатҳо.
  String get preview {
    if (isCallLog) return callLogText;
    if (isTheme) return tr('🎨 Chat theme changed', '🎨 Тема чата изменена');
    if (isBackground)
      return tr('🖼 Chat background changed', '🖼 Фон чата изменён');
    final r = reaction;
    if (r != null) {
      return r.emoji.isEmpty
          ? tr('Reaction removed', 'Реакция удалена')
          : tr('Reaction ${r.emoji}', 'Реакция ${r.emoji}');
    }
    if (isInstant) return tr('⚡ Instant photo', '⚡ Моментальное фото');
    final s = sharedRef;
    if (s != null) {
      return '${s.type.label}${s.owner.isEmpty ? '' : ' ${tr('from', 'от')} @${s.owner}'}';
    }
    if (isLocation) return tr('📍 Location', '📍 Местоположение');
    return body.isNotEmpty ? body : kind.label;
  }

  // ▶ ФАЪОЛИЯТ барои рӯйхати чатҳо (мисли Instagram):
  //   "Ба паёми шумо ❤️ гузошт", "Шумо: салом", "Сурат фиристод", ...
  String activity({required bool mine}) {
    if (isCallLog) return callLogText;
    if (isTheme) {
      return mine
          ? tr('You changed the chat theme', 'Вы изменили тему чата')
          : tr('Changed the chat theme', 'Изменил(а) тему чата');
    }
    if (isBackground) {
      return mine
          ? tr('You changed the chat background', 'Вы изменили фон чата')
          : tr('Changed the chat background', 'Изменил(а) фон чата');
    }
    final r = reaction;
    if (r != null) {
      if (r.emoji.isEmpty) {
        return mine
            ? tr('You removed a reaction', 'Вы удалили реакцию')
            : tr('Removed a reaction', 'Удалил(а) реакцию');
      }
      return mine
          ? tr(
              'You reacted ${r.emoji} to a message',
              'Вы отреагировали ${r.emoji} на сообщение',
            )
          : tr(
              'Reacted ${r.emoji} to your message',
              'Отреагировал(а) ${r.emoji} на ваше сообщение',
            );
    }
    if (mine) return tr('You: $preview', 'Вы: $preview');
    if (isInstant)
      return tr('⚡ Sent an instant photo', '⚡ Отправил(а) моментальное фото');
    final s = sharedRef;
    if (s != null) {
      return switch (s.type) {
        SharedType.post => tr('Sent a post', 'Отправил(а) публикацию'),
        SharedType.reel => tr('Sent a reel', 'Отправил(а) Reels'),
        SharedType.story => tr('Sent a story', 'Отправил(а) историю'),
      };
    }
    if (isLocation) return tr('Sent a location', 'Отправил(а) местоположение');
    if (isReply)
      return tr(
        'Replied to your message: $body',
        'Ответил(а) на ваше сообщение: $body',
      );
    if (body.isEmpty) {
      return switch (kind) {
        MessageKind.image => tr('Sent a photo', 'Отправил(а) фото'),
        MessageKind.video => tr('Sent a video', 'Отправил(а) видео'),
        MessageKind.voice => tr(
          'Sent a voice message',
          'Отправил(а) голосовое сообщение',
        ),
        MessageKind.file => tr('Sent a file', 'Отправил(а) файл'),
        MessageKind.text => preview,
      };
    }
    return preview;
  }

  // Барномаи дигари гурӯҳ нишонаҳоро бо аломати ноаёни U+2063 менависад:
  //  «⁣reel:46», «⁣post:12», «⁣react:N:❤️», «⁣voice:7», «⁣call:a:missed:0».
  // Онҳоро ба формати худамон мегардонем, то ҳамчун корт/занг/реаксия намоён шаванд.
  static String normalizeText(String raw, int id, [DateTime? date]) {
    final t = raw.replaceAll(RegExp('^[⁣​‌‍⁠﻿]+'), '');
    // Заметкаи барномаи дигар: «[[note]]{"t":"матн"}» → «📝note:{…}».
    if (t.startsWith(_otherNoteMark)) return _otherNote(t, date);
    if (t.startsWith(_otherCallMark)) return _fromForeignCall(t, id);
    // Дигар нишонаҳои техникии он барнома («[[…]]{…}») — пинҳон:
    // ҳамчун сигнали занг, ки дар чат нишон дода намешавад.
    if (RegExp(r'^\[\[\w+\]\]').hasMatch(t)) return '${callMark}x$id:foreign';
    if (t == raw) return raw;
    if (RegExp(r'^(?:reel|post|story):\d+').hasMatch(t)) return '$shareMark$t';
    if (t.startsWith('react:')) return '💟$t';
    if (t.startsWith('voice:')) return '🎤$t';
    final call = RegExp(r'^call:([va]):(\w+):(\d+)').firstMatch(t);
    if (call != null) {
      final secs = call.group(2) == 'missed' ? '0' : call.group(3);
      return '${callMark}t$id:log:${call.group(1)}:$secs';
    }
    return t;
  }

  static const _otherNoteMark = '[[note]]';

  // ---------------- Занг бо барномаи дигари гурӯҳ ----------------
  // Он барнома: «[[call]]{"t":"offer","id":"…","v":true,"sdp":"v=0…"}».
  // Мо дохилан «📞call:<id>:offer:v\n{"sdp":…,"type":"offer"}» дорем —
  // ҳангоми гирифтан ба формати мо, ҳангоми фиристодан ба формати онҳо.
  static const _otherCallMark = '[[call]]';

  static String _fromForeignCall(String t, int msgId) {
    Map<String, dynamic>? j;
    try {
      final d = jsonDecode(t.substring(_otherCallMark.length));
      if (d is Map<String, dynamic>) j = d;
    } catch (_) {}
    final id = (j?['id'] ?? '').toString().replaceAll(':', '');
    if (j == null || id.isEmpty) return '${callMark}x$msgId:foreign';
    final kind = (j['t'] ?? '').toString().toLowerCase();
    final sdp = j['sdp']?.toString();
    switch (kind) {
      case 'offer' when sdp != null:
        final v = j['v'] == true || j['video'] == true;
        return '$callMark$id:offer:${v ? 'v' : 'a'}\n'
            '${jsonEncode({'sdp': sdp, 'type': 'offer'})}';
      case 'answer' when sdp != null:
        return '$callMark$id:answer\n${jsonEncode({'sdp': sdp, 'type': 'answer'})}';
      case 'decline' || 'reject' || 'busy':
        return '$callMark$id:decline';
      case 'end' || 'hangup' || 'bye' || 'cancel':
        return '$callMark$id:end';
    }
    return '$callMark$id:foreign';
  }

  /// Сигнали занги мо → формати барномаи дигар (null — тарҷума лозим нест:
  /// fx, start ва ғ. танҳо барои барномаи мо).
  static String? toForeignCall(String ours) {
    if (!ours.startsWith(callMark)) return null;
    final nl = ours.indexOf('\n');
    final head = (nl < 0 ? ours : ours.substring(0, nl)).substring(
      callMark.length,
    );
    final p = head.split(':');
    if (p.length < 2) return null;
    final id = p[0];
    String? sdp;
    if (nl >= 0) {
      try {
        sdp = (jsonDecode(ours.substring(nl + 1)) as Map)['sdp']?.toString();
      } catch (_) {}
    }
    final Map<String, dynamic> j = switch (p[1]) {
      'offer' => {
        't': 'offer',
        'id': id,
        'v': p.length > 2 && p[2] == 'v',
        'sdp': sdp,
      },
      'answer' => {'t': 'answer', 'id': id, 'sdp': sdp},
      'decline' => {'t': 'decline', 'id': id},
      'end' => {'t': 'end', 'id': id},
      _ => const {},
    };
    if (j.isEmpty) return null;
    return '$_otherCallMark${jsonEncode(j)}';
  }

  /// Сатри таърихи занг дар формати умумӣ: «⁣call:v:missed:0» / «⁣call:a:ended:75»
  /// (барномаи дигар онро ҳамчун корти занг нишон медиҳад, мо — ҳам).
  static String encodeCallLog({required bool video, required int seconds}) =>
      '⁣call:${video ? 'v' : 'a'}:${seconds <= 0 ? 'missed' : 'ended'}:$seconds';

  // ▶ «[[note]]{"t":"aaa"}» → заметкаи мо. Вақт нест → вақти паём (24 соат аз он).
  //   Холӣ («[[note]]» / {"t":""}) → заметка нест карда шуд.
  static String _otherNote(String t, DateTime? date) {
    final rest = t.substring(_otherNoteMark.length).trim();
    var text = rest;
    Map<String, dynamic>? j;
    try {
      final d = jsonDecode(rest);
      if (d is Map<String, dynamic>) j = d;
    } catch (_) {}
    if (j != null) text = (j['t'] ?? j['text'] ?? '').toString();
    if (text.trim().isEmpty) return noteMark;
    return '$noteMark${jsonEncode({'text': text, 'color': j?['color'] is int ? j!['color'] : 0, 'createdAt': (j?['createdAt'] ?? (date ?? DateTime.now()).toIso8601String()).toString()})}';
  }

  factory ChatMessage.fromJson(Map<String, dynamic> j) {
    // Сервер дар API "sendMassageDate" навиштааст.
    final date =
        DateTime.tryParse(j['sendMassageDate']?.toString() ?? '')?.toLocal() ??
        DateTime.now();
    return ChatMessage(
      messageId: j['messageId'] as int,
      chatId: j['chatId'] as int,
      userId: j['userId']?.toString() ?? '',
      userName: j['userName']?.toString() ?? '',
      userImage: j['userImage']?.toString() ?? '',
      text: normalizeText(
        j['messageText']?.toString() ?? '',
        j['messageId'] as int,
        date,
      ),
      file: j['file']?.toString(),
      date: date,
    );
  }
}

// ▶ Навъи мубодила: пост, reels, ҳикоя.
enum SharedType {
  post,
  reel,
  story;

  String get label => switch (this) {
    post => tr('📷 Post', '📷 Публикация'),
    reel => '🎬 Reels',
    story => tr('📖 Story', '📖 История'),
  };
}

// ▶ Истинод ба пост/reels/ҳикоя (навъ, id, соҳиб).
/// Истинод ба пост / reels / ҳикоя, ки ба чат фиристода шудааст.
class SharedRef {
  final SharedType type;
  final int id;
  final String owner;
  const SharedRef(this.type, this.id, this.owner);
}
