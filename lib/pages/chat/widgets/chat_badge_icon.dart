// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: иконкаи ✈ дар Home бо рақами сурхи паёмҳои нахонда.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Иконкаи паёмҳо бо badge-и сурх. Дар Home (Nozanin) истифода мешавад:
//   ChatBadgeIcon(onTap: () => Navigator.pushNamed(context, AppRoutes.chat))
// Агар паёми нахонда набошад, badge пинҳон мешавад.
import 'package:flutter/material.dart';

import 'package:team3/pages/chat/widgets/chat_nav_icon.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/services/web_notifier.dart';
import 'package:team3/pages/chat/views/call/call_page.dart';

class ChatBadgeIcon extends StatefulWidget {
  final VoidCallback onTap;
  const ChatBadgeIcon({super.key, required this.onTap});

  @override
  State<ChatBadgeIcon> createState() => _ChatBadgeIconState();
}

class _ChatBadgeIconState extends State<ChatBadgeIcon>
    with IncomingCallListener {
  final _c = ChatController.instance;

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
    return IconButton(
      onPressed: () {
        WebNotifier.askOnce(); // браузер иҷозати огоҳиҳоро мепурсад (web)
        widget.onTap();
      },
      icon: ListenableBuilder(
        listenable: _c,
        builder: (_, _) {
          final n = _c.totalUnread;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              const PaperPlaneIcon(size: 26),
              Positioned(
                right: -8,
                top: -6,
                child: AnimatedScale(
                  scale: n > 0 ? 1 : 0,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutBack,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 18),
                    height: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: ChatColors.error,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: ChatColors.background,
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      n > 99 ? '99+' : '$n',
                      style: const TextStyle(
                        color: ChatColors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
