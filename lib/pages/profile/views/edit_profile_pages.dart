import 'package:flutter/material.dart';
import 'package:team3/pages/profile/view_models/edit_profile_view_model.dart';
import 'package:team3/pages/profile/views/edit_field_view.dart';
import 'package:team3/pages/profile/widgets/insta_sheet.dart';
import 'package:team3/pages/profile/widgets/insta_toggle.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/pages/profile/widgets/media_thumb.dart';

/// Саҳифаҳои хурди «Редактировать профиль». Ҳамаашон ҳамон
/// [EditProfileViewModel]-ро истифода мебаранд ва бо [ListenableBuilder] нав мешаванд.
class _VmPage extends StatelessWidget {
  const _VmPage({
    required this.vm,
    required this.title,
    required this.builder,
    this.action,
  });

  final EditProfileViewModel vm;
  final String title;
  final Widget Function(BuildContext) builder;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: [?action]),
    body: ListenableBuilder(
      listenable: vm,
      builder: (context, _) => builder(context),
    ),
  );
}

Future<void> _openField(
  BuildContext context, {
  required String title,
  String initial = '',
  String? hint,
  required Future<void> Function(String) save,
}) => Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => EditFieldView(
      title: title,
      initial: initial,
      hint: hint,
      onSave: (v) async {
        await save(v);
        return true;
      },
    ),
  ),
);

String _normalizeUrl(String v) {
  final t = v.trim();
  if (t.isEmpty) return t;
  return t.startsWith('http://') || t.startsWith('https://') ? t : 'https://$t';
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: AppColors.textPrimary),
    title: Text(title, style: AppTextStyles.body.copyWith(fontSize: 16)),
    subtitle: subtitle == null
        ? null
        : Text(subtitle!, style: AppTextStyles.secondary),
    trailing: trailing,
    onTap: onTap,
  );
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSizes.l),
    child: Text(text, style: AppTextStyles.secondary),
  );
}

// ---------------- Ссылки ----------------

class LinksPage extends StatelessWidget {
  const LinksPage({super.key, required this.vm});

  final EditProfileViewModel vm;

  @override
  Widget build(BuildContext context) => _VmPage(
    vm: vm,
    title: 'Links',
    builder: (context) => ListView(
      children: [
        _Tile(
          icon: Icons.add_link,
          title: 'Add external link',
          onTap: () => _openField(
            context,
            title: 'Add link',
            hint: 'URL',
            save: (v) => vm.addLink(_normalizeUrl(v)),
          ),
        ),
        const Divider(),
        if (vm.extras.links.isEmpty)
          const _Hint('Links you add will appear on your profile.'),
        for (final link in vm.extras.links)
          _Tile(
            icon: Icons.link,
            title: link,
            trailing: IconButton(
              icon: Icon(Icons.close, color: AppColors.textSecondary),
              onPressed: () => vm.removeLink(link),
            ),
          ),
      ],
    ),
  );
}

// ---------------- Баннеры ----------------

class BannersPage extends StatelessWidget {
  const BannersPage({super.key, required this.vm});

  final EditProfileViewModel vm;

  @override
  Widget build(BuildContext context) => _VmPage(
    vm: vm,
    title: 'Banners',
    builder: (context) {
      final e = vm.extras;
      return ListView(
        children: [
          const _Hint(
            'Banners appear under your bio. Add contacts, links and more.',
          ),
          _Tile(
            icon: Icons.contact_phone_outlined,
            title: 'Contact info',
            subtitle: e.hasContact
                ? [e.phone, e.email].where((s) => s.isNotEmpty).join(' · ')
                : 'Add',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ContactPage(vm: vm)),
            ),
          ),
          _Tile(
            icon: Icons.link,
            title: 'Links',
            subtitle: e.links.isEmpty ? 'Add' : '${e.links.length}',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => LinksPage(vm: vm)),
            ),
          ),
        ],
      );
    },
  );
}

// ---------------- Способы связи ----------------

class ContactPage extends StatelessWidget {
  const ContactPage({super.key, required this.vm});

  final EditProfileViewModel vm;

  @override
  Widget build(BuildContext context) => _VmPage(
    vm: vm,
    title: 'Contact options',
    builder: (context) {
      final e = vm.extras;
      return ListView(
        children: [
          _Tile(
            icon: Icons.phone_outlined,
            title: 'Phone',
            subtitle: e.phone.isEmpty ? 'Add phone number' : e.phone,
            trailing: e.phone.isEmpty
                ? const Icon(Icons.chevron_right)
                : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => vm.saveExtras(e.copyWith(phone: '')),
                  ),
            onTap: () => _openField(
              context,
              title: 'Phone',
              initial: e.phone,
              hint: '+992 ...',
              save: (v) => vm.saveExtras(vm.extras.copyWith(phone: v.trim())),
            ),
          ),
          _Tile(
            icon: Icons.mail_outline,
            title: 'Email',
            subtitle: e.email.isEmpty ? 'Add email' : e.email,
            trailing: e.email.isEmpty
                ? const Icon(Icons.chevron_right)
                : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => vm.saveExtras(e.copyWith(email: '')),
                  ),
            onTap: () => _openField(
              context,
              title: 'Email',
              initial: e.email,
              hint: 'name@example.com',
              save: (v) => vm.saveExtras(vm.extras.copyWith(email: v.trim())),
            ),
          ),
          const _Hint(
            'People can contact you with the «Contact» button on your profile.',
          ),
        ],
      );
    },
  );
}

// ---------------- Категория ----------------

class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key, required this.vm});

  final EditProfileViewModel vm;

  static const categories = [
    'Gamer',
    'Blogger',
    'Musician/band',
    'Photographer',
    'Artist',
    'Athlete',
    'Entrepreneur',
    'Digital creator',
    'Personal blog',
  ];

  @override
  Widget build(BuildContext context) => _VmPage(
    vm: vm,
    title: 'Category',
    builder: (context) => ListView(
      children: [
        for (final c in ['', ...categories])
          ListTile(
            title: Text(
              c.isEmpty ? 'No category' : c,
              style: AppTextStyles.body.copyWith(fontSize: 16),
            ),
            trailing: Icon(
              vm.extras.category == c
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: vm.extras.category == c
                  ? AppColors.textPrimary
                  : AppColors.textSecondary,
            ),
            onTap: () => vm.saveExtras(vm.extras.copyWith(category: c)),
          ),
      ],
    ),
  );
}

// ---------------- Показ в профиле ----------------

class DisplayPage extends StatelessWidget {
  const DisplayPage({super.key, required this.vm});

  final EditProfileViewModel vm;

  @override
  Widget build(BuildContext context) => _VmPage(
    vm: vm,
    title: 'Profile display',
    builder: (context) {
      final e = vm.extras;
      return ListView(
        children: [
          SwitchListTile.adaptive(
            title: const Text('Display category'),
            subtitle: Text(e.category.isEmpty ? 'None' : e.category),
            value: e.showCategory,
            onChanged: (v) => vm.saveExtras(e.copyWith(showCategory: v)),
            activeTrackColor: AppColors.textPrimary,
          ),
          ListTile(
            title: const Text('Display contact info'),
            subtitle: Text(e.hasContact ? 'Phone, email' : 'None'),
            trailing: InstaToggle(
              value: e.showContact,
              onChanged: (v) => vm.saveExtras(e.copyWith(showContact: v)),
            ),
          ),
        ],
      );
    },
  );
}

// ---------------- Тартиби grid ----------------

class GridOrderPage extends StatefulWidget {
  const GridOrderPage({super.key, required this.vm});

  final EditProfileViewModel vm;

  @override
  State<GridOrderPage> createState() => _GridOrderPageState();
}

class _GridOrderPageState extends State<GridOrderPage> {
  @override
  void initState() {
    super.initState();
    widget.vm.loadPosts();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    return _VmPage(
      vm: vm,
      title: 'Post order',
      action: TextButton(
        onPressed: () async {
          await vm.saveOrder();
          if (!context.mounted) return;
          showToast(context, 'Order saved');
          Navigator.pop(context);
        },
        child: Text('Done', style: AppTextStyles.link.copyWith(fontSize: 16)),
      ),
      builder: (context) {
        if (vm.isLoading && vm.posts.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (vm.posts.isEmpty) {
          return const _Hint('You have no posts yet.');
        }
        return Column(
          children: [
            const _Hint('Hold and drag posts.'),
            Expanded(
              child: ReorderableListView.builder(
                itemCount: vm.posts.length,
                onReorderItem: vm.movePost,
                itemBuilder: (context, i) {
                  final p = vm.posts[i];
                  return ListTile(
                    key: ValueKey(p.id),
                    leading: SizedBox.square(
                      dimension: 56,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppSizes.radius),
                        child: MediaThumb(file: p.image),
                      ),
                    ),
                    title: Text('Post ${i + 1}'),
                    subtitle: Text(
                      p.isVideo
                          ? 'Video'
                          : (p.isCarousel ? 'Carousel' : 'Photo'),
                      style: AppTextStyles.secondary,
                    ),
                    trailing: const Icon(Icons.drag_handle),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
