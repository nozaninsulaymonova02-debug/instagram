import 'package:flutter/material.dart';
import 'package:team3/pages/profile/models/picked_media_model.dart';
import 'package:team3/pages/profile/view_models/new_post_view_model.dart';
import 'package:team3/pages/profile/widgets/insta_sheet.dart';
import 'package:team3/pages/profile/widgets/local_media_view.dart';
import 'package:team3/pages/profile/widgets/profile_button.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Экрани охир пеш аз нашр — мисли Instagram:
/// превью · подпись · # Хэштеги · Отметить людей · Добавить место ·
/// Ваша история · «Сохранить черновик» / «Поделиться».
class PostComposerView extends StatefulWidget {
  const PostComposerView({
    super.key,
    required this.mode,
    required this.media,
    this.caption = '',
  });

  final CreateMode mode;
  final List<PickedMediaModel> media;
  final String caption;

  @override
  State<PostComposerView> createState() => _PostComposerViewState();
}

class _PostComposerViewState extends State<PostComposerView> {
  late final _caption = TextEditingController(text: widget.caption);
  final _focus = FocusNode();

  @override
  void dispose() {
    _caption.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _insert(String text) {
    final t = _caption.text;
    final sep = t.isEmpty || t.endsWith(' ') || t.endsWith('\n') ? '' : ' ';
    _caption.text = '$t$sep$text';
    _caption.selection = TextSelection.collapsed(offset: _caption.text.length);
    _focus.requestFocus();
  }

  Future<void> _share(NewPostViewModel vm) async {
    FocusScope.of(context).unfocus();
    final ok = await vm.share(_caption.text);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      showToast(context, vm.error ?? 'Error');
    }
  }

  Future<void> _saveDraft(NewPostViewModel vm) async {
    await vm.saveDraft(_caption.text);
    if (!mounted) return;
    showToast(context, 'Draft saved');
    Navigator.pop(context);
  }

  void _preview() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => _FullPreview(media: widget.media)),
  );

  @override
  Widget build(BuildContext context) {
    final title = widget.mode == CreateMode.reel ? 'New reel' : 'New post';
    return ViewModelBuilder<NewPostViewModel>(
      create: () => NewPostViewModel(mode: widget.mode, media: widget.media),
      builder: (context, vm) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ListView(
          children: [
            const SizedBox(height: AppSizes.l),
            Center(
              child: _PreviewCard(media: widget.media, onTap: _preview),
            ),
            const SizedBox(height: AppSizes.l),
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.l),
              child: TextField(
                controller: _caption,
                focusNode: _focus,
                minLines: 2,
                maxLines: 6,
                maxLength: 2200,
                style: AppTextStyles.body.copyWith(fontSize: 16),
                decoration: InputDecoration(
                  hintText: widget.mode == CreateMode.reel
                      ? 'Add a caption and hashtags...'
                      : 'Add a caption...',
                  hintStyle: AppTextStyles.secondary.copyWith(fontSize: 16),
                  filled: false,
                  counterText: '',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.l,
                0,
                AppSizes.l,
                AppSizes.s,
              ),
              child: Wrap(
                spacing: AppSizes.s,
                children: [
                  _Chip(
                    icon: Icons.tag,
                    label: 'Hashtags',
                    onTap: () => _insert('#'),
                  ),
                  _Chip(
                    icon: Icons.alternate_email,
                    label: 'Mention',
                    onTap: () => _insert('@'),
                  ),
                ],
              ),
            ),
            _Tile(
              icon: Icons.assignment_ind_outlined,
              title: 'Tag people',
              value: vm.tagged.isEmpty ? null : '${vm.tagged.length}',
              onTap: () => _openTagPeople(context, vm),
            ),
            _Tile(
              icon: Icons.location_on_outlined,
              title: vm.location?.label ?? 'Add location',
              onTap: () => _openLocations(context, vm),
              trailing: vm.location == null
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => vm.setLocation(null),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.l,
                0,
                AppSizes.l,
                AppSizes.l,
              ),
              child: Text(
                'People you share this content with can see the location you tag.',
                style: AppTextStyles.secondary.copyWith(fontSize: 13),
              ),
            ),
            SizedBox(height: 8, child: ColoredBox(color: AppColors.inputFill)),
            const _Tile(
              icon: Icons.visibility_outlined,
              title: 'Audience',
              value: 'Everyone',
            ),
            if (vm.canAlsoStory) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.l,
                  AppSizes.s,
                  AppSizes.l,
                  AppSizes.xs,
                ),
                child: Text(
                  'Also share to...',
                  style: AppTextStyles.title.copyWith(fontSize: 16),
                ),
              ),
              _Tile(
                icon: Icons.data_usage,
                title: 'Your story',
                onTap: () => vm.setAlsoStory(!vm.alsoStory),
                trailing: Switch(
                  value: vm.alsoStory,
                  onChanged: vm.setAlsoStory,
                  activeThumbColor: AppColors.background,
                  activeTrackColor: AppColors.textPrimary,
                  inactiveThumbColor: AppColors.textSecondary,
                  inactiveTrackColor: AppColors.inputFill,
                ),
              ),
            ],
            const SizedBox(height: AppSizes.xl),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.divider, width: 0.5),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (vm.isLoading)
                  LinearProgressIndicator(
                    minHeight: 2,
                    color: AppColors.primary,
                    backgroundColor: AppColors.inputFill,
                  ),
                Padding(
                  padding: const EdgeInsets.all(AppSizes.l),
                  child: Row(
                    children: [
                      Expanded(
                        child: ProfileButton(
                          label: 'Save draft',
                          height: 48,
                          onTap: vm.isLoading ? null : () => _saveDraft(vm),
                        ),
                      ),
                      const SizedBox(width: AppSizes.m),
                      Expanded(
                        child: ProfileButton(
                          label: vm.isLoading ? 'Sharing…' : 'Share',
                          primary: true,
                          height: 48,
                          loading: vm.isLoading,
                          onTap: vm.canShare ? () => _share(vm) : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openTagPeople(BuildContext context, NewPostViewModel vm) {
    vm.loadPeople();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.xl)),
      ),
      builder: (context) => SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: ListenableBuilder(
          listenable: vm,
          builder: (context, _) => Column(
            children: [
              const SizedBox(height: AppSizes.l),
              Text('Tag people', style: AppTextStyles.title),
              const SizedBox(height: AppSizes.s),
              if (vm.peopleLoading) const LinearProgressIndicator(),
              if (!vm.peopleLoading && vm.people.isEmpty)
                Padding(
                  padding: EdgeInsets.all(AppSizes.xl),
                  child: Text(
                    'Follow people to tag them.',
                    style: AppTextStyles.secondary,
                  ),
                ),
              Expanded(
                child: ListView(
                  children: [
                    for (final u in vm.people)
                      ListTile(
                        leading: AvatarView(image: u.image, size: 44),
                        title: Text(u.userName, style: AppTextStyles.username),
                        subtitle: u.fullName.isEmpty
                            ? null
                            : Text(u.fullName, style: AppTextStyles.secondary),
                        trailing: Checkbox(
                          value: vm.isTagged(u),
                          activeColor: AppColors.textPrimary,
                          onChanged: (_) => vm.toggleTag(u),
                        ),
                        onTap: () => vm.toggleTag(u),
                      ),
                  ],
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.l),
                  child: ProfileButton(
                    label: 'Done',
                    primary: true,
                    height: 44,
                    onTap: () => Navigator.pop(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openLocations(BuildContext context, NewPostViewModel vm) {
    vm.searchLocations('');
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.xl)),
      ),
      builder: (_) => _LocationSheet(vm: vm),
    );
  }
}

/// Превюи даврадор 180×320 бо «Предпросмотр».
class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.media, required this.onTap});

  final List<PickedMediaModel> media;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.xl),
      child: SizedBox(
        width: 180,
        height: 320,
        child: Stack(
          fit: StackFit.expand,
          children: [
            LocalMediaView(media: media.first),
            Positioned(
              top: AppSizes.m,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.m,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.overlay,
                    borderRadius: BorderRadius.circular(AppSizes.l),
                  ),
                  child: Text(
                    'Preview',
                    style: AppTextStyles.onDark.copyWith(fontSize: 13),
                  ),
                ),
              ),
            ),
            if (media.length > 1)
              Positioned(
                bottom: AppSizes.m,
                right: AppSizes.m,
                child: Text(
                  '1/${media.length}',
                  style: AppTextStyles.onDark.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _FullPreview extends StatelessWidget {
  const _FullPreview({required this.media});

  final List<PickedMediaModel> media;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.dark,
    appBar: AppBar(
      backgroundColor: AppColors.dark,
      iconTheme: const IconThemeData(color: AppColors.onDark),
    ),
    body: PageView(
      children: [
        for (final m in media)
          LocalMediaView(
            key: ValueKey(m.path),
            media: m,
            fit: BoxFit.contain,
            play: true,
          ),
      ],
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.inputFill,
    borderRadius: BorderRadius.circular(AppSizes.radius),
    child: InkWell(
      borderRadius: BorderRadius.circular(AppSizes.radius),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.m,
          vertical: AppSizes.s,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: AppSizes.xs),
            Text(label, style: AppTextStyles.username.copyWith(fontSize: 14)),
          ],
        ),
      ),
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.value,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.l, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 28),
          const SizedBox(width: AppSizes.l),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.body.copyWith(fontSize: 17),
            ),
          ),
          if (value != null) Text(value!, style: AppTextStyles.secondary),
          ?trailing,
          if (trailing == null && onTap != null)
            Icon(Icons.chevron_right, color: AppColors.textSecondary),
        ],
      ),
    ),
  );
}

/// Ҷустуҷӯ ва илова кардани ҷой (`/Location/get-Locations`, `add-Location`).
class _LocationSheet extends StatefulWidget {
  const _LocationSheet({required this.vm});

  final NewPostViewModel vm;

  @override
  State<_LocationSheet> createState() => _LocationSheetState();
}

class _LocationSheetState extends State<_LocationSheet> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: ListenableBuilder(
          listenable: vm,
          builder: (context, _) {
            final q = _query.text.trim();
            return Column(
              children: [
                const SizedBox(height: AppSizes.l),
                Text('Add location', style: AppTextStyles.title),
                Padding(
                  padding: const EdgeInsets.all(AppSizes.l),
                  child: TextField(
                    controller: _query,
                    autofocus: true,
                    onChanged: vm.searchLocations,
                    decoration: InputDecoration(
                      hintText: 'Search',
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                      fillColor: AppColors.inputFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSizes.m),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSizes.m),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                if (vm.locationsLoading) const LinearProgressIndicator(),
                Expanded(
                  child: ListView(
                    children: [
                      if (q.isNotEmpty)
                        ListTile(
                          leading: const Icon(Icons.add_location_alt_outlined),
                          title: Text('Add «$q»'),
                          onTap: () async {
                            final ok = await vm.addLocation(q);
                            if (!context.mounted) return;
                            if (ok) {
                              Navigator.pop(context);
                            } else {
                              showToast(context, vm.error ?? 'Error');
                            }
                          },
                        ),
                      for (final loc in vm.locations)
                        ListTile(
                          leading: const Icon(Icons.location_on_outlined),
                          title: Text(loc.label, style: AppTextStyles.body),
                          onTap: () {
                            vm.setLocation(loc);
                            Navigator.pop(context);
                          },
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
