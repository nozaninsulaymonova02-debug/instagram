// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ДИДАНИ АКСҲОИ ФАВРИИ ДӮСТОН паи ҳам (swipe чап/рост), мисли Instagram.
// Аз аввалин акси нодида сар мешавад; ҳар акси кушода — "дидашуда".
// Ҳар саҳифа — InstantViewerPage (реаксия, ҷавоб, ⊞ архив, 📷 акси нав).
// Пахш ба акс → навбатӣ; пас аз охирин (пахш ё swipe) → бозгашт ба чат.
// ==========================================================
import 'package:flutter/material.dart';

import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/views/instant/instant_camera_page.dart';
import 'package:team3/pages/chat/views/instant/instant_viewer_page.dart';

class InstantsPagerPage extends StatefulWidget {
  const InstantsPagerPage({super.key});

  @override
  State<InstantsPagerPage> createState() => _InstantsPagerPageState();
}

class _InstantsPagerPageState extends State<InstantsPagerPage> {
  final _c = ChatController.instance;
  // Рӯйхат як бор гирифта мешавад, то ҳангоми навсозӣ саҳифаҳо ҷаҳида наравад.
  late final List<({ChatMessage message, ChatItem chat})> _items =
      _c.friendInstants;
  late final PageController _page;

  @override
  void initState() {
    super.initState();
    final first = _items.indexWhere(
      (e) => !_c.isInstantViewed(e.message.messageId),
    );
    final start = first < 0 ? 0 : first;
    _page = PageController(initialPage: start);
    if (_items.isNotEmpty) {
      _c.markInstantViewed(_items[start].message.messageId);
    }
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  bool _closing = false;

  // ▶ БОЗГАШТ БА ЧАТ (як бор, то ду бор pop нашавад).
  void _close() {
    if (_closing || !mounted) return;
    _closing = true;
    Navigator.of(context).pop();
  }

  // ▶ АКСИ НАВБАТӢ: агар охирин бошад → бозгашт ба чат.
  void _next(int i) {
    if (i >= _items.length - 1) {
      _close();
    } else {
      _page.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Swipe аз охирин акс ба чап → бозгашт ба чат (мисли Instagram).
    return NotificationListener<OverscrollNotification>(
      onNotification: (n) {
        final atEnd =
            _page.hasClients && (_page.page ?? 0).round() == _items.length - 1;
        if (atEnd && n.overscroll > 8) _close();
        return false;
      },
      child: PageView.builder(
        controller: _page,
        itemCount: _items.length,
        onPageChanged: (i) => _c.markInstantViewed(_items[i].message.messageId),
        itemBuilder: (_, i) => InstantViewerPage(
          key: ValueKey(_items[i].message.messageId),
          message: _items[i].message,
          chat: _items[i].chat,
          mine: false,
          onNext: () => _next(i),
          onNewPhoto: instantCameraAvailable
              ? () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const InstantCameraPage()),
                )
              : null,
        ),
      ),
    );
  }
}
