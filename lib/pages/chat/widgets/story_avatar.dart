// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: АВАТАР БО ҲАЛҚАИ СТОРИС (дар рӯйхати чатҳо, сарлавҳаи чат, профили чат).
//   - сторис нест      → аватари оддӣ;
//   - сториси нодида   → ҳалқаи ранга (ChatColors.brandGradient);
//   - ҳама дида шуд    → ҳалқаи хокистарӣ.
// Пахш ба аватар (агар сторис бошад) → StoryViewerPage.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/views/story_viewer_page.dart';
import 'package:team3/pages/chat/widgets/user_avatar.dart';

// ▶ АВАТАР + ҲАЛҚА.
class StoryAvatar extends StatelessWidget {
  final ChatUser user;
  final double size;

  const StoryAvatar({super.key, required this.user, this.size = 56});

  @override
  Widget build(BuildContext context) {
    final c = ChatController.instance;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final ring = c.storyRing(user.id);
        if (ring == null) return UserAvatar(image: user.image, size: size);
        final stroke = size >= 80 ? 3.5 : 2.5;
        return GestureDetector(
          // ▶ Пахш → дидани сторисҳо.
          onTap: () => openStories(context, user),
          child: Container(
            width: size,
            height: size,
            padding: EdgeInsets.all(stroke),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: ring ? ChatColors.brandGradient : null,
              color: ring ? null : ChatColors.border,
            ),
            child: Container(
              padding: EdgeInsets.all(stroke * 0.8),
              decoration: const BoxDecoration(
                color: ChatColors.background,
                shape: BoxShape.circle,
              ),
              child: UserAvatar(
                image: user.image,
                size: size - stroke * 2 - stroke * 1.6,
              ),
            ),
          ),
        );
      },
    );
  }
}
