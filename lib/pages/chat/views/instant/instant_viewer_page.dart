// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ДИДАНИ АКСИ ФАВРӢ (пахш ба акс дар чат).
// Боло: X | ⊞ 📷. Мобайн: акс + имзо. Зери акс: аватар, ном, вақт, •••.
// Поён: реаксияҳо 😂 ❤️ 😍 🧢 + ва майдони "Ҷавоб ба ...".
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Нигоҳи акси фаврӣ (вақте пахш мекунед):
//  X                      ⊞  📷
//  [ акс дар квадрати мудаввар + имзо ]
//  аватар username • 4 дақ  •••
//  реаксияҳо: 😂 ❤️ 😍 🧢 +
//  [ Ҷавоб ба username...        🎤  GIF ]
// Реаксия ва ҷавоб ба чат фиристода мешаванд (backend), то фиристанда бинад.
import 'package:flutter/material.dart';

import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/shared/design/dark_scope.dart';
import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/widgets/emoji_burst.dart';
import 'package:team3/pages/chat/widgets/snack.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/services/chat_service.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/widgets/emoji_picker.dart';
import 'package:team3/pages/chat/widgets/time_ago.dart';
import 'package:team3/pages/chat/widgets/user_avatar.dart';
import 'package:team3/pages/chat/views/instant/instant_archive_page.dart';
import 'package:team3/pages/chat/views/instant/instant_camera_page.dart';
import 'package:team3/shared/i18n/app_language.dart';

// ▶ САҲИФАИ ДИДАНИ АКС.
class InstantViewerPage extends StatefulWidget {
  final ChatMessage message;
  final ChatItem chat;
  final bool mine;

  /// Пахш ба акс → акси навбатӣ (дар охирин — бозгашт ба чат).
  /// Агар дода нашавад, пахш саҳифаро мепӯшад.
  final VoidCallback? onNext;

  /// Тугмаи «📷 Акси нав» дар поён (null — нест).
  final VoidCallback? onNewPhoto;

  const InstantViewerPage({
    super.key,
    required this.message,
    required this.chat,
    required this.mine,
    this.onNext,
    this.onNewPhoto,
  });

  @override
  State<InstantViewerPage> createState() => _InstantViewerPageState();
}

class _InstantViewerPageState extends State<InstantViewerPage> {
  final _c = ChatController.instance;
  final _service = ChatService();
  final _reply = TextEditingController();
  bool _sending = false;

  static const _reactions = ['😂', '❤️', '😍', '🎱'];

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Реаксияҳои навтарин ба ҳамин акс.
    // Аввал аккаунти ҳозира (ном), баъд реаксияҳои навтарин ба ҳамин акс.
    _c.ensureAccount().then((_) {
      if (mounted) setState(() {});
      _c.reloadChat(widget.chat.chatId);
    });
  }

  // ▶ РЕАКСИЯ БА ХУДИ АКС: дар дохили акс мемонад (ҳарду тараф мебинанд).
  //   ЯК БОР: реаксияи гузошташуда бекор ё иваз намешавад.
  String? _sentReaction; // фавран (то омадани ҷавоби сервер)

  String? get _myReaction =>
      _sentReaction ??
      _c.reactionsOn(widget.chat.chatId, widget.message.messageId)[_c.myId]?.$1;

  // Эмодзие, ки ҳоло «метаркад» (null — не).
  String? _burst;
  int _burstId = 0;

  Future<void> _react(String emoji) async {
    if (_sending || _myReaction != null) return;
    final id = widget.message.messageId;
    setState(() {
      _sending = true;
      _sentReaction = emoji;
      _burst = emoji; // таркиши эмодзи мисли Instagram
      _burstId++;
    });
    final res = await _service.sendMessage(
      widget.chat.chatId,
      text: ChatMessage.encodeReaction(id, emoji),
    );
    if (res.isSuccess) {
      await _c.setReaction(id, emoji);
      await _c.reloadChat(widget.chat.chatId);
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (!res.isSuccess) _sentReaction = null; // хато → бори дигар мумкин
    });
    if (!res.isSuccess) showSnack(context, res.errorMessage, error: true);
  }

  // ▶ Реаксияҳо дар болои акс (поён): "😂 ❤️".
  Widget _reactionsOverlay() => ListenableBuilder(
    listenable: _c,
    builder: (_, _) {
      final r = _c.reactionsOn(widget.chat.chatId, widget.message.messageId);
      if (r.isEmpty) return const SizedBox.shrink();
      return Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: ChatColors.splashBackground.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            r.values.map((e) => e.$1).join(' '),
            style: const TextStyle(fontSize: 22),
          ),
        ),
      );
    },
  );

  // ▶ ҶАВОБ (матн) → ба чат (backend) фиристода мешавад.
  /// Реаксия ё ҷавоб — ҳамчун ҷавоб ба акс дар чат фиристода мешавад.
  Future<void> _send(String text) async {
    if (text.trim().isEmpty || _sending) return;
    setState(() => _sending = true);
    final body = ChatMessage.encodeReply(widget.message, text.trim());
    final res = await _service.sendMessage(widget.chat.chatId, text: body);
    if (!mounted) return;
    setState(() => _sending = false);
    if (res.isSuccess) {
      _reply.clear();
      if (!mounted) return;
      showSnack(context, tr('Sent', 'Отправлено'));
    } else {
      showSnack(context, res.errorMessage, error: true);
    }
  }

  // ▶ Менюи •••: профил, пинҳон кардан, бекор кардани обуна, шикоят.
  Future<void> _menu(Offset pos) async {
    final user = widget.chat.other;
    final a = await showMenu<String>(
      context: context,
      color: ChatColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      position: RelativeRect.fromLTRB(pos.dx, pos.dy, pos.dx + 1, pos.dy + 1),
      items: [
        _item(
          'profile',
          tr('View profile', 'Смотреть профиль'),
          Icons.account_circle_outlined,
        ),
        _item(
          'hide',
          tr('Hide instant photos', 'Скрыть моментальные фото'),
          Icons.visibility_off_outlined,
        ),
        _item(
          'unfollow',
          tr('Unfollow', 'Отписаться'),
          Icons.person_remove_outlined,
        ),
        _item(
          'report',
          tr('Report', 'Пожаловаться'),
          Icons.report_outlined,
          color: ChatColors.error,
        ),
      ],
    );
    if (!mounted || a == null) return;
    switch (a) {
      case 'profile':
        // TODO(Rajabali): вақте саҳифаи профил тайёр шавад — профили user.id.
        showSnack(
          context,
          tr('Profile @${user.userName}', 'Профиль @${user.userName}'),
        );
      case 'hide':
        await _c.toggleMute(widget.chat.chatId);
        if (mounted) {
          showSnack(
            context,
            tr(
              'Instant photos from @${user.userName} muted',
              'Моментальные фото @${user.userName} скрыты',
            ),
          );
          Navigator.pop(context);
        }
      case 'unfollow':
        final res = await _service.unfollow(user.id);
        if (!mounted) return;
        showSnack(
          context,
          res.isSuccess
              ? tr(
                  'Unfollowed @${user.userName}',
                  'Вы отписались от @${user.userName}',
                )
              : res.errorMessage,
          error: !res.isSuccess,
        );
        await _c.refresh();
      case 'report':
        showSnack(
          context,
          tr(
            'The server has no report API yet',
            'На сервере пока нет API для жалоб',
          ),
          error: true,
        );
    }
  }

  // ▶ Як сатри меню бо иконка.
  PopupMenuItem<String> _item(
    String v,
    String text,
    IconData icon, {
    Color? color,
  }) => PopupMenuItem(
    value: v,
    child: Row(
      children: [
        Icon(icon, color: color ?? ChatColors.textPrimary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: color ?? ChatColors.textPrimary),
          ),
        ),
      ],
    ),
  );

  // ▶ ТАРҲИ ЭКРАН.
  @override
  Widget build(BuildContext context) {
    final m = widget.message;
    final expired = m.isInstantExpired;
    final user = widget.mine
        ? ChatUser(id: _c.myId, userName: _c.myUserName)
        : widget.chat.other;
    final page = Scaffold(
      backgroundColor: ChatColors.black,
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.close,
                    size: 28,
                    color: ChatColors.white,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                const Spacer(),
                IconButton(
                  tooltip: tr('History', 'История'),
                  icon: const Icon(
                    Icons.grid_view_outlined,
                    color: ChatColors.white,
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const InstantArchivePage(),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: tr('New instant photo', 'Новое моментальное фото'),
                  icon: const Icon(
                    Icons.photo_camera_outlined,
                    color: ChatColors.white,
                  ),
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const InstantCameraPage(),
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: expired
                      ? Text(
                          tr(
                            '⚡ This photo has expired',
                            '⚡ Срок этого фото истёк',
                          ),
                          style: TextStyle(color: ChatColors.white70),
                        )
                      // ▶ Пахш ба акс → навбатӣ; охирин → бозгашт ба чат.
                      : GestureDetector(
                          onTap: widget.onNext ?? () => Navigator.pop(context),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(60),
                            child: AspectRatio(
                              aspectRatio: 1.1,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.network(
                                    ApiEndpoints.file(m.file),
                                    fit: BoxFit.cover,
                                  ),
                                  if (m.instantCaption.isNotEmpty)
                                    Center(
                                      child: Text(
                                        m.instantCaption.toUpperCase(),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: ChatColors.white,
                                          fontSize: 26,
                                          fontWeight: FontWeight.w900,
                                          shadows: [
                                            Shadow(
                                              blurRadius: 8,
                                              color: ChatColors.black,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  _reactionsOverlay(),
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
              ),
            ),
            // аватар username • вақт •••
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                UserAvatar(image: user.image, size: 34),
                const SizedBox(width: 10),
                Text(
                  user.userName,
                  style: const TextStyle(
                    color: ChatColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  ' • ${timeAgo(m.date)}',
                  style: const TextStyle(color: ChatColors.white60),
                ),
                if (!widget.mine)
                  GestureDetector(
                    onTapDown: (d) => _menu(d.globalPosition),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.more_horiz, color: ChatColors.white),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            if (!widget.mine && !expired) ...[
              // Реаксияҳо — камон (мисли Instagram):
              //      ❤️
              //  😂        ➕
              //     😍  🎱
              ListenableBuilder(
                listenable: _c,
                builder: (_, _) {
                  // Реаксия як бор: баъд аз гузоштан дигарҳо хира ва ғайрифаъол.
                  final my = _myReaction;
                  final custom = my != null && !_reactions.contains(my);
                  Widget r(String e) => _circle(
                    Text(e, style: const TextStyle(fontSize: 30)),
                    () => _react(e),
                    active: my == e,
                    dim: my != null && my != e,
                  );
                  final arc = SizedBox(
                    width: 280,
                    height: 150,
                    child: Stack(
                      children: [
                        Positioned(left: 8, top: 32, child: r(_reactions[0])),
                        Positioned(left: 109, top: 0, child: r(_reactions[1])),
                        Positioned(
                          right: 8,
                          top: 32,
                          // ➕ — emoji-и дигар; агар он гузошта шуда бошад,
                          // ҳамон emoji дар ҷои ➕ нишон дода мешавад.
                          child: _circle(
                            custom
                                ? Text(my, style: const TextStyle(fontSize: 30))
                                : const Icon(
                                    Icons.add,
                                    color: ChatColors.white,
                                    size: 30,
                                  ),
                            () async {
                              if (_myReaction != null) return;
                              final e = await pickEmoji(context);
                              if (e != null) await _react(e);
                            },
                            active: custom,
                            dim: my != null && !custom,
                          ),
                        ),
                        Positioned(left: 58, top: 86, child: r(_reactions[2])),
                        Positioned(right: 58, top: 86, child: r(_reactions[3])),
                      ],
                    ),
                  );
                  // Пас аз гузоштан: "✓ Шумо 😂 гузоштед" (бекор намешавад).
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      arc,
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: my == null
                            ? const SizedBox(height: 20)
                            : Row(
                                key: ValueKey(my),
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.check_circle,
                                    color: ChatColors.success,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    tr(
                                      'You reacted $my · ${widget.chat.other.userName} will see it',
                                      'Вы отреагировали $my · ${widget.chat.other.userName} увидит',
                                    ),
                                    style: TextStyle(
                                      color: ChatColors.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              // Ҷавоб
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Container(
                  padding: const EdgeInsets.only(left: 18, right: 4),
                  decoration: BoxDecoration(
                    color: ChatColors.surface,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _reply,
                          onChanged: (_) => setState(() {}),
                          onSubmitted: _send,
                          style: const TextStyle(color: ChatColors.white),
                          decoration: InputDecoration(
                            hintText: tr(
                              'Reply to ${user.userName}...',
                              'Ответить ${user.userName}...',
                            ),
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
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
                      else if (_reply.text.trim().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.all(4),
                          child: Material(
                            color: ChatColors.primary,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => _send(_reply.text),
                              child: const SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(
                                  Icons.send_rounded,
                                  color: ChatColors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        IconButton(
                          tooltip: tr('GIF / sticker', 'GIF / стикер'),
                          icon: const Icon(
                            Icons.gif_box_outlined,
                            color: ChatColors.white,
                          ),
                          onPressed: () async {
                            final e = await pickEmoji(context);
                            if (e != null) await _send(e);
                          },
                        ),
                    ],
                  ),
                ),
              ),
              // «📷 Акси нав» дар поён (мисли Instagram).
              if (widget.onNewPhoto != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: ChatColors.primary,
                      foregroundColor: ChatColors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.photo_camera),
                    label: Text(
                      tr('New photo', 'Новое фото'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    onPressed: widget.onNewPhoto,
                  ),
                ),
            ] else
              const SizedBox(height: 40),
          ],
        ),
      ),
    );
    // DarkScope (Нозанин): дар реҷаи равшан ҳам сиёҳ мемонад.
    return DarkScope(
      child: Stack(
        fit: StackFit.expand,
        children: [
          page,
          if (_burst != null)
            EmojiBurst(
              key: ValueKey(_burstId),
              emoji: _burst!,
              onDone: () {
                if (mounted) setState(() => _burst = null);
              },
            ),
        ],
      ),
    );
  }

  // ▶ Доираи реаксия.
  /// [active] — реаксияи ҳозираи ман (ҳошияи кабуд; пахш = бекор).
  /// [dim] — реаксия аллакай гузошта шуд: хира ва ғайрифаъол.
  Widget _circle(
    Widget child,
    VoidCallback onTap, {
    bool active = false,
    bool dim = false,
  }) => AnimatedOpacity(
    duration: const Duration(milliseconds: 150),
    opacity: dim ? 0.35 : 1,
    child: GestureDetector(
      onTap: _sending || dim || active ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 62,
        height: 62,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ChatColors.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: active ? ChatColors.primary : ChatColors.transparent,
            width: 2,
          ),
        ),
        child: child,
      ),
    ),
  );
}
