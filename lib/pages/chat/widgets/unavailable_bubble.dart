// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ҲУБОБИ "Паём дастрас нест" (файл нест шудааст).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Вақте файл (reels, сурат, видео) аз сервер нест шудааст (404).
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/shared/i18n/app_language.dart';

class UnavailableBubble extends StatelessWidget {
  const UnavailableBubble({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 320),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: ChatColors.tonalButton,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            tr('Message unavailable', 'Сообщение недоступно'),
            style: TextStyle(
              color: ChatColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4),
          Text(
            tr(
              'The owner may have deleted or hidden this content.',
              'Возможно, владелец удалил или скрыл этот контент.',
            ),
            style: TextStyle(color: ChatColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
