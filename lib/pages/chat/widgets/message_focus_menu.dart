// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: МЕНЮИ ПАЁМ мисли Instagram — як зарба (ё пахши дароз) ба паём:
//   боло — сатри emoji (❤️ 😂 😮 😢 😡 👍 +), поён — амалҳо
//   (Ҷавоб, Фиристодан, Нусха, Pin, Бекор кардани фиристодан).
// ==========================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:team3/pages/chat/widgets/emoji_picker.dart';
import 'package:team3/shared/design/chat_colors.dart';

/// Як сатри меню: (натиҷа, матн, икона, ранг).
typedef FocusMenuItem = (Object value, String text, IconData icon, Color color);

/// Менюро дар назди [anchor] (ҷойи паём дар экран) мекушояд.
/// Натиҷа: `String` — emoji, ё яке аз `value`-ҳои [items], ё `null`.
Future<Object?> showMessageFocusMenu(
  BuildContext context, {
  required Rect anchor,
  required bool mine,
  required List<FocusMenuItem> items,
  String? current,
}) {
  return showGeneralDialog<Object>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'message-menu',
    barrierColor: ChatColors.black54,
    transitionDuration: const Duration(milliseconds: 140),
    transitionBuilder: (_, a, _, child) => FadeTransition(
      opacity: a,
      child: ScaleTransition(
        scale: Tween(begin: 0.96, end: 1.0).animate(a),
        child: child,
      ),
    ),
    pageBuilder: (ctx, _, _) =>
        _FocusMenu(anchor: anchor, mine: mine, items: items, current: current),
  );
}

class _FocusMenu extends StatelessWidget {
  const _FocusMenu({
    required this.anchor,
    required this.mine,
    required this.items,
    this.current,
  });

  final Rect anchor;
  final bool mine;
  final List<FocusMenuItem> items;
  final String? current;

  static const double _barHeight = 52;
  static const double _rowHeight = 46;
  static const double _menuWidth = 230;
  static const double _gap = 8;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screen = media.size;
    final top = media.padding.top + _gap;
    final bottom = screen.height - media.padding.bottom - _gap;
    final menuHeight = items.length * _rowHeight;

    // Сатри emoji — болои паём; ҷой набошад — поёнтар, вале дар экран.
    final barTop = math.max(top, anchor.top - _barHeight - _gap);
    // Меню — зери паём; ҷой набошад — болотар, то пурра намоён бошад.
    final menuTop = math.max(
      barTop + _barHeight + _gap,
      math.min(anchor.bottom + _gap, bottom - menuHeight),
    );

    // Паёми ман — аз рост, паёми дигарон — аз чап (мисли Instagram).
    double? left(double width) =>
        mine ? null : anchor.left.clamp(_gap, screen.width - width - _gap);
    double? right(double width) => mine
        ? (screen.width - anchor.right).clamp(_gap, screen.width - width - _gap)
        : null;

    const barWidth = 7 * 44.0 + 12;
    return Stack(
      children: [
        Positioned(
          top: barTop,
          left: left(barWidth),
          right: right(barWidth),
          child: _emojiBar(context),
        ),
        Positioned(
          top: menuTop,
          left: left(_menuWidth),
          right: right(_menuWidth),
          width: _menuWidth,
          child: _menu(context),
        ),
      ],
    );
  }

  Widget _emojiBar(BuildContext context) => Material(
    color: ChatColors.surface,
    elevation: 6,
    borderRadius: BorderRadius.circular(_barHeight / 2),
    child: SizedBox(
      height: _barHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final e in kQuickReactions)
              InkResponse(
                radius: 22,
                onTap: () => Navigator.pop(context, e),
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: current == e ? ChatColors.tonalButton : null,
                    shape: BoxShape.circle,
                  ),
                  child: Text(e, style: const TextStyle(fontSize: 26)),
                ),
              ),
            InkResponse(
              radius: 22,
              onTap: () async {
                final e = await pickEmoji(context);
                if (e != null && context.mounted) Navigator.pop(context, e);
              },
              child: Container(
                width: 36,
                height: 36,
                margin: const EdgeInsets.only(left: 4),
                decoration: const BoxDecoration(
                  color: ChatColors.tonalButton,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add,
                  size: 22,
                  color: ChatColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _menu(BuildContext context) => Material(
    color: ChatColors.surface,
    elevation: 6,
    borderRadius: BorderRadius.circular(14),
    clipBehavior: Clip.antiAlias,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const Divider(height: 0.5, color: ChatColors.divider),
          InkWell(
            onTap: () => Navigator.pop(context, items[i].$1),
            child: SizedBox(
              height: _rowHeight - 0.5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        items[i].$2,
                        style: TextStyle(color: items[i].$4, fontSize: 15),
                      ),
                    ),
                    Icon(items[i].$3, size: 20, color: items[i].$4),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
