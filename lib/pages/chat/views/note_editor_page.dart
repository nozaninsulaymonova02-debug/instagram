// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: САҲИФАИ ЗАМЕТКА (пахши аватари худ дар болои рӯйхати чатҳо).
// Аз боло ба поён: X "Заметкаи нав" 🗑 → ҳубобча бо матн → аватар + 🎨
// → ♫ мусиқӣ, 📍 ҷой, GIF → "Мубодила бо: дӯстон >" + тугмаи "Мубодила".
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Саҳифаи заметка: ҳубобча болои аватар, 🎨 ранг, ♫ мусиқӣ, 📍 ҷой, GIF/стикер,
// "Мубодила бо: дӯстон >", тугмаи "Мубодила". 24 соат намоён аст.
// Backend API барои заметка надорад: заметка дар дастгоҳ сабт мешавад ва ҳамчун
// паёми пинҳони «📝note:» ба чати дӯстон фиристода мешавад — онҳо дар қатори
// заметкаҳо мебинанд (ChatController.saveNote → _broadcastNote).
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/services/music_service.dart';
import 'package:team3/pages/chat/models/note_data.dart';
import 'package:team3/pages/chat/widgets/audience_sheet.dart';
import 'package:team3/pages/chat/widgets/emoji_picker.dart';
import 'package:team3/pages/chat/widgets/music_picker.dart';
import 'package:team3/pages/chat/widgets/user_avatar.dart';
import 'package:team3/shared/i18n/app_language.dart';

// ▶ Кушодан: компютер — диалог, телефон — саҳифа.
Future<void> openNoteEditor(BuildContext context) {
  final wide = MediaQuery.of(context).size.width >= 800;
  if (wide) {
    return showDialog(
      context: context,
      builder: (_) => const Dialog(
        backgroundColor: ChatColors.background,
        child: SizedBox(width: 480, height: 640, child: NoteEditorPage()),
      ),
    );
  }
  return Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => const Scaffold(body: SafeArea(child: NoteEditorPage())),
    ),
  );
}

// ▶ САҲИФАИ ЗАМЕТКА.
class NoteEditorPage extends StatefulWidget {
  const NoteEditorPage({super.key});

  @override
  State<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends State<NoteEditorPage> {
  final _c = ChatController.instance;
  late final _old = _c.note;
  late final _text = TextEditingController(text: _old?.text ?? '');
  late int _color = _old?.colorIndex ?? 0;
  late String? _music = _old?.music;
  late String? _musicUrl = _old?.musicUrl;
  late String? _musicArt = _old?.musicArt;
  late String? _place = _old?.place;
  late String? _sticker = _old?.sticker;
  late Audience _audience = _old?.audience ?? Audience.friends;

  @override
  void dispose() {
    NoteMusicPlayer.instance.stop();
    _text.dispose();
    super.dispose();
  }

  // ▶ Тугмаи "Мубодила" фаъол, агар матн бошад.
  // ▶ Матн ҳатмӣ нест: мусиқӣ ё стикер ҳам кифоя.
  bool get _canShare =>
      _text.text.trim().isNotEmpty || _music != null || _sticker != null;

  // ▶ Диалог барои мусиқӣ ё ҷой.
  Future<String?> _askText(String title, String hint, String? current) async {
    final ctrl = TextEditingController(text: current ?? '');
    final r = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ChatColors.surface,
        title: Text(title),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 40,
          decoration: InputDecoration(hintText: hint),
        ),
        actions: [
          if (current != null)
            TextButton(
              onPressed: () => Navigator.pop(ctx, ''),
              child: Text(
                tr('Delete', 'Удалить'),
                style: TextStyle(color: ChatColors.error),
              ),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: Text(tr('OK', 'ОК')),
          ),
        ],
      ),
    );
    ctrl.dispose();
    return r;
  }

  // ▶ Тугмаи "Мубодила": заметка сабт мешавад (24 соат).
  Future<void> _share() async {
    await _c.saveNote(
      NoteData(
        text: _text.text.trim(),
        colorIndex: _color,
        music: _music,
        musicUrl: _musicUrl,
        musicArt: _musicArt,
        place: _place,
        sticker: _sticker,
        audience: _audience,
        createdAt: DateTime.now(),
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  // ▶ Тугмаи 🗑: нест кардани заметка.
  Future<void> _delete() async {
    await _c.saveNote(null);
    if (mounted) Navigator.of(context).pop();
  }

  // ▶ ТАРҲИ ЭКРАН.
  @override
  Widget build(BuildContext context) {
    final bubbleColor = NoteData.colors[_color];
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: Text(
                tr('New note', 'Новая заметка'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ChatColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
            if (_old != null)
              IconButton(
                tooltip: tr('Delete', 'Удалить'),
                icon: const Icon(Icons.delete_outline, color: ChatColors.error),
                onPressed: _delete,
              )
            else
              const SizedBox(width: 48),
          ],
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Ҳубобча
                  Container(
                    constraints: const BoxConstraints(
                      minWidth: 160,
                      maxWidth: 220,
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    decoration: BoxDecoration(
                      color: bubbleColor,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: const [
                        BoxShadow(color: ChatColors.black38, blurRadius: 12),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_music != null) _musicChip(),
                        if (_place != null)
                          _chip(Icons.place_outlined, _place!),
                        if (_sticker != null)
                          Text(_sticker!, style: const TextStyle(fontSize: 34)),
                        TextField(
                          controller: _text,
                          autofocus: true,
                          maxLength: 60,
                          maxLines: 3,
                          minLines: 1,
                          textAlign: TextAlign.center,
                          onChanged: (_) => setState(() {}),
                          style: TextStyle(
                            color: ChatColors.noteTextOn(bubbleColor),
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            hintText: tr(
                              'Share a thought...',
                              'Поделитесь мыслями...',
                            ),
                            hintStyle: TextStyle(color: ChatColors.noteHint),
                            // Заминаи сиёҳи теми торик набошад — матн дар пуфак намоён.
                            filled: false,
                            counterText: '',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Думчаи ҳубобча
                  Padding(
                    padding: const EdgeInsets.only(right: 70),
                    child: Column(
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          margin: const EdgeInsets.only(top: 2),
                          decoration: BoxDecoration(
                            color: bubbleColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.only(top: 2, right: 14),
                          decoration: BoxDecoration(
                            color: bubbleColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Аватар + 🎨
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const UserAvatar(image: '', size: 150),
                      Positioned(
                        right: 0,
                        bottom: 4,
                        child: GestureDetector(
                          onTap: () => setState(
                            () =>
                                _color = (_color + 1) % NoteData.colors.length,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: ChatColors.surface,
                              shape: BoxShape.circle,
                              border: Border.all(color: ChatColors.divider),
                            ),
                            child: const Icon(
                              Icons.palette_outlined,
                              size: 20,
                              color: ChatColors.notePink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // ♫ 📍 GIF
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _tool(
                        Icons.music_note,
                        ChatColors.noteGradientStart,
                        _music != null,
                        () async {
                          // ▶ ♫ → варақаи интихоби мусиқӣ (рӯйхат + "Худам менависам").
                          final r = await pickMusic(context, _music);
                          if (r != null) {
                            setState(() {
                              final remove = r.title.isEmpty;
                              _music = remove ? null : r.label;
                              _musicUrl = remove ? null : r.previewUrl;
                              _musicArt = remove ? null : r.artwork;
                            });
                            // Суруди интихобшуда фавран навохта мешавад.
                            if (r.previewUrl != null) {
                              await NoteMusicPlayer.instance.toggle(
                                r.previewUrl!,
                              );
                            }
                          }
                        },
                      ),
                      _tool(
                        Icons.place_outlined,
                        ChatColors.noteGradientEnd,
                        _place != null,
                        () async {
                          final r = await _askText(
                            tr('Location', 'Место'),
                            tr('e.g. Dushanbe', 'Например: Душанбе'),
                            _place,
                          );
                          if (r != null) {
                            setState(
                              () => _place = r.trim().isEmpty ? null : r.trim(),
                            );
                          }
                        },
                      ),
                      _tool(
                        Icons.gif_box_outlined,
                        ChatColors.success,
                        _sticker != null,
                        () async {
                          if (_sticker != null) {
                            setState(() => _sticker = null);
                            return;
                          }
                          final e = await pickEmoji(context);
                          if (e != null) setState(() => _sticker = e);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        // Поён: "Мубодила бо: дӯстон >" + тугма
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final a = await showAudienceSheet(context, _audience);
                    if (a != null) setState(() => _audience = a);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.group, size: 20),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            tr(
                              'Shared with: ${_audience.label}',
                              'Кто видит: ${_audience.label}',
                            ),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              ),
              FilledButton(
                onPressed: _canShare ? _share : null,
                style: FilledButton.styleFrom(
                  backgroundColor: ChatColors.primary,
                  disabledBackgroundColor: ChatColors.primaryDisabled,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  tr('Share', 'Поделиться'),
                  style: TextStyle(
                    color: ChatColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ▶ Тамғаи хурд дар ҳубобча (♫ ё 📍).
  // ▶ Тамғаи мусиқӣ дар ҳубобча: ▶/⏸ (агар аудио бошад) + ном.
  Widget _musicChip() => ValueListenableBuilder<String?>(
    valueListenable: NoteMusicPlayer.instance.playing,
    builder: (_, playing, _) {
      final url = _musicUrl;
      final on = url != null && playing == url;
      return GestureDetector(
        onTap: url == null ? null : () => NoteMusicPlayer.instance.toggle(url),
        child: _chip(
          url == null
              ? Icons.music_note
              : (on ? Icons.pause_circle_filled : Icons.play_circle_fill),
          _music!,
        ),
      );
    },
  );

  Widget _chip(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: ChatColors.noteTextOn(NoteData.colors[_color]),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: ChatColors.noteTextOn(NoteData.colors[_color]),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );

  // ▶ Тугмаҳои поён: ♫ 📍 GIF.
  Widget _tool(IconData icon, Color color, bool active, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: 60,
          height: 46,
          decoration: BoxDecoration(
            color: active
                ? color.withValues(alpha: 0.18)
                : ChatColors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: active ? color : ChatColors.border),
          ),
          child: Icon(icon, color: color),
        ),
      ),
    );
  }
}
