// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ИНТИХОБИ МУСИҚӢ барои заметка (♫).
// Боло: ҷустуҷӯ. Мобайн: сурудҳо (сурати албом | ном / иҷрокунанда | ▶ гӯш кардан).
// Пахш ба суруд → интихоб. Поён: "Худам менависам" (бе аудио), "Нест кардан".
// Сурудҳо аз iTunes (MusicService) — пешнамоиши 30 сония.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
import 'dart:async';

import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/services/music_service.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Аломати "нест кардани мусиқӣ".
const kRemoveMusic = MusicTrack(title: '');

// ▶ Варақаро мекушояд. Бармегардонад: суруд, kRemoveMusic — нест, null — бекор.
Future<MusicTrack?> pickMusic(BuildContext context, String? current) async {
  final r = await showModalBottomSheet<MusicTrack>(
    context: context,
    isScrollControlled: true,
    backgroundColor: ChatColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.85,
      child: _MusicSheet(current: current),
    ),
  );
  await NoteMusicPlayer.instance.stop();
  return r;
}

class _MusicSheet extends StatefulWidget {
  final String? current;
  const _MusicSheet({this.current});

  @override
  State<_MusicSheet> createState() => _MusicSheetState();
}

class _MusicSheetState extends State<_MusicSheet> {
  final _search = TextEditingController();
  final _player = NoteMusicPlayer.instance;
  Timer? _debounce;
  List<MusicTrack> _tracks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load('top hits'); // "Барои шумо"
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  // ▶ Сурудҳоро аз iTunes мегирад.
  Future<void> _load(String term) async {
    setState(() => _loading = true);
    final list = await MusicService.search(term);
    if (!mounted) return;
    setState(() {
      _tracks = list;
      _loading = false;
    });
  }

  // ▶ Ҷустуҷӯ бо таъхири 400мс.
  void _onSearch(String q) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => _load(q.trim().isEmpty ? 'top hits' : q),
    );
  }

  // ▶ "Худам менависам": номи суруд бе аудио.
  Future<void> _custom() async {
    final ctrl = TextEditingController(text: _search.text);
    final r = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ChatColors.surface,
        title: Text(tr('Your own song', 'Своя песня')),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 40,
          decoration: InputDecoration(
            hintText: tr('Song title — artist', 'Название песни — исполнитель'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('Cancel', 'Отмена')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text(tr('OK', 'ОК')),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (r != null && r.isNotEmpty && mounted) {
      Navigator.pop(context, MusicTrack(title: r));
    }
  }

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
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _search,
            onChanged: _onSearch,
            decoration: InputDecoration(
              hintText: tr('Search music', 'Поиск музыки'),
              prefixIcon: const Icon(Icons.search, color: ChatColors.hint),
              filled: true,
              fillColor: ChatColors.tonalButton,
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: ValueListenableBuilder<String?>(
            valueListenable: _player.playing,
            builder: (context, playing, _) => ListView(
              children: [
                if (_search.text.trim().isEmpty)
                  Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Text(
                      tr('For you', 'Для вас'),
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_tracks.isEmpty)
                  Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      tr(
                        'Nothing found (or no internet)',
                        'Ничего не найдено (или нет интернета)',
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: ChatColors.textSecondary),
                    ),
                  )
                else
                  for (final t in _tracks) _tile(t, playing),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: ChatColors.tonalButton,
                    child: Icon(
                      Icons.edit_outlined,
                      color: ChatColors.textPrimary,
                    ),
                  ),
                  title: Text(tr('Type it myself', 'Ввести вручную')),
                  subtitle: Text(
                    tr('Title only, no audio', 'Только название, без аудио'),
                    style: TextStyle(color: ChatColors.textSecondary),
                  ),
                  onTap: _custom,
                ),
                if (widget.current != null)
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: ChatColors.tonalButton,
                      child: Icon(
                        Icons.delete_outline,
                        color: ChatColors.error,
                      ),
                    ),
                    title: Text(
                      tr('Remove music', 'Удалить музыку'),
                      style: TextStyle(color: ChatColors.error),
                    ),
                    onTap: () => Navigator.pop(context, kRemoveMusic),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ▶ Як суруд: сурат | ном / иҷрокунанда | ▶/⏸ гӯш кардан.
  Widget _tile(MusicTrack t, String? playing) {
    final isPlaying = playing == t.previewUrl;
    final selected = t.label == widget.current;
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: t.artwork == null
            ? Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  gradient: ChatColors.brandGradient,
                ),
                child: const Icon(Icons.music_note, color: ChatColors.white),
              )
            : Image.network(t.artwork!, width: 48, height: 48),
      ),
      title: Text(
        t.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: selected ? ChatColors.primary : ChatColors.textPrimary,
        ),
      ),
      subtitle: Text(
        t.artist,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: ChatColors.textSecondary),
      ),
      trailing: IconButton(
        tooltip: isPlaying ? tr('Stop', 'Стоп') : tr('Play', 'Слушать'),
        icon: Icon(
          isPlaying ? Icons.pause_circle_filled : Icons.play_circle_outline,
          size: 32,
          color: ChatColors.textPrimary,
        ),
        onPressed: () => _player.toggle(t.previewUrl!),
      ),
      onTap: () => Navigator.pop(context, t),
    );
  }
}
