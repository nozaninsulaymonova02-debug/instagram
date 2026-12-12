// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ҚАТОРИ ЗАМЕТКАҲО дар болои рӯйхати чатҳо (аватари ман + ҳубобча).
// Пахш → саҳифаи заметка.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Сатри заметкаҳо дар болои рӯйхати чатҳо. Пахш → саҳифаи заметка.
// TODO(Rajabali): вақте саҳифаи профил тайёр шавад, пахш кардани аккаунти
// дигарон дар заметка бояд профили ӯро кушояд.
// Заметкаҳои дӯстон: ҳамчун паёми пинҳони «📝note:» ба чатҳо меоянд (API нест).
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/services/music_service.dart';
import 'package:team3/pages/chat/models/note_data.dart';
import 'package:team3/pages/chat/views/note_editor_page.dart';
import 'package:team3/pages/chat/widgets/user_avatar.dart';
import 'package:team3/shared/i18n/app_language.dart';

// ▶ ҚАТОРИ ЗАМЕТКАҲО.
class NotesRow extends StatelessWidget {
  const NotesRow({super.key});

  @override
  Widget build(BuildContext context) {
    // ListenableBuilder — пас аз сабт/нест кардани заметка фавран нав мешавад.
    return ListenableBuilder(
      listenable: ChatController.instance,
      builder: (context, _) => _row(context),
    );
  }

  Widget _row(BuildContext context) {
    final note = ChatController.instance.note;
    return SizedBox(
      height: 164,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          GestureDetector(
            onTap: () => openNoteEditor(context),
            child: SizedBox(
              width: 100,
              child: Column(
                children: [
                  SizedBox(
                    height: 116,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.topCenter,
                      children: [
                        const Positioned(
                          top: 40,
                          child: UserAvatar(image: '', size: 74),
                        ),
                        // ▶ Пахш ба ҳубобча → мусиқии заметка (агар бошад).
                        GestureDetector(
                          onTap: note?.musicUrl == null
                              ? null
                              : () => NoteMusicPlayer.instance.toggle(
                                  note!.musicUrl!,
                                ),
                          child: _Bubble(note: note),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    note == null
                        ? tr('Your note', 'Ваша заметка')
                        : tr('You', 'Вы'),
                    style: const TextStyle(
                      color: ChatColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  if (note != null)
                    Text(
                      _left(note),
                      style: const TextStyle(
                        color: ChatColors.hint,
                        fontSize: 10.5,
                      ),
                    ),
                ],
              ),
            ),
          ),
          // ▶ ЗАМЕТКАҲОИ ДӮСТОН (аз чатҳо, «📝note:»). Пахш → мусиқии заметка.
          for (final f in ChatController.instance.liveFriendNotes)
            GestureDetector(
              onTap: f.note.musicUrl == null
                  ? null
                  : () => NoteMusicPlayer.instance.toggle(f.note.musicUrl!),
              child: SizedBox(
                width: 100,
                child: Column(
                  children: [
                    SizedBox(
                      height: 116,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.topCenter,
                        children: [
                          Positioned(
                            top: 40,
                            child: UserAvatar(
                              image: f.chat.other.image,
                              size: 74,
                            ),
                          ),
                          _Bubble(note: f.note),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ChatController.instance.nameFor(f.chat),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ChatColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ▶ Чанд соат монд ("N с монд").
  String _left(NoteData n) {
    final left = n.createdAt.add(NoteData.lifetime).difference(DateTime.now());
    return left.inHours >= 1
        ? tr('${left.inHours}h left', 'осталось ${left.inHours} ч')
        : tr('${left.inMinutes}m left', 'осталось ${left.inMinutes} мин');
  }
}

// ▶ Ҳубобчаи заметка болои аватар.
class _Bubble extends StatelessWidget {
  final NoteData? note;
  const _Bubble({required this.note});

  @override
  Widget build(BuildContext context) {
    final n = note;
    const dark = ChatColors.noteDark;
    return Container(
      constraints: const BoxConstraints(maxWidth: 100, minWidth: 64),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: n?.color ?? ChatColors.tonalButton,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: ChatColors.black26,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: n == null
          ? Text(
              tr('What\'s new?', 'Что нового?'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, color: ChatColors.textSecondary),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (n.music != null)
                  ValueListenableBuilder<String?>(
                    valueListenable: NoteMusicPlayer.instance.playing,
                    builder: (_, playing, _) => Text(
                      '${playing != null && playing == n.musicUrl ? '⏸' : '♫'} ${n.music}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9.5,
                        color: dark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (n.place != null)
                  Text(
                    '📍 ${n.place}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 9.5, color: dark),
                  ),
                if ('${n.sticker ?? ''} ${n.text}'.trim().isNotEmpty)
                  Text(
                    '${n.sticker ?? ''} ${n.text}'.trim(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.2,
                      color: dark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
    );
  }
}
