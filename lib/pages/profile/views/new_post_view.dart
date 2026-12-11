import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team3/pages/profile/view_models/new_post_view_model.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';

class NewPostView extends StatefulWidget {
  const NewPostView({super.key});

  @override
  State<NewPostView> createState() => _NewPostViewState();
}

class _NewPostViewState extends State<NewPostView> {
  final _content = TextEditingController();

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  Future<void> _pick(NewPostViewModel vm) async {
    final files = await ImagePicker().pickMultiImage();
    for (final f in files) {
      vm.addImage(
        ApiFile(
          field: 'Images',
          fileName: f.name,
          bytes: await f.readAsBytes(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<NewPostViewModel>(
      create: NewPostViewModel.new,
      builder: (context, vm) => Scaffold(
        appBar: AppBar(
          title: const Text('New post'),
          actions: [
            TextButton(
              onPressed: vm.canShare
                  ? () async {
                      if (await vm.share(content: _content.text) &&
                          context.mounted) {
                        Navigator.pop(context);
                      }
                    }
                  : null,
              child: const Text('Share'),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSizes.l),
          children: [
            OutlinedButton.icon(
              onPressed: () => _pick(vm),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text('Расм интихоб кунед (${vm.images.length})'),
            ),
            const SizedBox(height: AppSizes.l),
            TextField(
              controller: _content,
              maxLines: 4,
              decoration: const InputDecoration(hintText: 'Write a caption...'),
            ),
            if (vm.error != null)
              Text(
                vm.error!,
                style: AppTextStyles.secondary.copyWith(color: AppColors.error),
              ),
            // TODO(profile): preview-и расмҳо (Image.memory(file.bytes)).
          ],
        ),
      ),
    );
  }
}
