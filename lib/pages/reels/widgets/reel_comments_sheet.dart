import 'package:flutter/material.dart';
import 'package:team3/pages/reels/models/reel_model.dart';
import 'package:team3/pages/reels/widgets/format_count.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/time_ago.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Амалҳои reel, ки аз варақаи шарҳҳо ҳам даъват мешаванд (❤ 💬 🔁 ✈ 🔖, Follow).
class ReelSheetActions {
  const ReelSheetActions({
    required this.onLike,
    required this.onRepost,
    required this.onShare,
    required this.onSave,
    required this.onFollow,
    required this.onOpenProfile,
  });

  final VoidCallback onLike;
  final VoidCallback onRepost;
  final VoidCallback onShare;
  final VoidCallback onSave;
  final VoidCallback onFollow;
  final VoidCallback onOpenProfile;
}

/// Варақаи шарҳҳо мисли Instagram: муаллиф, матни reel, шарҳҳо бо ҷавобҳо,
/// сатри амалҳо ва майдони навиштан.
Future<void> showReelComments(
  BuildContext context, {
  required ReelModel reel,
  required Future<void> Function(String text) onSend,
  required Future<void> Function(ReelCommentModel comment) onLike,
  required ReelSheetActions actions,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusLarge),
      ),
    ),
    builder: (_) => ReelCommentsSheet(
      reel: reel,
      onSend: onSend,
      onLike: onLike,
      actions: actions,
    ),
  );
}

/// Шарҳ ва ҷавобҳояш. Сервер «ҷавоб» надорад: ҷавоб — шарҳе, ки бо `@ном`
/// сар мешавад; онро зери охирин шарҳи ҳамон кас мегузорем.
class _Thread {
  _Thread(this.comment);

  final ReelCommentModel comment;
  final List<ReelCommentModel> replies = [];
}

List<_Thread> _threads(List<ReelCommentModel> comments) {
  // Аз кӯҳна ба нав, то ҷавоб пас аз шарҳи асосӣ ояд.
  final ordered = [...comments]
    ..sort((a, b) {
      final da = a.date, db = b.date;
      if (da == null || db == null) return 0;
      return da.compareTo(db);
    });
  final threads = <_Thread>[];
  final lastByUser = <String, _Thread>{};
  for (final c in ordered) {
    final target = c.isReply ? lastByUser[c.mention.toLowerCase()] : null;
    if (target != null) {
      target.replies.add(c);
    } else {
      final t = _Thread(c);
      threads.add(t);
      lastByUser[c.userName.toLowerCase()] = t;
    }
  }
  // Навтарин шарҳҳо дар боло, ҷавобҳо дар дохил аз кӯҳна ба нав.
  return threads.reversed.toList();
}

class ReelCommentsSheet extends StatefulWidget {
  const ReelCommentsSheet({
    super.key,
    required this.reel,
    required this.onSend,
    required this.onLike,
    required this.actions,
  });

  final ReelModel reel;
  final Future<void> Function(String text) onSend;
  final Future<void> Function(ReelCommentModel comment) onLike;
  final ReelSheetActions actions;

  @override
  State<ReelCommentsSheet> createState() => _ReelCommentsSheetState();
}

class _ReelCommentsSheetState extends State<ReelCommentsSheet> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _sending = false;
  String? _error;

  /// Ба кӣ ҷавоб медиҳем (`null` — шарҳи оддӣ).
  String? _replyTo;

  /// Шарҳҳое, ки ҷавобҳояшон кушода аст.
  final Set<ReelCommentModel> _expanded = {};

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Амали reel + аз нав кашидани варақа (рақамҳо фавран иваз шаванд).
  void _act(VoidCallback action) {
    action();
    setState(() {});
  }

  /// «Reply»: майдон бо `@ном ` пур мешавад ва клавиатура мекушояд.
  void _reply(ReelCommentModel c) {
    final mention = '@${c.userName} ';
    setState(() => _replyTo = c.userName);
    _controller.value = TextEditingValue(
      text: mention,
      selection: TextSelection.collapsed(offset: mention.length),
    );
    _focus.requestFocus();
  }

  void _cancelReply() {
    setState(() => _replyTo = null);
    _controller.clear();
  }

  Future<void> _like(ReelCommentModel c) async {
    final f = widget.onLike(c);
    setState(() {}); // ❤ фавран иваз шавад
    await f;
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.onSend(text);
      _controller.clear();
      _replyTo = null;
    } catch (e) {
      _error = tr('Comment was not sent', 'Комментарий не отправлен');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reel = widget.reel;
    final threads = _threads(reel.comments);
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SizedBox(
        height: media.size.height * 0.75,
        child: Column(
          children: [
            const SizedBox(height: AppSizes.s),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            _header(reel),
            Divider(height: 1, color: AppColors.divider),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: AppSizes.s),
                children: [
                  if (reel.content.isNotEmpty) _caption(reel),
                  if (threads.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(AppSizes.xxl),
                      child: Text(
                        tr(
                          'No comments yet.\nStart the conversation.',
                          'Комментариев пока нет.\nНачните переписку.',
                        ),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.secondary,
                      ),
                    ),
                  for (final t in threads) ..._thread(t),
                ],
              ),
            ),
            Divider(height: 1, color: AppColors.divider),
            _actionsBar(reel),
            if (_replyTo != null) _replyBanner(),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.xs),
                child: Text(
                  _error!,
                  style: AppTextStyles.caption.copyWith(color: AppColors.error),
                ),
              ),
            Divider(height: 1, color: AppColors.divider),
            _input(),
          ],
        ),
      ),
    );
  }

  /// Муаллиф: аватар бо ҳалқа, ном, «Original audio», Follow.
  Widget _header(ReelModel reel) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.l,
        AppSizes.m,
        AppSizes.s,
        AppSizes.m,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: widget.actions.onOpenProfile,
            child: AvatarView(image: reel.userImage, size: 36, hasStory: true),
          ),
          const SizedBox(width: AppSizes.m),
          Expanded(
            child: GestureDetector(
              onTap: widget.actions.onOpenProfile,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reel.userName,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.username,
                  ),
                  Text(
                    tr('Original audio', 'Оригинальное аудио'),
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
          ),
          if (reel.userId.isNotEmpty)
            TextButton(
              onPressed: () => _act(widget.actions.onFollow),
              child: Text(
                reel.isFollowing
                    ? tr('Following', 'Вы подписаны')
                    : tr('Follow', 'Подписаться'),
                style: AppTextStyles.username.copyWith(
                  color: reel.isFollowing
                      ? AppColors.textPrimary
                      : AppColors.accent,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Матни reel ҳамчун «шарҳи аввал» — бо #ҳештегҳои кабуд.
  Widget _caption(ReelModel reel) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.l,
        AppSizes.s,
        AppSizes.l,
        AppSizes.m,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AvatarView(image: reel.userImage, size: AppSizes.avatarSmall),
          const SizedBox(width: AppSizes.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _nameAndTime(reel.userName, reel.date),
                const SizedBox(height: 2),
                Text.rich(_rich(reel.content)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _thread(_Thread t) {
    final open = _expanded.contains(t.comment);
    return [
      _CommentTile(
        comment: t.comment,
        onLike: () => _like(t.comment),
        onReply: () => _reply(t.comment),
      ),
      if (t.replies.isNotEmpty)
        _RepliesToggle(
          label: open
              ? tr('Hide replies', 'Скрыть ответы')
              : tr(
                  'View all replies (${t.replies.length})',
                  'Смотреть все ответы (${t.replies.length})',
                ),
          onTap: () => setState(
            () => open ? _expanded.remove(t.comment) : _expanded.add(t.comment),
          ),
        ),
      if (open)
        for (final r in t.replies)
          _CommentTile(
            comment: r,
            indent: true,
            onLike: () => _like(r),
            onReply: () => _reply(r),
          ),
    ];
  }

  /// ❤ 318  💬 32  🔁  ✈        🔖  ва «19 hours ago».
  Widget _actionsBar(ReelModel reel) {
    Widget action(
      IconData icon,
      String count,
      VoidCallback onTap, {
      Color? color,
    }) {
      return GestureDetector(
        onTap: () => _act(onTap),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.only(right: 22),
          child: Row(
            children: [
              Icon(icon, size: 27, color: color ?? AppColors.textPrimary),
              if (count.isNotEmpty) ...[
                const SizedBox(width: 6),
                Text(
                  count,
                  style: AppTextStyles.username.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final a = widget.actions;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.l,
        AppSizes.m + 2,
        AppSizes.s,
        AppSizes.m,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              action(
                reel.isLiked ? AppIcons.liked : AppIcons.like,
                formatCount(reel.likeCount),
                a.onLike,
                color: reel.isLiked ? AppColors.like : AppColors.textPrimary,
              ),
              action(
                AppIcons.comment,
                formatCount(reel.commentCount),
                () => _focus.requestFocus(),
              ),
              action(
                AppIcons.repost,
                reel.isReposted ? '1' : '',
                a.onRepost,
                color: reel.isReposted
                    ? AppColors.textPrimary.withValues(alpha: 0.6)
                    : AppColors.textPrimary,
              ),
              action(AppIcons.share, '', a.onShare),
              const Spacer(),
              GestureDetector(
                onTap: () => _act(a.onSave),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.only(right: AppSizes.s),
                  child: Icon(
                    reel.isFavorite ? AppIcons.saved : AppIcons.save,
                    size: 27,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          if (reel.date != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSizes.s + 2),
              child: Text(
                timeAgoLong(reel.date),
                style: AppTextStyles.secondary.copyWith(fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }

  Widget _replyBanner() {
    return Container(
      color: AppColors.inputFill,
      padding: const EdgeInsets.only(left: AppSizes.l),
      child: Row(
        children: [
          Expanded(
            child: Text(
              tr('Replying to @$_replyTo', 'Ответ @$_replyTo'),
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.secondary,
            ),
          ),
          IconButton(
            onPressed: _cancelReply,
            icon: const Icon(AppIcons.close, size: 18),
          ),
        ],
      ),
    );
  }

  /// Аватар · «Add a comment…» · Post / 🙂.
  Widget _input() {
    final hasText = _controller.text.trim().isNotEmpty;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.l,
          AppSizes.s,
          AppSizes.s,
          AppSizes.s,
        ),
        child: Row(
          children: [
            const AvatarView(image: '', size: AppSizes.avatarSmall),
            const SizedBox(width: AppSizes.m),
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                onSubmitted: (_) => _send(),
                style: AppTextStyles.body,
                decoration: InputDecoration(
                  hintText: tr('Add a comment...', 'Добавьте комментарий...'),
                  hintStyle: AppTextStyles.secondary,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                ),
              ),
            ),
            if (_sending)
              const Padding(
                padding: EdgeInsets.all(AppSizes.m),
                child: SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else if (hasText)
              TextButton(
                onPressed: _send,
                child: Text(
                  tr('Post', 'Опубликовать'),
                  style: AppTextStyles.link,
                ),
              )
            else
              IconButton(
                onPressed: () => _focus.requestFocus(),
                icon: const Icon(AppIcons.smile, size: 24),
              ),
          ],
        ),
      ),
    );
  }
}

/// «ном  19h» — ном ғафс, вақт хокистарӣ.
Widget _nameAndTime(String name, DateTime? date) => Text.rich(
  TextSpan(
    children: [
      TextSpan(text: name, style: AppTextStyles.username),
      TextSpan(text: '  ${timeAgo(date)}', style: AppTextStyles.caption),
    ],
  ),
);

/// Матн бо `@ном` ва `#ҳештег` бо ранги кабуд.
InlineSpan _rich(String text) {
  final parts = <InlineSpan>[];
  final pattern = RegExp(r'[@#][\w.]+');
  var last = 0;
  for (final m in pattern.allMatches(text)) {
    if (m.start > last) {
      parts.add(
        TextSpan(
          text: text.substring(last, m.start),
          style: AppTextStyles.body,
        ),
      );
    }
    parts.add(
      TextSpan(
        text: m.group(0),
        style: AppTextStyles.body.copyWith(color: AppColors.accent),
      ),
    );
    last = m.end;
  }
  if (last < text.length) {
    parts.add(TextSpan(text: text.substring(last), style: AppTextStyles.body));
  }
  return TextSpan(children: parts);
}

/// «——— View all replies (1)».
class _RepliesToggle extends StatelessWidget {
  const _RepliesToggle({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.l + AppSizes.avatarSmall + AppSizes.m,
          AppSizes.xs,
          AppSizes.l,
          AppSizes.s,
        ),
        child: Row(
          children: [
            Container(width: 24, height: 1, color: AppColors.textSecondary),
            const SizedBox(width: AppSizes.m),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    required this.onLike,
    required this.onReply,
    this.indent = false,
  });

  final ReelCommentModel comment;
  final VoidCallback onLike;
  final VoidCallback onReply;

  /// Ҷавоб — дарунтар ва бо аватари хурдтар, мисли Instagram.
  final bool indent;

  @override
  Widget build(BuildContext context) {
    final meta = AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        indent ? AppSizes.l + AppSizes.avatarSmall + AppSizes.m : AppSizes.l,
        AppSizes.s,
        AppSizes.xs,
        AppSizes.s,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AvatarView(
            image: comment.userImage,
            size: indent ? 24 : AppSizes.avatarSmall,
          ),
          const SizedBox(width: AppSizes.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _nameAndTime(comment.userName, comment.date),
                const SizedBox(height: 2),
                Text.rich(_rich(comment.text)),
                const SizedBox(height: AppSizes.xs + 2),
                Row(
                  children: [
                    if (comment.likeCount > 0) ...[
                      Text(
                        comment.likeCount == 1
                            ? tr('1 like', '1 отметка «Нравится»')
                            : tr(
                                '${comment.likeCount} likes',
                                '${comment.likeCount} отметок «Нравится»',
                              ),
                        style: meta,
                      ),
                      const SizedBox(width: AppSizes.l),
                    ],
                    GestureDetector(
                      onTap: onReply,
                      child: Text(tr('Reply', 'Ответить'), style: meta),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onLike,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              comment.isLiked ? AppIcons.liked : AppIcons.like,
              size: 16,
              color: comment.isLiked ? AppColors.like : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
