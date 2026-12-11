// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ҲУБОБИ ПАЁМ (матн ё сурат) + реаксияҳо дар поён.
// TimeDivider — сатри сана/вақт байни паёмҳо.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/pages/chat/models/message_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/network_image_view.dart';

/// Ҳубоби паём: матн ё сурат, реаксияҳо дар поён.
/// Пахши дароз → [onLongPress] (реаксия, нусха, бекор кардан).
// ▶ ҲУБОБИ ПАЁМ.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.mine,
    required this.showAvatar,
    required this.reactions,
    required this.onLongPress,
    required this.onImageTap,
  });

  final MessageModel message;
  final bool mine;

  /// Аватар танҳо дар охирин паёми пайдарпайи ҳамсуҳбат.
  final bool showAvatar;

  /// emoji-ҳои реаксия (аз ҳар корбар як).
  final List<String> reactions;
  final VoidCallback onLongPress;
  final VoidCallback onImageTap;

  @override
  Widget build(BuildContext context) {
    final m = message;
    final maxW = MediaQuery.sizeOf(context).width * 0.7;
    final bubble = GestureDetector(
      onLongPress: onLongPress,
      onSecondaryTap: onLongPress,
      child: Column(
        crossAxisAlignment: mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          if (m.hasFile && m.isImage)
            GestureDetector(
              onTap: onImageTap,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxW, maxHeight: 300),
                  child: NetworkImageView(image: m.file),
                ),
              ),
            )
          else if (m.hasFile)
            _box(
              maxW,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.attach_file,
                    size: 18,
                    color: mine ? AppColors.onDark : AppColors.textPrimary,
                  ),
                  const SizedBox(width: AppSizes.xs),
                  Flexible(
                    child: Text(
                      m.file,
                      overflow: TextOverflow.ellipsis,
                      style: mine ? AppTextStyles.onDark : AppTextStyles.body,
                    ),
                  ),
                ],
              ),
            ),
          if (m.text.isNotEmpty) ...[
            if (m.hasFile) const SizedBox(height: AppSizes.xs),
            _box(
              maxW,
              Text(
                m.text,
                style: mine ? AppTextStyles.onDark : AppTextStyles.body,
              ),
            ),
          ],
          if (reactions.isNotEmpty)
            Transform.translate(
              offset: const Offset(0, -6),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.s,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Text(
                  reactions.length > 1
                      ? '${reactions.toSet().join()} ${reactions.length}'
                      : reactions.first,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: mine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!mine)
            SizedBox(
              width: AppSizes.avatarSmall,
              child: showAvatar
                  ? AvatarView(image: m.userImage, size: 28)
                  : null,
            ),
          if (!mine) const SizedBox(width: AppSizes.s),
          Flexible(child: bubble),
        ],
      ),
    );
  }

  // ▶ Қуттии ранга (кабуд — ман, хокистарӣ — ӯ).
  Widget _box(double maxW, Widget child) => Container(
    constraints: BoxConstraints(maxWidth: maxW),
    padding: const EdgeInsets.symmetric(
      horizontal: AppSizes.m + 2,
      vertical: AppSizes.s + 2,
    ),
    decoration: BoxDecoration(
      color: mine ? AppColors.bubbleMine : AppColors.bubbleOther,
      borderRadius: BorderRadius.circular(AppSizes.radiusBubble),
    ),
    child: child,
  );
}

/// Сатри мобайнӣ бо сана/вақт (агар байни паёмҳо > 15 дақ гузашта бошад).
// ▶ САТРИ САНА/ВАҚТ.
class TimeDivider extends StatelessWidget {
  const TimeDivider(this.date, {super.key});

  final DateTime date;

  static const _months = [
    'янв',
    'фев',
    'мар',
    'апр',
    'май',
    'июн',
    'июл',
    'авг',
    'сен',
    'окт',
    'ноя',
    'дек',
  ];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final hm =
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
    final sameDay =
        now.year == date.year && now.month == date.month && now.day == date.day;
    final text = sameDay ? hm : '${date.day} ${_months[date.month - 1]}, $hm';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.m),
      child: Center(child: Text(text, style: AppTextStyles.caption)),
    );
  }
}
