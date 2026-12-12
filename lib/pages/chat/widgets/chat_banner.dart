// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: БАННЕРИ ПАЁМИ НАВ дар болои экран (мисли Instagram), вақте барнома
// кушода аст, вале шумо дар ҳамон чат нестед:
//   ┌ (аватар) ibrohim              ┐
//   └          салом, чӣ хел?       ┘
// Аз боло мефарояд, 4 сония мемонад. Пахш → чат; ба боло кашидан → пинҳон.
// Инчунин пахш ба огоҳии системавӣ (ChatNotifications.taps) → ҳамон чат.
// Mixin дар саҳифае, ки ҳамеша зинда аст (ChatPage дар IndexedStack).
// ==========================================================
import 'dart:async';

import 'package:flutter/material.dart';

import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/services/chat_notifications.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/views/chat_room_view.dart';
import 'package:team3/pages/chat/widgets/user_avatar.dart';
import 'package:team3/shared/design/chat_colors.dart';

mixin ChatBannerHost<T extends StatefulWidget> on State<T> {
  // Танҳо як «соҳиб», то баннер ду бор набарояд.
  static State? _owner;

  final _bc = ChatController.instance;
  StreamSubscription<int>? _tapSub;
  OverlayEntry? _entry;
  Timer? _hide;

  bool get _isOwner => _owner == this;

  @override
  void initState() {
    super.initState();
    if (_owner != null) return;
    _owner = this;
    _bc.banner.addListener(_onBanner);
    ChatNotifications.init();
    _tapSub = ChatNotifications.taps.stream.listen(_openById);
  }

  @override
  void dispose() {
    if (_isOwner) {
      _owner = null;
      _bc.banner.removeListener(_onBanner);
      _tapSub?.cancel();
      _hide?.cancel();
      _entry?.remove();
      _entry = null;
    }
    super.dispose();
  }

  // ▶ Пахш ба огоҳии системавӣ → чат.
  // Агар чатҳо ҳанӯз бор нашуда бошанд (барнома нав кушода шуд) — интизор.
  void _openById(int chatId) {
    final chat = _bc.chatById(chatId);
    if (chat != null) return _openChat(chat);
    late final VoidCallback wait;
    final stop = Timer(
      const Duration(seconds: 20),
      () => _bc.removeListener(wait),
    );
    wait = () {
      final c = _bc.chatById(chatId);
      if (c == null) return;
      stop.cancel();
      _bc.removeListener(wait);
      _openChat(c);
    };
    _bc.addListener(wait);
  }

  void _openChat(ChatItem chat) {
    if (!mounted) return;
    _bc.banner.value = null;
    // Ҳамин чат аллакай кушода аст → такрор намекушоем.
    if (_bc.activeChatId == chat.chatId) return;
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          body: SafeArea(child: ChatRoomView(chat: chat)),
        ),
      ),
    );
  }

  // ▶ Баннер нав → нишон; null → пинҳон.
  void _onBanner() {
    _hide?.cancel();
    _entry?.remove();
    _entry = null;
    final b = _bc.banner.value;
    if (b == null || !mounted) return;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    _entry = OverlayEntry(
      builder: (_) => _BannerCard(
        key: ValueKey(b),
        image: b.chat.other.image,
        title: b.title,
        body: b.body,
        onTap: () => _openChat(b.chat),
        onDismiss: () => _bc.banner.value = null,
      ),
    );
    overlay.insert(_entry!);
    _hide = Timer(const Duration(seconds: 4), () {
      if (identical(_bc.banner.value, b)) _bc.banner.value = null;
    });
  }
}

class _BannerCard extends StatefulWidget {
  final String image;
  final String title;
  final String body;
  final VoidCallback onTap;
  final VoidCallback onDismiss;
  const _BannerCard({
    super.key,
    required this.image,
    required this.title,
    required this.body,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  State<_BannerCard> createState() => _BannerCardState();
}

class _BannerCardState extends State<_BannerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  )..forward();

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Positioned(
      left: 8,
      right: 8,
      top: top + 6,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, -1.4),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: _a, curve: Curves.easeOutCubic)),
        child: GestureDetector(
          onTap: widget.onTap,
          onVerticalDragEnd: (d) {
            if ((d.primaryVelocity ?? 0) < 0) widget.onDismiss();
          },
          child: Material(
            color: ChatColors.surface,
            elevation: 8,
            shadowColor: ChatColors.black54,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
              child: Row(
                children: [
                  UserAvatar(image: widget.image, size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ChatColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ChatColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
