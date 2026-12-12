// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ⊕ → РАСМ КАШИДАН.
// Боло: ↶ бекор, 🗑 тоза, "Фиристодан". Мобайн: варақи расм. Поён: рангҳо + ғафсии қалам.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// ⊕ → Расм кашидан: корбар бо ангушт/муш расм мекашад, баъд PNG ба чат
// ҳамчун сурат фиристода мешавад (sendFileBytes).
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/shared/design/dark_scope.dart';

// ▶ Саҳифаро мекушояд; расмро (PNG) бармегардонад.
/// Саҳифаи расмкашӣ. PNG-ро бармегардонад ё null.
Future<Uint8List?> openDrawPage(BuildContext context) =>
    Navigator.of(context)
        .push<Uint8List>(MaterialPageRoute(builder: (_) => DrawPage()));

// ▶ Як хати кашидашуда (ранг, ғафсӣ, нуқтаҳо).
class _Stroke {
  final Color color;
  final double width;
  final List<Offset> points = [];
  _Stroke(this.color, this.width);
}

// ▶ САҲИФАИ РАСМ.
class DrawPage extends StatefulWidget {
  DrawPage({super.key});

  @override
  State<DrawPage> createState() => _DrawPageState();
}

class _DrawPageState extends State<DrawPage> {
  final _key = GlobalKey();
  final _strokes = <_Stroke>[];
  // Ранги қалам аз палитраи AppColors (+ сафед).
  static List<Color> get _colors => <Color>[
    ChatColors.white,
    ChatColors.primary,
    ChatColors.error,
    ChatColors.success,
    ChatColors.link,
    ChatColors.hint,
  ];
  Color _color = ChatColors.white;
  double _width = 6;
  bool _saving = false;

  // ▶ Тугмаи "Фиристодан": расм → PNG.
  Future<void> _done() async {
    if (_strokes.isEmpty) return;
    setState(() => _saving = true);
    final boundary =
        _key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (!mounted) return;
    Navigator.pop(context, data?.buffer.asUint8List());
  }

  // ▶ ТАРҲИ ЭКРАН: варақ + рангҳо.
  @override
  Widget build(BuildContext context) {
    return DarkScope(
      child: Scaffold(
        backgroundColor: ChatColors.background,
        appBar: AppBar(
          backgroundColor: ChatColors.background,
          title: Text(tr('Draw', 'Рисовать')),
          actions: [
            IconButton(
              tooltip: tr('Cancel', 'Отмена'),
              icon: const Icon(Icons.undo),
              onPressed: _strokes.isEmpty
                  ? null
                  : () => setState(() => _strokes.removeLast()),
            ),
            IconButton(
              tooltip: tr('Clear', 'Очистить'),
              icon: const Icon(Icons.delete_outline),
              onPressed: _strokes.isEmpty
                  ? null
                  : () => setState(() => _strokes.clear()),
            ),
            TextButton(
              onPressed: _strokes.isEmpty || _saving ? null : _done,
              child: Text(
                tr('Send', 'Отправить'),
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: RepaintBoundary(
                key: _key,
                child: GestureDetector(
                  onPanStart: (d) => setState(
                    () => _strokes.add(
                      _Stroke(_color, _width)..points.add(d.localPosition),
                    ),
                  ),
                  onPanUpdate: (d) =>
                      setState(() => _strokes.last.points.add(d.localPosition)),
                  child: CustomPaint(
                    painter: _Painter(_strokes),
                    size: Size.infinite,
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    for (final c in _colors)
                      GestureDetector(
                        onTap: () => setState(() => _color = c),
                        child: Container(
                          width: 30,
                          height: 30,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _color == c
                                  ? ChatColors.textPrimary
                                  : ChatColors.border,
                              width: _color == c ? 3 : 1,
                            ),
                          ),
                        ),
                      ),
                    Expanded(
                      child: Slider(
                        value: _width,
                        min: 2,
                        max: 24,
                        onChanged: (v) => setState(() => _width = v),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ▶ Хатҳоро дар экран мекашад.
class _Painter extends CustomPainter {
  final List<_Stroke> strokes;
  _Painter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    // Замина, то PNG шаффоф набошад.
    canvas.drawRect(Offset.zero & size, Paint()..color = ChatColors.background);
    for (final s in strokes) {
      final paint = Paint()
        ..color = s.color
        ..strokeWidth = s.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      if (s.points.length == 1) {
        canvas.drawCircle(
          s.points.first,
          s.width / 2,
          paint..style = PaintingStyle.fill,
        );
        continue;
      }
      final path = Path()..moveTo(s.points.first.dx, s.points.first.dy);
      for (final p in s.points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _Painter old) => true;
}
