// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ТАВСИЯҲО, вақте чат нест: "Аккаунтҳо барои обуна".
// Ҳар сатр: аватар | логин | [Обуна шудан] [×]. Ҳама пӯшида → матни холӣ.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Вақте чат нест: "Аккаунтҳо барои обуна" — корбарон аз /User/get-users,
// ки ман ба онҳо обуна нестам. [Обуна шудан] → API, [×] → пинҳон (дар дастгоҳ).
// Вақте ҳама пӯшида шаванд — матни холӣ.
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/widgets/snack.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/services/chat_local_store.dart';
import 'package:team3/pages/chat/services/chat_service.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/widgets/user_avatar.dart';
import 'package:team3/shared/i18n/app_language.dart';

class RecommendationsList extends StatefulWidget {
  const RecommendationsList({super.key});

  @override
  State<RecommendationsList> createState() => _RecommendationsListState();
}

class _RecommendationsListState extends State<RecommendationsList> {
  final _c = ChatController.instance;
  final _service = ChatService();
  late final _store = ChatLocalStore(_c.myId);
  List<ChatUser>? _users;
  Set<String> _dismissed = {};
  final _followed = <String>{};
  final _busy = <String>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  // ▶ Корбарон аз backend (бе худам ва бе онҳое, ки обуна ҳастам).
  Future<void> _load() async {
    _dismissed = await _store.dismissedRecs();
    final results = await Future.wait([
      _service.getUsersPage(),
      _service.getSubscriptions(_c.myId),
    ]);
    final following = (results[1].data ?? []).map((u) => u.id).toSet();
    final users = (results[0].data ?? [])
        .where((u) => u.id != _c.myId && !following.contains(u.id))
        .toList();
    if (mounted) setState(() => _users = users);
  }

  // ▶ Тугмаи ×: пинҳон кардан.
  Future<void> _dismiss(ChatUser u) async {
    setState(() => _dismissed.add(u.id));
    await _store.saveDismissedRecs(_dismissed);
  }

  // ▶ Тугмаи "Обуна шудан".
  Future<void> _toggleFollow(ChatUser u) async {
    setState(() => _busy.add(u.id));
    final was = _followed.contains(u.id);
    final res = was
        ? await _service.unfollow(u.id)
        : await _service.follow(u.id);
    if (!mounted) return;
    setState(() {
      _busy.remove(u.id);
      if (res.isSuccess) {
        was ? _followed.remove(u.id) : _followed.add(u.id);
      }
    });
    if (!res.isSuccess) showSnack(context, res.errorMessage, error: true);
  }

  // ▶ Пахш ба сатр: чат сохта мешавад.
  Future<void> _message(ChatUser u) async {
    final res = await _service.createChat(u.id);
    if (!mounted) return;
    if (res.isSuccess) {
      await _c.refresh();
    } else {
      showSnack(context, res.errorMessage, error: true);
    }
  }

  // ▶ ТАРҲ: сарлавҳа + рӯйхат (ё матни холӣ).
  @override
  Widget build(BuildContext context) {
    final users = _users;
    if (users == null) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final visible = users.where((u) => !_dismissed.contains(u.id)).toList();
    if (visible.isEmpty) {
      return Padding(
        padding: EdgeInsets.fromLTRB(24, 60, 24, 24),
        child: Column(
          children: [
            Icon(Icons.forum_outlined, size: 56, color: ChatColors.hint),
            SizedBox(height: 12),
            Text(
              tr('No messages yet', 'Сообщений пока нет'),
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 6),
            Text(
              tr(
                'Tap ✎ to message your friends.',
                'Нажмите ✎, чтобы написать друзьям.',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(color: ChatColors.textSecondary),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text(
            tr('Accounts to follow', 'Аккаунты для подписки'),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        for (final u in visible.take(15))
          ListTile(
            leading: UserAvatar(image: u.image, size: 52),
            title: Text(
              u.userName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              u.fullName.isNotEmpty && u.fullName != u.userName
                  ? u.fullName
                  : tr('Suggested for you', 'Рекомендации для вас'),
              style: const TextStyle(color: ChatColors.textSecondary),
            ),
            onTap: () => _message(u),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 34,
                  child: FilledButton(
                    onPressed: _busy.contains(u.id)
                        ? null
                        : () => _toggleFollow(u),
                    style: FilledButton.styleFrom(
                      backgroundColor: _followed.contains(u.id)
                          ? ChatColors.tonalButton
                          : ChatColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      _followed.contains(u.id)
                          ? tr('Following', 'Вы подписаны')
                          : tr('Follow', 'Подписаться'),
                      style: const TextStyle(
                        color: ChatColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: tr('Hide', 'Скрыть'),
                  icon: const Icon(
                    Icons.close,
                    size: 20,
                    color: ChatColors.hint,
                  ),
                  onPressed: () => _dismiss(u),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
