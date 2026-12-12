// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ДИДАНИ СУРАТ — пахш ба сурат дар чат → сурат дар мобайни экран,
// заминаи торики нимшаффоф (чат аз пушт намоён). Zoom бо ду ангушт / чарх.
// Пӯшидан: пахш берун аз сурат, ✕ ё Esc.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/shared/i18n/app_language.dart';

// ▶ Суратро дар болои ҳама нишон медиҳад.
/// [onSave] — тугмаи ⬇ (захира кардан); null — пинҳон.
Future<void> showImageViewer(
  BuildContext context,
  String url, {
  VoidCallback? onSave,
}) => showGeneralDialog(
  context: context,
  barrierDismissible: true,
  barrierLabel: tr('Close', 'Закрыть'),
  barrierColor: ChatColors.splashBackground.withValues(alpha: 0.85),
  transitionDuration: const Duration(milliseconds: 180),
  pageBuilder: (ctx, _, _) => _ImageViewer(url: url, onSave: onSave),
  transitionBuilder: (_, a, _, child) => FadeTransition(
    opacity: a,
    child: ScaleTransition(
      scale: Tween(
        begin: 0.96,
        end: 1.0,
      ).animate(CurvedAnimation(parent: a, curve: Curves.easeOut)),
      child: child,
    ),
  ),
);

class _ImageViewer extends StatelessWidget {
  final String url;
  final VoidCallback? onSave;
  const _ImageViewer({required this.url, this.onSave});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Stack(
      children: [
        // Пахш ба ҷои холӣ → пӯшидан.
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).pop(),
          ),
        ),
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: size.width * 0.9,
              maxHeight: size.height * 0.88,
            ),
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 5,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  loadingBuilder: (_, child, p) => p == null
                      ? child
                      : const SizedBox(
                          width: 80,
                          height: 80,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                  errorBuilder: (_, _, _) => Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      tr('Photo unavailable', 'Фото недоступно'),
                      style: TextStyle(color: ChatColors.textSecondary),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: SafeArea(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onSave != null)
                  IconButton(
                    tooltip: tr('Save', 'Сохранить'),
                    iconSize: 28,
                    icon: const Icon(
                      Icons.download_outlined,
                      color: ChatColors.white,
                    ),
                    onPressed: onSave,
                  ),
                IconButton(
                  tooltip: tr('Close', 'Закрыть'),
                  iconSize: 28,
                  icon: const Icon(Icons.close, color: ChatColors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
