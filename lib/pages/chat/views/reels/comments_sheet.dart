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
  final _focus = FocusNode();
  bool _sending = false;

  /// Шохаҳое, ки ҷавобҳояшон кушода аст (id-и шарҳи асосӣ).
  final Set<int> _expanded = {};

  /// Ба кадом шарҳ ҷавоб медиҳем (барои «Ҷавоб ба …» болои майдон).
  ReelComment? _replyTo;

  List<ReelComment> get _comments => widget.reel.comments;

  @override
  void initState() {
    super.initState();
    _fillNames();
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  // ▶ Сервер дар шарҳ userName намедиҳад → аз профил (бо кэш) мегирем.
  Future<void> _fillNames() async {
    final missing = {
      for (final c in _comments)
        if (c.userName.isEmpty && c.userId.isNotEmpty) c.userId,
    };
    if (missing.isEmpty) return;
    final found = <String, ({String name, String image})>{};
    await Future.wait([
      for (final id in missing)
        _service.getUserBrief(id).then((b) {
          if (b != null && b.name.isNotEmpty) found[id] = b;
        }),
    ]);
    if (!mounted || found.isEmpty) return;
    setState(() {
      for (var i = 0; i < _comments.length; i++) {
        final b = found[_comments[i].userId];
        if (b != null && _comments[i].userName.isEmpty) {
          _comments[i] = _comments[i].withUser(b.name, b.image);
        }
      }
    });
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
    await _fillNames();
  }

  // ▶ «Ҷавоб додан» → «@username » дар майдон ва клавиатура.
  void _reply(ReelComment c) {
    if (c.userName.isEmpty) return;
    final mention = '@${c.userName} ';
    setState(() => _replyTo = c);
    _text.value = TextEditingValue(
      text: mention,
      selection: TextSelection.collapsed(offset: mention.length),
    );
    _focus.requestFocus();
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
    // Ҷавоб фиристода шуд → шохаи ӯро кушода нишон медиҳем.
    final parent = _replyTo;
    _text.clear();
    setState(() => _replyTo = null);
    await _reload();
    if (parent != null && mounted) {
      for (final t in CommentThread.build(_comments)) {
        if (t.root.id == parent.id || t.replies.any((r) => r.id == parent.id)) {
          setState(() => _expanded.add(t.root.id));
        }
      }
    }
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

  // ▶ РӮЙХАТИ ШОХАҲО (мисли Instagram):
  //   шарҳ
  //     ── Дидани 3 ҷавоб        ← пахш → ҷавобҳо кушода мешаванд
  //     (ҷавоб) (ҷавоб) ...
  //     ── Пинҳон кардани ҷавобҳо
  Widget _threadList(String myId) {
    final threads = CommentThread.build(_comments);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        for (final t in threads) ...[
          _commentRow(t.root, myId),
          if (t.replies.isNotEmpty) ...[
            if (_expanded.contains(t.root.id))
              for (final r in t.replies) _commentRow(r, myId, reply: true),
            _toggleReplies(t),
          ],
        ],
      ],
    );
  }

  // ▶ «── Дидани N ҷавоб» / «── Пинҳон кардани ҷавобҳо».
  Widget _toggleReplies(CommentThread t) {
    final open = _expanded.contains(t.root.id);
    return InkWell(
      onTap: () => setState(
        () => open ? _expanded.remove(t.root.id) : _expanded.add(t.root.id),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(64, 4, 16, 10),
        child: Row(
          children: [
            Container(width: 24, height: 1, color: ChatColors.hint),
            const SizedBox(width: 10),
            Text(
              open
                  ? tr('Hide replies', 'Скрыть ответы')
                  : tr('View ${t.replies.length} replies', 'Показать ответы (${t.replies.length})'),
              style: TextStyle(
                color: ChatColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ▶ ЯК ШАРҲ: аватар, ном · вақт, матн («@name» ранги дигар), «Ҷавоб додан».
  Widget _commentRow(ReelComment c, String myId, {bool reply = false}) {
    final mine = c.userId.isNotEmpty && c.userId == myId;
    final to = c.replyToName;
    final rest = to == null
        ? c.text
        : c.text.substring(c.text.indexOf(to) + to.length).trimLeft();
    return InkWell(
      onLongPress: mine ? () => _delete(c) : null,
      child: Padding(
        padding: EdgeInsets.fromLTRB(reply ? 64 : 16, 8, 8, 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UserAvatar(image: c.userImage, size: reply ? 26 : 34),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: c.userName.isEmpty ? '…' : c.userName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        if (c.date != null)
                          TextSpan(
                            text: '  ${timeAgo(c.date!)}',
                            style: TextStyle(
                              color: ChatColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text.rich(
                    TextSpan(
                      children: [
                        if (to != null)
                          TextSpan(
                            text: '@$to ',
                            style: TextStyle(color: ChatColors.link),
                          ),
                        TextSpan(text: rest),
                      ],
                    ),
                    style: TextStyle(
                      color: ChatColors.textPrimary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () => _reply(c),
                    child: Text(
                      tr('Reply', 'Ответить'),
                      style: TextStyle(
                        color: ChatColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (mine)
              IconButton(
                tooltip: tr('Delete', 'Удалить'),
                icon: Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: ChatColors.hint,
                ),
                onPressed: () => _delete(c),
              ),
          ],
        ),
      ),
    );
  }

  // ▶ «Ҷавоб ба @name  ✕» болои майдон.
  Widget _replyBanner() => Container(
    color: ChatColors.tonalButton,
    padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
    child: Row(
      children: [
        Expanded(
          child: Text(
            tr('Replying to @${_replyTo!.userName}', 'Ответ @${_replyTo!.userName}'),
            style: TextStyle(color: ChatColors.textSecondary, fontSize: 13),
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: Icon(Icons.close, size: 18, color: ChatColors.hint),
          onPressed: () => setState(() {
            _replyTo = null;
            _text.clear();
          }),
        ),
      ],
    ),
  );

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
          Divider(height: 1, color: ChatColors.divider),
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
                : _threadList(myId),
          ),
          Divider(height: 1, color: ChatColors.divider),
          if (_replyTo != null) _replyBanner(),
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
                      focusNode: _focus,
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
