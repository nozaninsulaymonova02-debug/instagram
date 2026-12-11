import 'package:flutter/material.dart';
import 'package:team3/pages/profile/models/highlight_model.dart';
import 'package:team3/pages/profile/view_models/highlight_view_model.dart';
import 'package:team3/pages/profile/widgets/insta_sheet.dart';
import 'package:team3/pages/profile/widgets/media_thumb.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/media_view.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// «Актуальное» → интихоби stories → ном. Бармегардонад `true`, агар сабт шуд.
class HighlightCreateView extends StatelessWidget {
  const HighlightCreateView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<HighlightViewModel>(
      create: HighlightViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        appBar: AppBar(
          title: const Text('New highlight'),
          actions: [
            TextButton(
              onPressed: vm.selected.isEmpty ? null : () => _name(context, vm),
              child: Text(
                'Next',
                style: AppTextStyles.link.copyWith(
                  fontSize: 16,
                  color: vm.selected.isEmpty
                      ? AppColors.primaryDisabled
                      : AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        body: StateView(
          viewModel: vm,
          isEmpty: vm.stories.isEmpty,
          emptyText:
              'No stories in archive.\nPost a story to add it to highlights.',
          onRetry: vm.load,
          child: GridView.builder(
            padding: const EdgeInsets.all(1),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 1,
              crossAxisSpacing: 1,
              childAspectRatio: 9 / 16,
            ),
            itemCount: vm.stories.length,
            itemBuilder: (context, i) {
              final s = vm.stories[i];
              final index = vm.indexOf(s);
              return GestureDetector(
                onTap: () => vm.toggle(s),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(
                      color: AppColors.inputFill,
                      child: MediaThumb(file: s.file),
                    ),
                    if (s.createdAt != null)
                      Positioned(
                        left: AppSizes.s,
                        top: AppSizes.s,
                        child: Text(
                          '${s.createdAt!.day}.${s.createdAt!.month.toString().padLeft(2, '0')}',
                          style: AppTextStyles.onDark.copyWith(
                            fontWeight: FontWeight.w600,
                            shadows: const [
                              Shadow(color: AppColors.overlay, blurRadius: 4),
                            ],
                          ),
                        ),
                      ),
                    Positioned(
                      right: AppSizes.s,
                      bottom: AppSizes.s,
                      child: Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: index > 0
                              ? AppColors.primary
                              : AppColors.overlay,
                          border: Border.all(
                            color: AppColors.onDark,
                            width: 1.5,
                          ),
                        ),
                        child: index > 0
                            ? Text(
                                '$index',
                                style: AppTextStyles.onDark.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _name(BuildContext context, HighlightViewModel vm) async {
    final controller = TextEditingController(text: 'Highlights');
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text('Title', textAlign: TextAlign.center),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 16,
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text('Add', style: AppTextStyles.link),
          ),
        ],
      ),
    );
    controller.dispose();
    if (title == null) return;
    await vm.save(title);
    if (context.mounted) {
      showToast(context, 'Added to highlights');
      Navigator.pop(context, true);
    }
  }
}

/// Дидани «Актуальное» — экрани сиёҳ бо progress bar, мисли stories.
class HighlightPlayerView extends StatefulWidget {
  const HighlightPlayerView({super.key, required this.highlight});

  final HighlightModel highlight;

  @override
  State<HighlightPlayerView> createState() => _HighlightPlayerViewState();
}

class _HighlightPlayerViewState extends State<HighlightPlayerView>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(seconds: 5);

  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: _duration,
  )..addStatusListener(_onStatus);
  int _index = 0;

  List<String> get _files => widget.highlight.files;

  @override
  void initState() {
    super.initState();
    if (_files.isNotEmpty) _progress.forward();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _next();
  }

  void _next() {
    if (_index >= _files.length - 1) {
      Navigator.pop(context);
      return;
    }
    setState(() => _index++);
    _progress.forward(from: 0);
  }

  void _prev() {
    if (_index > 0) setState(() => _index--);
    _progress.forward(from: 0);
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dark,
      body: SafeArea(
        child: _files.isEmpty
            ? Center(child: Text('Empty', style: AppTextStyles.onDark))
            : GestureDetector(
                onTapUp: (d) {
                  final w = MediaQuery.sizeOf(context).width;
                  d.globalPosition.dx < w / 3 ? _prev() : _next();
                },
                onLongPressStart: (_) => _progress.stop(),
                onLongPressEnd: (_) => _progress.forward(),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    MediaView(
                      key: ValueKey(_index),
                      file: _files[_index],
                      fit: BoxFit.contain,
                      autoPlay: true,
                      interactive: false,
                    ),
                    Positioned(
                      left: AppSizes.s,
                      right: AppSizes.s,
                      top: AppSizes.s,
                      child: Row(
                        children: [
                          for (var i = 0; i < _files.length; i++)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
                                child: AnimatedBuilder(
                                  animation: _progress,
                                  builder: (context, _) =>
                                      LinearProgressIndicator(
                                        minHeight: 2.5,
                                        borderRadius: BorderRadius.circular(2),
                                        value: i < _index
                                            ? 1
                                            : (i == _index
                                                  ? _progress.value
                                                  : 0),
                                        color: AppColors.onDark,
                                        backgroundColor: AppColors.onDark
                                            .withValues(alpha: 0.35),
                                      ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: AppSizes.m,
                      right: 0,
                      top: AppSizes.l,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.highlight.title,
                              style: AppTextStyles.onDark.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: AppColors.onDark,
                            ),
                            onPressed: () => Navigator.pop(context),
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
