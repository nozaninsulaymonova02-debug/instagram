// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: иконкаи Чат дар bottom bar / sidebar бо badge-и сурх.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Иконкаи паёмҳо барои bottom bar (Nozanin дар MainShell истифода мебарад):
//  - ҳамвораи коғазӣ ✈, ҳангоми интихоб — пур ва бо заминаи "pill"
//  - badge-и сурх бо шумораи нахондаҳо; агар 0 бошад — пинҳон
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/services/web_notifier.dart';
import 'package:team3/pages/chat/views/call/call_page.dart';

class ChatNavIcon extends StatefulWidget {
  final bool selected;

  /// true — бе фони мудаввар (барои sidebar-и web).
  final bool compact;
  const ChatNavIcon({super.key, this.selected = false, this.compact = false});

  @override
  State<ChatNavIcon> createState() => _ChatNavIconState();
}

class _ChatNavIconState extends State<ChatNavIcon> with IncomingCallListener {
  final _c = ChatController.instance;

  @override
  void initState() {
    super.initState();
    _c.startPolling();
  }

  @override
  void dispose() {
    _c.stopPolling();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Пахши аввал → браузер иҷозати огоҳиҳоро мепурсад (танҳо web).
    return Listener(
      onPointerDown: (_) => WebNotifier.askOnce(),
      child: ListenableBuilder(
        listenable: _c,
        builder: (_, _) {
          final n = _c.totalUnread;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: widget.compact
                ? EdgeInsets.zero
                : const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            decoration: BoxDecoration(
              color: widget.selected && !widget.compact
                  ? ChatColors.tonalButton
                  : ChatColors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                PaperPlaneIcon(filled: widget.selected, size: 26),
                Positioned(
                  right: -8,
                  bottom: -4,
                  child: AnimatedScale(
                    scale: n > 0 ? 1 : 0,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutBack,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 18),
                      height: 18,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: ChatColors.error,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: ChatColors.background,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        n > 99 ? '99+' : '$n',
                        style: const TextStyle(
                          color: ChatColors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ▶ ИКОНКАИ САМОЛЁТЧА (услуби Instagram): хаттӣ; интихобшуда — пур.
class PaperPlaneIcon extends StatelessWidget {
  final bool filled;
  final double size;
  final Color color;

  const PaperPlaneIcon({
    super.key,
    this.filled = false,
    this.size = 26,
    this.color = ChatColors.textPrimary,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _PlanePainter(filled, color),
  );
}

class _PlanePainter extends CustomPainter {
  final bool filled;
  final Color color;
  _PlanePainter(this.filled, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 24; // тарҳ дар майдони 24×24
    Offset p(double x, double y) => Offset(x * k, y * k);
    // Секунҷа: нӯг дар рост-боло, қанотҳо дар чап-боло ва поён.
    final plane = Path()
      ..moveTo(p(22, 3).dx, p(22, 3).dy)
      ..lineTo(p(2.5, 3).dx, p(2.5, 3).dy)
      ..lineTo(p(9.5, 10).dx, p(9.5, 10).dy)
      ..lineTo(p(12, 20.5).dx, p(12, 20.5).dy)
      ..close();
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * k
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    if (filled) {
      canvas.drawPath(plane, Paint()..color = color);
      canvas.drawPath(plane, stroke);
      // Хати буриш дар дохили иконкаи пур (ранги замина).
      canvas.drawLine(
        p(21, 3.6),
        p(9.8, 9.8),
        Paint()
          ..color = ChatColors.background
          ..strokeWidth = 1.8 * k
          ..strokeCap = StrokeCap.round,
      );
    } else {
      canvas.drawPath(plane, stroke);
      canvas.drawLine(p(22, 3), p(9.5, 10), stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _PlanePainter old) =>
      old.filled != filled || old.color != color;
}
