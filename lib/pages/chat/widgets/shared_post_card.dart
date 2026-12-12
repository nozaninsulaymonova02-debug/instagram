// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: КОРТИ ПОСТ/REELS/ҲИКОЯ дар чат.
// Боло: аватар + соҳиб. Мобайн: сурат ё видео. Агар нест шуда бошад → "дастрас нест".
// Ҳикоя пас аз 24 соат → "Ҳикоя дастрас нест".
// Пахш ба пост/reels → плеери калон (reels/reel_viewer_page.dart): ❤ 💬 ✈ 🔖.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Пост / reels / ҳикояе, ки ба чат фиристода шудааст (мисли Instagram):
//  ┌ аватар  username ┐
//  │  сурат ё видео ▶  │
//  └───────────────────┘
// Агар нест шуда бошад: "Паём дастрас нест" / "Ҳикоя дастрас нест".
import 'package:flutter/material.dart';

import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/services/chat_service.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/models/shared_content.dart';
import 'package:team3/pages/chat/widgets/snack.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/views/reels/reel_viewer_page.dart';
import 'package:team3/pages/chat/widgets/share_sheet.dart';

import 'package:video_player/video_player.dart';

import 'package:team3/pages/chat/widgets/user_avatar.dart';
import 'package:team3/shared/i18n/app_language.dart';

class SharedPostCard extends StatefulWidget {
  final SharedRef ref;
  final DateTime sentAt;

  /// Паёми чат, ки ин корт дар он аст (барои ҷавоб ва реаксия дар плеер).
  final ChatMessage? message;
  const SharedPostCard({
    super.key,
    required this.ref,
    required this.sentAt,
    this.message,
  });

  @override
  State<SharedPostCard> createState() => _SharedPostCardState();
}

class _SharedPostCardState extends State<SharedPostCard> {
  late final Future<SharedContent?> _future = ChatService().getShared(
    widget.ref,
  );

  // ▶ Ҳикоя 24 соат гузашт?
  /// Ҳикоя 24 соат зинда аст.
  bool get _storyExpired =>
      widget.ref.type == SharedType.story &&
      DateTime.now().difference(widget.sentAt) > const Duration(hours: 24);

  @override
  Widget build(BuildContext context) {
    if (_storyExpired) return _unavailable();
    return FutureBuilder<SharedContent?>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return Container(
            width: 220,
            height: 300,
            decoration: BoxDecoration(
              color: ChatColors.surface,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        final c = snap.data;
        if (c == null) return _unavailable();
        return _card(c);
      },
    );
  }

  // ▶ Корти "дастрас нест".
  Widget _unavailable() {
    final story = widget.ref.type == SharedType.story;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.ref.owner.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 4, left: 4),
            child: Text(
              '${story ? 'Ҳикояи' : widget.ref.type.label.substring(2)} @${widget.ref.owner}',
              style: const TextStyle(
                color: ChatColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
        Container(
          constraints: const BoxConstraints(maxWidth: 300),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: ChatColors.tonalButton,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                story
                    ? tr('Story unavailable', 'История недоступна')
                    : tr('Message unavailable', 'Сообщение недоступно'),
                style: const TextStyle(
                  color: ChatColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                story
                    ? tr(
                        'This story has expired or was deleted.',
                        'История истекла или была удалена.',
                      )
                    : tr(
                        'The owner may have deleted or hidden this content.',
                        'Возможно, владелец удалил или скрыл этот контент.',
                      ),
                style: const TextStyle(
                  color: ChatColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ▶ Корти пурра (соҳиб + медиа + матн).
  //   Пахш (пост/reels) → плеери калон мисли Instagram (лайк, шарҳ, ✈, 🔖).
  // ▶ КОРТИ REELS/ПОСТ дар чат (мисли Instagram):
  //  ┌──────────────────┐
  //  │ (аватар) username │  ← болои видео
  //  │        ▶          │      (✈)  ← мубодила ба чатҳои дигар
  //  │                   │      (✂)  ← «Сохтан»: ба ҳикояи худ
  //  │ ▣                 │  ← нишони reels (поён-чап)
  //  └──────────────────┘
  //  Пахш ба корт → плеери калон (reel_viewer_page.dart).
  Widget _card(SharedContent c) {
    final canOpen = widget.ref.type != SharedType.story;
    final mine =
        widget.message != null &&
        widget.message!.userId == ChatController.instance.myId;
    final card = MouseRegion(
      cursor: canOpen ? SystemMouseCursors.click : MouseCursor.defer,
      child: GestureDetector(
        onTap: canOpen
            ? () => openReelViewer(
                context,
                widget.ref.id,
                message: widget.message,
              )
            : null,
        child: _cardBody(c),
      ),
    );
    if (!canOpen) return card;
    final side = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _sideButton(
          icon: Icons.send_outlined,
          tooltip: tr('Send', 'Отправить'),
          onTap: () => showShareSheet(context, widget.ref),
        ),
        const SizedBox(height: 10),
        _sideButton(
          icon: Icons.content_cut_rounded,
          tooltip: tr('Create (to your story)', 'Создать (в свою историю)'),
          onTap: () => _toStory(c),
        ),
      ],
    );
    // Тугмаҳо дар тарафи холӣ: паёми ман — чап, паёми ӯ — рост.
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: mine
          // Flexible — дар экрани танг корт хурд мешавад (бе overflow).
          ? [side, const SizedBox(width: 8), Flexible(child: card)]
          : [Flexible(child: card), const SizedBox(width: 8), side],
    );
  }

  Widget _sideButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) => Material(
    color: ChatColors.tonalButton,
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Tooltip(
        message: tooltip,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: ChatColors.textPrimary, size: 20),
        ),
      ),
    ),
  );

  // ▶ «Сохтан»: reels/пост ба ҳикояи худ (/Story/AddStories?PostId=…).
  Future<void> _toStory(SharedContent c) async {
    final res = await ChatService().repostToStory(widget.ref.id, c.file);
    if (!mounted) return;
    showSnack(
      context,
      res.isSuccess
          ? tr('Added to your story', 'Добавлено в вашу историю')
          : res.errorMessage,
      error: !res.isSuccess,
    );
  }

  // ▶ Худи корт: медиа дар тамоми корт, соҳиб дар боло, ▶ дар мобайн.
  Widget _cardBody(SharedContent c) {
    const w = 220.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: w,
        height: 360,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: ChatColors.black),
            if (c.isVideo)
              _ReelThumb(fileName: c.file)
            else
              Image.network(
                ApiEndpoints.file(c.file),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Center(
                  child: Icon(Icons.broken_image, color: ChatColors.hint),
                ),
              ),
            // Сояи боло, то ном хонда шавад.
            const Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 70,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      ChatColors.splashBackground,
                      ChatColors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Соҳиб: аватар + username.
            Positioned(
              left: 10,
              right: 10,
              top: 10,
              child: Row(
                children: [
                  UserAvatar(image: c.ownerImage, size: 28),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      c.ownerName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ChatColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        shadows: [Shadow(blurRadius: 4)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // ▶ дар мобайн (танҳо видео).
            if (c.isVideo)
              const Center(
                child: Icon(
                  Icons.play_arrow_rounded,
                  size: 64,
                  color: ChatColors.white,
                  shadows: [Shadow(blurRadius: 8)],
                ),
              ),
            // Нишони reels / пост дар поён-чап.
            Positioned(
              left: 10,
              bottom: 10,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: ChatColors.white,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  c.isVideo ? Icons.play_arrow_rounded : Icons.photo_outlined,
                  size: 18,
                  color: ChatColors.splashBackground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReelThumb extends StatefulWidget {
  final String fileName;
  const _ReelThumb({required this.fileName});

  @override
  State<_ReelThumb> createState() => _ReelThumbState();
}

class _ReelThumbState extends State<_ReelThumb> {
  late final VideoPlayerController _v = VideoPlayerController.networkUrl(
    Uri.parse(ApiEndpoints.file(widget.fileName)),
  );
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _v.setVolume(0);
    _v
        .initialize()
        .then((_) {
          if (mounted) setState(() => _ready = true);
        })
        .catchError((_) {
          if (mounted) setState(() => _failed = true);
        });
  }

  @override
  void dispose() {
    _v.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return const Center(
        child: Icon(Icons.videocam_off_outlined, color: ChatColors.hint),
      );
    }
    if (!_ready) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }
    return FittedBox(
      fit: BoxFit.contain,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: _v.value.size.width,
        height: _v.value.size.height,
        child: VideoPlayer(_v),
      ),
    );
  }
}
