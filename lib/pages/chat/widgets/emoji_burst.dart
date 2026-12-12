// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: «ТАРКИШИ ЭМОДЗИ» мисли Instagram — вақте реаксия мегузорӣ,
// эмодзи дар мобайн калон мешавад ва ~16 нусхааш аз поён ба боло парида,
// лаппида, хира мешаванд (1.8 сония). Болои экран, пахшро намегирад.
// ==========================================================
import 'dart:math';

import 'package:flutter/material.dart';

class EmojiBurst extends StatefulWidget {
  final String emoji;
  final VoidCallback? onDone;
  const EmojiBurst({super.key, required this.emoji, this.onDone});

  @override
  State<EmojiBurst> createState() => _EmojiBurstState();
}

class _EmojiBurstState extends State<EmojiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..forward().whenComplete(() => widget.onDone?.call());

  // Ҳар зарра: x-и оғоз/охир (−1..1), таъхир, андоза, баландии парвоз, гардиш.
  late final _parts = () {
    final r = Random();
    return List.generate(16, (_) {
      return (
        x0: (r.nextDouble() - 0.5) * 0.5,
        x1: (r.nextDouble() - 0.5) * 1.8,
        delay: r.nextDouble() * 0.35,
        size: 26 + r.nextDouble() * 30,
        rise: 0.55 + r.nextDouble() * 0.4,
        spin: (r.nextDouble() - 0.5) * 0.8,
        wob: r.nextDouble() * pi * 2,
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
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) => AnimatedBuilder(
          animation: _t,
          builder: (_, _) {
            final t = _t.value;
            final w = box.maxWidth, h = box.maxHeight;
            // Эмодзии калон дар мобайн: 0 → 1.5 → 1.2, баъд хира.
            final pop = t < 0.25
                ? Curves.easeOutBack.transform(t / 0.25) * 1.5
                : 1.5 - 0.3 * ((t - 0.25) / 0.75);
            final popOpacity = t < 0.6 ? 1.0 : (1 - (t - 0.6) / 0.4);
            return Stack(
              children: [
                for (final p in _parts)
                  () {
                    final k = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
                    if (k <= 0) return const SizedBox.shrink();
                    final e = Curves.easeOutCubic.transform(k);
                    final x =
                        p.x0 + (p.x1 - p.x0) * e + sin(k * 6 + p.wob) * 0.05;
                    final y = 0.85 - p.rise * e; // 0 — боло, 1 — поён
                    final scale = k < 0.15 ? k / 0.15 : 1.0;
                    final opacity = k > 0.6 ? (1 - (k - 0.6) / 0.4) : 1.0;
                    return Positioned(
                      left: (x + 1) / 2 * w - p.size / 2,
                      top: y * h - p.size / 2,
                      child: Opacity(
                        opacity: opacity.clamp(0.0, 1.0),
                        child: Transform.rotate(
                          angle: p.spin * k * pi,
                          child: Transform.scale(
                            scale: scale,
                            child: Text(
                              widget.emoji,
                              style: TextStyle(fontSize: p.size),
                            ),
                          ),
                        ),
                      ),
                    );
                  }(),
                Center(
                  child: Opacity(
                    opacity: popOpacity.clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: pop,
                      child: Text(
                        widget.emoji,
                        style: const TextStyle(fontSize: 90),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
