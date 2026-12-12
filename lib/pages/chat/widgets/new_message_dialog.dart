// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: "ПАЁМИ НАВ" (тугмаи ✎). Боло: ҷустуҷӯ. Мобайн: обунаҳо ё натиҷаи ҷустуҷӯ.
// Поён: тугмаи "Чат" → чат сохта мешавад.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// "Паёми нав": бе ҷустуҷӯ — танҳо обунаҳо (подписки);
// бо ҷустуҷӯ — ҳар корбар аз рӯи логин.
// Натиҷа: ChatItem-и сохташуда ё null.
import 'dart:async';

import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/widgets/app_button.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/services/chat_service.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/widgets/user_avatar.dart';
import 'package:team3/shared/i18n/app_language.dart';

// ▶ Кушодан; чати сохташударо бармегардонад.
Future<ChatItem?> showNewMessageDialog(BuildContext context) {
  return showDialog<ChatItem>(
    context: context,
    builder: (_) => const _NewMessageDialog(),
  );
}

class _NewMessageDialog extends StatefulWidget {
  const _NewMessageDialog();

  @override
  State<_NewMessageDialog> createState() => _NewMessageDialogState();
}

class _NewMessageDialogState extends State<_NewMessageDialog> {
  final _service = ChatService();
  final _c = ChatController.instance;
  final _search = TextEditingController();
  Timer? _debounce;

  List<ChatUser> _subscriptions = [];
  List<ChatUser> _results = [];
  bool _loading = true;
  bool _creating = false;
  String? _error;
  ChatUser? _selected;

  bool get _searching => _search.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _loadSubscriptions();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  // ▶ Обунаҳои ман (рӯйхати аввал).
  Future<void> _loadSubscriptions() async {
    final res = await _service.getSubscriptions(_c.myId);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _subscriptions = res.data ?? [];
      _error = res.isSuccess ? null : res.errorMessage;
    });
  }

  // ▶ Ҷустуҷӯи ҳар корбар.
  void _onSearch(String q) {
    _debounce?.cancel();
    setState(() {});
    if (q.trim().isEmpty) return;
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      setState(() => _loading = true);
      final res = await _service.searchUsers(q.trim());
      if (!mounted || _search.text.trim() != q.trim()) return;
      setState(() {
        _loading = false;
        // Худамро нишон намедиҳем.
        _results = (res.data ?? []).where((u) => u.id != _c.myId).toList();
        _error = res.isSuccess ? null : res.errorMessage;
      });
    });
  }

  // ▶ Тугмаи "Чат": createChat.
  Future<void> _create() async {
    final u = _selected;
    if (u == null) return;
    setState(() => _creating = true);
    final res = await _service.createChat(u.id);
    if (!mounted) return;
    setState(() => _creating = false);
    if (!res.isSuccess || res.data == null) {
      setState(() => _error = res.errorMessage);
      return;
    }
    final chat = ChatItem(chatId: res.data!, other: u);
    _c.addChatIfMissing(chat);
    Navigator.of(context).pop(chat);
  }

  @override
  Widget build(BuildContext context) {
    final list = _searching ? _results : _subscriptions;
    return Dialog(
      backgroundColor: ChatColors.surface,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 620),
        child: Column(
          children: [
            // Сарлавҳа
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(
                children: [
                  const SizedBox(width: 40),
                  Expanded(
                    child: Text(
                      tr('New message', 'Новое сообщение'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ChatColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: ChatColors.divider),
            // Кому:
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Text(
                    tr('To:', 'Кому:'),
                    style: TextStyle(
                      color: ChatColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _search,
                      autofocus: true,
                      onChanged: _onSearch,
                      style: const TextStyle(color: ChatColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: tr('Search...', 'Поиск...'),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: ChatColors.divider),
            if (!_searching)
              Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    tr('Following', 'Подписки'),
                    style: TextStyle(
                      color: ChatColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            Expanded(child: _buildList(list)),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _error!,
                  style: const TextStyle(color: ChatColors.error),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: AppButton(
                  text: tr('Chat', 'Чат'),
                  loading: _creating,
                  onPressed: _selected == null ? null : _create,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ▶ Рӯйхати корбарон бо интихоб.
  Widget _buildList(List<ChatUser> list) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (list.isEmpty) {
      return Center(
        child: Text(
          _searching
              ? tr('No account found', 'Аккаунт не найден')
              : tr(
                  'You\'re not following anyone yet.\nSearch by username.',
                  'Вы пока ни на кого не подписаны.\nНайдите по имени пользователя.',
                ),
          textAlign: TextAlign.center,
          style: const TextStyle(color: ChatColors.textSecondary),
        ),
      );
    }
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) {
        final u = list[i];
        final sel = _selected?.id == u.id;
        return InkWell(
          onTap: () => setState(() => _selected = sel ? null : u),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                UserAvatar(image: u.image, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        u.displayName,
                        style: const TextStyle(
                          color: ChatColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        u.userName,
                        style: const TextStyle(
                          color: ChatColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: sel ? ChatColors.primary : ChatColors.transparent,
                    border: Border.all(
                      color: sel ? ChatColors.primary : ChatColors.textPrimary,
                      width: 1.5,
                    ),
                  ),
                  child: sel
                      ? const Icon(
                          Icons.check,
                          size: 16,
                          color: ChatColors.white,
                        )
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
