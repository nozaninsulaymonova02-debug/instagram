import 'package:flutter/material.dart';
import 'package:team3/pages/profile/models/picked_media_model.dart';
import 'package:team3/pages/profile/view_models/gallery_view_model.dart';
import 'package:team3/pages/profile/views/media_editor_view.dart';
import 'package:team3/pages/profile/views/post_composer_view.dart';
import 'package:team3/pages/profile/widgets/local_media_view.dart';
import 'package:team3/pages/profile/widgets/media_picker.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';

/// «Новое видео Reels» / «Новая публикация» / «Добавить в историю» — экрани сиёҳ.
/// Бармегардонад `true`, агар чизе нашр шуд.
class GalleryView extends StatelessWidget {
  const GalleryView({super.key, required this.mode});

  final CreateMode mode;

  static final Color _tile = AppColors.onDark.withValues(alpha: 0.12);

  Future<void> _fromGallery(BuildContext context, GalleryViewModel vm) async {
    final picked = await MediaPicker.gallery(vm.mode);
    if (picked.isEmpty) return;
    await vm.remember(picked);
    if (context.mounted) await _next(context, vm, picked);
  }

  Future<void> _fromCamera(BuildContext context, GalleryViewModel vm) async {
    final m = await MediaPicker.camera(vm.mode);
    if (m == null) return;
    await vm.remember([m]);
    if (context.mounted) await _next(context, vm, [m]);
  }

  /// Ба экрани тамошо/таҳрир → «Далее».
  Future<void> _next(
    BuildContext context,
    GalleryViewModel vm,
    List<PickedMediaModel> media, {
    String caption = '',
  }) async {
    final done = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            MediaEditorView(mode: vm.mode, media: media, caption: caption),
      ),
    );
    if (done == true && context.mounted) Navigator.pop(context, true);
  }

  Future<void> _openDrafts(BuildContext context, GalleryViewModel vm) async {
    final draft = await showModalBottomSheet<PostDraftModel>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.xl)),
      ),
      builder: (context) => ListenableBuilder(
        listenable: vm,
        builder: (context, _) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: AppSizes.l),
              Text('Drafts', style: AppTextStyles.title),
              const SizedBox(height: AppSizes.s),
              if (vm.drafts.isEmpty)
                Padding(
                  padding: EdgeInsets.all(AppSizes.xl),
                  child: Text('No drafts', style: AppTextStyles.secondary),
                ),
              for (final d in vm.drafts)
                ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(AppSizes.xs),
                    child: SizedBox(
                      width: 44,
                      height: 56,
                      child: LocalMediaView(media: d.media.first),
                    ),
                  ),
                  title: Text(
                    d.caption.isEmpty
                        ? (d.mode == CreateMode.reel ? 'Reels' : 'Post')
                        : d.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body,
                  ),
                  subtitle: Text(
                    '${d.createdAt.day.toString().padLeft(2, '0')}.'
                    '${d.createdAt.month.toString().padLeft(2, '0')}.${d.createdAt.year}',
                    style: AppTextStyles.caption,
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => vm.deleteDraft(d),
                  ),
                  onTap: () => Navigator.pop(context, d),
                ),
              const SizedBox(height: AppSizes.l),
            ],
          ),
        ),
      ),
    );
    if (draft == null || !context.mounted) return;
    vm.setMode(draft.mode);
    final media = draft.media.where((m) => m.exists).toList();
    final done = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => PostComposerView(
          mode: draft.mode,
          media: media,
          caption: draft.caption,
        ),
      ),
    );
    if (done == true) {
      await vm.deleteDraft(draft);
      if (context.mounted) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<GalleryViewModel>(
      create: () => GalleryViewModel(mode),
      onReady: (vm) => vm.load(),
      builder: (context, vm) {
        final story = vm.mode == CreateMode.story;
        return Scaffold(
          backgroundColor: AppColors.dark,
          appBar: AppBar(
            backgroundColor: AppColors.dark,
            foregroundColor: AppColors.onDark,
            iconTheme: const IconThemeData(color: AppColors.onDark),
            leading: IconButton(
              icon: const Icon(Icons.close, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
            centerTitle: true,
            title: Text(
              vm.title,
              style: AppTextStyles.title.copyWith(
                color: AppColors.onDark,
                fontSize: 18,
              ),
            ),
          ),
          body: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  if (!story)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSizes.l,
                          AppSizes.s,
                          AppSizes.l,
                          0,
                        ),
                        child: Row(
                          children: [
                            _DarkChip(
                              icon: Icons.add_box_outlined,
                              label: 'Drafts · ${vm.drafts.length}',
                              onTap: () => _openDrafts(context, vm),
                            ),
                          ],
                        ),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.l,
                        AppSizes.l,
                        AppSizes.l,
                        AppSizes.m,
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => _fromGallery(context, vm),
                            child: Row(
                              children: [
                                Text(
                                  'Recents',
                                  style: AppTextStyles.title.copyWith(
                                    color: AppColors.onDark,
                                    fontSize: 20,
                                  ),
                                ),
                                const Icon(
                                  Icons.keyboard_arrow_down,
                                  color: AppColors.onDark,
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          if (vm.canMultiSelect)
                            _DarkChip(
                              icon: Icons.copy_outlined,
                              label: vm.multiSelect ? 'Cancel' : 'Select',
                              onTap: vm.toggleMultiSelect,
                              round: true,
                            ),
                        ],
                      ),
                    ),
                  ),
                  SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 1.5,
                      crossAxisSpacing: 1.5,
                      childAspectRatio: vm.mode == CreateMode.post
                          ? 3 / 4
                          : 9 / 16,
                    ),
                    itemCount: vm.recent.length + 2,
                    itemBuilder: (context, i) {
                      if (i == 0) {
                        return _ActionTile(
                          color: _tile,
                          icon: Icons.camera_alt,
                          onTap: () => _fromCamera(context, vm),
                        );
                      }
                      if (i == 1) {
                        return _ActionTile(
                          color: _tile,
                          icon: Icons.photo_library_outlined,
                          label: 'Gallery',
                          onTap: () => _fromGallery(context, vm),
                        );
                      }
                      final m = vm.recent[i - 2];
                      return _MediaTile(
                        media: m,
                        number: vm.multiSelect ? vm.indexOf(m) : null,
                        onTap: () => vm.multiSelect
                            ? vm.toggle(m)
                            : _next(context, vm, [m]),
                      );
                    },
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 120)),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: AppSizes.xl,
                child: Center(child: _ModeSwitcher(vm: vm)),
              ),
              if (vm.multiSelect && vm.selected.isNotEmpty)
                Positioned(
                  right: AppSizes.l,
                  bottom: 84,
                  child: _NextButton(
                    onTap: () => _next(context, vm, List.of(vm.selected)),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _DarkChip extends StatelessWidget {
  const _DarkChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.round = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool round;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.onDark.withValues(alpha: 0.14),
    borderRadius: BorderRadius.circular(round ? 24 : AppSizes.m),
    child: InkWell(
      borderRadius: BorderRadius.circular(round ? 24 : AppSizes.m),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSizes.m,
          vertical: round ? AppSizes.s : AppSizes.m,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.onDark, size: 22),
            const SizedBox(width: AppSizes.s),
            Text(
              label,
              style: AppTextStyles.username.copyWith(
                color: AppColors.onDark,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.color,
    required this.icon,
    required this.onTap,
    this.label,
  });

  final Color color;
  final IconData icon;
  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: ColoredBox(
      color: color,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.onDark, size: 34),
          if (label != null) ...[
            const SizedBox(height: AppSizes.s),
            Text(label!, style: AppTextStyles.onDark),
          ],
        ],
      ),
    ),
  );
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({required this.media, required this.onTap, this.number});

  final PickedMediaModel media;
  final VoidCallback onTap;

  /// null — режими як интихоб; 0 — интихоб нашудааст; 1.. — рақам.
  final int? number;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Stack(
      fit: StackFit.expand,
      children: [
        LocalMediaView(key: ValueKey(media.path), media: media),
        if (media.isVideo)
          const Positioned(
            right: AppSizes.s,
            bottom: AppSizes.s,
            child: Icon(Icons.videocam, color: AppColors.onDark, size: 18),
          ),
        if (number != null) ...[
          if (number! > 0)
            ColoredBox(color: AppColors.onDark.withValues(alpha: 0.3)),
          Positioned(
            top: AppSizes.s,
            right: AppSizes.s,
            child: Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: number! > 0 ? AppColors.primary : AppColors.overlay,
                border: Border.all(color: AppColors.onDark, width: 1.5),
              ),
              child: number! > 0
                  ? Text(
                      '$number',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.onDark,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : null,
            ),
          ),
        ],
      ],
    ),
  );
}

/// Pill-и поён: REELS · ПУБЛИКАЦИЯ · ИСТОРИЯ.
class _ModeSwitcher extends StatelessWidget {
  const _ModeSwitcher({required this.vm});

  final GalleryViewModel vm;

  static const _labels = {
    CreateMode.reel: 'REELS',
    CreateMode.post: 'POST',
    CreateMode.story: 'STORY',
  };

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSizes.l,
      vertical: AppSizes.m,
    ),
    decoration: BoxDecoration(
      color: AppColors.dark.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(32),
      border: Border.all(color: AppColors.onDark.withValues(alpha: 0.15)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final mode in CreateMode.values)
          GestureDetector(
            onTap: () => vm.setMode(mode),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.s),
              child: Text(
                _labels[mode]!,
                style: AppTextStyles.username.copyWith(
                  fontSize: 15,
                  letterSpacing: 1.5,
                  color: mode == vm.mode
                      ? AppColors.onDark
                      : AppColors.onDark.withValues(alpha: 0.45),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _NextButton extends StatelessWidget {
  const _NextButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.primary,
    borderRadius: BorderRadius.circular(32),
    child: InkWell(
      borderRadius: BorderRadius.circular(32),
      onTap: onTap,
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Next', style: AppTextStyles.button),
            SizedBox(width: AppSizes.s),
            Icon(Icons.arrow_forward, color: AppColors.onDark, size: 20),
          ],
        ),
      ),
    ),
  );
}
