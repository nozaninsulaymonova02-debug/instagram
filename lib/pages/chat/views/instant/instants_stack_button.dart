// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ТУГМАИ "АКСҲОИ ФАВРӢ" дар кунҷи рӯйхати чатҳо (мисли Instagram):
// 2–3 акси охирини дӯстон ҳамчун кортҳои каҷ, болои ҳамдигар (веер).
// Нодида — рақами сурх. Акс нест — кортҳои холӣ бо иконкаи камера.
// Пахш → саҳифаи "Аксҳои фаврӣ".
// ==========================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/views/instant/instant_camera_page.dart';
import 'package:team3/pages/chat/views/instant/instants_feed_page.dart';
import 'package:team3/pages/chat/views/instant/instants_pager_page.dart';
import 'package:team3/shared/i18n/app_language.dart';

class InstantsStackButton extends StatelessWidget {
  const InstantsStackButton({super.key});

  // Кортҳо: кунҷи гардиш (дараҷа) ва ҷойивазкунӣ, аз поён ба боло.
  static const _cards = [
    (-14.0, Offset(-10, 4)),
    (10.0, Offset(10, 2)),
    (0.0, Offset.zero),
  ];

  @override
  Widget build(BuildContext context) {
    final c = ChatController.instance;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final items = c.friendInstants.take(3).toList();
        final unseen = c.unseenInstants;
        // Акси навтарин — корти болоӣ (охирин дар Stack).
        final images = items.reversed.map((e) => e.message.file).toList();
        return Tooltip(
          message: tr('Instant photos', 'Моментальные фото'),
          child: GestureDetector(
            // Акси дӯстон ҳаст → рост ба дидан (swipe); нест → саҳифаи
            // "Аксҳои фаврӣ" (акси нав, архив).
            // Акс нест → рост камера (дар web — саҳифаи «Аксҳои фаврӣ»).
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => items.isNotEmpty
                    ? const InstantsPagerPage()
                    : instantCameraAvailable
                    ? const InstantCameraPage()
                    : const InstantsFeedPage(),
              ),
            ),
            child: SizedBox(
              width: 106,
              height: 120,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  for (var i = 0; i < 3; i++)
                    _card(
                      angle: _cards[i].$1,
                      offset: _cards[i].$2,
                      // Агар акс кам бошад — кортҳои поёнӣ холӣ.
                      file: i - (3 - images.length) >= 0
                          ? images[i - (3 - images.length)]
                          : null,
                      top: i == 2,
                    ),
                  if (unseen > 0)
                    Positioned(
                      top: 0,
                      right: 4,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 22),
                        height: 22,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: ChatColors.error,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: ChatColors.background,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          unseen > 99 ? '99+' : '$unseen',
                          style: const TextStyle(
                            color: ChatColors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ▶ Як корт: сурат (ё холӣ), кунҷҳои мудаввар, ҳошияи тира, соя.
  Widget _card({
    required double angle,
    required Offset offset,
    required String? file,
    required bool top,
  }) {
    return Transform.translate(
      offset: offset,
      child: Transform.rotate(
        angle: angle * math.pi / 180,
        child: Container(
          width: 72,
          height: 94,
          decoration: BoxDecoration(
            color: ChatColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ChatColors.background, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: ChatColors.splashBackground.withValues(alpha: 0.6),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: file != null
              ? Image.network(
                  ApiEndpoints.file(file),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                )
              : top
              ? const Icon(
                  Icons.photo_camera_outlined,
                  color: ChatColors.hint,
                  size: 30,
                )
              : null,
        ),
      ),
    );
  }
}
