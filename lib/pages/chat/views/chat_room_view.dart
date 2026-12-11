// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: САҲИФАИ ЯК ЧАТ.
// Боло: аватар + ном (→ профил). Мобайн: паёмҳо (нав — поён), сана байни онҳо.
// Поён: 📷 камера · «Паём...» · 🖼 сурат ё «Фиристодан».
// Пахши дароз ба паём → реаксия / нусха / бекор кардан.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/chat/models/message_model.dart';
import 'package:team3/pages/chat/view_models/chat_room_view_model.dart';
import 'package:team3/pages/chat/widgets/message_actions_sheet.dart';
import 'package:team3/pages/chat/widgets/message_bubble.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/network_image_view.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// Як чат. Аргумент: `chatId` (int).
/// Паёмҳо (нав — поён), сурат, реаксия, нусха, бекор кардан.
class ChatRoomView extends StatefulWidget {
  const ChatRoomView({super.key, required this.chatId});

  final int chatId;

  @override
  State<ChatRoomView> createState() => _ChatRoomViewState();
}

class _ChatRoomViewState extends State<ChatRoomView> {
  final _text = TextEditingController();
  final _picker = ImagePicker();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _text.addListener(() {
      final has = _text.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  // ▶ Фиристодани матн (агар нашуд — матн бармегардад).
  Future<void> _sendText(ChatRoomViewModel vm) async {
    final t = _text.text;
    _text.clear();
    if (!await vm.sendText(t)) _text.text = t;
  }

  // ▶ Интихоби сурат (камера/галерея) ва фиристодан.
  Future<void> _pickImage(ChatRoomViewModel vm, ImageSource source) async {
    final x = await _picker.pickImage(source: source, imageQuality: 85);
    if (x == null) return;
    final bytes = await x.readAsBytes();
    await vm.sendImage(ApiFile(field: 'File', fileName: x.name, bytes: bytes));
  }

  // ▶ ПАХШИ ДАРОЗ: реаксия / нусха / бекор кардан.
  Future<void> _onLongPress(ChatRoomViewModel vm, MessageModel m) async {
    final mine = vm.isMine(m);
    final action = await showMessageActions(
      context,
      mine: mine,
      hasText: m.text.isNotEmpty,
      myReaction: vm.reactionsOn(m.id)[vm.myId]?.$1,
    );
    if (!mounted || action == null) return;
    switch (action) {
      case ReactAction(:final emoji):
        await vm.react(m, emoji);
      case CopyAction():
        await Clipboard.setData(ClipboardData(text: m.text));
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Нусха гирифта шуд')));
        }
      case UnsendAction():
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text(
              'Фиристоданро бекор кунем?',
              style: AppTextStyles.title,
            ),
            content: const Text(
              'Паём барои ҳама нест мешавад.',
              style: AppTextStyles.secondary,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Не'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  'Бекор кардан',
                  style: AppTextStyles.body.copyWith(color: AppColors.error),
                ),
              ),
            ],
          ),
        );
        if (ok == true) await vm.unsend(m);
    }
  }

  // ▶ Суратро калон нишон медиҳад.
  void _openImage(MessageModel m) {
    showDialog<void>(
      context: context,
      barrierColor: AppColors.overlay,
      builder: (context) => GestureDetector(
        onTap: () => Navigator.pop(context),
        child: InteractiveViewer(
          child: Center(
            child: NetworkImageView(image: m.file, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }

  @override
  // ▶ ТАРҲИ САҲИФА: сарлавҳа, паёмҳо, майдони навиштан.
  Widget build(BuildContext context) {
    return ViewModelBuilder<ChatRoomViewModel>(
      create: () => ChatRoomViewModel(widget.chatId),
      onReady: (vm) => vm.load(),
      builder: (context, vm) {
        final list = vm.messages;
        final partner = vm.partner;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            titleSpacing: 0,
            title: InkWell(
              onTap: partner == null
                  ? null
                  : () => Navigator.pushNamed(
                      context,
                      AppRoutes.profile,
                      arguments: partner.userId,
                    ),
              child: Row(
                children: [
                  AvatarView(
                    image: partner?.userImage,
                    size: AppSizes.avatarSmall,
                  ),
                  const SizedBox(width: AppSizes.m),
                  Flexible(
                    child: Text(
                      partner?.userName ?? 'Чат',
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.title,
                    ),
                  ),
                ],
              ),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: StateView(
                  viewModel: vm,
                  isEmpty: list.isEmpty,
                  onRetry: vm.load,
                  emptyText: 'Салом гӯед 👋',
                  // reverse: нав дар поён, ва рӯйхат худкор поён меравад.
                  child: ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.m,
                      vertical: AppSizes.s,
                    ),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final i = list.length - 1 - index;
                      final m = list[i];
                      final prev = i > 0 ? list[i - 1] : null;
                      final next = i < list.length - 1 ? list[i + 1] : null;
                      final mine = vm.isMine(m);
                      final showTime =
                          m.sentAt != null &&
                          (prev?.sentAt == null ||
                              m.sentAt!.difference(prev!.sentAt!).inMinutes >
                                  15);
                      return Column(
                        children: [
                          if (showTime) TimeDivider(m.sentAt!),
                          MessageBubble(
                            message: m,
                            mine: mine,
                            showAvatar: !mine && next?.userId != m.userId,
                            reactions: [
                              for (final r in vm.reactionsOn(m.id).values) r.$1,
                            ],
                            onLongPress: () => _onLongPress(vm, m),
                            onImageTap: () => _openImage(m),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              if (vm.sendError != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.l),
                  child: Text(
                    vm.sendError!,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
              if (vm.sending) const LinearProgressIndicator(minHeight: 2),
              _composer(vm),
            ],
          ),
        );
      },
    );
  }

  // ▶ Майдони навиштан: 📷 | «Паём...» | 🖼 ё «Фиристодан».
  Widget _composer(ChatRoomViewModel vm) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.all(AppSizes.s),
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.xs),
        decoration: BoxDecoration(
          color: AppColors.inputFill,
          borderRadius: BorderRadius.circular(AppSizes.radiusBubble),
        ),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSizes.xs),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: vm.sending
                    ? null
                    : () => _pickImage(vm, ImageSource.camera),
                child: Container(
                  padding: const EdgeInsets.all(AppSizes.s),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.photo_camera,
                    size: 20,
                    color: AppColors.onDark,
                  ),
                ),
              ),
            ),
            Expanded(
              child: TextField(
                controller: _text,
                minLines: 1,
                maxLines: 5,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendText(vm),
                decoration: const InputDecoration(
                  hintText: 'Паём...',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                ),
              ),
            ),
            if (_hasText)
              TextButton(
                onPressed: vm.sending ? null : () => _sendText(vm),
                child: const Text('Фиристодан', style: AppTextStyles.link),
              )
            else
              IconButton(
                tooltip: 'Сурат',
                icon: const Icon(Icons.image_outlined),
                onPressed: vm.sending
                    ? null
                    : () => _pickImage(vm, ImageSource.gallery),
              ),
          ],
        ),
      ),
    );
  }
}
