// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: EMOJI: рӯйхати emoji, реаксияҳои зуд ва варақаҳои интихоб.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Emoji-ҳои маъмул (бе package-и иловагӣ).
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';

// ▶ Реаксияҳои зуд (қатори боло).
const kQuickReactions = ['❤️', '😂', '😮', '😢', '😡', '👍'];

// ▶ Ҳамаи emoji.
const kEmojis = [
  '😀',
  '😃',
  '😄',
  '😁',
  '😆',
  '😅',
  '😂',
  '🤣',
  '😊',
  '😇',
  '🙂',
  '😉',
  '😍',
  '🥰',
  '😘',
  '😋',
  '😜',
  '🤪',
  '😎',
  '🤩',
  '🥳',
  '😏',
  '😒',
  '😔',
  '😢',
  '😭',
  '😤',
  '😡',
  '🤯',
  '😳',
  '🥺',
  '😱',
  '🤔',
  '🤗',
  '🤭',
  '😴',
  '👍',
  '👎',
  '👏',
  '🙌',
  '🙏',
  '💪',
  '🤝',
  '✌️',
  '👌',
  '👋',
  '🔥',
  '✨',
  '❤️',
  '🧡',
  '💛',
  '💚',
  '💙',
  '💜',
  '🖤',
  '💔',
  '💯',
  '🎉',
  '🎁',
  '⭐',
  '🌹',
  '🌸',
  '☀️',
  '🌙',
  '⚽',
  '🎵',
  '📷',
  '🍕',
  '☕',
  '🇹🇯',
  '😈',
  '💀',
];

// ▶ Варақаи интихоби emoji.
/// Рӯйхати emoji дар bottom sheet. Натиҷа — emoji-и интихобшуда.
Future<String?> pickEmoji(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: ChatColors.surface,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.count(
          shrinkWrap: true,
          crossAxisCount: 8,
          children: [
            for (final e in kEmojis)
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => Navigator.pop(ctx, e),
                child: Center(
                  child: Text(e, style: const TextStyle(fontSize: 26)),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

// ▶ Интихоби реаксия ба паём.
/// Панели реаксияҳои зуд: ❤️ 😂 😮 😢 😡 👍 ва "+".
Future<String?> pickReaction(BuildContext context, {String? current}) {
  return showDialog<String>(
    context: context,
    barrierColor: ChatColors.black38,
    builder: (ctx) => Center(
      child: Material(
        color: ChatColors.surface,
        borderRadius: BorderRadius.circular(30),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final e in kQuickReactions)
                GestureDetector(
                  onTap: () => Navigator.pop(ctx, e),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: current == e ? ChatColors.tonalButton : null,
                      shape: BoxShape.circle,
                    ),
                    child: Text(e, style: const TextStyle(fontSize: 28)),
                  ),
                ),
              IconButton(
                icon: const Icon(Icons.add, color: ChatColors.textSecondary),
                onPressed: () async {
                  final e = await pickEmoji(ctx);
                  if (ctx.mounted) Navigator.pop(ctx, e);
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
