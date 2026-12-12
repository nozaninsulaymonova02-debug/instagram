// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ЯК САТР ДАР РӮЙХАТИ ЧАТҲО: аватар | ном + охирин паём • вақт | 📌 🔕 •.
// Компютер: hover → "..." меню. Телефон: пахши дароз → варақи поён.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Як сатр дар рӯйхати чатҳо + менюи "...": Pin, Mute, Нест кардан.
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/widgets/snack.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/widgets/time_ago.dart';
import 'package:team3/pages/chat/widgets/story_avatar.dart';
import 'package:team3/shared/i18n/app_language.dart';

// ▶ Амалҳо: pin, mute, нест кардан.
enum _ChatAction { pin, mute, general, delete }

// ▶ САТРИ ЧАТ.
class ChatTile extends StatelessWidget {
  final ChatItem chat;
  final bool selected;
  final VoidCallback onTap;

  const ChatTile({
    super.key,
    required this.chat,
    required this.onTap,
    this.selected = false,
  });

  // ▶ Матни охирин паём.
  String _preview(ChatController c) {
    final m = c.lastMessage[chat.chatId];
    if (m == null) return tr('No messages', 'Нет сообщений');
    // 2+ нахонда → шумораи дақиқ: "7 паёми нав · Сурат фиристод".
    final n = c.unread[chat.chatId] ?? 0;
    if (n >= 2) {
      final count = n > 99 ? '99+' : '$n';
      return tr(
        '$count new messages · ${c.activityOf(chat.chatId, m)}',
        'Новых сообщений: $count · ${c.activityOf(chat.chatId, m)}',
      );
    }
    return c.activityOf(chat.chatId, m);
  }

  // ▶ Иҷрои амал (pin/mute/нест).
  Future<void> _onAction(BuildContext context, _ChatAction a) async {
    final c = ChatController.instance;
    switch (a) {
      case _ChatAction.pin:
        await c.togglePin(chat.chatId);
      case _ChatAction.mute:
        await c.toggleMute(chat.chatId);
      case _ChatAction.general:
        await c.toggleGeneral(chat.chatId);
      case _ChatAction.delete:
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: ChatColors.surface,
            title: Text(tr('Delete chat?', 'Удалить чат?')),
            content: Text(
              tr(
                'The chat with ${chat.other.userName} and all messages will be deleted.',
                'Чат с ${chat.other.userName} и все сообщения будут удалены.',
              ),
              style: const TextStyle(color: ChatColors.textSecondary),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(tr('Cancel', 'Отмена')),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(
                  tr('Delete', 'Удалить'),
                  style: TextStyle(color: ChatColors.error),
                ),
              ),
            ],
          ),
        );
        if (ok != true) return;
        final err = await c.deleteChat(chat.chatId);
        if (context.mounted && err != null) {
          showSnack(context, err, error: true);
        }
    }
  }

  // ▶ ТАРҲИ САТР.
  @override
  Widget build(BuildContext context) {
    final c = ChatController.instance;
    final unread = c.isUnread(chat.chatId);
    final isPinned = c.pinned.contains(chat.chatId);
    final isMuted = c.muted.contains(chat.chatId);
    final last = c.lastMessage[chat.chatId];
    final isBlocked = c.blocked.contains(chat.chatId);
    // Дар компютер/web меню "..." танҳо ҳангоми hover; дар телефон — пахши дароз.
    final p = Theme.of(context).platform;
    final desktop =
        MediaQuery.of(context).size.width >= 800 ||
        p == TargetPlatform.windows ||
        p == TargetPlatform.macOS ||
        p == TargetPlatform.linux;

    return _Hover(
      builder: (hover) => Material(
        color: selected || hover ? ChatColors.surface : ChatColors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: () => _showSheet(context, isPinned, isMuted),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
            child: Row(
              children: [
                StoryAvatar(user: chat.other, size: 56),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.nameFor(chat),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ChatColors.textPrimary,
                          fontSize: 15,
                          fontWeight: unread
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              _preview(c),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: unread
                                    ? ChatColors.textPrimary
                                    : ChatColors.textSecondary,
                                fontWeight: unread
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                          if (last != null)
                            Text(
                              ' · ${timeAgo(last.date)}',
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: ChatColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isPinned)
                  const Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: Icon(
                      Icons.push_pin,
                      size: 16,
                      color: ChatColors.hint,
                    ),
                  ),
                if (isMuted)
                  const Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: Icon(
                      Icons.notifications_off_outlined,
                      size: 18,
                      color: ChatColors.hint,
                    ),
                  ),
                if (isBlocked)
                  const Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: Icon(Icons.block, size: 16, color: ChatColors.hint),
                  ),
                // 1 нахонда — нуқтаи кабуд; 2+ — рақам дар доираи кабуд.
                if (unread)
                  Builder(
                    builder: (_) {
                      final n = c.unread[chat.chatId] ?? 0;
                      if (n < 2) {
                        return Container(
                          margin: const EdgeInsets.only(left: 8),
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: ChatColors.primary,
                            shape: BoxShape.circle,
                          ),
                        );
                      }
                      return Container(
                        margin: const EdgeInsets.only(left: 8),
                        constraints: const BoxConstraints(minWidth: 20),
                        height: 20,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isMuted ? ChatColors.hint : ChatColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          n > 99 ? '99+' : '$n',
                          style: const TextStyle(
                            color: ChatColors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    },
                  ),
                if (!desktop)
                  const SizedBox(width: 12)
                else
                  Visibility(
                    visible: hover,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: PopupMenuButton<_ChatAction>(
                      tooltip: tr('Menu', 'Меню'),
                      icon: const Icon(
                        Icons.more_horiz,
                        color: ChatColors.textSecondary,
                      ),
                      color: ChatColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onSelected: (a) => _onAction(context, a),
                      itemBuilder: (_) => [
                        _item(
                          _ChatAction.pin,
                          isPinned
                              ? tr('Unpin', 'Открепить')
                              : tr('Pin', 'Закрепить'),
                          isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                        ),
                        _item(
                          _ChatAction.mute,
                          isMuted
                              ? tr('Unmute', 'Включить уведомления')
                              : tr('Mute', 'Без звука'),
                          isMuted
                              ? Icons.notifications_active_outlined
                              : Icons.notifications_off_outlined,
                        ),
                        if (ChatController.instance.publicAccount)
                          _item(
                            _ChatAction.general,
                            _generalLabel,
                            Icons.swap_horiz_rounded,
                          ),
                        _item(
                          _ChatAction.delete,
                          tr('Delete', 'Удалить'),
                          Icons.delete_outline,
                          color: ChatColors.error,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PopupMenuItem<_ChatAction> _item(
    _ChatAction a,
    String text,
    IconData icon, {
    Color color = ChatColors.textPrimary,
  }) {
    return PopupMenuItem(
      value: a,
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: TextStyle(color: color)),
          ),
          const SizedBox(width: 16),
          Icon(icon, color: color, size: 20),
        ],
      ),
    );
  }

  String get _generalLabel => ChatController.instance.isGeneral(chat)
      ? 'Ба «Асосӣ» гузаронидан'
      : 'Ба «Умумӣ» гузаронидан';

  // ▶ Варақи поён дар телефон.
  void _showSheet(BuildContext context, bool isPinned, bool isMuted) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ChatColors.surface,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                isPinned ? Icons.push_pin : Icons.push_pin_outlined,
              ),
              title: Text(
                isPinned ? tr('Unpin', 'Открепить') : tr('Pin', 'Закрепить'),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _onAction(context, _ChatAction.pin);
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications_off_outlined),
              title: Text(
                isMuted
                    ? tr('Unmute', 'Включить уведомления')
                    : tr('Mute', 'Без звука'),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _onAction(context, _ChatAction.mute);
              },
            ),
            if (ChatController.instance.publicAccount)
              ListTile(
                leading: const Icon(Icons.swap_horiz_rounded),
                title: Text(_generalLabel),
                onTap: () {
                  Navigator.pop(ctx);
                  _onAction(context, _ChatAction.general);
                },
              ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline,
                color: ChatColors.error,
              ),
              title: Text(
                tr('Delete', 'Удалить'),
                style: TextStyle(color: ChatColors.error),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _onAction(context, _ChatAction.delete);
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ▶ Муайян мекунад, ки муш болои сатр аст.
/// Ҳолати hover (курсор болои сатр) барои компютер/web.
class _Hover extends StatefulWidget {
  final Widget Function(bool hover) builder;
  const _Hover({required this.builder});

  @override
  State<_Hover> createState() => _HoverState();
}

class _HoverState extends State<_Hover> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hover = true),
    onExit: (_) => setState(() => _hover = false),
    child: widget.builder(_hover),
  );
}
