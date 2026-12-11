import 'package:flutter/material.dart';
import 'package:team3/pages/profile/models/picked_media_model.dart';
import 'package:team3/pages/profile/view_models/new_post_view_model.dart';
import 'package:team3/pages/profile/views/post_composer_view.dart';
import 'package:team3/pages/profile/widgets/insta_sheet.dart';
import 'package:team3/pages/profile/widgets/local_media_view.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';

/// Экрани сиёҳи тамошо: медиа дар тамоми экран, «Далее →».
/// Дар режими «История» — тугмаи «Ваша история» (фавран нашр мекунад).
class MediaEditorView extends StatefulWidget {
  const MediaEditorView({
    super.key,
    required this.mode,
    required this.media,
    this.caption = '',
  });

  final CreateMode mode;
  final List<PickedMediaModel> media;
  final String caption;

  @override
  State<MediaEditorView> createState() => _MediaEditorViewState();
}

class _MediaEditorViewState extends State<MediaEditorView> {
  int _page = 0;

  Future<void> _next() async {
    final done = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => PostComposerView(
          mode: widget.mode,
          media: widget.media,
          caption: widget.caption,
        ),
      ),
    );
    if (done == true && mounted) Navigator.pop(context, true);
  }

  Future<void> _shareStory(NewPostViewModel vm) async {
    final ok = await vm.shareStory();
    if (!mounted) return;
    if (ok) {
      showToast(context, 'Story shared');
      Navigator.pop(context, true);
    } else {
      showToast(context, vm.error ?? 'Error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.mode == CreateMode.story;
    return ViewModelBuilder<NewPostViewModel>(
      create: () => NewPostViewModel(mode: widget.mode, media: widget.media),
      builder: (context, vm) => Scaffold(
        backgroundColor: AppColors.dark,
        body: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: PageView.builder(
                  itemCount: widget.media.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) => LocalMediaView(
                    key: ValueKey(widget.media[i].path),
                    media: widget.media[i],
                    fit: BoxFit.contain,
                    play: true,
                  ),
                ),
              ),
              Positioned(
                top: AppSizes.m,
                left: AppSizes.m,
                child: _RoundButton(
                  icon: Icons.close,
                  onTap: () => Navigator.pop(context),
                ),
              ),
              if (widget.media.length > 1)
                Positioned(
                  top: AppSizes.xl,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < widget.media.length; i++)
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == _page
                                ? AppColors.onDark
                                : AppColors.onDark.withValues(alpha: 0.4),
                          ),
                        ),
                    ],
                  ),
                ),
              Positioned(
                left: AppSizes.l,
                right: AppSizes.l,
                bottom: AppSizes.l,
                child: Row(
                  children: [
                    if (story)
                      Expanded(
                        child: _Pill(
                          color: AppColors.onDark.withValues(alpha: 0.18),
                          textColor: AppColors.onDark,
                          icon: Icons.account_circle,
                          label: vm.isLoading ? 'Sharing...' : 'Your story',
                          onTap: vm.isLoading ? null : () => _shareStory(vm),
                        ),
                      )
                    else
                      const Spacer(),
                    const SizedBox(width: AppSizes.m),
                    _Pill(
                      color: AppColors.primary,
                      textColor: AppColors.onDark,
                      label: story ? '' : 'Next',
                      trailing: Icons.arrow_forward,
                      onTap: story
                          ? (vm.isLoading ? null : () => _shareStory(vm))
                          : _next,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.overlay,
    shape: const CircleBorder(),
    child: IconButton(
      icon: Icon(icon, color: AppColors.onDark, size: 28),
      onPressed: onTap,
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.color,
    required this.textColor,
    required this.label,
    required this.onTap,
    this.icon,
    this.trailing,
  });

  final Color color;
  final Color textColor;
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final IconData? trailing;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(32),
    child: InkWell(
      borderRadius: BorderRadius.circular(32),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: textColor, size: 24),
              const SizedBox(width: AppSizes.s),
            ],
            if (label.isNotEmpty)
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.button.copyWith(
                    color: textColor,
                    fontSize: 16,
                  ),
                ),
              ),
            if (trailing != null) ...[
              if (label.isNotEmpty) const SizedBox(width: AppSizes.s),
              Icon(trailing, color: textColor, size: 22),
            ],
          ],
        ),
      ),
    ),
  );
}
