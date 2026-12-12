// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: REELS/ПОСТИ ФИРИСТОДАШУДА — ПЛЕЕРИ КАЛОН, айнан мисли Instagram.
// Дар чат корти reels-ро пахш мекунед → ҳамин саҳифа кушода мешавад.
//  Боло: ← · аватар + «Шумо»/номи фиристанда + вақт · матни ӯ дар болои видео.
//  Мобайн: видео (пахш → pause/play, ду бор пахш → ❤ лайк) ё сурат.
//   Дар pause: ▶ ва болояш 🔊/🔇 — пахш → овоз хомӯш/фаъол.
//  Рост: ❤ лайк · 💬 шарҳҳо · 🔁 ба ҳикояи худ · ✈ мубодила · 🔖 сабт · ≡ меню.
//  Поён: аватари муаллиф + ном + «Обуна шудан», матни пост.
//  Поёнтарин: «Ҷавоб ба …» + ❤️ 😂 😮 (реаксия ба ҳамон паём дар чат) + ➕.
//  Reels-и худам: боло «← Reels +», поён «Ба чат фиристодан» · «Сохтан» (ба ҳикоя).
// Дидан → /Post/view-post. Шарҳҳо → comments_sheet.dart.
// Endpoint-ҳои Post/Follow/Story — дар ин ҷо танҳо барои чат.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/widgets/snack.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/services/chat_service.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/models/reel_details.dart';
import 'package:team3/pages/chat/widgets/emoji_picker.dart';
import 'package:team3/pages/chat/widgets/share_sheet.dart';
import 'package:team3/pages/chat/widgets/time_ago.dart';
import 'package:team3/pages/chat/widgets/user_avatar.dart';
import 'package:team3/pages/chat/views/reels/comments_sheet.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/shared/design/dark_scope.dart';

// ▶ Кушодани плеер: openReelViewer(context, postId, message: паёми чат).
//   [message] — паёме, ки reels-ро овард (барои ҷавоб ва реаксия).
Future<void> openReelViewer(
  BuildContext context,
  int postId, {
  ChatMessage? message,
}) {
  return Navigator.of(context).push(
    PageRouteBuilder(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (_, _, _) =>
          ReelViewerPage(postId: postId, message: message),
      transitionsBuilder: (_, a, _, child) => FadeTransition(
        opacity: a,
        child: ScaleTransition(
          scale: Tween(begin: 0.96, end: 1.0).animate(a),
          child: child,
        ),
      ),
    ),
  );
}

class ReelViewerPage extends StatefulWidget {
  final int postId;
  final ChatMessage? message;
  const ReelViewerPage({super.key, required this.postId, this.message});

  @override
  State<ReelViewerPage> createState() => _ReelViewerPageState();
}

class _ReelViewerPageState extends State<ReelViewerPage>
    with SingleTickerProviderStateMixin {
  final _service = ChatService();
  final _c = ChatController.instance;
  final _reply = TextEditingController();
  ReelDetails? _reel;
  bool _loading = true;
  bool _failed = false;

  VideoPlayerController? _video;
  bool _muted = false;
  bool _captionOpen = false;

  // Обуна: null — ҳанӯз маълум нест / худам.
  bool? _following;
  bool _followBusy = false;
  bool _sending = false;
  String? _myReaction;

  // Анимацияи ❤-и калон ҳангоми ду бор пахш кардан.
  late final AnimationController _heart = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  ChatMessage? get _msg => widget.message;
  bool get _fromMe => _msg != null && _msg!.userId == _c.myId;

  @override
  void initState() {
    super.initState();
    final m = _msg;
    if (m != null) {
      _myReaction = _c.reactionsOn(m.chatId, m.messageId)[_c.myId]?.$1;
    }
    _load();
  }

  // ▶ БОР КАРДАН: маълумоти пост + видео + «дида шуд» + обуна.
  Future<void> _load() async {
    final r = await _service.getReelDetails(widget.postId);
    if (!mounted) return;
    if (r == null || r.file.isEmpty) {
      setState(() {
        _loading = false;
        _failed = true;
      });
      return;
    }
    setState(() {
      _reel = r;
      _loading = false;
    });
    _service.viewPost(r.postId);
    if (r.userId.isNotEmpty && r.userId != _c.myId) {
      _service.isFollowing(r.userId).then((v) {
        if (mounted) setState(() => _following = v);
      });
    }
    if (r.isVideo) {
      final v = VideoPlayerController.networkUrl(
        Uri.parse(ApiEndpoints.file(r.file)),
      );
      _video = v;
      v.addListener(_onTick);
      try {
        await v.initialize();
        await v.setLooping(true);
        await v.play();
      } catch (_) {
        if (mounted) setState(() => _failed = true);
      }
      if (mounted) setState(() {});
    }
  }

  void _onTick() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    _video?.removeListener(_onTick);
    _video?.dispose();
    _heart.dispose();
    _reply.dispose();
    super.dispose();
  }

  // ▶ Pause / play.
  void _togglePlay() {
    final v = _video;
    if (v == null || !v.value.isInitialized) return;
    v.value.isPlaying ? v.pause() : v.play();
  }

  // ▶ Овоз.
  // Нишони 🔊/🔇 пас аз иваз як лаҳза намоён мемонад.
  bool _soundFlash = false;
  Timer? _flashTimer;

  void _toggleMute() {
    setState(() {
      _muted = !_muted;
      _soundFlash = true;
    });
    _video?.setVolume(_muted ? 0 : 1);
    _flashTimer?.cancel();
    _flashTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _soundFlash = false);
    });
  }

  // ▶ ЛАЙК: дарҳол дар экран, баъд сервер. Агар хато — бармегардонем.
  Future<void> _toggleLike({bool onlyLike = false}) async {
    final r = _reel;
    if (r == null) return;
    if (onlyLike && r.isLiked) return;
    setState(() {
      r.isLiked = !r.isLiked;
      r.likeCount += r.isLiked ? 1 : -1;
      if (r.likeCount < 0) r.likeCount = 0;
    });
    final res = await _service.likePost(r.postId);
    if (!res.isSuccess && mounted) {
      setState(() {
        r.isLiked = !r.isLiked;
        r.likeCount += r.isLiked ? 1 : -1;
      });
      showSnack(context, res.errorMessage, error: true);
    }
  }

  // ▶ Ду бор пахш → ❤-и калон + лайк.
  void _doubleTapLike() {
    _heart.forward(from: 0);
    _toggleLike(onlyLike: true);
  }

  // ▶ 🔖 САБТ.
  Future<void> _toggleSave() async {
    final r = _reel;
    if (r == null) return;
    setState(() => r.isFavorite = !r.isFavorite);
    final res = await _service.favoritePost(r.postId);
    if (!mounted) return;
    if (!res.isSuccess) {
      setState(() => r.isFavorite = !r.isFavorite);
      showSnack(context, res.errorMessage, error: true);
    } else {
      showSnack(
        context,
        r.isFavorite
            ? tr('Saved', 'Сохранено')
            : tr('Removed from saved', 'Удалено из сохранённого'),
      );
    }
  }

  // ▶ ✈ МУБОДИЛА ба чатҳои дигар.
  void _share() {
    final r = _reel;
    if (r == null) return;
    showShareSheet(
      context,
      SharedRef(
        r.isVideo ? SharedType.reel : SharedType.post,
        r.postId,
        r.userName,
      ),
    );
  }

  // ▶ 🔁 REPOST → ба ҳикояи худ.
  Future<void> _repost() async {
    final r = _reel;
    if (r == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ChatColors.surface,
        title: Text(tr('Add to your story?', 'Добавить в вашу историю?')),
        content: Text(
          tr(
            '${r.userName}\'s reel will be visible in your story for 24 hours.',
            'Reels ${r.userName} будет виден в вашей истории 24 часа.',
          ),
          style: TextStyle(color: ChatColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('Cancel', 'Отмена')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('Add', 'Добавить')),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final res = await _service.repostToStory(r.postId, r.file);
    if (!mounted) return;
    showSnack(
      context,
      res.isSuccess
          ? tr('Added to your story', 'Добавлено в вашу историю')
          : res.errorMessage,
      error: !res.isSuccess,
    );
  }

  // ▶ 💬 ШАРҲҲО.
  Future<void> _openComments() async {
    final r = _reel;
    if (r == null) return;
    await showCommentsSheet(context, r);
    if (mounted) setState(() {});
  }

  // ▶ ОБУНА ШУДАН / бекор кардан.
  Future<void> _toggleFollow() async {
    final r = _reel;
    if (r == null || _followBusy) return;
    final now = _following ?? false;
    setState(() {
      _followBusy = true;
      _following = !now;
    });
    final res = now
        ? await _service.unfollow(r.userId)
        : await _service.follow(r.userId);
    if (!mounted) return;
    setState(() {
      _followBusy = false;
      if (!res.isSuccess) _following = now;
    });
    if (!res.isSuccess) showSnack(context, res.errorMessage, error: true);
  }

  // ▶ ≡ МЕНЮ: нусхаи матн, сабт, профил ва ғ.
  Future<void> _more() async {
    final r = _reel;
    if (r == null) return;
    final a = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: ChatColors.surface,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                r.isFavorite ? Icons.bookmark : Icons.bookmark_border,
              ),
              title: Text(
                r.isFavorite
                    ? tr('Remove from saved', 'Удалить из сохранённого')
                    : tr('Save', 'Сохранить'),
              ),
              onTap: () => Navigator.pop(ctx, 'save'),
            ),
            ListTile(
              leading: const Icon(Icons.add_circle_outline),
              title: Text(tr('Add to story', 'В свою историю')),
              onTap: () => Navigator.pop(ctx, 'repost'),
            ),
            if (r.caption.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.copy_outlined),
                title: Text(tr('Copy text', 'Копировать текст')),
                onTap: () => Navigator.pop(ctx, 'copy'),
              ),
            ListTile(
              leading: Icon(
                _muted ? Icons.volume_up_outlined : Icons.volume_off_outlined,
              ),
              title: Text(
                _muted ? tr('Sound on', 'Со звуком') : tr('Muted', 'Без звука'),
              ),
              onTap: () => Navigator.pop(ctx, 'mute'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (a) {
      case 'save':
        await _toggleSave();
      case 'repost':
        await _repost();
      case 'copy':
        await Clipboard.setData(ClipboardData(text: r.caption));
        if (mounted) showSnack(context, tr('Copied', 'Скопировано'));
      case 'mute':
        _toggleMute();
    }
  }

  // ▶ ҶАВОБ ба паёме, ки reels-ро овард → дар ҳамон чат.
  Future<void> _sendReply() async {
    final m = _msg;
    final t = _reply.text.trim();
    if (m == null || t.isEmpty || _sending) return;
    setState(() => _sending = true);
    final res = await _service.sendMessage(
      m.chatId,
      text: ChatMessage.encodeReply(m, t),
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (res.isSuccess) {
      _reply.clear();
      FocusScope.of(context).unfocus();
      showSnack(context, tr('Reply sent', 'Ответ отправлен'));
      _c.reloadChat(m.chatId);
    } else {
      showSnack(context, res.errorMessage, error: true);
    }
  }

  // ▶ РЕАКСИЯ ❤️ 😂 😮 ба ҳамон паём (дар чат ҳам намоён).
  //   Ҳамон emoji боз → бекор.
  Future<void> _react(String emoji) async {
    final m = _msg;
    if (m == null) return;
    final removing = _myReaction == emoji;
    setState(() => _myReaction = removing ? null : emoji);
    final res = await _service.sendMessage(
      m.chatId,
      text: ChatMessage.encodeReaction(m.messageId, removing ? '' : emoji),
    );
    if (!mounted) return;
    if (!res.isSuccess) {
      showSnack(context, res.errorMessage, error: true);
    } else {
      _c.reloadChat(m.chatId);
    }
  }

  // ▶ ➕ — emoji-и дигар.
  Future<void> _moreEmoji() async {
    final e = await pickReaction(context, current: _myReaction);
    if (e != null && e.isNotEmpty) await _react(e);
  }

  @override
  Widget build(BuildContext context) {
    return DarkScope(
      child: Scaffold(
        backgroundColor: ChatColors.splashBackground,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
              : _failed || _reel == null
              ? _unavailable()
              : Column(
                  children: [
                    Expanded(child: _player(_reel!)),
                    // Reels-и худам → «Ба чат фиристодан» · «Сохтан»;
                    // аз дигарон → «Ҷавоб ба …» + реаксияҳо.
                    if (_msg != null) _fromMe ? _ownBar() : _replyBar(),
                  ],
                ),
        ),
      ),
    );
  }

  // ▶ «Дастрас нест».
  Widget _unavailable() => Stack(
    children: [
      Positioned(
        left: 0,
        top: 0,
        child: IconButton(
          icon: const Icon(Icons.arrow_back, color: ChatColors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            tr(
              'Reel unavailable.\nThe owner may have deleted it.',
              'Reels недоступен.\nВозможно, автор удалил его.',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(color: ChatColors.textSecondary, fontSize: 15),
          ),
        ),
      ),
    ],
  );

  // ▶ БОЛО: ← · аватар + «Шумо»/ном + вақт · ➕ (ба ҳикоя).
  Widget _topBar() {
    final m = _msg;
    return Row(
      children: [
        IconButton(
          tooltip: tr('Back', 'Назад'),
          icon: const Icon(Icons.arrow_back, color: ChatColors.white, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        if (m != null && !_fromMe) ...[
          UserAvatar(image: m.userImage, size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _fromMe ? tr('You', 'Вы') : m.userName,
                  style: const TextStyle(
                    color: ChatColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                Text(
                  timeAgo(m.date),
                  style: const TextStyle(
                    color: ChatColors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ] else
          const Expanded(
            child: Text(
              'Reels',
              style: TextStyle(
                color: ChatColors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        IconButton(
          tooltip: tr('Add to story', 'В свою историю'),
          icon: const Icon(Icons.add, color: ChatColors.white, size: 30),
          onPressed: _repost,
        ),
      ],
    );
  }

  // ▶ ПЛЕЕР: медиа + матни фиристанда + тугмаҳо + маълумот.
  Widget _player(ReelDetails r) {
    final v = _video;
    final ready = v != null && v.value.isInitialized;
    final note = _msg?.body ?? '';
    return Stack(
      fit: StackFit.expand,
      children: [
        // Медиа
        GestureDetector(
          onTap: _togglePlay,
          onDoubleTap: _doubleTapLike,
          child: Container(
            color: ChatColors.splashBackground,
            child: r.isVideo
                ? (ready
                      ? Center(
                          child: AspectRatio(
                            aspectRatio: v.value.aspectRatio,
                            child: VideoPlayer(v),
                          ),
                        )
                      : const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ))
                : Image.network(ApiEndpoints.file(r.file), fit: BoxFit.contain),
          ),
        ),
        // ▶ ДАР МОБАЙН (мисли Instagram): пахш → pause, ва дар болои ▶
        //   тугмаи 🔊/🔇 пайдо мешавад; онро пахш кунед → овоз хомӯш/фаъол.
        //   Ҳангоми иваз кардани овоз нишонаш як лаҳза дар мобайн намоён аст.
        if (ready && (!v.value.isPlaying || _soundFlash))
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: _toggleMute,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ChatColors.splashBackground.withValues(
                        alpha: 0.55,
                      ),
                    ),
                    child: Icon(
                      _muted
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      color: ChatColors.white,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (!v.value.isPlaying)
                  IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ChatColors.splashBackground.withValues(
                          alpha: 0.55,
                        ),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        size: 54,
                        color: ChatColors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        // ❤-и калон
        IgnorePointer(
          child: Center(
            child: AnimatedBuilder(
              animation: _heart,
              builder: (_, _) {
                final t = _heart.value;
                if (t == 0 || t == 1) return const SizedBox.shrink();
                final scale = t < 0.3 ? t / 0.3 * 1.2 : 1.2 - (t - 0.3) * 0.3;
                return Opacity(
                  opacity: t < 0.7 ? 1 : (1 - t) / 0.3,
                  child: Transform.scale(
                    scale: scale,
                    child: const Icon(
                      Icons.favorite,
                      size: 110,
                      color: ChatColors.white,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        // Сояҳои боло ва поён (то матн хонда шавад)
        _shade(top: true),
        _shade(top: false),
        // Боло: сарлавҳа + матни фиристанда
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: Column(
            children: [
              _topBar(),
              if (note.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    note,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ChatColors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      fontStyle: FontStyle.italic,
                      shadows: [Shadow(blurRadius: 6)],
                    ),
                  ),
                ),
            ],
          ),
        ),
        // Тугмаҳои рост
        Positioned(right: 4, bottom: 16, child: _actions(r)),
        // Маълумоти поён
        Positioned(left: 12, right: 72, bottom: 16, child: _info(r)),
        // Хати пешрафт
        if (ready)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: VideoProgressIndicator(
              v,
              allowScrubbing: true,
              padding: EdgeInsets.zero,
              colors: VideoProgressColors(
                playedColor: ChatColors.white,
                bufferedColor: ChatColors.white.withValues(alpha: 0.3),
                backgroundColor: ChatColors.white.withValues(alpha: 0.1),
              ),
            ),
          ),
      ],
    );
  }

  Widget _shade({required bool top}) => Positioned(
    left: 0,
    right: 0,
    top: top ? 0 : null,
    bottom: top ? null : 0,
    height: top ? 160 : 240,
    child: IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: top ? Alignment.bottomCenter : Alignment.topCenter,
            end: top ? Alignment.topCenter : Alignment.bottomCenter,
            colors: [
              ChatColors.transparent,
              ChatColors.splashBackground.withValues(alpha: 0.75),
            ],
          ),
        ),
      ),
    ),
  );

  // ▶ ТУГМАҲОИ РОСТ: ❤ 💬 🔁 ✈ 🔖 ≡.
  Widget _actions(ReelDetails r) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _actionButton(
          icon: r.isLiked ? Icons.favorite : Icons.favorite_border,
          color: r.isLiked ? ChatColors.error : ChatColors.white,
          label: _count(r.likeCount),
          tooltip: r.isLiked
              ? tr('Unlike', 'Убрать «Нравится»')
              : tr('Like', 'Нравится'),
          onTap: _toggleLike,
        ),
        _actionButton(
          icon: Icons.mode_comment_outlined,
          label: _count(r.comments.length),
          tooltip: tr('Comments', 'Комментарии'),
          onTap: _openComments,
        ),
        _actionButton(
          icon: Icons.repeat_rounded,
          label: '',
          tooltip: tr('Add to story (repost)', 'В свою историю (репост)'),
          onTap: _repost,
        ),
        _actionButton(
          icon: Icons.send_outlined,
          label: r.viewCount > 0 ? _count(r.viewCount) : '',
          tooltip: tr('Share', 'Поделиться'),
          onTap: _share,
        ),
        _actionButton(
          icon: r.isFavorite ? Icons.bookmark : Icons.bookmark_border,
          label: '',
          tooltip: r.isFavorite
              ? tr('Remove from saved', 'Удалить из сохранённого')
              : tr('Save', 'Сохранить'),
          onTap: _toggleSave,
        ),
        _actionButton(
          icon: Icons.menu_rounded,
          label: '',
          tooltip: tr('More', 'Ещё'),
          onTap: _more,
        ),
      ],
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required String tooltip,
    required VoidCallback onTap,
    Color color = ChatColors.white,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          IconButton(
            tooltip: tooltip,
            onPressed: onTap,
            icon: Icon(icon, color: color, size: 30),
          ),
          if (label.isNotEmpty)
            Text(
              label,
              style: const TextStyle(
                color: ChatColors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }

  // ▶ ПОЁН: аватар + ном + «Обуна шудан», матни пост.
  Widget _info(ReelDetails r) {
    final showFollow = _following != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: ChatColors.brandGradient,
              ),
              child: UserAvatar(image: r.userImage, size: 36),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                r.userName,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ChatColors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
            if (showFollow) ...[
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: _followBusy ? null : _toggleFollow,
                style: OutlinedButton.styleFrom(
                  foregroundColor: ChatColors.white,
                  side: const BorderSide(color: ChatColors.white70),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  minimumSize: const Size(0, 32),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  _following!
                      ? tr('Following', 'Вы подписаны')
                      : tr('Follow', 'Подписаться'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
        if (r.caption.isNotEmpty) ...[
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => setState(() => _captionOpen = !_captionOpen),
            child: Text(
              r.caption,
              maxLines: _captionOpen ? 10 : 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: ChatColors.white, fontSize: 14),
            ),
          ),
        ],
      ],
    );
  }

  // ▶ ПОЁНТАРИН (reels-и худам, мисли Instagram):
  //   [аватари ҳамсуҳбат] «Ба чат фиристодан» · [⊕] «Сохтан» (ба ҳикоя).
  Widget _ownBar() {
    final chat = _c.chatById(_msg!.chatId);
    Widget pill({
      required Widget leading,
      required String text,
      required VoidCallback onTap,
    }) => Expanded(
      child: Material(
        color: ChatColors.surface,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                leading,
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    text,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ChatColors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Row(
        children: [
          pill(
            leading: UserAvatar(image: chat?.other.image ?? '', size: 28),
            text: tr('Send to chat', 'Отправить в чат'),
            onTap: _share,
          ),
          const SizedBox(width: 12),
          pill(
            leading: const Icon(
              Icons.add_circle_outline_rounded,
              color: ChatColors.white,
              size: 26,
            ),
            text: tr('Create', 'Создать'),
            onTap: _repost,
          ),
        ],
      ),
    );
  }

  // ▶ ПОЁНТАРИН: «Ҷавоб ба …» + ❤️ 😂 😮 + ➕.
  Widget _replyBar() {
    final m = _msg!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
      child: Container(
        padding: const EdgeInsets.only(left: 16, right: 4),
        decoration: BoxDecoration(
          color: ChatColors.surface,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _reply,
                style: const TextStyle(color: ChatColors.white),
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendReply(),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: _fromMe
                      ? tr('Replying to yourself', 'Ответ себе')
                      : tr('Replying to ${m.userName}', 'Ответ ${m.userName}'),
                  hintStyle: TextStyle(color: ChatColors.hint),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                ),
              ),
            ),
            if (_reply.text.trim().isNotEmpty)
              TextButton(
                onPressed: _sending ? null : _sendReply,
                child: Text(
                  tr('Send', 'Отправить'),
                  style: TextStyle(
                    color: ChatColors.link,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            else ...[
              for (final e in const ['❤️', '😂', '😮'])
                GestureDetector(
                  onTap: () => _react(e),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _myReaction == e
                          ? ChatColors.tonalButton
                          : ChatColors.transparent,
                    ),
                    child: Text(e, style: const TextStyle(fontSize: 22)),
                  ),
                ),
              IconButton(
                tooltip: tr('More emoji', 'Другие эмодзи'),
                icon: const Icon(Icons.add, color: ChatColors.white),
                onPressed: _moreEmoji,
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ▶ 1200 → «1,2 ҳаз».
  String _count(int n) {
    if (n >= 1000000)
      return tr(
        '${(n / 1000000).toStringAsFixed(1)}M',
        '${(n / 1000000).toStringAsFixed(1)} млн',
      );
    if (n >= 1000)
      return tr(
        '${(n / 1000).toStringAsFixed(1)}K',
        '${(n / 1000).toStringAsFixed(1)} тыс.',
      );
    return '$n';
  }
}
