// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ВАРАҚИ «МУБОДИЛА» (✈) — пост/reels-ро ба чатҳо фиристодан.
// showShareSheet() — рӯйхати чатҳо ва одамон, ҷустуҷӯ, интихоб, «Фиристодан».
// Дар shared/ аст, то Home ва Reels ҳам онро истифода баранд (бе import-и саҳифаи дигар).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/api/api_exception.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/json_reader.dart';
import 'package:team3/shared/token/token_storage.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Ҳамон формати паём, ки чат мешиносад (MessageModel.encodeShare).
String _encode({required bool reel, required int postId}) =>
    '🔗share:${reel ? 'reel' : 'post'}:$postId';

class _Target {
  _Target({
    required this.userId,
    required this.userName,
    required this.userImage,
    this.chatId,
  });

  final String userId;
  final String userName;
  final String userImage;
  int? chatId;
}

/// ➤ Варақи «Фиристодан»: пост ё reel ба чат (мисли Instagram).
/// Аввал чатҳои мавҷуда, бо ҷустуҷӯ — ҳар корбари дигар.
// ▶ ВАРАҚРО МЕКУШОЯД.
Future<void> showShareSheet(
  BuildContext context, {
  required int postId,
  bool reel = false,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusLarge),
      ),
    ),
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.75,
      child: _ShareSheet(postId: postId, reel: reel),
    ),
  );
}

class _ShareSheet extends StatefulWidget {
  const _ShareSheet({required this.postId, required this.reel});

  final int postId;
  final bool reel;

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  final _api = ApiClient.instance;
  List<_Target> _chats = [];
  List<_Target> _found = [];
  String _query = '';
  bool _loading = true;

  /// userId → ҳолат: null — нафиристода, false — мефиристад, true — фиристода.
  final Map<String, bool> _sent = {};

  String get _me => TokenStorage.userId;

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  // ▶ ЧАТҲОИ МАВҶУДА.
  Future<void> _loadChats() async {
    try {
      final data = await _api.get('/Chat/get-chats');
      final seen = <String>{};
      _chats = [
        for (final j in JsonReader.list(data))
          () {
            final iAmSender = JsonReader.string(j, const ['sendUserId']) == _me;
            final side = iAmSender ? 'receive' : 'send';
            return _Target(
              chatId: JsonReader.integer(j, const ['chatId', 'id']),
              userId: JsonReader.string(j, ['${side}UserId', 'userId']),
              userName: JsonReader.string(j, ['${side}UserName', 'userName']),
              userImage: JsonReader.avatar(j, ['${side}UserImage']),
            );
          }(),
      ].where((t) => seen.add(t.userId)).toList();
    } on ApiException {
      _chats = [];
    }
    await _addFollowing();
    if (mounted) setState(() => _loading = false);
  }

  // ▶ КАСОНЕ, КИ МАН FOLLOW КАРДАМ — то рӯйхат ҳеҷ гоҳ холӣ набошад (мисли Instagram).
  Future<void> _addFollowing() async {
    try {
      final data = await _api.get(
        '/FollowingRelationShip/get-subscriptions',
        query: {'UserId': _me},
      );
      final known = {for (final c in _chats) c.userId};
      for (final j in JsonReader.list(data)) {
        final short = JsonReader.map(j['userShortInfo']);
        final src = short.isEmpty ? j : short;
        final id = JsonReader.string(src, const ['userId', 'id']);
        if (id.isEmpty || id == _me || !known.add(id)) continue;
        _chats.add(
          _Target(
            userId: id,
            userName: JsonReader.string(src, const ['userName']),
            userImage: JsonReader.avatar(src, const [
              'userPhoto',
              'image',
              'avatar',
            ]),
          ),
        );
      }
    } on ApiException {
      // Танҳо чатҳо мемонанд.
    }
  }

  // ▶ ҶУСТУҶӮИ КОРБАР.
  Future<void> _search(String q) async {
    setState(() => _query = q.trim());
    if (_query.isEmpty) return;
    try {
      final data = await _api.get(
        '/User/get-users',
        query: {'UserName': _query},
      );
      final list = JsonReader.list(data);
      if (!mounted || q.trim() != _query) return;
      setState(() {
        _found = [
          for (final j in list)
            _Target(
              userId: JsonReader.string(j, const ['id', 'userId']),
              userName: JsonReader.string(j, const ['userName']),
              userImage: JsonReader.avatar(j, const ['image']),
            ),
        ].where((t) => t.userId.isNotEmpty && t.userId != _me).toList();
      });
    } on ApiException {
      // Рӯйхати пешина мемонад.
    }
  }

  // ▶ ФИРИСТОДАН: агар чат набошад — месозем.
  Future<void> _send(_Target t) async {
    if (_sent[t.userId] != null) return;
    setState(() => _sent[t.userId] = false);
    try {
      var chatId = t.chatId ?? _chatIdOf(t.userId);
      if (chatId == null) {
        final data = await _api.post(
          '/Chat/create-chat',
          query: {'receiverUserId': t.userId},
        );
        chatId = data is int ? data : int.tryParse('$data');
      }
      if (chatId == null || chatId == 0) throw const FormatException();
      await _api.multipart(
        'PUT',
        '/Chat/send-message',
        fields: {
          'ChatId': chatId,
          'MessageText': _encode(reel: widget.reel, postId: widget.postId),
        },
        files: const [],
      );
      if (mounted) setState(() => _sent[t.userId] = true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _sent.remove(t.userId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              "Couldn't send to ${t.userName}",
              'Не удалось отправить ${t.userName}',
            ),
          ),
        ),
      );
    }
  }

  int? _chatIdOf(String userId) {
    for (final c in _chats) {
      if (c.userId == userId) return c.chatId;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final list = q.isEmpty
        ? _chats
        : [
            ..._chats.where((c) => c.userName.toLowerCase().contains(q)),
            ..._found.where((f) => _chatIdOf(f.userId) == null),
          ];
    return Column(
      children: [
        const SizedBox(height: AppSizes.m),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.divider,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSizes.m),
          child: Text(
            widget.reel
                ? tr('Share reel', 'Поделиться Reels')
                : tr('Share post', 'Поделиться публикацией'),
            style: AppTextStyles.title,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.l),
          child: TextField(
            onChanged: _search,
            decoration: InputDecoration(
              hintText: tr('Search', 'Поиск'),
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              filled: true,
              fillColor: AppColors.inputFill,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radius),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSizes.s),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
              : list.isEmpty
              ? Center(
                  child: Text(
                    tr('No one found', 'Никого не найдено'),
                    style: AppTextStyles.secondary,
                  ),
                )
              : ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final t = list[i];
                    final state = _sent[t.userId];
                    return ListTile(
                      leading: AvatarView(image: t.userImage),
                      title: Text(t.userName, style: AppTextStyles.username),
                      trailing: SizedBox(
                        width: 112,
                        child: state == true
                            ? OutlinedButton(
                                onPressed: null,
                                child: Text(tr('Sent', 'Отправлено')),
                              )
                            : FilledButton(
                                onPressed: state == false
                                    ? null
                                    : () => _send(t),
                                child: state == false
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(tr('Send', 'Отправить')),
                              ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
