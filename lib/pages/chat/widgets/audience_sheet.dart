// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ИНТИХОБИ АУДИТОРИЯ: "Дӯстон" ё "Дӯстони наздик" (+ таҳрири рӯйхат).
// Барои заметка ва акси фаврӣ.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// "Чӣ тавр мубодила кунем": Дӯстон (обунаҳо, обуначиён, ҳамсуҳбатон) ё Дӯстони наздик.
// Барои заметка ва акси фаврӣ.
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/models/note_data.dart';
import 'package:team3/pages/chat/widgets/user_avatar.dart';

// ▶ Варақро мекушояд.
Future<Audience?> showAudienceSheet(BuildContext context, Audience current) {
  return showModalBottomSheet<Audience>(
    context: context,
    backgroundColor: ChatColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _AudienceSheet(current: current),
  );
}

class _AudienceSheet extends StatefulWidget {
  final Audience current;
  const _AudienceSheet({required this.current});

  @override
  State<_AudienceSheet> createState() => _AudienceSheetState();
}

class _AudienceSheetState extends State<_AudienceSheet> {
  final _c = ChatController.instance;
  late Audience _value = widget.current;

  // ▶ Таҳрири дӯстони наздик.
  Future<void> _editCloseFriends() async {
    await showDialog(
      context: context,
      builder: (_) => const _CloseFriendsDialog(),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: ChatColors.hint,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
            child: Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Бекор',
                    style: TextStyle(color: ChatColors.textPrimary),
                  ),
                ),
                const Expanded(
                  child: Text(
                    'Бо кӣ мубодила кунем?',
                    style: TextStyle(
                      color: ChatColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: ChatColors.divider),
          _option(
            Audience.friends,
            icon: Icons.group,
            color: ChatColors.primary,
            title: 'Дӯстон',
            subtitle: const Text(
              'Обунаҳо, обуначиён ва ҳамсуҳбатон',
              style: TextStyle(color: ChatColors.textSecondary),
            ),
          ),
          _option(
            Audience.closeFriends,
            icon: Icons.star,
            color: ChatColors.success,
            title: 'Дӯстони наздик',
            subtitle: GestureDetector(
              onTap: _editCloseFriends,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${_c.closeFriends.length} корбар',
                    style: const TextStyle(color: ChatColors.textSecondary),
                  ),
                  const Icon(
                    Icons.expand_more,
                    size: 18,
                    color: ChatColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            leading: const CircleAvatar(
              radius: 26,
              backgroundColor: ChatColors.tonalButton,
              child: Icon(Icons.add, color: ChatColors.textPrimary),
            ),
            title: const Text(
              'Таҳрири дӯстони наздик',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              'Аз рӯйхати дӯстон интихоб кунед',
              style: TextStyle(color: ChatColors.textSecondary),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: _editCloseFriends,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  // ▶ Як вариант (радио).
  Widget _option(
    Audience a, {
    required IconData icon,
    required Color color,
    required String title,
    required Widget subtitle,
  }) {
    final sel = _value == a;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CircleAvatar(
        radius: 26,
        backgroundColor: color,
        child: Icon(icon, color: ChatColors.white),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: subtitle,
      trailing: Icon(
        sel ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: ChatColors.textPrimary,
      ),
      onTap: () {
        setState(() => _value = a);
        Navigator.pop(context, a);
      },
    );
  }
}

// ▶ ДИАЛОГИ ДӮСТОНИ НАЗДИК (бо checkbox).
class _CloseFriendsDialog extends StatefulWidget {
  const _CloseFriendsDialog();

  @override
  State<_CloseFriendsDialog> createState() => _CloseFriendsDialogState();
}

class _CloseFriendsDialogState extends State<_CloseFriendsDialog> {
  final _c = ChatController.instance;
  late final Set<String> _selected = {..._c.closeFriends};
  List<ChatUser>? _friends;

  @override
  void initState() {
    super.initState();
    _c.loadFriends().then((f) {
      if (mounted) setState(() => _friends = f);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: ChatColors.surface,
      title: const Text('Дӯстони наздик'),
      content: SizedBox(
        width: 360,
        height: 400,
        child: _friends == null
            ? const Center(child: CircularProgressIndicator())
            : _friends!.isEmpty
            ? const Center(
                child: Text(
                  'Ҳанӯз касе нест.\n(Ба касе нависед ё обуна шавед.)',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: ChatColors.textSecondary),
                ),
              )
            : ListView(
                children: [
                  for (final u in _friends!)
                    CheckboxListTile(
                      value: _selected.contains(u.id),
                      onChanged: (v) => setState(
                        () => v == true
                            ? _selected.add(u.id)
                            : _selected.remove(u.id),
                      ),
                      secondary: UserAvatar(image: u.image, size: 40),
                      title: Text(u.displayName),
                      subtitle: Text(
                        u.userName,
                        style: const TextStyle(color: ChatColors.textSecondary),
                      ),
                    ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Бекор'),
        ),
        TextButton(
          onPressed: () async {
            await _c.saveCloseFriends(_selected);
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('Сабт'),
        ),
      ],
    );
  }
}
