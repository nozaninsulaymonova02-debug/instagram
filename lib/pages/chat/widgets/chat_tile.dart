// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ЯК САТР ДАР РӮЙХАТИ ЧАТҲО: аватар · ном + охирин паём · вақт.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/pages/chat/models/chat_model.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/time_ago.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Як сатр: аватар | ном + охирин паём · вақт.
// ▶ САТРИ ЧАТ.
class ChatTile extends StatelessWidget {
  const ChatTile({
    super.key,
    required this.chat,
    required this.myId,
    required this.onTap,
    required this.onLongPress,
  });

  final ChatModel chat;
  final String myId;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final last = chat.lastMessage;
    final preview = last == null
        ? 'Паём нест'
        : last.preview(mine: last.userId == myId);
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.l,
          vertical: AppSizes.s,
        ),
        child: Row(
          children: [
            AvatarView(image: chat.userImage, size: 56),
            const SizedBox(width: AppSizes.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chat.userName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          preview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.secondary,
                        ),
                      ),
                      if (last?.sentAt != null)
                        Text(
                          ' · ${timeAgo(last!.sentAt)}',
                          style: AppTextStyles.secondary,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
