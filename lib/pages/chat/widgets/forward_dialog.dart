// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: "ФИРИСТОДАН БА..." — интихоби як ё чанд чат барои forward.
// Ҷустуҷӯ → рӯйхат бо доираҳои интихоб → тугмаи "Фиристодан" дар поён.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/widgets/app_button.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/widgets/user_avatar.dart';
import 'package:team3/shared/i18n/app_language.dart';

// ▶ Диалогро мекушояд → рӯйхати чатҳои интихобшуда (холӣ/null — бекор).
Future<List<ChatItem>?> pickChatsToForward(
  BuildContext context, {
  int? exceptChatId,
}) => showDialog<List<ChatItem>>(
  context: context,
  builder: (_) => _ForwardDialog(exceptChatId: exceptChatId),
);

class _ForwardDialog extends StatefulWidget {
  final int? exceptChatId;
  const _ForwardDialog({this.exceptChatId});

  @override
  State<_ForwardDialog> createState() => _ForwardDialogState();
}

class _ForwardDialogState extends State<_ForwardDialog> {
  final _c = ChatController.instance;
  final _selected = <int>{};
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final all = _c.allChats
        .where((x) => x.chatId != widget.exceptChatId)
        .toList();
    final q = _query.trim().toLowerCase();
    final chats = q.isEmpty
        ? all
        : all
              .where(
                (x) =>
                    _c.nameFor(x).toLowerCase().contains(q) ||
                    x.other.userName.toLowerCase().contains(q),
              )
              .toList();

    return Dialog(
      clipBehavior: Clip.antiAlias,
      backgroundColor: ChatColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 560),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 4, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      tr('Send to...', 'Отправить...'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ChatColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: tr('Close', 'Закрыть'),
                    icon: const Icon(
                      Icons.close,
                      color: ChatColors.textPrimary,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                style: const TextStyle(color: ChatColors.textPrimary),
                decoration: InputDecoration(
                  hintText: tr('Search', 'Поиск'),
                  prefixIcon: const Icon(Icons.search, color: ChatColors.hint),
                  filled: true,
                  fillColor: ChatColors.tonalButton,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const Divider(height: 1, color: ChatColors.divider),
            Expanded(
              child: chats.isEmpty
                  ? Center(
                      child: Text(
                        tr('No chats found', 'Чаты не найдены'),
                        style: TextStyle(color: ChatColors.textSecondary),
                      ),
                    )
                  : ListView.builder(
                      itemCount: chats.length,
                      itemBuilder: (_, i) => _tile(chats[i]),
                    ),
            ),
            const Divider(height: 1, color: ChatColors.divider),
            Padding(
              padding: const EdgeInsets.all(12),
              child: AppButton(
                text: _selected.length > 1
                    ? tr(
                        'Send (${_selected.length})',
                        'Отправить (${_selected.length})',
                      )
                    : tr('Send', 'Отправить'),
                onPressed: _selected.isEmpty
                    ? null
                    : () => Navigator.pop(context, [
                        for (final x in all)
                          if (_selected.contains(x.chatId)) x,
                      ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ▶ Сатри чат: аватар | ном | доираи интихоб.
  Widget _tile(ChatItem chat) {
    final on = _selected.contains(chat.chatId);
    return ListTile(
      onTap: () => setState(
        () => on ? _selected.remove(chat.chatId) : _selected.add(chat.chatId),
      ),
      leading: ClipOval(child: UserAvatar(image: chat.other.image, size: 44)),
      title: Text(_c.nameFor(chat)),
      subtitle: Text(
        chat.other.userName,
        style: const TextStyle(color: ChatColors.textSecondary),
      ),
      trailing: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: on ? ChatColors.primary : ChatColors.transparent,
          border: Border.all(
            color: on ? ChatColors.primary : ChatColors.border,
            width: 2,
          ),
        ),
        child: on
            ? const Icon(Icons.check, size: 16, color: ChatColors.white)
            : null,
      ),
    );
  }
}
