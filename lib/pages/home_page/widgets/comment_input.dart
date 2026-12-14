import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Поёни панели шарҳҳо мисли Instagram:
///   ❤️ 🙌 🔥 👏 😢 😍 😮 😂     ← зарба — emoji ба матн илова мешавад
///   (avatar) ( Add a comment...        Post )
class CommentInput extends StatefulWidget {
  const CommentInput({
    super.key,
    required this.onSend,
    this.isSending = false,
    this.myAvatar,
    this.controller,
    this.focusNode,
    this.hint = 'Add a comment...',
  });

  /// `true` баргардонад — майдон тоза мешавад.
  final Future<bool> Function(String text) onSend;
  final bool isSending;
  final String? myAvatar;

  /// Ихтиёрӣ: агар берун лозим бошад (масалан «Reply» → «@username »).
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Масалан «Add a comment for username».
  final String hint;

  @override
  State<CommentInput> createState() => _CommentInputState();
}

class _CommentInputState extends State<CommentInput> {
  static const _emojis = ['❤️', '🙌', '🔥', '👏', '😢', '😍', '😮', '😂'];

  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _addEmoji(String emoji) {
    final text = _controller.text;
    final selection = _controller.selection;
    final at = selection.isValid ? selection.start : text.length;
    _controller.value = TextEditingValue(
      text: text.replaceRange(
        at,
        selection.isValid ? selection.end : at,
        emoji,
      ),
      selection: TextSelection.collapsed(offset: at + emoji.length),
    );
  }

  Future<void> _send() async {
    if (await widget.onSend(_controller.text) && mounted) {
      _controller.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSend = _controller.text.trim().isNotEmpty && !widget.isSending;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.l,
                vertical: AppSizes.s,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final e in _emojis)
                    GestureDetector(
                      onTap: () => _addEmoji(e),
                      child: Text(e, style: const TextStyle(fontSize: 24)),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.l,
                0,
                AppSizes.m,
                AppSizes.s,
              ),
              child: Row(
                children: [
                  AvatarView(image: widget.myAvatar, size: 36),
                  const SizedBox(width: AppSizes.m),
                  Expanded(
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 42),
                      padding: const EdgeInsets.only(
                        left: AppSizes.l,
                        right: AppSizes.xs,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              focusNode: widget.focusNode,
                              minLines: 1,
                              maxLines: 4,
                              style: AppTextStyles.body,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (_) => _send(),
                              decoration: InputDecoration(
                                hintText: widget.hint,
                                hintStyle: AppTextStyles.secondary,
                                isDense: true,
                                filled: false,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: AppSizes.s + 2,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                              ),
                            ),
                          ),
                          if (widget.isSending)
                            const Padding(
                              padding: EdgeInsets.all(AppSizes.m),
                              child: SizedBox.square(
                                dimension: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          else if (canSend)
                            GestureDetector(
                              onTap: _send,
                              behavior: HitTestBehavior.opaque,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSizes.m,
                                  vertical: AppSizes.s,
                                ),
                                child: Text(
                                  tr('Post', 'Опубликовать'),
                                  style: AppTextStyles.body.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.accent,
                                  ),
                                ),
                              ),
                            )
                          else ...[
                            Icon(
                              AppIcons.image,
                              size: 26,
                              color: AppColors.textPrimary,
                            ),
                            const SizedBox(width: AppSizes.m),
                            Icon(
                              AppIcons.smile,
                              size: 26,
                              color: AppColors.textPrimary,
                            ),
                            const SizedBox(width: AppSizes.m),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
