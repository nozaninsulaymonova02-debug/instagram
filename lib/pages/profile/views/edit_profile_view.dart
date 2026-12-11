import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/profile/models/profile_model.dart';
import 'package:team3/pages/profile/models/update_profile_model.dart';
import 'package:team3/pages/profile/view_models/edit_profile_view_model.dart';
import 'package:team3/pages/profile/views/edit_field_view.dart';
import 'package:team3/pages/profile/views/edit_profile_pages.dart';
import 'package:team3/pages/profile/widgets/insta_sheet.dart';
import 'package:team3/pages/profile/widgets/insta_toggle.dart';
import 'package:team3/pages/profile/widgets/media_picker.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// «Редактировать профиль» — мисли Instagram. Бармегардонад `true`, агар чизе тағйир ёфт.
class EditProfileView extends StatelessWidget {
  const EditProfileView({super.key, this.profile});

  /// Профили аллакай боршуда — экран фавран кушода мешавад.
  final ProfileModel? profile;

  static const _localNote =
      'Saved on this device and shown on your profile. '
      'This app\'s server can\'t change this field yet, '
      'so other people will still see the old value.';

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<EditProfileViewModel>(
      create: () => EditProfileViewModel(initial: profile),
      onReady: (vm) => vm.load(),
      builder: (context, vm) {
        final p = vm.profile;
        final e = vm.extras;
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) Navigator.pop(context, vm.changed);
          },
          child: Scaffold(
            appBar: AppBar(title: const Text('Edit profile')),
            body: StateView(
              viewModel: vm,
              isEmpty: p == null,
              onRetry: vm.load,
              child: p == null
                  ? const SizedBox.shrink()
                  : ListView(
                      children: [
                        const SizedBox(height: AppSizes.l),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _Photo(vm: vm, onTap: () => _photo(context, vm)),
                            const SizedBox(width: AppSizes.l),
                            GestureDetector(
                              onTap: () => _photo(context, vm),
                              child: Container(
                                width: 86,
                                height: 86,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.textSecondary,
                                ),
                                child: const Icon(
                                  Icons.face_retouching_natural,
                                  size: 40,
                                  color: AppColors.onDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.m),
                        Center(
                          child: GestureDetector(
                            onTap: () => _photo(context, vm),
                            child: Text(
                              'Edit picture or avatar',
                              style: AppTextStyles.link.copyWith(fontSize: 15),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSizes.xl),
                        _pad(
                          _Box(
                            label: 'Name',
                            value: vm.name,
                            onTap: () => _field(
                              context,
                              title: 'Name',
                              initial: vm.name,
                              note: _localNote,
                              maxLength: 64,
                              save: (v) =>
                                  vm.saveExtras(e.copyWith(name: v.trim())),
                            ),
                          ),
                        ),
                        _pad(
                          _Box(
                            label: 'Username',
                            value: vm.userName,
                            onTap: () => _field(
                              context,
                              title: 'Username',
                              initial: vm.userName,
                              note: _localNote,
                              maxLength: 30,
                              save: (v) => vm.saveExtras(
                                e.copyWith(
                                  userName: v.trim().toLowerCase().replaceAll(
                                    ' ',
                                    '_',
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        _pad(
                          _Box(
                            label: 'Pronouns',
                            value: e.pronouns,
                            onTap: () => _field(
                              context,
                              title: 'Pronouns',
                              initial: e.pronouns,
                              hint: 'e.g. he/him',
                              maxLength: 30,
                              save: (v) =>
                                  vm.saveExtras(e.copyWith(pronouns: v.trim())),
                            ),
                          ),
                        ),
                        _pad(
                          _Box(
                            label: 'Bio',
                            value: p.about,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditFieldView(
                                  title: 'Bio',
                                  initial: p.about,
                                  maxLength: 150,
                                  multiline: true,
                                  onSave: (v) async {
                                    final ok = await vm.saveAbout(v);
                                    if (!ok && context.mounted) {
                                      showToast(context, vm.error ?? 'Error');
                                    }
                                    return ok;
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                        _Row(
                          title: 'Links',
                          value: e.links.isEmpty
                              ? 'Add link'
                              : '${e.links.length}',
                          onTap: () => _push(context, LinksPage(vm: vm)),
                        ),
                        _Row(
                          title: 'Banners',
                          subtitle: 'Add contacts, links and more.',
                          value: e.bannerCount == 0 ? null : '${e.bannerCount}',
                          onTap: () => _push(context, BannersPage(vm: vm)),
                        ),
                        _pad(
                          _Box(
                            label: 'Gender',
                            value: vm.gender == Gender.male ? 'Male' : 'Female',
                            trailing: Icons.keyboard_arrow_down,
                            onTap: () => _gender(context, vm),
                          ),
                        ),
                        _Row(
                          title: 'Change the order of posts in the grid',
                          onTap: () => _push(context, GridOrderPage(vm: vm)),
                        ),
                        _Row(
                          title: 'AI-generated profile',
                          subtitle: 'Add this label if your profile has an AI-generated persona.',
                          more: true,
                          onTap: () =>
                              vm.saveExtras(e.copyWith(aiLabel: !e.aiLabel)),
                          trailing: InstaToggle(
                            value: e.aiLabel,
                            onChanged: (v) =>
                                vm.saveExtras(e.copyWith(aiLabel: v)),
                          ),
                        ),
                        const Divider(),
                        _Row(title: 'Public business information'),
                        _Row(
                          title: 'Category',
                          value: e.category.isEmpty ? 'None' : e.category,
                          chevron: true,
                          onTap: () => _push(context, CategoryPage(vm: vm)),
                        ),
                        _Row(
                          title: 'Contact options',
                          value: e.phone.isNotEmpty
                              ? 'Phone'
                              : (e.email.isNotEmpty ? 'Email' : 'None'),
                          chevron: true,
                          onTap: () => _push(context, ContactPage(vm: vm)),
                        ),
                        _Row(
                          title: 'Profile display',
                          value: e.showCategory && e.showContact
                              ? 'All info displayed'
                              : 'Partly hidden',
                          chevron: true,
                          onTap: () => _push(context, DisplayPage(vm: vm)),
                        ),
                        const Divider(),
                        _Link(
                          text: 'Personal information settings',
                          onTap: () =>
                              Navigator.pushNamed(context, AppRoutes.settings),
                        ),
                        const Divider(),
                        _Link(
                          text: 'Verify your business',
                          onTap: () =>
                              showToast(context, 'Verification request sent'),
                        ),
                        const Divider(),
                        const SizedBox(height: AppSizes.xxl),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  static Widget _pad(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSizes.l),
    child: child,
  );

  void _push(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  void _field(
    BuildContext context, {
    required String title,
    required String initial,
    required Future<void> Function(String) save,
    String? note,
    String? hint,
    int? maxLength,
  }) => _push(
    context,
    EditFieldView(
      title: title,
      initial: initial,
      note: note,
      hint: hint,
      maxLength: maxLength,
      onSave: (v) async {
        await save(v);
        return true;
      },
    ),
  );

  Future<void> _photo(BuildContext context, EditProfileViewModel vm) async {
    final hasImage =
        vm.localImage != null ||
        (!vm.imageDeleted && (vm.profile?.image ?? '').isNotEmpty);
    final action = await showInstaSheet<String>(
      context,
      title: 'Change profile photo',
      items: [
        const SheetItem(
          value: 'gallery',
          title: 'New photo from gallery',
          icon: Icons.photo_library_outlined,
        ),
        const SheetItem(
          value: 'camera',
          title: 'Take photo',
          icon: Icons.camera_alt_outlined,
        ),
        if (hasImage)
          const SheetItem(
            value: 'delete',
            title: 'Remove current photo',
            icon: Icons.delete_outline,
            danger: true,
          ),
      ],
    );
    if (action == null) return;
    bool ok;
    if (action == 'delete') {
      ok = await vm.deleteImage();
    } else {
      final file = await MediaPicker.image(
        'imageFile',
        camera: action == 'camera',
      );
      if (file == null) return;
      ok = await vm.changeImage(file);
    }
    if (context.mounted) {
      showToast(
        context,
        ok
            ? 'Profile photo updated'
            : 'Could not update photo: ${vm.error ?? 'server error'}',
      );
    }
  }

  Future<void> _gender(BuildContext context, EditProfileViewModel vm) async {
    final value = await showInstaSheet<Gender>(
      context,
      title: 'Gender',
      items: const [
        SheetItem(value: Gender.male, title: 'Male'),
        SheetItem(value: Gender.female, title: 'Female'),
      ],
    );
    if (value == null || value == vm.gender) return;
    final ok = await vm.setGender(value);
    if (!ok && context.mounted) showToast(context, vm.error ?? 'Error');
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.vm, required this.onTap});

  final EditProfileViewModel vm;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final local = vm.localImage;
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          local != null
              ? ClipOval(
                  child: Image.memory(
                    local,
                    width: 86,
                    height: 86,
                    fit: BoxFit.cover,
                  ),
                )
              : AvatarView(image: vm.imageDeleted ? '' : vm.avatar, size: 86),
          if (vm.isLoading)
            const SizedBox.square(
              dimension: 86,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
    );
  }
}

/// Майдони даврадор бо label-и хурд — мисли Instagram.
class _Box extends StatelessWidget {
  const _Box({
    required this.label,
    required this.value,
    required this.onTap,
    this.trailing,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final IconData? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSizes.s),
    child: Material(
      color: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.divider),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.l,
            vertical: AppSizes.m,
          ),
          child: Row(
            children: [
              Expanded(
                child: value.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSizes.s,
                        ),
                        child: Text(
                          label,
                          style: AppTextStyles.secondary.copyWith(fontSize: 16),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: AppTextStyles.caption),
                          const SizedBox(height: 2),
                          Text(
                            value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.body.copyWith(fontSize: 16),
                          ),
                        ],
                      ),
              ),
              if (trailing != null)
                Icon(trailing, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Сатри оддӣ: сарлавҳа (+ тавсиф) ... қимат / switch / «>».
class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    this.subtitle,
    this.value,
    this.onTap,
    this.trailing,
    this.chevron = false,
    this.more = false,
  });

  final String title;
  final String? subtitle;
  final String? value;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool chevron;
  final bool more;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.l, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.body.copyWith(fontSize: 16)),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: AppTextStyles.secondary.copyWith(fontSize: 13),
                  ),
                if (more)
                  Text(
                    'Learn more',
                    style: AppTextStyles.secondary.copyWith(
                      fontSize: 13,
                      color: AppColors.link,
                    ),
                  ),
              ],
            ),
          ),
          if (value != null) ...[
            const SizedBox(width: AppSizes.s),
            Flexible(
              child: Text(
                value!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.secondary,
              ),
            ),
          ],
          ?trailing,
          if (chevron)
            Icon(Icons.chevron_right, color: AppColors.textSecondary),
        ],
      ),
    ),
  );
}

class _Link extends StatelessWidget {
  const _Link({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.all(AppSizes.l),
      child: Text(
        text,
        style: AppTextStyles.link.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w400,
        ),
      ),
    ),
  );
}
