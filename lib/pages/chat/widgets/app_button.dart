// Соҳиб: Nozanin (Team Lead). Ҳамаи команда истифода мебарад, вале танҳо Team Lead тағйир медиҳад.
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';

enum AppButtonStyle { filled, outlined, tonal }

/// Тугмаи мудаввар (pill): кабуд, ҳошиядор ё хокистарӣ.
class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool loading;
  final AppButtonStyle style;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.loading = false,
    this.style = AppButtonStyle.filled,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;

    final (Color bg, Color fg, BorderSide side) = switch (style) {
      AppButtonStyle.filled => (
        enabled ? ChatColors.primary : ChatColors.primaryDisabled,
        enabled ? ChatColors.white : ChatColors.white54,
        BorderSide.none,
      ),
      AppButtonStyle.outlined => (
        ChatColors.transparent,
        ChatColors.link,
        const BorderSide(color: ChatColors.primary),
      ),
      AppButtonStyle.tonal => (
        ChatColors.tonalButton,
        ChatColors.textSecondary,
        BorderSide.none,
      ),
    };

    return SizedBox(
      height: 46,
      child: TextButton(
        onPressed: enabled ? onPressed : null,
        style: TextButton.styleFrom(
          backgroundColor: bg,
          disabledBackgroundColor: bg,
          foregroundColor: fg,
          disabledForegroundColor: fg,
          shape: StadiumBorder(side: side),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: ChatColors.white,
                ),
              )
            : Text(text),
      ),
    );
  }
}
