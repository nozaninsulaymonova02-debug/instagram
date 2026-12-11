// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: АВАТАРИ МУДАВВАР (сурат аз сервер ё иконкаи холӣ).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
import 'package:flutter/material.dart';

import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/shared/design/chat_colors.dart';

class UserAvatar extends StatelessWidget {
  final String image;
  final double size;
  const UserAvatar({super.key, required this.image, this.size = 56});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: size,
      height: size,
      color: ChatColors.tonalButton,
      child: Icon(Icons.person, size: size * 0.6, color: ChatColors.hint),
    );
    return ClipOval(
      child: image.isEmpty
          ? placeholder
          : Image.network(
              ApiEndpoints.file(image),
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}
