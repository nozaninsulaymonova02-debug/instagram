import 'package:flutter/material.dart';
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/design/app_colors.dart';

/// Расм аз сервер. Агар суроғаи аввал кор накунад, вариантҳои дигарро месанҷад
/// (`/images/`, `/uploads/` ...). То боркунӣ — заминаи хокистарии ором.
class NetworkImageView extends StatefulWidget {
  const NetworkImageView({
    super.key,
    required this.image,
    this.fit = BoxFit.cover,
    this.placeholderIcon = Icons.image_outlined,
  });

  final String? image;
  final BoxFit fit;
  final IconData? placeholderIcon;

  @override
  State<NetworkImageView> createState() => _NetworkImageViewState();
}

class _NetworkImageViewState extends State<NetworkImageView> {
  late List<String> _urls = ApiConfig.mediaCandidates(widget.image);
  int _attempt = 0;

  @override
  void didUpdateWidget(NetworkImageView old) {
    super.didUpdateWidget(old);
    if (old.image != widget.image) {
      _urls = ApiConfig.mediaCandidates(widget.image);
      _attempt = 0;
    }
  }

  void _tryNext() {
    if (_attempt >= _urls.length - 1) {
      // Ҳеҷ суроға кор накард — дар DEBUG CONSOLE нишон медиҳем.
      debugPrint('IMAGE FAIL: ${widget.image} → ${_urls.join(' | ')}');
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _attempt++);
    });
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: AppColors.inputFill,
      child: widget.placeholderIcon == null
          ? const SizedBox.expand()
          : Center(
              child: Icon(
                widget.placeholderIcon,
                color: AppColors.textSecondary,
              ),
            ),
    );
    if (_urls.isEmpty) return placeholder;

    final url = _urls[_attempt];
    return Image.network(
      url,
      key: ValueKey(url),
      fit: widget.fit,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, sync) {
        if (frame == null) return placeholder;
        ApiConfig.rememberWorking(url);
        return child;
      },
      errorBuilder: (_, _, _) {
        _tryNext();
        return placeholder;
      },
    );
  }
}
