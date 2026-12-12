// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ЯК ПАЁМ дар чат (ҳубоб).
// Тартиб: (агар reply) "Шумо ҷавоб додед" + паёми аслӣ (хира) → худи паём → реаксия.
// Навъҳо: матн, сурат, видео/reels, овоз, файл, пост, ҷойгиршавӣ, акси фаврӣ.
// Компютер: ҳангоми hover иконкаҳои 😊 ↩ ⋮. Як зарба / пахши дароз → emoji + меню.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Як паём: матн / сурат / видео (reels) / овоз / файл / пост / ҳикоя /
// ҷойгиршавӣ / акси фаврӣ + ҷавоб (reply) + реаксия.
// Компютер/web: ҳангоми hover иконкаҳои ⋮ ↩ 😊 пайдо мешаванд.
// Телефон: пахши дароз → меню.
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/services/media_sniffer.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/models/chat_theme.dart';
import 'package:team3/pages/chat/widgets/location_card.dart';
import 'package:team3/pages/chat/widgets/chat_video.dart';
import 'package:team3/pages/chat/widgets/shared_post_card.dart';
import 'package:team3/pages/chat/widgets/time_ago.dart';
import 'package:team3/pages/chat/widgets/image_viewer.dart';
import 'package:team3/pages/chat/widgets/message_focus_menu.dart';
import 'package:team3/pages/chat/widgets/unavailable_bubble.dart';
import 'package:team3/pages/chat/widgets/voice_player.dart';
import 'package:team3/shared/i18n/app_language.dart';

// ▶ АМАЛҲО: реаксия, ҷавоб, forward, нусха, pin, unsend, кушодани акс.
enum MessageAction {
  react,
  reply,
  forward,
  copy,
  save,
  pin,
  unsend,
  openInstant,

  /// Пахш ба реаксияи зери паём → кӣ чӣ гузошт.
  reactions,

  /// «Бозгашт занг задан» дар корти занги бепосух.
  callBack,
}

// ▶ ҲУБОБИ ПАЁМ.
class MessageBubble extends StatefulWidget {
  final ChatMessage message;
  final bool mine;
  final String? reaction;

  /// Мавзӯи чат (ранги ҳубобҳои ман).
  final ChatTheme theme;
  final bool pinned;

  /// Паёми аслӣ, агар ин паём ҷавоб бошад (барои нишон додани он болои ҷавоб).
  final ChatMessage? original;

  /// Номи ҳамсуҳбат (барои "X ба шумо ҷавоб дод").
  final String otherName;
  final String myId;

  final void Function(MessageAction action) onAction;

  /// Реаксияи худам ба ин паём (дар сатри emoji ҷудо нишон дода мешавад).
  final String? myReaction;

  /// Emoji аз сатри болои паём интихоб шуд. null — [MessageAction.react].
  final void Function(String emoji)? onReact;

  const MessageBubble({
    super.key,
    required this.message,
    required this.mine,
    required this.onAction,
    this.theme = ChatTheme.classic,
    required this.myId,
    this.otherName = '',
    this.original,
    this.reaction,
    this.pinned = false,
    this.myReaction,
    this.onReact,
  });

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  bool _hover = false;

  /// Худи ҳубоб (бе фосилаҳо) — меню дар назди ҳамин кушода мешавад.
  final GlobalKey _bubbleKey = GlobalKey();

  // ▶ НАВЪИ ФАЙЛ АЗ МУҲТАВО: агар аз ном/нишона маълум набошад (GUID бе
  //   васеъшавӣ), аввали файл хонда мешавад (media_sniffer.dart).
  MessageKind? _sniffed;

  MessageKind get _kind => _sniffed ?? widget.message.kind;

  @override
  void initState() {
    super.initState();
    final m = widget.message;
    if (m.kindUncertain) {
      MediaSniffer.kindOf(m.file!).then((k) {
        if (mounted && k != null && k != _kind) setState(() => _sniffed = k);
      });
    }
  }

  // ▶ «❤️» ё «❤️😂 2» (якчанд нафар).
  String _reactionLabel(String r) {
    final list = r.split(' ').where((e) => e.isNotEmpty).toList();
    return list.length > 1 ? '${list.join()} ${list.length}' : r;
  }

  // ▶ Компютер/web (муш) ё телефон?
  bool get _isDesktopLike {
    final p = Theme.of(context).platform;
    return p == TargetPlatform.windows ||
        p == TargetPlatform.macOS ||
        p == TargetPlatform.linux ||
        MediaQuery.of(context).size.width >= 800;
  }

  // ---------------- Меню ----------------

  List<(MessageAction, String, IconData, Color)> get _menuItems {
    final m = widget.message;
    return [
      (
        MessageAction.forward,
        tr('Send to...', 'Отправить...'),
        Icons.send_outlined,
        ChatColors.textPrimary,
      ),
      if (m.body.isNotEmpty)
        (
          MessageAction.copy,
          tr('Copy', 'Копировать'),
          Icons.copy_outlined,
          ChatColors.textPrimary,
        ),
      // Сурат / видео / овоз → захира кардан (боргирӣ).
      if (m.hasFile &&
          !m.isInstant &&
          (_kind == MessageKind.image ||
              _kind == MessageKind.video ||
              _kind == MessageKind.voice))
        (
          MessageAction.save,
          tr('Save', 'Сохранить'),
          Icons.download_outlined,
          ChatColors.textPrimary,
        ),
      (
        MessageAction.pin,
        widget.pinned ? tr('Unpin', 'Открепить') : tr('Pin', 'Закрепить'),
        widget.pinned ? Icons.push_pin : Icons.push_pin_outlined,
        ChatColors.textPrimary,
      ),
      if (widget.mine)
        (
          MessageAction.unsend,
          tr('Unsend', 'Отменить отправку'),
          Icons.undo,
          ChatColors.error,
        ),
    ];
  }

  // ▶ Амалро ба ChatRoomView мефиристад.
  Future<void> _run(MessageAction a) async {
    if (a == MessageAction.copy) {
      await Clipboard.setData(ClipboardData(text: widget.message.body));
    }
    widget.onAction(a);
  }

  // ▶ Менюи ⋮ дар компютер.
  Future<void> _showMenu(Offset position) async {
    final a = await showMenu<MessageAction>(
      context: context,
      color: ChatColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx + 1,
        position.dy + 1,
      ),
      items: [
        PopupMenuItem(
          enabled: false,
          height: 32,
          child: Text(
            hhmm(widget.message.date),
            style: TextStyle(color: ChatColors.textSecondary, fontSize: 12),
          ),
        ),
        for (final (act, text, icon, color) in _menuItems)
          PopupMenuItem(
            value: act,
            child: Row(
              children: [
                Expanded(
                  child: Text(text, style: TextStyle(color: color)),
                ),
                const SizedBox(width: 24),
                Icon(icon, size: 20, color: color),
              ],
            ),
          ),
      ],
    );
    if (a != null) await _run(a);
  }

  // ▶ Мисли Instagram: як зарба / пахши дароз → emoji болои паём + меню поён.
  Future<void> _showFocusMenu() async {
    final box = _bubbleKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    HapticFeedback.selectionClick();
    final anchor = box.localToGlobal(Offset.zero) & box.size;
    final choice = await showMessageFocusMenu(
      context,
      anchor: anchor,
      mine: widget.mine,
      current: widget.myReaction,
      items: [
        (
          MessageAction.reply,
          tr('Reply', 'Ответить'),
          Icons.reply,
          ChatColors.textPrimary,
        ),
        for (final (act, text, icon, color) in _menuItems)
          (act, text, icon, color),
      ],
    );
    if (!mounted) return;
    if (choice is String) {
      final onReact = widget.onReact;
      onReact == null ? widget.onAction(MessageAction.react) : onReact(choice);
    } else if (choice is MessageAction) {
      await _run(choice);
    }
  }

  // ---------------- UI ----------------

  // ▶ ТАРҲИ ПАЁМ: reply-сарлавҳа → ҳубоб → реаксия.
  @override
  Widget build(BuildContext context) {
    final mine = widget.mine;
    final desktop = _isDesktopLike;

    final actions = AnimatedOpacity(
      opacity: _hover ? 1 : 0,
      duration: const Duration(milliseconds: 120),
      child: IgnorePointer(
        ignoring: !_hover,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ActionIcon(
              icon: Icons.more_vert,
              onTapDown: (d) => _showMenu(d.globalPosition),
            ),
            _ActionIcon(
              icon: Icons.reply,
              onTap: () => widget.onAction(MessageAction.reply),
            ),
            _ActionIcon(
              icon: Icons.emoji_emotions_outlined,
              onTap: () => widget.onAction(MessageAction.react),
            ),
          ],
        ),
      ),
    );

    final column = Column(
      key: _bubbleKey,
      crossAxisAlignment: mine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.message.isForwarded)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 2, 8, 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shortcut, size: 13, color: ChatColors.textSecondary),
                SizedBox(width: 4),
                Text(
                  tr('Forwarded', 'Пересланное сообщение'),
                  style: TextStyle(
                    color: ChatColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        if (widget.message.isReply) _replyHeader(),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (mine && desktop) actions,
            Flexible(child: _content(context)),
            if (!mine && desktop) actions,
          ],
        ),
        // ▶ РЕАКСИЯ — хурд, мисли Instagram: «ҳаб»-и мудаввар, ки ба кунҷи
        //   поёни паём часпидааст (боло 6px ба ҳубоб медарояд). Пахш → кӣ гузошт.
        if (widget.reaction != null)
          Transform.translate(
            offset: const Offset(0, -7),
            child: GestureDetector(
              onTap: () => widget.onAction(MessageAction.reactions),
              child: Container(
                margin: EdgeInsets.only(
                  left: mine ? 0 : 10,
                  right: mine ? 10 : 0,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: ChatColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ChatColors.background, width: 2),
                ),
                child: Text(
                  _reactionLabel(widget.reaction!),
                  style: const TextStyle(fontSize: 12.5, height: 1.25),
                ),
              ),
            ),
          ),
      ],
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        // Як зарба ё пахши дароз — emoji ва меню (мисли Instagram).
        // Ду зарба — ❤️ фавран.
        onTap: _showFocusMenu,
        onLongPress: _showFocusMenu,
        onDoubleTap: () => widget.onReact == null
            ? widget.onAction(MessageAction.react)
            : widget.onReact!('❤️'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Align(
            alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
            child: column,
          ),
        ),
      ),
    );
  }

  // ▶ REPLY: "Шумо ҷавоб додед" + паёми аслӣ (хира).
  /// Ҷавоб: "Шумо ҷавоб додед" + паёми аслӣ (хира), баъд худи паём дар поён.
  Widget _replyHeader() {
    final r = widget.message.replyTo!;
    final o = widget.original;
    final repliedToMe = o != null ? o.userId == widget.myId : false;
    final label = widget.mine
        ? (o != null && !repliedToMe
              ? tr('You replied to ${o.userName}', 'Вы ответили ${o.userName}')
              : tr('You replied', 'Вы ответили'))
        : (repliedToMe
              ? tr(
                  '${widget.otherName} replied to you',
                  '${widget.otherName} ответил(а) вам',
                )
              : tr(
                  '${widget.otherName} replied',
                  '${widget.otherName} ответил(а)',
                ));

    Widget preview;
    if (o != null &&
        (o.kind == MessageKind.image || o.isInstant) &&
        !o.isInstantExpired) {
      preview = ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.network(
          ApiEndpoints.file(o.file),
          width: 110,
          height: 150,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _quoteBox(r.quote),
        ),
      );
    } else if (o != null && o.kind == MessageKind.video) {
      preview = Container(
        width: 110,
        height: 150,
        decoration: BoxDecoration(
          color: ChatColors.black,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(
          Icons.play_circle_outline,
          color: ChatColors.white70,
          size: 36,
        ),
      );
    } else if (o != null && o.isShared) {
      preview = SizedBox(
        width: 140,
        child: FittedBox(
          alignment: widget.mine ? Alignment.centerRight : Alignment.centerLeft,
          child: SharedPostCard(ref: o.sharedRef!, sentAt: o.date),
        ),
      );
    } else {
      preview = _quoteBox(o?.preview ?? r.quote);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 2, left: 4, right: 4),
      child: Column(
        crossAxisAlignment: widget.mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.reply, size: 14, color: ChatColors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: ChatColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Opacity(opacity: 0.6, child: preview),
        ],
      ),
    );
  }

  // ▶ Қуттии иқтибос (матн).
  Widget _quoteBox(String text) => Container(
    constraints: const BoxConstraints(maxWidth: 260),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: ChatColors.tonalButton,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: ChatColors.textPrimary, fontSize: 13.5),
    ),
  );

  // ▶ КОРТИ АКСИ ФАВРӢ (пахш → кушодан).
  /// ⚡ Акси фаврӣ: сурат + имзо + вақти боқимонда. Пахш → нигоҳ.
  Widget _instant(ChatMessage m, bool mine) {
    if (m.isInstantExpired) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: ChatColors.tonalButton,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          mine
              ? tr(
                  '⚡ Your instant photo (expired)',
                  '⚡ Ваше моментальное фото (истекло)',
                )
              : tr(
                  '⚡ Instant photo unavailable',
                  '⚡ Моментальное фото недоступно',
                ),
          style: TextStyle(color: ChatColors.textSecondary),
        ),
      );
    }
    final caption = m.instantCaption;
    return GestureDetector(
      onTap: () => widget.onAction(MessageAction.openInstant),
      child: Column(
        crossAxisAlignment: mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 4, left: 4, right: 4),
            child: Text(
              tr(
                '⚡ Instant photo · ${hhmm(m.date)}',
                '⚡ Моментальное фото · ${hhmm(m.date)}',
              ),
              style: TextStyle(color: ChatColors.textSecondary, fontSize: 12),
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: SizedBox(
              width: 200,
              height: 260,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    ApiEndpoints.file(m.file),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const UnavailableBubble(),
                  ),
                  if (caption.isNotEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          caption.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: ChatColors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            shadows: [
                              Shadow(blurRadius: 8, color: ChatColors.black),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ▶ МУҲТАВО: вобаста ба навъ (матн/сурат/видео/овоз/пост/ҷой).
  // ▶ КОРТИ ЗАНГ (мисли Instagram):
  //   📞 «Занги овозӣ» · вақт · давомнокӣ — агар гап зада шуд;
  //   📵 сурх «Занги овозии бепосух» + [Бозгашт занг задан] — агар ба ман
  //   занг заданд ва ман набардоштам; барои зангзананда — «Ҷавоб надод».
  Widget _callLog(ChatMessage m, bool mine) {
    final video = m.callLogVideo;
    final secs = m.callLogSeconds;
    // Сатри таърихро зангзананда менависад → «mine» = ман занг задам.
    final missed = secs <= 0 && !m.isCallStart;
    final missedForMe = missed && !mine;
    final kind = video
        ? tr('Video call', 'Видеозвонок')
        : tr('Audio call', 'Аудиозвонок');
    final start = m.isCallStart;
    final title = start
        ? tr('$kind started', '$kind начат')
        : !missed
        ? tr('$kind ended', '$kind завершён')
        : missedForMe
        ? (video
              ? tr('Missed video call', 'Пропущенный видеозвонок')
              : tr('Missed audio call', 'Пропущенный аудиозвонок'))
        : tr('$kind · no answer', '$kind · нет ответа');
    final hm =
        '${m.date.hour.toString().padLeft(2, '0')}:'
        '${m.date.minute.toString().padLeft(2, '0')}';
    final sub = missed || start
        ? hm
        : '$hm · ${secs ~/ 60}:${(secs % 60).toString().padLeft(2, '0')}';
    final iconBg = missedForMe ? ChatColors.error : ChatColors.hint;
    final icon = missedForMe
        ? (video ? Icons.videocam_off_rounded : Icons.phone_missed_rounded)
        : start
        ? (video ? Icons.videocam_rounded : Icons.call_rounded)
        : (video ? Icons.videocam_outlined : Icons.phone_callback_rounded);
    return Container(
      width: 280,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ChatColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: iconBg,
                child: Icon(icon, color: ChatColors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ChatColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      sub,
                      style: TextStyle(
                        color: ChatColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Бепосух → тугмаи «Бозгашт занг задан».
          if (missed && !start) ...[
            const SizedBox(height: 12),
            Material(
              color: ChatColors.tonalButton,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => widget.onAction(MessageAction.callBack),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    tr('Call back', 'Перезвонить'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ChatColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _content(BuildContext context) {
    final m = widget.message;
    final mine = widget.mine;
    final maxW = (MediaQuery.of(context).size.width * 0.7).clamp(0.0, 420.0);

    if (m.isInstant) return _instant(m, mine);
    if (m.isCallLog) return _callLog(m, mine);

    Widget? media;
    final shared = m.sharedRef;
    final loc = m.location;
    if (shared != null) {
      media = SharedPostCard(ref: shared, sentAt: m.date, message: m);
    } else if (loc != null) {
      media = LocationCard(lat: loc.$1, lng: loc.$2, label: m.body);
    } else {
      switch (_kind) {
        case MessageKind.image:
          // Пахш → сурат дар мобайни экран (заминаи нимшаффоф).
          media = MouseRegion(
            cursor: SystemMouseCursors.zoomIn,
            child: GestureDetector(
              onTap: () => showImageViewer(
                context,
                ApiEndpoints.file(m.file),
                onSave: () => widget.onAction(MessageAction.save),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 260,
                    maxHeight: 340,
                  ),
                  child: Image.network(
                    ApiEndpoints.file(m.file),
                    fit: BoxFit.cover,
                    loadingBuilder: (_, child, p) => p == null
                        ? child
                        : const SizedBox(
                            width: 200,
                            height: 200,
                            child: Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                    errorBuilder: (_, _, _) => const UnavailableBubble(),
                  ),
                ),
              ),
            ),
          );
        case MessageKind.video:
          // Видеои оддӣ (на reels): кадри аввал + ▶ → тамоми экран.
          media = ChatVideoThumb(
            fileName: m.file!,
            mine: mine,
            onSave: () => widget.onAction(MessageAction.save),
            onForward: () => widget.onAction(MessageAction.forward),
          );
        case MessageKind.voice:
        case MessageKind.file:
        case MessageKind.text:
          media = null;
      }
    }

    final showBody = m.body.isNotEmpty && loc == null;
    final hasTextBubble =
        showBody || _kind == MessageKind.voice || _kind == MessageKind.file;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxW),
      child: Column(
        crossAxisAlignment: mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ?media,
          if (media != null && hasTextBubble) const SizedBox(height: 4),
          if (hasTextBubble)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: mine
                  ? widget.theme.bubble(BorderRadius.circular(20))
                  : BoxDecoration(
                      color: ChatColors.tonalButton,
                      borderRadius: BorderRadius.circular(20),
                    ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_kind == MessageKind.voice && shared == null)
                    VoicePlayer(
                      fileName: m.file!,
                      mine: mine,
                      seconds: m.voiceSeconds,
                    ),
                  if (_kind == MessageKind.file && shared == null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.attach_file,
                          size: 16,
                          color: mine
                              ? ChatColors.white
                              : ChatColors.textPrimary,
                        ),
                        SizedBox(width: 4),
                        Text(
                          tr('File', 'Файл'),
                          style: TextStyle(
                            color: mine
                                ? ChatColors.white
                                : ChatColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  if (showBody)
                    Text(
                      m.body,
                      // Ҳубоби ман — матни сафед рӯи кабуд; ҳубоби ҳамсуҳбат —
                      // матни асосӣ (сиёҳ дар ҳолати сафед, сафед дар сиёҳ).
                      style: TextStyle(
                        color: mine ? ChatColors.white : ChatColors.textPrimary,
                        fontSize: 15,
                        height: 1.3,
                      ),
                    ),
                ],
              ),
            ),
          if (widget.pinned)
            Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(Icons.push_pin, size: 12, color: ChatColors.hint),
            ),
        ],
      ),
    );
  }
}

// ▶ Иконкаи хурди hover (😊 ↩ ⋮).
class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final void Function(TapDownDetails)? onTapDown;
  const _ActionIcon({required this.icon, this.onTap, this.onTapDown});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onTapDown: onTapDown,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Icon(icon, size: 18, color: ChatColors.textSecondary),
      ),
    );
  }
}
