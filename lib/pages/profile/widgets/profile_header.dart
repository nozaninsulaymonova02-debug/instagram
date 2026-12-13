import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:team3/pages/profile/models/banner_model.dart';
import 'package:team3/pages/profile/models/highlight_model.dart';
import 'package:team3/pages/profile/models/profile_extras_model.dart';
import 'package:team3/pages/profile/models/profile_model.dart';
import 'package:team3/pages/profile/widgets/banner_icon.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/shared/helpers/count_format.dart';
import 'package:team3/shared/storage/my_note_storage.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/network_image_view.dart';

/// Қисми болои профил: avatar · ном · шумораҳо · категория · биография ·
/// ссылкаҳо · баннерҳо. «Актуальное» — [ProfileHighlights] (зери тугмаҳо).
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.profile,
    required this.postCount,
    required this.isMine,
    required this.aboutExpanded,
    required this.onExpandAbout,
    required this.onFollowers,
    required this.onFollowing,
    this.onAddStory,
    this.onAvatarTap,
    this.displayName = '',
    this.extras = const ProfileExtrasModel(),
    this.onContact,
    this.onBanner,
    this.onAddBanner,
    this.onNote,
    this.avatar,
  });

  final ProfileModel profile;
  final int postCount;
  final bool isMine;
  final bool aboutExpanded;
  final VoidCallback onExpandAbout;
  final VoidCallback onFollowers;
  final VoidCallback onFollowing;
  final VoidCallback? onAddStory;
  final VoidCallback? onAvatarTap;

  /// Номе, ки нишон дода мешавад (бо иваз дар «Редактировать профиль»).
  final String displayName;
  final ProfileExtrasModel extras;
  final VoidCallback? onContact;

  /// Пахш кардани чипи баннер (WhatsApp, Часы работы ва ғ.).
  final void Function(BannerKind kind)? onBanner;

  /// «+ Добавить» → саҳифаи «Баннеры».
  final VoidCallback? onAddBanner;

  /// Пахши пуфаки заметка → муҳаррири заметка.
  final VoidCallback? onNote;

  /// Суроғаи расм бо `?v=` — то пас аз иваз расми кӯҳна аз cache нишон дода нашавад.
  final String? avatar;

  @override
  Widget build(BuildContext context) {
    final p = profile;
    final e = extras;
    final name = displayName.isNotEmpty ? displayName : p.fullName;
    final hasCategory = e.showCategory && e.category.isNotEmpty;
    // Дар профили худам «Контактная информация» ва «+ Добавить» ҳамеша ҳастанд
    // (мисли Instagram); контакт холӣ бошад — пахш кардан ба илова кардан мебарад.
    final showContact = e.showContact && (e.hasContact || isMine);
    final banners = e.activeBanners;
    final showAdd = isMine && onAddBanner != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSizes.l,
        // Ҷои пуфаки заметка ([_noteSpace]) дар дохили Stack аст.
        isMine ? AppSizes.xxl - _noteSpace : AppSizes.s,
        AppSizes.l,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onAvatarTap,
                onLongPress: onAvatarTap,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Пуфак бояд ДАР ДОХИЛИ ҳудуди Stack бошад — вагарна тап намерасад.
                    Padding(
                      padding: EdgeInsets.only(
                        top: isMine ? _noteSpace : 0,
                        right: isMine ? 2 : 0,
                        bottom: isMine ? 2 : 0,
                      ),
                      child: AvatarView(
                        image: avatar ?? p.image,
                        size: AppSizes.avatarProfile,
                      ),
                    ),
                    if (isMine)
                      Positioned(
                        top: 0,
                        left: 0,
                        child: _NoteBubble(onTap: onNote),
                      ),
                    if (isMine)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: GestureDetector(
                          onTap: onAddStory,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: AppColors.textPrimary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.background,
                                width: 2.5,
                              ),
                            ),
                            child: Icon(
                              Icons.add,
                              size: 16,
                              color: AppColors.background,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.xl),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: isMine ? _noteSpace : 0,
                    bottom: isMine ? 2 : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (name.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSizes.xs),
                          child: Text.rich(
                            TextSpan(
                              text: name,
                              children: [
                                if (e.pronouns.isNotEmpty)
                                  TextSpan(
                                    text: '  ${e.pronouns}',
                                    style: AppTextStyles.secondary.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.username.copyWith(
                              fontSize: 15,
                            ),
                          ),
                        ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _Counter(value: postCount, label: tr('posts', 'публикации')),
                          _Counter(
                            value: p.subscribersCount,
                            label: tr('followers', 'подписчики'),
                            onTap: onFollowers,
                          ),
                          _Counter(
                            value: p.subscriptionsCount,
                            label: tr('following', 'подписки'),
                            onTap: onFollowing,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // «Блогер • Профиль, сгенерированный ИИ» — як сатри хокистарӣ.
          if (hasCategory || e.aiLabel)
            Padding(
              padding: const EdgeInsets.only(top: AppSizes.m),
              child: Text(
                [
                  if (hasCategory) e.category,
                  if (e.aiLabel) tr('AI-generated profile', 'Профиль, сгенерированный ИИ'),
                ].join(' • '),
                style: AppTextStyles.secondary,
              ),
            ),
          if (p.about.isNotEmpty) ...[
            SizedBox(height: hasCategory || e.aiLabel ? 2 : AppSizes.m),
            _About(
              text: p.about,
              expanded: aboutExpanded,
              onExpand: onExpandAbout,
            ),
          ],
          if (e.links.isNotEmpty) _LinkLine(links: e.links),
          if (showContact || banners.isNotEmpty || showAdd)
            Padding(
              padding: const EdgeInsets.only(top: AppSizes.m),
              child: Wrap(
                spacing: AppSizes.s,
                runSpacing: AppSizes.s,
                children: [
                  if (showContact)
                    _Chip(
                      icon: Icons.phone_outlined,
                      text: tr('Contact information', 'Контактная информация'),
                      onTap: onContact,
                    ),
                  for (final b in banners)
                    _Chip(
                      icon: bannerIcon(b),
                      text: b.title,
                      onTap: onBanner == null ? null : () => onBanner!(b),
                    ),
                  // «+ Добавить» — дар профили худам ҳамеша.
                  if (showAdd)
                    _Chip(
                      icon: Icons.add,
                      text: tr('Add', 'Добавить'),
                      secondary: true,
                      onTap: onAddBanner,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Қатори «Актуальное» зери тугмаҳо: аввал доираи калони «Добавить» (+),
/// баъд актуальныеҳои сохташуда — мисли Instagram.
class ProfileHighlights extends StatelessWidget {
  const ProfileHighlights({
    super.key,
    required this.highlights,
    this.onAdd,
    this.onTap,
    this.onLongPress,
  });

  final List<HighlightModel> highlights;

  /// `null` — тугмаи «Добавить» нест (профили каси дигар).
  final VoidCallback? onAdd;
  final ValueChanged<HighlightModel>? onTap;
  final ValueChanged<HighlightModel>? onLongPress;

  @override
  Widget build(BuildContext context) {
    if (highlights.isEmpty && onAdd == null) return const SizedBox.shrink();
    return SizedBox(
      height: 124,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(
          AppSizes.s,
          AppSizes.m,
          AppSizes.s,
          0,
        ),
        children: [
          if (onAdd != null) _HighlightCircle(title: tr('Add', 'Добавить'), onTap: onAdd!),
          for (final h in highlights)
            _HighlightCircle(
              title: h.title,
              cover: h.cover,
              onTap: () => onTap?.call(h),
              onLongPress: () => onLongPress?.call(h),
            ),
        ],
      ),
    );
  }
}

class _LinkLine extends StatelessWidget {
  const _LinkLine({required this.links});

  final List<String> links;

  @override
  Widget build(BuildContext context) {
    final first = links.first.replaceFirst(RegExp(r'^https?://'), '');
    final more = links.length > 1 ? ' и ещё ${links.length - 1}' : '';
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.xs),
      child: GestureDetector(
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: links.first));
          if (context.mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Ссылка скопирована')));
          }
        },
        child: Row(
          children: [
            Icon(Icons.link, size: 16, color: AppColors.link),
            const SizedBox(width: AppSizes.xs),
            Flexible(
              child: Text(
                '$first$more',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.username.copyWith(
                  fontSize: 14,
                  color: AppColors.link,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.icon,
    required this.text,
    this.onTap,
    this.secondary = false,
  });

  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  /// Хокистарӣ — барои «+ Добавить».
  final bool secondary;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.background,
    shape: StadiumBorder(side: BorderSide(color: AppColors.divider)),
    child: InkWell(
      customBorder: const StadiumBorder(),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.m,
          vertical: 6,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: secondary ? AppColors.textSecondary : null,
            ),
            const SizedBox(width: AppSizes.xs),
            Text(
              text,
              style: AppTextStyles.username.copyWith(
                fontSize: 13,
                color: secondary ? AppColors.textSecondary : null,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Доираи «Актуальное».
class _HighlightCircle extends StatelessWidget {
  const _HighlightCircle({
    required this.title,
    required this.onTap,
    this.cover,
    this.onLongPress,
  });

  final String title;
  final String? cover;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    onLongPress: onLongPress,
    child: SizedBox(
      width: 92,
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                // «Добавить» — ҳошияи равшан, мисли Instagram.
                color: cover == null
                    ? AppColors.textPrimary
                    : AppColors.divider,
                width: cover == null ? 1.2 : 1,
              ),
            ),
            child: ClipOval(
              child: cover == null
                  ? ColoredBox(
                      color: AppColors.background,
                      child: Center(child: Icon(Icons.add, size: 36)),
                    )
                  : ColoredBox(
                      color: AppColors.inputFill,
                      child: NetworkImageView(image: cover),
                    ),
            ),
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary),
          ),
        ],
      ),
    ),
  );
}

class _Counter extends StatelessWidget {
  const _Counter({required this.value, required this.label, this.onTap});

  final int value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_format(value), style: AppTextStyles.count),
        Text(label, style: AppTextStyles.body.copyWith(fontSize: 13)),
      ],
    ),
  );

  static String _format(int n) => formatCount(n, compact: true);
}

/// Пуфаки заметка болои аватар — мисли Instagram.
/// Ҳамон заметкаи Чат: дар Чат навишта шавад — инҷо ҳам; инҷо — дар Чат ҳам.
class _NoteBubble extends StatelessWidget {
  const _NoteBubble({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String?>(
    valueListenable: MyNoteStorage.current,
    builder: (context, note, _) {
      final has = note != null && note.isNotEmpty;
      return GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 110),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.inputFill,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            has ? note : tr('Note...', 'Заметка...'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              color: has ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
      );
    },
  );
}

/// Биография: 3 сатр ва «... ещё».
class _About extends StatelessWidget {
  const _About({
    required this.text,
    required this.expanded,
    required this.onExpand,
  });

  final String text;
  final bool expanded;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    if (expanded) return Text(text, style: AppTextStyles.body);
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: AppTextStyles.body),
          maxLines: 3,
          textDirection: Directionality.of(context),
        )..layout(maxWidth: constraints.maxWidth);
        if (!painter.didExceedMaxLines) {
          return Text(text, style: AppTextStyles.body);
        }
        return GestureDetector(
          onTap: onExpand,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body,
              ),
              Text(tr('more', 'ещё'), style: AppTextStyles.secondary),
            ],
          ),
        );
      },
    );
  }
}

/// Баландии ҷои пуфаки заметка болои аватар.
const double _noteSpace = 26;
