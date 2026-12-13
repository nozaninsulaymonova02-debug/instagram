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
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/widgets/snack.dart';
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
    ChatController.instance.loadMyImage(); // як бор барои ҳар аккаунт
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
                        Positioned(
                          top: 40,
                          child: UserAvatar(
                            image: ChatController.instance.myImage,
                            size: 74,
                          ),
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
                    style: TextStyle(
                      color: ChatColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  if (note != null)
                    Text(
                      _left(note),
                      style: TextStyle(color: ChatColors.hint, fontSize: 10.5),
                    ),
                ],
              ),
            ),
          ),
          // ▶ ЗАМЕТКАҲОИ ДӮСТОН (аз чатҳо, «📝note:»). Пахш → мусиқии заметка.
          for (final f in ChatController.instance.liveFriendNotes)
            GestureDetector(
              // Мисли Instagram: заметкаи калон + реаксия + «Ҷавоб».
              onTap: () => _openFriendNote(context, f.note, f.chat),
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
                      style: TextStyle(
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

  // ▶ ЗАМЕТКАИ ДӮСТ (мисли Instagram): аватар + ҳубобчаи калон, ном, вақт,
  //   ♫ мусиқӣ; поён: ❤️😂😮😢🔥👏 ва «Ҷавоб ба заметка…» → ба чат.
  Future<void> _openFriendNote(
    BuildContext context,
    NoteData n,
    ChatItem chat,
  ) {
    final c = ChatController.instance;
    final input = TextEditingController();
    Future<void> send(BuildContext ctx, String text) async {
      final ok = await c.replyToNote(chat, n, text);
      if (!ctx.mounted) return;
      Navigator.pop(ctx);
      showSnack(
        ctx,
        ok
            ? tr('Sent to ${c.nameFor(chat)}', 'Отправлено: ${c.nameFor(chat)}')
            : tr('Not sent', 'Не отправлено'),
        error: !ok,
      );
    }

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: ChatColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ChatColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                // Аватари калон ва ҳубобча болояш.
                SizedBox(
                  height: 190,
                  width: 220,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      Positioned(
                        top: 70,
                        child: UserAvatar(image: chat.other.image, size: 120),
                      ),
                      Transform.scale(
                        scale: 1.5,
                        alignment: Alignment.topCenter,
                        child: GestureDetector(
                          onTap: n.musicUrl == null
                              ? null
                              : () => NoteMusicPlayer.instance.toggle(
                                  n.musicUrl!,
                                ),
                          child: _Bubble(note: n),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  c.nameFor(chat),
                  style: TextStyle(
                    color: ChatColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _ago(n),
                  style: TextStyle(
                    color: ChatColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 18),
                // Реаксияҳои зуд.
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final e in const ['❤️', '😂', '😮', '😢', '🔥', '👏'])
                      GestureDetector(
                        onTap: () => send(ctx, e),
                        child: Text(e, style: const TextStyle(fontSize: 30)),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                // «Ҷавоб ба заметка…»
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: input,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (t) => send(ctx, t),
                        decoration: InputDecoration(
                          hintText: tr('Reply to ${c.nameFor(chat)}\'s note…', 'Ответ на заметку ${c.nameFor(chat)}…'),
                          isDense: true,
                          filled: true,
                          fillColor: ChatColors.tonalButton,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: tr('Send', 'Отправить'),
                      icon: Icon(Icons.send_rounded, color: ChatColors.primary),
                      onPressed: () => send(ctx, input.text),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(input.dispose);
  }

  // ▶ Кай гузошта шуд ("2h ago" / "15m ago").
  String _ago(NoteData n) {
    final d = DateTime.now().difference(n.createdAt);
    if (d.inHours >= 1) return tr('${d.inHours}h ago', '${d.inHours} ч назад');
    if (d.inMinutes >= 1) return tr('${d.inMinutes}m ago', '${d.inMinutes} мин назад');
    return tr('now', 'сейчас');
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
    final dark = ChatColors.noteTextOn(n?.color ?? ChatColors.tonalButton);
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
                      style: TextStyle(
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
                    style: TextStyle(fontSize: 9.5, color: dark),
                  ),
                if ('${n.sticker ?? ''} ${n.text}'.trim().isNotEmpty)
                  Text(
                    '${n.sticker ?? ''} ${n.text}'.trim(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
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
