import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';

/// Экрани як майдон (мисли Instagram: «Имя», «Биография» ...) бо ✓ дар боло.
/// `onSave` `true` баргардонад — экран баста мешавад.
/// `readOnly` — майдонро иваз кардан мумкин нест, танҳо [note] нишон дода мешавад.
class EditFieldView extends StatefulWidget {
  const EditFieldView({
    super.key,
    required this.title,
    required this.initial,
    this.onSave,
    this.note,
    this.maxLength,
    this.multiline = false,
    this.readOnly = false,
    this.hint,
  });

  final String title;
  final String initial;
  final Future<bool> Function(String value)? onSave;
  final String? note;
  final int? maxLength;
  final bool multiline;
  final bool readOnly;
  final String? hint;

  @override
  State<EditFieldView> createState() => _EditFieldViewState();
}

class _EditFieldViewState extends State<EditFieldView> {
  late final _text = TextEditingController(text: widget.initial);
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final save = widget.onSave;
    if (save == null) return;
    setState(() => _saving = true);
    final ok = await save(_text.text);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.title),
      actions: [
        if (!widget.readOnly)
          _saving
              ? const Padding(
                  padding: EdgeInsets.all(AppSizes.l),
                  child: SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  icon: const Icon(
                    Icons.check,
                    color: AppColors.primary,
                    size: 30,
                  ),
                  onPressed: _save,
                ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(AppSizes.l),
      children: [
        TextField(
          controller: _text,
          autofocus: !widget.readOnly,
          readOnly: widget.readOnly,
          maxLength: widget.maxLength,
          minLines: widget.multiline ? 3 : 1,
          maxLines: widget.multiline ? 8 : 1,
          style: AppTextStyles.body.copyWith(
            fontSize: 16,
            color: widget.readOnly
                ? AppColors.textSecondary
                : AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            labelText: widget.title,
            hintText: widget.hint,
            labelStyle: AppTextStyles.secondary,
            filled: false,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.m),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.m),
              borderSide: BorderSide(color: AppColors.divider),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.m),
              borderSide: BorderSide(color: AppColors.textPrimary),
            ),
          ),
        ),
        if (widget.note != null) ...[
          const SizedBox(height: AppSizes.s),
          Text(
            widget.note!,
            style: AppTextStyles.caption.copyWith(fontSize: 13),
          ),
        ],
      ],
    ),
  );
}
