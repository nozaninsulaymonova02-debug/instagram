import 'package:flutter/material.dart';
import 'package:team3/pages/stories/view_models/story_viewer_view_model.dart';
import 'package:team3/pages/stories/widgets/story_progress_bars.dart';
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/time_ago.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/error_view.dart';
import 'package:team3/shared/widgets/loading_view.dart';
import 'package:team3/shared/widgets/media_view.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Экрани пурраи story. Аргумент: `userId` (String).
/// Бо `pop(true)` мепӯшад, агар story-и худам нест шуда бошад.
class StoryViewerView extends StatelessWidget {
  const StoryViewerView({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<StoryViewerViewModel>(
      create: () => StoryViewerViewModel(userId),
      onReady: (vm) => vm.load(),
      builder: (context, vm) {
        final Widget body;
        if (vm.current != null) {
          body = _StoryPlayer(vm: vm);
        } else if (vm.isLoading) {
          body = const LoadingView();
        } else {
          body = ErrorView(
            message: vm.error ?? tr('No story', 'Истории нет'),
            onRetry: vm.error != null ? vm.load : null,
          );
        }
        return Scaffold(
          backgroundColor: AppColors.dark,
          body: SafeArea(child: body),
        );
      },
    );
  }
}

/// Таймер ва идоракунӣ: зарба ба чап/рост, пахш карда нигоҳ доштан — таваққуф,
/// ба поён кашидан — пӯшидан.
class _StoryPlayer extends StatefulWidget {
  const _StoryPlayer({required this.vm});

  final StoryViewerViewModel vm;

  @override
  State<_StoryPlayer> createState() => _StoryPlayerState();
}

class _StoryPlayerState extends State<_StoryPlayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _timer = AnimationController(
    vsync: this,
    duration: StoryViewerViewModel.storyDuration,
  )..addStatusListener(_onTimer);

  bool _deleted = false;

  /// Майдони «Send message» (ҷавоб ба story).
  final _reply = TextEditingController();
  final _replyFocus = FocusNode();
  bool _hasText = false;

  StoryViewerViewModel get vm => widget.vm;

  @override
  void initState() {
    super.initState();
    _restart();
    // Вақте менависӣ — story таваққуф мекунад.
    _replyFocus.addListener(() {
      _replyFocus.hasFocus ? _pause() : _resume();
      setState(() {});
    });
    _reply.addListener(() {
      final has = _reply.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _timer.dispose();
    _reply.dispose();
    _replyFocus.dispose();
    super.dispose();
  }

  void _toast(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _like() async {
    final error = await vm.toggleLike();
    if (error != null && mounted) _toast(error);
  }

  /// Матн ба соҳиби story (дар чат).
  Future<void> _send(String text) async {
    if (text.trim().isEmpty) return;
    _replyFocus.unfocus();
    _reply.clear();
    final error = await vm.reply(text);
    if (!mounted) return;
    _toast(error ?? tr('Sent', 'Отправлено'));
  }

  void _onTimer(AnimationStatus status) {
    if (status == AnimationStatus.completed) _next();
  }

  /// Расм — 5 сония. Видео — таймер то тайёр шудани видео меистад, баъд ба дарозии видео.
  void _restart() {
    _timer.duration = StoryViewerViewModel.storyDuration;
    if (ApiConfig.isVideo(vm.current?.fileName)) {
      _timer.stop();
      _timer.value = 0;
    } else {
      _timer.forward(from: 0);
    }
  }

  void _onVideoReady(Duration length) {
    if (!mounted) return;
    _timer.duration = length > Duration.zero
        ? length
        : StoryViewerViewModel.storyDuration;
    _timer.forward(from: 0);
  }

  void _next() {
    if (vm.next()) {
      _restart();
    } else {
      _close();
    }
  }

  void _previous() {
    vm.previous();
    _restart();
  }

  void _close() {
    if (mounted) Navigator.pop(context, _deleted);
  }

  void _pause() => _timer.stop();
  void _resume() {
    if (!_timer.isAnimating && _timer.value < 1) _timer.forward();
  }

  Future<void> _delete() async {
    _pause();
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(
          tr('Delete story?', 'Удалить историю?'),
          style: AppTextStyles.title,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(tr('Cancel', 'Отмена'), style: AppTextStyles.body),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(
              tr('Delete', 'Удалить'),
              style: AppTextStyles.link.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (sure != true) {
      _resume();
      return;
    }
    _deleted = true;
    if (await vm.deleteCurrent()) {
      _restart();
    } else {
      _close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final story = vm.current!;
    final width = MediaQuery.sizeOf(context).width;

    return GestureDetector(
      onTapUp: (d) => d.localPosition.dx < width / 3 ? _previous() : _next(),
      onLongPressStart: (_) => _pause(),
      onLongPressEnd: (_) => _resume(),
      onVerticalDragEnd: (d) {
        if ((d.primaryVelocity ?? 0) > 300) _close();
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          MediaView(
            key: ValueKey(story.id),
            file: story.fileName,
            fit: BoxFit.contain,
            muted: false,
            interactive: false,
            onVideoReady: _onVideoReady,
          ),
          // Сояи боло, то матни сафед хонда шавад.
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 120,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.overlay, AppColors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            top: AppSizes.s,
            left: AppSizes.s,
            right: AppSizes.s,
            child: Column(
              children: [
                StoryProgressBars(
                  count: vm.stories.length,
                  index: vm.index,
                  progress: _timer,
                ),
                const SizedBox(height: AppSizes.s),
                Row(
                  children: [
                    AvatarView(
                      image: story.userAvatar,
                      size: AppSizes.avatarSmall,
                    ),
                    const SizedBox(width: AppSizes.s),
                    Flexible(
                      child: Text(
                        vm.isMine
                            ? tr('Your story', 'Ваша история')
                            : story.userName,
                        style: AppTextStyles.username.copyWith(
                          color: AppColors.onDark,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSizes.s),
                    Text(
                      timeAgo(story.createdAt),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.onDark,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(AppIcons.close, color: AppColors.onDark),
                      onPressed: _close,
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Сатри поён — заминаи сиёҳ, мисли Instagram.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ColoredBox(
              color: AppColors.dark,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.m,
                  AppSizes.s,
                  AppSizes.s,
                  AppSizes.s,
                ),
                child: vm.isMine
                    ? _mineFooter(story.viewCount)
                    : _otherFooter(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Story-и худам: шумораи тамошобинон ва нест кардан.
  Widget _mineFooter(int views) => Row(
    children: [
      const Icon(AppIcons.views, color: AppColors.onDark, size: 20),
      const SizedBox(width: AppSizes.xs),
      Text('$views', style: AppTextStyles.onDark),
      const Spacer(),
      IconButton(
        icon: const Icon(AppIcons.delete, color: AppColors.onDark),
        onPressed: _delete,
      ),
    ],
  );

  /// Story-и дигарон, мисли Instagram: «Send message» · ❤ · ➤.
  Widget _otherFooter() => Row(
    children: [
      Expanded(
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.l),
          decoration: BoxDecoration(
            color: AppColors.dark,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.onDarkBorder, width: 1),
          ),
          child: TextField(
            controller: _reply,
            focusNode: _replyFocus,
            textInputAction: TextInputAction.send,
            onSubmitted: _send,
            cursorColor: AppColors.onDark,
            style: AppTextStyles.onDark.copyWith(fontSize: 15),
            decoration: InputDecoration(
              hintText: tr('Send message', 'Отправить сообщение'),
              hintStyle: AppTextStyles.onDark.copyWith(fontSize: 15),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ),
      if (_hasText)
        TextButton(
          onPressed: () => _send(_reply.text),
          child: Text(
            tr('Send', 'Отправить'),
            style: AppTextStyles.onDark.copyWith(fontWeight: FontWeight.w600),
          ),
        )
      else ...[
        IconButton(
          iconSize: 28,
          icon: Icon(
            vm.isLiked ? AppIcons.liked : AppIcons.like,
            color: vm.isLiked ? AppColors.like : AppColors.onDark,
          ),
          onPressed: _like,
        ),
        IconButton(
          iconSize: 26,
          icon: const Icon(AppIcons.share, color: AppColors.onDark),
          onPressed: () => _replyFocus.requestFocus(),
        ),
      ],
    ],
  );
}
