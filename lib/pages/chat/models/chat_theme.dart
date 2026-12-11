// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: МАВЗӮИ ЧАТ (ранги ҳубобҳои ман). Танҳо рангҳои ChatColors.
// Мавзӯъ ба backend ҳамчун паёми "🎨theme:<ном>" фиристода мешавад,
// бинобар ин ҳар ду тараф як мавзӯъро мебинанд.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';

// ▶ МАВЗӮЪҲО: ном (барои нишон додан) + ранг ё градиент.
enum ChatTheme {
  classic('Классикӣ', ChatColors.primary),
  instagram('Instagram', null),
  sky('Осмонӣ', ChatColors.link),
  mint('Сабз', ChatColors.success),
  love('Ишқ', ChatColors.error),
  mono('Ором', ChatColors.tonalButton);

  final String label;
  final Color? color; // null → градиенти бренд
  const ChatTheme(this.label, this.color);

  // ▶ Ороиши ҳубоби ман (ранг ё градиент).
  BoxDecoration bubble(BorderRadius radius) => BoxDecoration(
    color: color,
    gradient: color == null ? ChatColors.brandGradient : null,
    borderRadius: radius,
  );

  // ▶ Ранги асосӣ (тугмаҳо, иконкаҳо).
  Color get accent => color ?? ChatColors.brandGradient.colors.first;

  static ChatTheme byName(String? name) => ChatTheme.values.firstWhere(
    (t) => t.name == name,
    orElse: () => ChatTheme.classic,
  );
}

// ▶ ФОНИ ЧАТ (заминаи паёмҳо). Алоҳида аз мавзӯъ; танҳо аз рангҳои ChatColors.
// Ба backend ҳамчун паёми "🖼bg:<ном>" — ҳар ду тараф як фонро мебинанд.
enum ChatBackground {
  classic('Классикӣ'),
  dark('Торик'),
  instagram('Instagram'),
  ocean('Уқёнус'),
  forest('Ҷангал'),
  sunset('Ғуруб');

  final String label;
  const ChatBackground(this.label);

  // Ранги AppColors-ро бо заминаи асосӣ омехта мекунад (хира).
  static Color _tint(Color c, double a) =>
      Color.alphaBlend(c.withValues(alpha: a), ChatColors.background);

  static LinearGradient _grad(List<Color> colors) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: colors,
  );

  // ▶ Ороиши заминаи чат.
  BoxDecoration get decoration => switch (this) {
    classic => const BoxDecoration(color: ChatColors.background),
    dark => const BoxDecoration(color: ChatColors.splashBackground),
    instagram => BoxDecoration(
      gradient: _grad([
        for (final c in ChatColors.brandGradient.colors) _tint(c, 0.22),
      ]),
    ),
    ocean => BoxDecoration(
      gradient: _grad([
        _tint(ChatColors.primary, 0.25),
        ChatColors.background,
        _tint(ChatColors.link, 0.18),
      ]),
    ),
    forest => BoxDecoration(
      gradient: _grad([
        _tint(ChatColors.success, 0.22),
        ChatColors.background,
        _tint(ChatColors.success, 0.10),
      ]),
    ),
    sunset => BoxDecoration(
      gradient: _grad([
        _tint(ChatColors.error, 0.22),
        ChatColors.background,
        _tint(ChatColors.brandGradient.colors.last, 0.20),
      ]),
    ),
  };

  static ChatBackground byName(String? name) => ChatBackground.values
      .firstWhere((b) => b.name == name, orElse: () => ChatBackground.classic);
}
