// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ВАРАҚАИ МУБОДИЛА (тугмаи ✈ дар Reels/пост).
// Боло: ҷустуҷӯ. Мобайн: аватарҳо (интихоби якчанд). Поён: "Паём..." + Фиристодан
// ё (агар касе интихоб нашуда бошад) Ба ҳикоя | Нусхаи пайванд | Мубодила.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Варақаи "Мубодила" (тугмаи ✈ дар Reels / пост / ҳикоя).
//   [🔍 Ҷустуҷӯ]
//   аватарҳои чатҳо/дӯстон (интихоби якчанд)
//   [Паём нависед...] [Фиристодан]
//   ➕ Ба ҳикоя · 🔗 Нусхаи пайванд · ↗ Мубодила
//
// Истифода (масалан Abubakr дар Reels):
//   import '../../chat/presentation/widgets/share_sheet.dart';
//   showShareSheet(context, SharedRef(SharedType.reel, postId, ownerUserName));
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/widgets/snack.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/services/chat_service.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/widgets/user_avatar.dart';
import 'package:team3/shared/i18n/app_language.dart';

// ▶ Кушодан: компютер — диалог, телефон — варақи поён.
/// [onAddToStory] — агар дода шавад, тугмаи "Ба ҳикоя" онро даъват мекунад
/// (Nozanin: Stories). Агар не — паёми "ҳоло дастрас нест".
Future<void> showShareSheet(
  BuildContext context,
  SharedRef ref, {
  VoidCallback? onAddToStory,
}) {
  final wide = MediaQuery.of(context).size.width >= 800;
  final sheet = _ShareSheet(ref: ref, onAddToStory: onAddToStory);
  if (wide) {
    return showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: ChatColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: SizedBox(width: 520, height: 560, child: sheet),
      ),
    );
  }
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: ChatColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: FractionallySizedBox(heightFactor: 0.8, child: sheet),
    ),
  );
}

class _ShareSheet extends StatefulWidget {
  final SharedRef ref;
  final VoidCallback? onAddToStory;
  const _ShareSheet({required this.ref, this.onAddToStory});

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  final _c = ChatController.instance;
  final _service = ChatService();
  final _search = TextEditingController();
  final _text = TextEditingController();
  final _selected = <String, ChatUser>{}; // userId → user
  List<ChatUser> _people = [];
  List<ChatUser>? _results;
  Timer? _debounce;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _loadPeople();
  }

  // ▶ Одамон: аввал чатҳо, баъд обунаҳо.
  Future<void> _loadPeople() async {
    // Аввал чатҳои мавҷуда, баъд обунаҳо (бе такрор).
    final seen = <String>{};
    final list = <ChatUser>[];
    for (final ch in _c.allChats) {
      if (seen.add(ch.other.id)) list.add(ch.other);
    }
    setState(() => _people = List.of(list));
    final subs = await _service.getSubscriptions(_c.myId);
    for (final u in subs.data ?? <ChatUser>[]) {
      if (seen.add(u.id)) list.add(u);
    }
    if (mounted) setState(() => _people = list);
  }

  // ▶ Ҷустуҷӯи корбар (бо таъхири 350мс).
  void _onSearch(String q) {
    _debounce?.cancel();
    if (q.trim().isEmpty) {
      setState(() => _results = null);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      final res = await _service.searchUsers(q.trim());
      if (!mounted) return;
      setState(
        () =>
            _results = (res.data ?? []).where((u) => u.id != _c.myId).toList(),
      );
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _text.dispose();
    super.dispose();
  }

  // ▶ Ба ҳар интихобшуда: чат сохта → пост фиристода мешавад.
  Future<void> _send() async {
    if (_selected.isEmpty || _sending) return;
    setState(() => _sending = true);
    var ok = 0;
    String? error;
    for (final u in _selected.values) {
      final chat = await _service.createChat(u.id);
      if (!chat.isSuccess || chat.data == null) {
        error = chat.errorMessage;
        continue;
      }
      final res = await _service.sendShare(chat.data!, widget.ref, _text.text);
      if (res.isSuccess) {
        ok++;
      } else {
        error = res.errorMessage;
      }
    }
    unawaited(_c.refresh());
    if (!mounted) return;
    Navigator.pop(context);
    showSnack(
      context,
      error == null
          ? tr('Sent ($ok)', 'Отправлено ($ok)')
          : tr('Sent: $ok. Failed: $error', 'Отправлено: $ok. Ошибок: $error'),
      error: error != null,
    );
  }

  // ▶ Пайванд барои нусха.
  String get _link =>
      '${ApiEndpoints.baseUrl}/${widget.ref.type.name}/${widget.ref.id}';

  // ▶ ТАРҲИ ВАРАҚА.
  @override
  Widget build(BuildContext context) {
    final list = _results ?? _people;
    return Column(
      children: [
        const SizedBox(height: 8),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: ChatColors.border,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _search,
            onChanged: _onSearch,
            decoration: InputDecoration(
              hintText: tr('Search', 'Поиск'),
              prefixIcon: const Icon(Icons.search, color: ChatColors.hint),
              filled: true,
              fillColor: ChatColors.tonalButton,
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? Center(
                  child: Text(
                    tr('No one found', 'Никого не найдено'),
                    style: TextStyle(color: ChatColors.textSecondary),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 110,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final u = list[i];
                    final sel = _selected.containsKey(u.id);
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(
                        () =>
                            sel ? _selected.remove(u.id) : _selected[u.id] = u,
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 6),
                          Stack(
                            children: [
                              UserAvatar(image: u.image, size: 64),
                              if (sel)
                                const Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: CircleAvatar(
                                    radius: 11,
                                    backgroundColor: ChatColors.primary,
                                    child: Icon(
                                      Icons.check,
                                      size: 14,
                                      color: ChatColors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            u.displayName,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        const Divider(height: 1, color: ChatColors.divider),
        if (_selected.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _text,
                  decoration: InputDecoration(
                    hintText: tr('Message...', 'Напишите сообщение...'),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton(
                    onPressed: _sending ? null : _send,
                    style: FilledButton.styleFrom(
                      backgroundColor: ChatColors.primary,
                      shape: const StadiumBorder(),
                    ),
                    child: _sending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            _selected.length == 1
                                ? tr('Send', 'Отправить')
                                : tr(
                                    'Send separately',
                                    'Отправить по отдельности',
                                  ),
                            style: const TextStyle(
                              color: ChatColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          )
        else
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _action(
                    Icons.add_circle_outline,
                    tr('Add to story', 'В историю'),
                    () {
                      Navigator.pop(context);
                      if (widget.onAddToStory != null) {
                        widget.onAddToStory!();
                      } else {
                        showSnack(context, tr('Coming soon', 'Скоро'));
                      }
                    },
                  ),
                  _action(
                    Icons.link,
                    tr('Copy link', 'Копировать ссылку'),
                    () async {
                      await Clipboard.setData(ClipboardData(text: _link));
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      showSnack(
                        context,
                        tr('Link copied', 'Ссылка скопирована'),
                      );
                    },
                  ),
                  _action(Icons.ios_share, tr('Share', 'Поделиться'), () async {
                    await Clipboard.setData(ClipboardData(text: _link));
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    showSnack(
                      context,
                      tr(
                        'Link copied — paste it anywhere',
                        'Ссылка скопирована — вставьте куда угодно',
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // ▶ Тугмаҳои поён (Ба ҳикоя, Пайванд, Мубодила).
  Widget _action(IconData icon, String label, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.all(6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: ChatColors.tonalButton,
            child: Icon(icon, color: ChatColors.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    ),
  );
}
