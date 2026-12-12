// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ПАНЕЛИ ⓘ (маълумоти чат): mute, иштирокчиён, лақабҳо, блок, шикоят, нест кардан.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// "Маълумот" дар бораи чат: хомӯш кардан, иштирокчиён, лақаб, блок, шикоят, нест кардан.
import 'package:flutter/material.dart';

import 'package:team3/pages/chat/models/chat_theme.dart';
import 'package:team3/pages/chat/services/chat_service.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/widgets/snack.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/widgets/story_avatar.dart';
import 'package:team3/shared/i18n/app_language.dart';

class ChatInfoPanel extends StatelessWidget {
  final ChatItem chat;
  final VoidCallback onClose;
  final VoidCallback onDeleted;

  /// Мавзӯи ҳозираи чат (аз сервер).
  final String? currentTheme;

  /// Фони ҳозираи чат (аз сервер).
  final String? currentBackground;

  const ChatInfoPanel({
    super.key,
    required this.chat,
    required this.onClose,
    required this.onDeleted,
    this.currentTheme,
    this.currentBackground,
  });

  ChatBackground _bgNow(ChatController c) => ChatBackground.byName(
    c.backgroundOverride[chat.chatId] ?? currentBackground,
  );

  // ▶ ИНТИХОБИ ФОН: шабака бо намунаҳо → паёми "🖼bg:" ба backend.
  Future<void> _pickBackground(BuildContext context) async {
    final c = ChatController.instance;
    final now = _bgNow(c);
    final picked = await showModalBottomSheet<ChatBackground>(
      context: context,
      backgroundColor: ChatColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  tr('Chat background', 'Фон чата'),
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  for (final b in ChatBackground.values)
                    GestureDetector(
                      onTap: () => Navigator.pop(ctx, b),
                      child: Column(
                        children: [
                          Container(
                            width: 84,
                            height: 120,
                            padding: const EdgeInsets.all(8),
                            decoration: b.decoration.copyWith(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: b == now
                                    ? ChatColors.primary
                                    : ChatColors.border,
                                width: b == now ? 2 : 1,
                              ),
                            ),
                            // Намуна: ду ҳубоби хурд.
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                _miniBubble(ChatColors.tonalButton, left: true),
                                const SizedBox(height: 4),
                                _miniBubble(ChatColors.primary, left: false),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            b.label,
                            style: TextStyle(
                              fontSize: 12,
                              color: b == now
                                  ? ChatColors.textPrimary
                                  : ChatColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || picked == now) return;
    c.setBackgroundOverride(chat.chatId, picked.name);
    final res = await ChatService().sendMessage(
      chat.chatId,
      text: ChatMessage.encodeBackground(picked.name),
    );
    if (!context.mounted) return;
    if (!res.isSuccess) {
      c.setBackgroundOverride(chat.chatId, null);
      showSnack(context, res.errorMessage, error: true);
    }
  }

  static Widget _miniBubble(Color color, {required bool left}) => Align(
    alignment: left ? Alignment.centerLeft : Alignment.centerRight,
    child: Container(
      width: 40,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
    ),
  );

  // ▶ ИНТИХОБИ МАВЗӮЪ: рӯйхат бо намуна → паёми "🎨theme:" ба backend.
  Future<void> _pickTheme(BuildContext context) async {
    final c = ChatController.instance;
    final now = ChatTheme.byName(c.themeOverride[chat.chatId] ?? currentTheme);
    final picked = await showModalBottomSheet<ChatTheme>(
      context: context,
      backgroundColor: ChatColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  tr('Chat theme', 'Тема чата'),
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              for (final t in ChatTheme.values)
                ListTile(
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: t.bubble(BorderRadius.circular(18)),
                  ),
                  title: Text(t.label),
                  // Намунаи ҳубоб
                  subtitle: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(top: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: t.bubble(BorderRadius.circular(14)),
                      child: Text(
                        tr('Hi! 👋', 'Привет! 👋'),
                        style: TextStyle(color: ChatColors.white, fontSize: 13),
                      ),
                    ),
                  ),
                  trailing: t == now
                      ? const Icon(
                          Icons.check_circle,
                          color: ChatColors.primary,
                        )
                      : null,
                  onTap: () => Navigator.pop(ctx, t),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (picked == null || picked == now) return;
    c.setThemeOverride(chat.chatId, picked.name);
    final res = await ChatService().sendMessage(
      chat.chatId,
      text: ChatMessage.encodeTheme(picked.name),
    );
    if (!context.mounted) return;
    if (!res.isSuccess) {
      c.setThemeOverride(chat.chatId, null);
      showSnack(context, res.errorMessage, error: true);
    }
  }

  // ▶ Гузоштани лақаб.
  Future<void> _nickname(BuildContext context) async {
    final c = ChatController.instance;
    final ctrl = TextEditingController(text: c.nicknames[chat.chatId] ?? '');
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ChatColors.surface,
        title: Text(tr('Nickname', 'Псевдоним')),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 30,
          decoration: InputDecoration(hintText: chat.other.displayName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, ''),
            child: Text(tr('Clear', 'Очистить')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: Text(tr('Save', 'Сохранить')),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (name != null) await c.setNickname(chat.chatId, name);
  }

  // ▶ Шикоят (API нест).
  Future<void> _report(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ChatColors.surface,
        title: Text(tr('Report', 'Пожаловаться')),
        content: Text(
          tr(
            'The server has no report API yet. This button will work once the backend adds it.',
            'На сервере пока нет API для жалоб. Кнопка заработает, когда его добавят.',
          ),
          style: TextStyle(color: ChatColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('OK', 'ОК')),
          ),
        ],
      ),
    );
  }

  // ▶ Нест кардани чат.
  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ChatColors.surface,
        title: Text(tr('Delete chat?', 'Удалить чат?')),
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
    final err = await ChatController.instance.deleteChat(chat.chatId);
    if (!context.mounted) return;
    if (err != null) {
      showSnack(context, err, error: true);
    } else {
      onDeleted();
    }
  }

  // ▶ ТАРҲИ ПАНЕЛ.
  @override
  Widget build(BuildContext context) {
    final c = ChatController.instance;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final muted = c.muted.contains(chat.chatId);
        final blocked = c.blocked.contains(chat.chatId);
        return Container(
          color: ChatColors.background,
          // ListView — то дар экрани паст ҳам ҳамаи бандҳо намоён бошанд.
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              SizedBox(
                height: 64,
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        tr('Details', 'Информация'),
                        style: TextStyle(
                          color: ChatColors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: onClose,
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: ChatColors.divider),
              SwitchListTile(
                secondary: const Icon(Icons.notifications_none),
                title: Text(tr('Mute notifications', 'Отключить уведомления')),
                value: muted,
                onChanged: (_) => c.toggleMute(chat.chatId),
              ),
              // ▶ МАВЗӮИ ЧАТ → варақаи интихоб.
              ListTile(
                leading: Container(
                  width: 24,
                  height: 24,
                  decoration: ChatTheme.byName(
                    c.themeOverride[chat.chatId] ?? currentTheme,
                  ).bubble(BorderRadius.circular(12)),
                ),
                title: Text(tr('Theme', 'Тема')),
                subtitle: Text(
                  ChatTheme.byName(c.themeOverride[chat.chatId] ?? currentTheme)
                      .label,
                  style: const TextStyle(color: ChatColors.textSecondary),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _pickTheme(context),
              ),
              // ▶ ФОНИ ЧАТ → варақаи интихоб (алоҳида аз мавзӯъ).
              ListTile(
                leading: Container(
                  width: 24,
                  height: 24,
                  decoration: _bgNow(c).decoration.copyWith(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: ChatColors.border),
                  ),
                ),
                title: Text(tr('Background', 'Фон')),
                subtitle: Text(
                  _bgNow(c).label,
                  style: const TextStyle(color: ChatColors.textSecondary),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _pickBackground(context),
              ),
              const Divider(height: 1, color: ChatColors.divider),
              Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  tr('Members', 'Участники'),
                  style: TextStyle(
                    color: ChatColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ListTile(
                leading: StoryAvatar(user: chat.other, size: 48),
                title: Text(c.nameFor(chat)),
                subtitle: Text(
                  chat.other.userName,
                  style: const TextStyle(color: ChatColors.textSecondary),
                ),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, color: ChatColors.divider),
              ListTile(
                title: Text(tr('Nicknames', 'Псевдонимы')),
                onTap: () => _nickname(context),
              ),
              ListTile(
                title: Text(
                  blocked
                      ? tr('Unblock', 'Разблокировать')
                      : tr('Block', 'Заблокировать'),
                ),
                onTap: () => c.toggleBlock(chat.chatId),
              ),
              ListTile(
                title: Text(
                  tr('Report', 'Пожаловаться'),
                  style: TextStyle(color: ChatColors.error),
                ),
                onTap: () => _report(context),
              ),
              ListTile(
                title: Text(
                  tr('Delete chat', 'Удалить чат'),
                  style: TextStyle(color: ChatColors.error),
                ),
                onTap: () => _delete(context),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}
