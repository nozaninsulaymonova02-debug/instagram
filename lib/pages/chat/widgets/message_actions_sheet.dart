// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: МЕНЮИ ПАЁМ (пахши дароз).
// Сатри реаксияҳо ❤️😂😮😢😡👍 + «Нусха гирифтан» + «Бекор кардани фиристодан».
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';

/// Натиҷаи менюи паём.
// ▶ НАТИҶАҲОИ МЕНЮ.
sealed class MessageAction {
  const MessageAction();
}

class ReactAction extends MessageAction {
  const ReactAction(this.emoji);
  final String emoji;
}

class CopyAction extends MessageAction {
  const CopyAction();
}

class UnsendAction extends MessageAction {
  const UnsendAction();
}

// ▶ Реаксияҳои зуд.
const List<String> quickReactions = ['❤️', '😂', '😮', '😢', '😡', '👍'];

/// Варақи поён: сатри реаксияҳо + «Нусха» + «Бекор кардан» (танҳо паёми худ).
// ▶ МЕНЮРО МЕКУШОЯД.
Future<MessageAction?> showMessageActions(
  BuildContext context, {
  required bool mine,
  required bool hasText,
  String? myReaction,
}) {
  return showModalBottomSheet<MessageAction>(
    context: context,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusLarge),
      ),
    ),
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSizes.l),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final e in quickReactions)
                  InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.pop(context, ReactAction(e)),
                    child: Container(
                      padding: const EdgeInsets.all(AppSizes.s),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: e == myReaction
                            ? AppColors.inputFill
                            : AppColors.transparent,
                      ),
                      child: Text(
                        e,
                        style: AppTextStyles.title.copyWith(fontSize: 26),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          if (hasText)
            ListTile(
              leading: const Icon(Icons.copy_outlined),
              title: const Text('Нусха гирифтан', style: AppTextStyles.body),
              onTap: () => Navigator.pop(context, const CopyAction()),
            ),
          if (mine)
            ListTile(
              leading: const Icon(Icons.undo, color: AppColors.error),
              title: Text(
                'Бекор кардани фиристодан',
                style: AppTextStyles.body.copyWith(color: AppColors.error),
              ),
              onTap: () => Navigator.pop(context, const UnsendAction()),
            ),
        ],
      ),
    ),
  );
}
