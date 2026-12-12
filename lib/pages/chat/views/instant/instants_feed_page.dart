// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: "АКСҲОИ ФАВРӢ" — ЯК ҶОЙ барои ҳамаи аксҳои фаврии дӯстон (24 соат).
// Аксҳо дар чатҳо нишон дода намешаванд; ҳама ба ин саҳифа меоянд ва
// дӯстон аз ҳамин ҷо тамошо мекунанд. Нодида — ҳалқаи ранга.
// Боло: ⊞ — таърихи аксҳои ман. Поён (телефон): 📷 — акси нав.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/widgets/time_ago.dart';
import 'package:team3/pages/chat/widgets/user_avatar.dart';
import 'package:team3/pages/chat/views/instant/instant_archive_page.dart';
import 'package:team3/pages/chat/views/instant/instant_camera_page.dart';
import 'package:team3/pages/chat/views/instant/instant_viewer_page.dart';
import 'package:team3/shared/i18n/app_language.dart';

class InstantsFeedPage extends StatefulWidget {
  const InstantsFeedPage({super.key});

  @override
  State<InstantsFeedPage> createState() => _InstantsFeedPageState();
}

class _InstantsFeedPageState extends State<InstantsFeedPage> {
  final _c = ChatController.instance;

  // Камераи фаврӣ танҳо дар телефон.
  bool get _phone =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    _c.ensureAccount();
    _c.startPolling();
  }

  @override
  void dispose() {
    _c.stopPolling();
    super.dispose();
  }

  // ▶ Пахш ба акс → дидашуда + саҳифаи дидан (ҷавоб/реаксия тавассути чат).
  Future<void> _open(int index) async {
    final items = _c.friendInstants;
    if (index >= items.length) return;
    final e = items[index];
    await _c.markInstantViewed(e.message.messageId);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            InstantViewerPage(message: e.message, chat: e.chat, mine: false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr('Instant photos', 'Моментальные фото'),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: tr('My photos', 'Мои фото'),
            icon: const Icon(Icons.grid_view_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const InstantArchivePage()),
            ),
          ),
        ],
      ),
      floatingActionButton: _phone
          ? FloatingActionButton.extended(
              backgroundColor: ChatColors.primary,
              foregroundColor: ChatColors.white,
              icon: const Icon(Icons.photo_camera),
              label: Text(tr('New photo', 'Новое фото')),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const InstantCameraPage()),
              ),
            )
          : null,
      body: ListenableBuilder(
        listenable: _c,
        builder: (context, _) {
          final items = _c.friendInstants;
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.burst_mode_outlined,
                      size: 64,
                      color: ChatColors.hint,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tr('No instant photos yet', 'Моментальных фото пока нет'),
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _phone
                          ? tr(
                              "Your friends' photos stay here.\nTake your own with «New photo».",
                              'Фото друзей остаются здесь.\nСделайте своё кнопкой «Новое фото».',
                            )
                          : tr(
                              'Your friends\' photos stay here.',
                              'Фото друзей остаются здесь.',
                            ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: ChatColors.textSecondary),
                    ),
                  ],
                ),
              ),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 180,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.66,
            ),
            itemCount: items.length,
            itemBuilder: (_, i) => _tile(i, items[i].message.messageId),
          );
        },
      ),
    );
  }

  // ▶ Як акс: сурат + аватар/ном + вақт; нодида — ҳошияи ранга.
  Widget _tile(int i, int messageId) {
    final e = _c.friendInstants[i];
    final m = e.message;
    final seen = _c.isInstantViewed(messageId);
    return GestureDetector(
      onTap: () => _open(i),
      child: Container(
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: seen ? null : ChatColors.brandGradient,
          color: seen ? ChatColors.border : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                ApiEndpoints.file(m.file),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: ChatColors.surface,
                  child: const Icon(Icons.broken_image, color: ChatColors.hint),
                ),
              ),
              // Хираи поён барои матн.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        ChatColors.transparent,
                        ChatColors.splashBackground.withValues(alpha: 0.85),
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      ClipOval(
                        child: UserAvatar(image: e.chat.other.image, size: 24),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _c.nameFor(e.chat),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: ChatColors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              timeAgo(m.date),
                              style: const TextStyle(
                                color: ChatColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
