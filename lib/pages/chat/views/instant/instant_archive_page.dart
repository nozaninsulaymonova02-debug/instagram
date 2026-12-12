// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: "АКСҲОИ ФАВРИИ ШУМО" (⊞ дар боло-рост) — архиви аксҳои худам.
// Бахшҳо: "Охирин 24 соат" (дастрас барои дидан) → "Дар ҳамин ҳафта" → "Пештар".
// Ҳар акс — корти мудаввар бо реаксияҳои дӯстон (❤️ 2). Пахш → калон.
// Архив дар дастгоҳ нигоҳ дошта мешавад (ҷудо барои ҳар аккаунт).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
import 'package:flutter/material.dart';

import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/views/instant/instant_archive_viewer.dart';
import 'package:team3/shared/i18n/app_language.dart';

// ▶ САҲИФАИ АРХИВ.
class InstantArchivePage extends StatefulWidget {
  const InstantArchivePage({super.key});

  @override
  State<InstantArchivePage> createState() => _InstantArchivePageState();
}

class _InstantArchivePageState extends State<InstantArchivePage> {
  final _c = ChatController.instance;
  List<Map<String, dynamic>>? _items;

  @override
  void initState() {
    super.initState();
    _c.instantHistory().then((v) {
      if (mounted) setState(() => _items = v);
    });
    // Реаксияҳои навтарин (аз чатҳо).
    _c.refresh();
  }

  static DateTime _date(Map<String, dynamic> it) =>
      DateTime.tryParse(it['date']?.toString() ?? '') ?? DateTime.now();

  @override
  Widget build(BuildContext context) {
    final items = [...?_items]..sort((a, b) => _date(b).compareTo(_date(a)));
    final now = DateTime.now();
    final day = items
        .where((i) => now.difference(_date(i)) < ChatMessage.instantLifetime)
        .toList();
    final week = items
        .where(
          (i) =>
              now.difference(_date(i)) >= ChatMessage.instantLifetime &&
              now.difference(_date(i)).inDays < 7,
        )
        .toList();
    final older = items
        .where((i) => now.difference(_date(i)).inDays >= 7)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr('Your instant photos', 'Ваши моментальные фото'),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: _items == null
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
          ? Center(
              child: Text(
                tr('No instant photos yet', 'Моментальных фото пока нет'),
                style: TextStyle(color: ChatColors.textSecondary),
              ),
            )
          : ListenableBuilder(
              listenable: _c,
              builder: (context, _) => CustomScrollView(
                slivers: [
                  const SliverToBoxAdapter(child: _Info()),
                  ..._section(
                    tr('Last 24 hours', 'Последние 24 часа'),
                    tr('Available to view', 'Доступно для просмотра'),
                    day,
                    items,
                  ),
                  ..._section(
                    tr('This week', 'На этой неделе'),
                    null,
                    week,
                    items,
                  ),
                  ..._section(tr('Earlier', 'Ранее'), null, older, items),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              ),
            ),
    );
  }

  // ▶ Бахш: сарлавҳа + шабакаи аксҳо.
  List<Widget> _section(
    String title,
    String? subtitle,
    List<Map<String, dynamic>> list,
    List<Map<String, dynamic>> all,
  ) {
    if (list.isEmpty) return const [];
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: ChatColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
            ],
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 160,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.78,
          ),
          itemCount: list.length,
          itemBuilder: (_, i) => _Tile(
            item: list[i],
            reactions: _c.myInstantReactions(list[i]['file']?.toString()),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => InstantArchiveViewer(
                  items: all,
                  index: all.indexOf(list[i]),
                ),
              ),
            ),
          ),
        ),
      ),
    ];
  }
}

// ▶ Матни болоӣ: архив дар дастгоҳ аст.
class _Info extends StatelessWidget {
  const _Info();

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: ChatColors.surface,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Icon(Icons.burst_mode_outlined, color: ChatColors.link, size: 32),
        SizedBox(width: 12),
        Expanded(
          child: Text(
            tr(
              'All your instant photos are kept here. Friends can always see them.',
              'Все ваши моментальные фото хранятся здесь. Друзья всегда могут их увидеть.',
            ),
            style: TextStyle(color: ChatColors.textSecondary, fontSize: 13),
          ),
        ),
      ],
    ),
  );
}

// ▶ Як акс: корти мудаввар + реаксияҳо (❤️ 2) дар боло-рост.
class _Tile extends StatelessWidget {
  final Map<String, dynamic> item;
  final Map<String, int> reactions;
  final VoidCallback onTap;
  const _Tile({
    required this.item,
    required this.reactions,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final caption = item['caption']?.toString() ?? '';
    // Реаксияи бештар — аввал.
    final top = reactions.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              ApiEndpoints.file(item['file']?.toString()),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: ChatColors.surface,
                child: const Icon(Icons.broken_image, color: ChatColors.hint),
              ),
            ),
            if (caption.isNotEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    caption.toUpperCase(),
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    style: TextStyle(
                      color: ChatColors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      shadows: [
                        Shadow(
                          blurRadius: 6,
                          color: ChatColors.splashBackground,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (top.isNotEmpty)
              Positioned(
                top: 8,
                right: 10,
                child: Text(
                  '${top.first.key} ${reactions.values.fold(0, (a, b) => a + b)}',
                  style: TextStyle(
                    color: ChatColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    shadows: [
                      Shadow(blurRadius: 6, color: ChatColors.splashBackground),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
