// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: "ПАЁМҲО" — тугмаи шинокунанда дар web (поён-рост), вақте корбар
// дар саҳифаи дигар аст (Reels, Home ...), мисли Instagram web.
//  - пӯшида: pill [✈ Паёмҳо  ●●● (3 аватари аввал)] + badge-и нахондаҳо
//  - кушода: равзанаи хурд — рӯйхати чатҳо → чат (бе тарк кардани саҳифа)
//    ⤢ — ба саҳифаи пурраи Чат, ✕ — пӯшидан.
// Истифода (Nozanin, lib/app/main_shell.dart, дар Stack-и web):
//   if (_index != 2) ChatDock(onOpenFull: () => setState(() => _index = 2)),
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/views/chat_room_view.dart';
import 'package:team3/pages/chat/widgets/chat_nav_icon.dart';
import 'package:team3/pages/chat/widgets/chat_tile.dart';
import 'package:team3/pages/chat/widgets/user_avatar.dart';
import 'package:team3/shared/i18n/app_language.dart';

class ChatDock extends StatefulWidget {
  /// ⤢ — кушодани саҳифаи пурраи Чат (масалан, иваз кардани таб).
  final VoidCallback? onOpenFull;

  const ChatDock({super.key, this.onOpenFull});

  @override
  State<ChatDock> createState() => _ChatDockState();
}

class _ChatDockState extends State<ChatDock> {
  final _c = ChatController.instance;
  bool _open = false;
  ChatItem? _chat; // чати кушода дар равзана (null — рӯйхат)

  @override
  void initState() {
    super.initState();
    _c.startPolling();
  }

  @override
  void dispose() {
    _c.stopPolling();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ListenableBuilder(
          listenable: _c,
          builder: (_, _) => AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, a) => FadeTransition(
              opacity: a,
              child: ScaleTransition(
                scale: Tween(begin: 0.95, end: 1.0).animate(a),
                alignment: Alignment.bottomRight,
                child: child,
              ),
            ),
            child: _open ? _panel() : _pill(),
          ),
        ),
      ),
    );
  }

  // ▶ ПӮШИДА: [✈ Паёмҳо ●●●].
  Widget _pill() {
    final n = _c.totalUnread;
    final avatars = _c.chats.take(3).toList();
    return Material(
      key: const ValueKey('pill'),
      color: ChatColors.surface,
      elevation: 8,
      shape: const StadiumBorder(side: BorderSide(color: ChatColors.divider)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => setState(() => _open = true),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  const PaperPlaneIcon(size: 22),
                  if (n > 0)
                    Positioned(
                      right: -8,
                      top: -6,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 16),
                        height: 16,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: ChatColors.error,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          n > 99 ? '99+' : '$n',
                          style: const TextStyle(
                            color: ChatColors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Text(
                tr('Messages', 'Сообщения'),
                style: TextStyle(
                  color: ChatColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (avatars.isNotEmpty) ...[
                const SizedBox(width: 16),
                // Аватарҳо бо ҳам меафтанд (overlap).
                SizedBox(
                  width: 28.0 + (avatars.length - 1) * 18,
                  height: 28,
                  child: Stack(
                    children: [
                      for (var i = 0; i < avatars.length; i++)
                        Positioned(
                          left: i * 18.0,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: ChatColors.surface,
                                width: 2,
                              ),
                            ),
                            child: ClipOval(
                              child: UserAvatar(
                                image: avatars[i].other.image,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ▶ КУШОДА: равзанаи хурд (рӯйхат ё як чат).
  Widget _panel() {
    final h = MediaQuery.of(context).size.height;
    return Material(
      key: const ValueKey('panel'),
      color: ChatColors.surface,
      elevation: 12,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: ChatColors.divider),
      ),
      child: SizedBox(
        width: 380,
        height: (h - 48).clamp(320.0, 560.0),
        child: _chat == null
            ? _list()
            : ChatRoomView(
                key: ValueKey(_chat!.chatId),
                chat: _chat!,
                compact: true,
                onBack: () => setState(() => _chat = null),
              ),
      ),
    );
  }

  // ▶ Рӯйхати чатҳо + сарлавҳа [Паёмҳо  ⤢ ✕].
  Widget _list() {
    final chats = _c.chats;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  tr('Messages', 'Сообщения'),
                  style: TextStyle(
                    color: ChatColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (widget.onOpenFull != null)
                IconButton(
                  tooltip: tr('Open full page', 'Открыть на всю страницу'),
                  icon: const Icon(Icons.open_in_full, size: 20),
                  onPressed: () {
                    setState(() => _open = false);
                    widget.onOpenFull!();
                  },
                ),
              IconButton(
                tooltip: tr('Close', 'Закрыть'),
                icon: const Icon(Icons.close),
                onPressed: () => setState(() => _open = false),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: ChatColors.divider),
        Expanded(
          child: !_c.loadedOnce && chats.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : chats.isEmpty
              ? Center(
                  child: Text(
                    tr('No messages yet', 'Сообщений пока нет'),
                    style: TextStyle(color: ChatColors.textSecondary),
                  ),
                )
              : ListView.builder(
                  itemCount: chats.length,
                  itemBuilder: (_, i) => ChatTile(
                    chat: chats[i],
                    onTap: () => setState(() => _chat = chats[i]),
                  ),
                ),
        ),
      ],
    );
  }
}
