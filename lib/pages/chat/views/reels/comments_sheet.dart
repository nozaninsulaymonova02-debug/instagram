// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ВАРАҚИ ШАРҲҲО барои reels/пост дар плеери чат (мисли Instagram).
//  Боло: «Шарҳҳо». Мобайн: рӯйхат (аватар, ном, вақт, матн).
//  Поён: аватари ман + «Шарҳ илова кунед...» + Фиристодан.
//  Шарҳи худ → пахши дароз → нест кардан.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/widgets/snack.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/services/chat_service.dart';
import 'package:team3/pages/chat/models/reel_details.dart';
import 'package:team3/pages/chat/widgets/time_ago.dart';
import 'package:team3/pages/chat/widgets/user_avatar.dart';
import 'package:team3/shared/i18n/app_language.dart';

// ▶ Варақро мекушояд. Пас аз пӯшидан r.comments навсозӣ шудааст.
Future<void> showCommentsSheet(BuildContext context, ReelDetails r) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: ChatColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.75,
      child: _CommentsSheet(reel: r),
    ),
  );
}

class _CommentsSheet extends StatefulWidget {
  final ReelDetails reel;
  const _CommentsSheet({required this.reel});

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final _service = ChatService();
  final _text = TextEditingController();
  bool _sending = false;

  List<ReelComment> get _comments => widget.reel.comments;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  // ▶ Шарҳҳоро аз сервер аз нав мегирад.
  Future<void> _reload() async {
    final fresh = await _service.getReelDetails(widget.reel.postId);
    if (fresh == null || !mounted) return;
    setState(() {
      _comments
        ..clear()
        ..addAll(fresh.comments);
    });
  }

  // ▶ ФИРИСТОДАНИ ШАРҲ.
  Future<void> _send() async {
    final t = _text.text.trim();
    if (t.isEmpty || _sending) return;
    setState(() => _sending = true);
    final res = await _service.addComment(widget.reel.postId, t);
    if (!mounted) return;
    setState(() => _sending = false);
    if (!res.isSuccess) {
      showSnack(context, res.errorMessage, error: true);
      return;
    }
    _text.clear();
    await _reload();
  }

  // ▶ НЕСТ КАРДАНИ ШАРҲИ ХУД.
  Future<void> _delete(ReelComment c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ChatColors.surface,
        title: Text(tr('Delete comment?', 'Удалить комментарий?')),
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
    final res = await _service.deleteComment(c.id);
    if (!mounted) return;
    if (!res.isSuccess) {
      showSnack(context, res.errorMessage, error: true);
      return;
    }
    setState(() => _comments.removeWhere((x) => x.id == c.id));
  }

  @override
  Widget build(BuildContext context) {
    final myId = ChatController.instance.myId;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: ChatColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              tr('Comments', 'Комментарии'),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          const Divider(height: 1, color: ChatColors.divider),
          // Рӯйхат
          Expanded(
            child: _comments.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          tr('No comments yet', 'Комментариев пока нет'),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          tr('Start the conversation.', 'Начните переписку.'),
                          style: TextStyle(color: ChatColors.textSecondary),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _comments.length,
                    itemBuilder: (_, i) {
                      final c = _comments[i];
                      final mine = c.userId.isNotEmpty && c.userId == myId;
                      return ListTile(
                        onLongPress: mine ? () => _delete(c) : null,
                        leading: UserAvatar(image: c.userImage, size: 36),
                        title: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: c.userName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              if (c.date != null)
                                TextSpan(
                                  text: '  ${timeAgo(c.date!)}',
                                  style: const TextStyle(
                                    color: ChatColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        subtitle: Text(
                          c.text,
                          style: const TextStyle(
                            color: ChatColors.textPrimary,
                            fontSize: 14,
                          ),
                        ),
                        trailing: mine
                            ? IconButton(
                                tooltip: tr('Delete', 'Удалить'),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: ChatColors.hint,
                                ),
                                onPressed: () => _delete(c),
                              )
                            : null,
                      );
                    },
                  ),
          ),
          const Divider(height: 1, color: ChatColors.divider),
          // Майдони навиштан
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: tr(
                          'Add a comment...',
                          'Добавьте комментарий...',
                        ),
                        isDense: true,
                        filled: true,
                        fillColor: ChatColors.tonalButton,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  _sending
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : TextButton(
                          onPressed: _send,
                          child: Text(
                            tr('Send', 'Отправить'),
                            style: TextStyle(
                              color: ChatColors.link,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
