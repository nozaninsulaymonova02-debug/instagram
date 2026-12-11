// Соҳиб: Nozanin (Team Lead). Ҳамаи команда истифода мебарад, вале танҳо Team Lead тағйир медиҳад.
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';

void showSnack(BuildContext context, String msg, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? ChatColors.error : ChatColors.success,
      ),
    );
}
