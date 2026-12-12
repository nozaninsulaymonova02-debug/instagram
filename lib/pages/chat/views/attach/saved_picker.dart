// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ⊕ → САБТШУДАҲО: варақ бо постҳои сабтшуда (3 сутун). Пахш → ба чат.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// ⊕ → Сабтшудаҳо: постҳои сабтшуда (/UserProfile/get-post-favorites).
// Интихоб → пост ба чат мубодила мешавад.
import 'package:flutter/material.dart';

import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/services/chat_service.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/shared/i18n/app_language.dart';

// ▶ Варақро мекушояд; пости интихобшударо бармегардонад.
/// Пости сабтшударо интихоб мекунад ва [SharedRef] бармегардонад.
Future<SharedRef?> pickSavedPost(BuildContext context) =>
    showModalBottomSheet<SharedRef>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ChatColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) =>
          const FractionallySizedBox(heightFactor: 0.75, child: _SavedSheet()),
    );

class _SavedSheet extends StatefulWidget {
  const _SavedSheet();

  @override
  State<_SavedSheet> createState() => _SavedSheetState();
}

class _SavedSheetState extends State<_SavedSheet> {
  late final Future<List<Map<String, dynamic>>> _future = _load();

  // ▶ Постҳои сабтшуда аз backend.
  Future<List<Map<String, dynamic>>> _load() async {
    final res = await ChatService().getFavorites();
    if (!res.isSuccess) throw res.errorMessage;
    return (res.data ?? [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  // ▶ Номи сурати пост.
  static String _file(Map<String, dynamic> p) {
    final imgs = p['images'] ?? p['image'] ?? p['fileName'];
    if (imgs is List) return imgs.isEmpty ? '' : imgs.first.toString();
    return imgs?.toString() ?? '';
  }

  // ▶ ID-и пост.
  static int? _id(Map<String, dynamic> p) =>
      int.tryParse((p['postId'] ?? p['id'] ?? '').toString());

  // ▶ Видео (reels) аст?
  static bool _isVideo(String f) {
    final l = f.toLowerCase();
    return l.endsWith('.mp4') || l.endsWith('.mov') || l.endsWith('.webm');
  }

  // ▶ ТАРҲ: сарлавҳа + торчаи постҳо.
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 8),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: ChatColors.border,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            tr('Saved', 'Сохранённое'),
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Center(
                  child: Text(
                    '${snap.error}',
                    style: const TextStyle(color: ChatColors.error),
                  ),
                );
              }
              final posts = snap.data!.where((p) => _id(p) != null).toList();
              if (posts.isEmpty) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      tr(
                        "You haven't saved any posts yet.\nTap 🔖 in the feed.",
                        'Вы ещё ничего не сохранили.\nНажмите 🔖 в ленте.',
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: ChatColors.textSecondary),
                    ),
                  ),
                );
              }
              return GridView.builder(
                padding: const EdgeInsets.all(2),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 2,
                  crossAxisSpacing: 2,
                ),
                itemCount: posts.length,
                itemBuilder: (_, i) {
                  final p = posts[i];
                  final f = _file(p);
                  final video = _isVideo(f);
                  return InkWell(
                    onTap: () => Navigator.pop(
                      context,
                      SharedRef(
                        video ? SharedType.reel : SharedType.post,
                        _id(p)!,
                        p['userName']?.toString() ?? '',
                      ),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(color: ChatColors.tonalButton),
                        if (f.isNotEmpty && !video)
                          Image.network(
                            ApiEndpoints.file(f),
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.broken_image_outlined,
                              color: ChatColors.hint,
                            ),
                          ),
                        if (video)
                          const Center(
                            child: Icon(
                              Icons.movie_outlined,
                              color: ChatColors.textPrimary,
                              size: 36,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
