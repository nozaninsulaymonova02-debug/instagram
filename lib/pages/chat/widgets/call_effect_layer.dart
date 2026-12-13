// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ЭФФЕКТ БОЛОИ ВИДЕО дар занг.
//  CallEffectLayer — видеоро бо филтри ранг мепӯшонад ва эмодзиҳоро мерезонад.
//  showCallEffectsSheet — варақи интихоби эффект (доираҳо мисли Instagram).
// ==========================================================
import 'dart:math';
import 'package:team3/shared/i18n/app_language.dart';

import 'package:flutter/material.dart';

import 'package:team3/pages/chat/models/call_effect.dart';
import 'package:team3/shared/design/chat_colors.dart';

// ▶ Видео + филтр + эмодзиҳои резанда.
class CallEffectLayer extends StatelessWidget {
  final CallEffect effect;
  final Widget child;

  /// Андозаи эмодзи (дар PiP хурдтар).
  final double emojiSize;

  const CallEffectLayer({
    super.key,
    required this.effect,
    required this.child,
    this.emojiSize = 30,
  });

  @override
  Widget build(BuildContext context) {
    final m = effect.matrix;
    return Stack(
      fit: StackFit.expand,
      children: [
        m == null
            ? child
            : ColorFiltered(colorFilter: ColorFilter.matrix(m), child: child),
        if (effect.rain.isNotEmpty)
          IgnorePointer(
            child: _EmojiRain(
              key: ValueKey(effect),
              emojis: effect.rain,
              size: emojiSize,
            ),
          ),
      ],
    );
  }
}

// ▶ Эмодзиҳо аз боло ба поён бо лаппиш мерезанд (давра 6 сония).
class _EmojiRain extends StatefulWidget {
  final List<String> emojis;
  final double size;
  const _EmojiRain({super.key, required this.emojis, required this.size});

  @override
  State<_EmojiRain> createState() => _EmojiRainState();
}

class _EmojiRainState extends State<_EmojiRain>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  // Ҳар зарра: x (0..1), оғоз (0..1), суръат, андоза, эмодзи.
  late final List<
    ({double x, double start, double speed, double scale, String e})
  >
  _drops = () {
    final r = Random(widget.emojis.join().hashCode);
    return List.generate(16, (i) {
      return (
        x: r.nextDouble(),
        start: r.nextDouble(),
        speed: 0.7 + r.nextDouble() * 0.6,
        scale: 0.7 + r.nextDouble() * 0.6,
        e: widget.emojis[i % widget.emojis.length],
      );
    });
  }();

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => AnimatedBuilder(
        animation: _t,
        builder: (_, _) => Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            for (final d in _drops)
              () {
                final p = (_t.value * d.speed + d.start) % 1.0;
                final s = widget.size * d.scale;
                final sway = sin((p + d.x) * pi * 4) * s * 0.6;
                return Positioned(
                  left: d.x * (box.maxWidth - s) + sway,
                  top: -s + p * (box.maxHeight + s),
                  child: Opacity(
                    opacity: p > 0.85 ? (1 - p) / 0.15 : 1,
                    child: Text(d.e, style: TextStyle(fontSize: s)),
                  ),
                );
              }(),
          ],
        ),
      ),
    );
  }
}

// ▶ ВАРАҚИ ЭФФЕКТҲО: «Фон» (агар дастгирӣ шавад) + эффектҳо; пахш → фавран.
Future<void> showCallEffectsSheet(
  BuildContext context, {
  required CallEffect current,
  required ValueChanged<CallEffect> onPick,
  CallBackground? background,
  Future<bool> Function(CallBackground)? onBackground,
}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: ChatColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) {
      var selected = current;
      var bg = background;
      return StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 14, 0, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tr('Effects', 'Эффекты'),
                  style: TextStyle(
                    color: ChatColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tr('They can see your effect too', 'Собеседник тоже видит ваш эффект'),
                  style: TextStyle(
                    color: ChatColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                if (bg != null && onBackground != null) ...[
                  _sectionTitle(tr('Background', 'Фон')),
                  _circleRow([
                    for (final b in CallBackground.values)
                      _circle(
                        icon: b.icon,
                        label: b.title,
                        active: b == bg,
                        onTap: () async {
                          if (await onBackground(b)) setSheet(() => bg = b);
                        },
                      ),
                  ]),
                  _sectionTitle(tr('Effect', 'Эффект')),
                ] else
                  const SizedBox(height: 14),
                _circleRow([
                  for (final fx in CallEffect.values)
                    _circle(
                      icon: fx.icon,
                      label: fx.title,
                      active: fx == selected,
                      onTap: () {
                        setSheet(() => selected = fx);
                        onPick(fx);
                      },
                    ),
                ]),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Widget _sectionTitle(String text) => Padding(
  padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
  child: Align(
    alignment: Alignment.centerLeft,
    child: Text(
      text,
      style: TextStyle(
        color: ChatColors.textPrimary,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
);

Widget _circleRow(List<Widget> children) => SizedBox(
  height: 92,
  child: ListView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    children: children,
  ),
);

Widget _circle({
  required String icon,
  required String label,
  required bool active,
  required VoidCallback onTap,
}) => GestureDetector(
  onTap: onTap,
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: Column(
      children: [
        Container(
          width: 62,
          height: 62,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: ChatColors.tonalButton,
            shape: BoxShape.circle,
            border: Border.all(
              color: active ? ChatColors.white : ChatColors.transparent,
              width: 3,
            ),
          ),
          child: Text(icon, style: const TextStyle(fontSize: 26)),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            color: active ? ChatColors.textPrimary : ChatColors.textSecondary,
            fontSize: 11,
          ),
        ),
      ],
    ),
  ),
);
