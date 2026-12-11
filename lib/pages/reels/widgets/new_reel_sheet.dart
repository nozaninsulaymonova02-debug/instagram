import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team3/pages/reels/view_models/new_reel_view_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Варақаи «Reel-и нав» аз поён: видео интихоб кардан, матн ва «Share».
/// `true` бармегардонад, агар reel бор шуда бошад.
Future<bool> showNewReelSheet(BuildContext context) async {
  final shared = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusLarge),
      ),
    ),
    builder: (_) => const NewReelSheet(),
  );
  return shared ?? false;
}

class NewReelSheet extends StatefulWidget {
  const NewReelSheet({super.key});

  @override
  State<NewReelSheet> createState() => _NewReelSheetState();
}

class _NewReelSheetState extends State<NewReelSheet> {
  final _caption = TextEditingController();

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  Future<void> _pick(NewReelViewModel vm) async {
    final file = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (file == null) return;
    vm.setVideo(file.name, await file.readAsBytes());
  }

  Future<void> _share(NewReelViewModel vm) async {
    if (await vm.share(_caption.text) && mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<NewReelViewModel>(
      create: NewReelViewModel.new,
      builder: (context, vm) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSizes.l,
          AppSizes.l,
          AppSizes.l,
          AppSizes.l + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              tr('New reel', 'Новое видео Reels'),
              style: AppTextStyles.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.l),
            if (vm.video == null)
              OutlinedButton.icon(
                onPressed: vm.isLoading ? null : () => _pick(vm),
                icon: const Icon(Icons.video_library_outlined),
                label: Text(tr('Choose video', 'Выбрать видео')),
              )
            else
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.movie_outlined),
                title: Text(
                  vm.video!.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(vm.sizeLabel, style: AppTextStyles.secondary),
                trailing: IconButton(
                  onPressed: vm.isLoading ? null : vm.clearVideo,
                  icon: const Icon(Icons.close),
                ),
              ),
            const SizedBox(height: AppSizes.l),
            TextField(
              controller: _caption,
              enabled: !vm.isLoading,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: tr('Write a caption...', 'Добавьте подпись...'),
              ),
            ),
            if (vm.error != null) ...[
              const SizedBox(height: AppSizes.s),
              Text(
                vm.error!,
                style: AppTextStyles.secondary.copyWith(color: AppColors.error),
              ),
            ],
            const SizedBox(height: AppSizes.l),
            FilledButton(
              onPressed: vm.canShare ? () => _share(vm) : null,
              child: vm.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(tr('Share', 'Поделиться')),
            ),
          ],
        ),
      ),
    );
  }
}
