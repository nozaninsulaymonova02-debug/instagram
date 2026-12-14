import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:team3/pages/reels/models/reel_model.dart';
import 'package:team3/pages/reels/widgets/format_count.dart';
import 'package:team3/pages/reels/widgets/reel_player.dart';
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Як reel дар тамоми экран: видео + тугмаҳо дар рост + муаллиф ва матн дар поён.
class ReelItem extends StatefulWidget {
  const ReelItem({
    super.key,
    required this.reel,
    required this.isActive,
    required this.onLike,
    required this.onDoubleTapLike,
    required this.onComments,
    required this.onSave,
    required this.onFollow,
    required this.onShare,
    required this.onRepost,
    required this.onOpenProfile,
  });

  final ReelModel reel;
  final bool isActive;
  final VoidCallback onLike;
  final VoidCallback onDoubleTapLike;
  final VoidCallback onComments;
  final VoidCallback onSave;
  final VoidCallback onFollow;
  final VoidCallback onShare;
  final VoidCallback onRepost;
  final VoidCallback onOpenProfile;

  @override
  State<ReelItem> createState() => _ReelItemState();
}

class _ReelItemState extends State<ReelItem> {
  bool _captionExpanded = false;

  /// Пас аз repost — пуфаки «Add a thought…» бо avatar (мисли Instagram).
  bool _thought = false;
  Timer? _thoughtTimer;

  @override
  void dispose() {
    _thoughtTimer?.cancel();
    super.dispose();
  }

  void _repost() {
    final wasReposted = widget.reel.isReposted;
    widget.onRepost();
    _thoughtTimer?.cancel();
    if (wasReposted) {
      setState(() => _thought = false);
      return;
    }
    setState(() => _thought = true);
    _thoughtTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _thought = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final reel = widget.reel;
    return Stack(
      fit: StackFit.expand,
      children: [
        ReelPlayer(
          file: reel.video,
          isActive: widget.isActive,
          onDoubleTap: widget.onDoubleTapLike,
        ),
        // Сояи поён, то матни сафед хонда шавад.
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment(0, 0.2),
                colors: [AppColors.overlay, AppColors.transparent],
              ),
            ),
          ),
        ),
        Positioned(
          left: AppSizes.l,
          bottom: 150,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: _thought ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: const _ThoughtBubble(),
            ),
          ),
        ),
        Positioned(
          right: AppSizes.xs,
          bottom: AppSizes.l,
          child: _Actions(
            reel: reel,
            onLike: widget.onLike,
            onComments: widget.onComments,
            onShare: widget.onShare,
            onRepost: _repost,
            onSave: widget.onSave,
          ),
        ),
        Positioned(
          left: AppSizes.l,
          right: 72,
          bottom: AppSizes.l,
          child: _Info(
            reel: reel,
            expanded: _captionExpanded,
            onToggleCaption: () =>
                setState(() => _captionExpanded = !_captionExpanded),
            onFollow: widget.onFollow,
            onOpenProfile: widget.onOpenProfile,
          ),
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.reel,
    required this.onLike,
    required this.onComments,
    required this.onShare,
    required this.onRepost,
    required this.onSave,
  });

  final ReelModel reel;
  final VoidCallback onLike;
  final VoidCallback onComments;
  final VoidCallback onShare;
  final VoidCallback onRepost;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ActionButton(
          icon: reel.isLiked ? AppIcons.liked : AppIcons.like,
          color: reel.isLiked ? AppColors.like : AppColors.onDark,
          label: formatCount(reel.likeCount),
          onTap: onLike,
        ),
        _ActionButton(
          icon: AppIcons.comment,
          label: formatCount(reel.commentCount),
          onTap: onComments,
        ),
        _ActionButton(
          icon: AppIcons.repost,
          // Repost шуд — стрелкаҳо бо ✓ дар мобайн (мисли Instagram).
          glyph: reel.isReposted
              ? const Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(AppIcons.repost, color: AppColors.onDark, size: 31),
                    Icon(Icons.check_rounded, color: AppColors.onDark, size: 13),
                  ],
                )
              : null,
          label: reel.isReposted ? '1' : '',
          onTap: onRepost,
        ),
        _ActionButton(icon: AppIcons.share, onTap: onShare),
        _ActionButton(
          icon: reel.isFavorite ? AppIcons.saved : AppIcons.save,
          onTap: onSave,
        ),
        // «=» — менюи reel, мисли Instagram.
        _ActionButton(
          icon: AppIcons.moreLines,
          onTap: () => _showMore(context),
        ),
      ],
    );
  }

  void _showMore(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusLarge),
        ),
      ),
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                reel.isFavorite ? Icons.bookmark : Icons.bookmark_border,
              ),
              title: Text(
                reel.isFavorite
                    ? tr('Remove from saved', 'Убрать из сохранённого')
                    : tr('Save', 'Сохранить'),
                style: AppTextStyles.body,
              ),
              onTap: () {
                Navigator.pop(sheet);
                onSave();
              },
            ),
            ListTile(
              leading: const Icon(Icons.link),
              title: Text(
                tr('Copy link', 'Копировать ссылку'),
                style: AppTextStyles.body,
              ),
              onTap: () {
                Clipboard.setData(
                  ClipboardData(text: ApiConfig.imageUrl(reel.video)),
                );
                Navigator.pop(sheet);
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(tr('Link copied', 'Ссылка скопирована')),
                    ),
                  );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.onTap,
    this.label = '',
    this.color = AppColors.onDark,
    this.glyph,
  });

  /// Агар дода шавад — ба ҷои [icon] нишон дода мешавад.
  final Widget? glyph;
  final IconData icon;
  final VoidCallback onTap;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final iconWidget = glyph ?? Icon(icon, color: color, size: 31);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: SizedBox(
          width: 60,
          child: Column(
            children: [
              iconWidget,
              if (label.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  label,
                  maxLines: 1,
                  style: AppTextStyles.onDark.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({
    required this.reel,
    required this.expanded,
    required this.onToggleCaption,
    required this.onFollow,
    required this.onOpenProfile,
  });

  final ReelModel reel;
  final bool expanded;
  final VoidCallback onToggleCaption;
  final VoidCallback onFollow;
  final VoidCallback onOpenProfile;

  /// «Following» → меню: See shared activity · Mute · Unfollow (мисли Instagram).
  Future<void> _showFollowingMenu(BuildContext button) async {
    final box = button.findRenderObject() as RenderBox;
    final overlay =
        Overlay.of(button).context.findRenderObject() as RenderBox;
    final origin = box.localToGlobal(Offset.zero, ancestor: overlay);
    final choice = await showMenu<String>(
      context: button,
      color: AppColors.surface,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      position: RelativeRect.fromLTRB(
        origin.dx,
        origin.dy - 170,
        overlay.size.width - origin.dx - box.size.width,
        overlay.size.height - origin.dy,
      ),
      items: [
        PopupMenuItem(
          value: 'activity',
          child: Text(
            tr('See shared activity', 'Общая активность'),
            style: AppTextStyles.body.copyWith(fontSize: 16),
          ),
        ),
        PopupMenuItem(
          value: 'mute',
          child: Text(
            tr('Mute', 'Скрыть'),
            style: AppTextStyles.body.copyWith(fontSize: 16),
          ),
        ),
        PopupMenuItem(
          value: 'unfollow',
          child: Text(
            tr('Unfollow', 'Отписаться'),
            style: AppTextStyles.body.copyWith(
              fontSize: 16,
              color: AppColors.error,
            ),
          ),
        ),
      ],
    );
    if (choice == 'unfollow') onFollow();
  }

  @override
  Widget build(BuildContext context) {
    final caption = reel.content;
    final userStyle = AppTextStyles.onDark.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: onOpenProfile,
              child: AvatarView(
                image: reel.userImage,
                size: 40,
                hasStory: reel.hasStory,
                storySeen: reel.storySeen,
              ),
            ),
            const SizedBox(width: AppSizes.m),
            Flexible(
              child: GestureDetector(
                onTap: onOpenProfile,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reel.userName,
                      overflow: TextOverflow.ellipsis,
                      style: userStyle,
                    ),
                    Text(
                      '♫ ${reel.userName} · ${tr('Original audio', 'Оригинальный звук')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.onDark.copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSizes.l),
            if (reel.userId.isNotEmpty)
              Builder(
                builder: (btn) => GestureDetector(
                  // Follow болои он «Following» шуд — пахш меню мекушояд (Unfollow).
                  onTap: reel.isFollowing
                      ? () => _showFollowingMenu(btn)
                      : onFollow,
                  child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.l,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.onDark, width: 1.2),
                  ),
                  child: Text(
                    reel.isFollowing
                        ? tr('Following', 'Вы подписаны')
                        : tr('Follow', 'Подписаться'),
                    style: userStyle.copyWith(fontSize: 14),
                  ),
                ),
                ),
              ),
          ],
        ),
        if (caption.isNotEmpty) ...[
          const SizedBox(height: AppSizes.m),
          // Як сатр бо «…»; пахш — пурра кушода мешавад.
          GestureDetector(
            onTap: onToggleCaption,
            child: Text(
              expanded ? caption : caption.replaceAll('\n', ' '),
              maxLines: expanded ? 8 : 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.onDark.copyWith(fontSize: 14),
            ),
          ),
        ],
      ],
    );
  }
}

/// «Add a thought…» болои avatar-и ман бо нишони repost.
class _ThoughtBubble extends StatelessWidget {
  const _ThoughtBubble();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.onDark.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            tr('Add a thought...', 'Добавьте мысль...'),
            style: AppTextStyles.body.copyWith(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const AvatarView(image: '', size: 72),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary,
                    border: Border.all(color: AppColors.onDark, width: 1.5),
                  ),
                  child: const Icon(
                    AppIcons.repost,
                    color: AppColors.onDark,
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
