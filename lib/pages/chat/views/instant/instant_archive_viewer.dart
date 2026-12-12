// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: АКСИ ФАВРИИ САБТШУДАИ МАН (аз архив), мисли Instagram:
//  1) аввал реаксияҳои дӯстон ҳамчун "борон" аз поён ба боло парвоз мекунанд;
//  2) баъд рӯйхати одамоне, ки реаксия гузоштанд (аватар + emoji, ном, ✈ → чат);
//  3) поён — тасмаи аксҳои дигар (пахш → гузариш).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/views/chat_room_view.dart';
import 'package:team3/pages/chat/widgets/user_avatar.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/shared/design/dark_scope.dart';

class InstantArchiveViewer extends StatefulWidget {
  /// Ҳамаи аксҳои архив (нав → кӯҳна) ва индекси акси кушода.
  final List<Map<String, dynamic>> items;
  final int index;

  const InstantArchiveViewer({
    super.key,
    required this.items,
    required this.index,
  });

  @override
  State<InstantArchiveViewer> createState() => _InstantArchiveViewerState();
}

class _InstantArchiveViewerState extends State<InstantArchiveViewer> {
  final _c = ChatController.instance;
  late int _i = widget.index;
  // Барои аз нав сар кардани анимация ҳангоми иваз кардани акс.
  int _burst = 0;
  // Swipe аз боло ба поён → пӯшидан.
  double _dragY = 0;
  bool _dragging = false;

  void _onDragEnd(DragEndDetails e) {
    if (_dragY > 120 || (e.primaryVelocity ?? 0) > 700) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _dragging = false;
      _dragY = 0;
    });
  }

  Map<String, dynamic> get _item => widget.items[_i];

  DateTime get _date =>
      DateTime.tryParse(_item['date']?.toString() ?? '') ?? DateTime.now();

  static List<String> get _months => tr(
    'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec',
    'янв. фев. мар. апр. мая июня июля авг. сен. окт. ноя. дек.',
  ).split(' ');

  late final _page = PageController(initialPage: widget.index);
  final _strip = ScrollController();
  static const _thumbW = 40.0, _thumbSelW = 50.0, _gap = 6.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _centerStrip(false));
  }

  @override
  void dispose() {
    _page.dispose();
    _strip.dispose();
    super.dispose();
  }

  // ▶ Акси дигар: аз swipe (onPageChanged) ё аз тасма (tap).
  void _select(int i, {bool fromPage = false}) {
    if (i == _i) return;
    setState(() {
      _i = i;
      _burst++;
    });
    if (!fromPage) {
      _page.animateToPage(
        i,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
    _centerStrip(true);
  }

  // ▶ Акси интихобшуда дар мобайни тасма.
  void _centerStrip(bool animate) {
    if (!_strip.hasClients) return;
    final p = _strip.position;
    final target =
        (_i * (_thumbW + _gap) + _thumbSelW / 2 - p.viewportDimension / 2)
            .clamp(0.0, p.maxScrollExtent);
    animate
        ? _strip.animateTo(
            target,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          )
        : _strip.jumpTo(target);
  }

  // ▶ ✈ → чат бо ҳамон одам.
  void _openChat(ChatItem chat) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          body: SafeArea(child: ChatRoomView(chat: chat)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = _date;

    final h = MediaQuery.sizeOf(context).height;
    return DarkScope(
      child: Scaffold(
        backgroundColor: ChatColors.background.withValues(
          alpha: (1 - _dragY / h * 1.5).clamp(0.3, 1.0),
        ),
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onVerticalDragStart: (_) => setState(() => _dragging = true),
          onVerticalDragUpdate: (e) =>
              setState(() => _dragY = (_dragY + e.delta.dy).clamp(0.0, h)),
          onVerticalDragEnd: _onDragEnd,
          child: AnimatedContainer(
            duration: Duration(milliseconds: _dragging ? 0 : 200),
            transform: Matrix4.translationValues(0, _dragY, 0),
            child: SafeArea(
              child: ListenableBuilder(
                listenable: _c,
                builder: (context, _) {
                  final reactors = _c.myInstantReactors(
                    _item['file']?.toString(),
                  );
                  return Stack(
                    children: [
                      Column(
                        children: [
                          // ✕   5 дек. 16:45
                          // ✕ дар чап, сана дар мобайн (Row — то бо ҳам наафтанд).
                          SizedBox(
                            height: 56,
                            child: Row(
                              children: [
                                const SizedBox(width: 4),
                                IconButton(
                                  tooltip: tr('Close', 'Закрыть'),
                                  icon: const Icon(Icons.close, size: 28),
                                  onPressed: () => Navigator.pop(context),
                                ),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${d.day} ${_months[d.month - 1]}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 16,
                                        ),
                                      ),
                                      Text(
                                        '${d.hour.toString().padLeft(2, '0')}:'
                                        '${d.minute.toString().padLeft(2, '0')}',
                                        style: TextStyle(
                                          color: ChatColors.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Ҳамвазни ✕, то сана дақиқ дар мобайн бошад.
                                const SizedBox(width: 52),
                              ],
                            ),
                          ),
                          // Акс — swipe чап/рост → акси дигар.
                          Expanded(
                            flex: 5,
                            child: PageView.builder(
                              controller: _page,
                              itemCount: widget.items.length,
                              onPageChanged: (i) => _select(i, fromPage: true),
                              itemBuilder: (_, i) => _photo(widget.items[i]),
                            ),
                          ),
                          // Одамон — баъд аз анимация пайдо мешаванд.
                          Expanded(
                            flex: 3,
                            child: _DelayedFade(
                              key: ValueKey('list$_burst'),
                              delay: Duration(
                                milliseconds: reactors.isEmpty ? 0 : 1400,
                              ),
                              child: reactors.isEmpty
                                  ? Center(
                                      child: Text(
                                        tr(
                                          "No reactions yet · sent to ${_item['sentTo'] ?? 0} people",
                                          "Реакций пока нет · отправлено: ${_item['sentTo'] ?? 0}",
                                        ),
                                        style: TextStyle(
                                          color: ChatColors.textSecondary,
                                        ),
                                      ),
                                    )
                                  : ListView(
                                      padding: const EdgeInsets.only(top: 8),
                                      children: [
                                        for (final r in reactors) _person(r),
                                      ],
                                    ),
                            ),
                          ),
                          // Тасмаи аксҳо (агар зиёда аз як бошад).
                          if (widget.items.length > 1) _thumbStrip(),
                        ],
                      ),
                      // Борони реаксияҳо — болои ҳама, пахшро намегирад.
                      if (reactors.isNotEmpty)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: _EmojiRain(
                              key: ValueKey('rain$_burst'),
                              emojis: [for (final r in reactors) r.emoji],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ▶ Як акс (мудаввар) + имзо.
  Widget _photo(Map<String, dynamic> item) {
    final caption = item['caption']?.toString() ?? '';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Center(
        child: AspectRatio(
          aspectRatio: 0.9,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(56),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  ApiEndpoints.file(item['file']?.toString()),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      Container(color: ChatColors.surface),
                ),
                if (caption.isNotEmpty)
                  Center(
                    child: Text(
                      caption.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ChatColors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        shadows: [
                          Shadow(
                            blurRadius: 8,
                            color: ChatColors.splashBackground,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ▶ ТАСМАИ ПОЁН (мисли Instagram): аксҳои хурди мудаввар, интихобшуда —
  //   калонтар бо ҳошияи сафед ва дар мобайн. Пахш → ҳамон акс.
  Widget _thumbStrip() {
    return SizedBox(
      height: 72,
      child: Center(
        child: ListView.separated(
          controller: _strip,
          shrinkWrap: true,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: widget.items.length,
          separatorBuilder: (_, _) => const SizedBox(width: _gap),
          itemBuilder: (_, i) {
            final sel = i == _i;
            return GestureDetector(
              onTap: () => _select(i),
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  width: sel ? _thumbSelW : _thumbW,
                  height: sel ? 56 : 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(sel ? 16 : 12),
                    border: Border.all(
                      color: sel ? ChatColors.white : ChatColors.transparent,
                      width: 2.5,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(sel ? 13 : 10),
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 250),
                      opacity: sel ? 1 : 0.55,
                      child: Image.network(
                        ApiEndpoints.file(widget.items[i]['file']?.toString()),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            Container(color: ChatColors.surface),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ▶ Як сатр: аватар (+ emoji) | ном, номи пурра | ✈.
  Widget _person(({ChatItem chat, String emoji}) r) {
    final u = r.chat.other;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: SizedBox(
        width: 52,
        height: 52,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            ClipOval(child: UserAvatar(image: u.image, size: 52)),
            Positioned(
              right: -4,
              bottom: -4,
              child: Text(r.emoji, style: const TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
      title: Text(
        u.userName,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: u.fullName.isEmpty || u.fullName == u.userName
          ? null
          : Text(u.fullName, style: TextStyle(color: ChatColors.textSecondary)),
      trailing: IconButton(
        tooltip: tr('Write', 'Написать'),
        icon: const Icon(Icons.send_outlined),
        onPressed: () => _openChat(r.chat),
      ),
    );
  }
}

// ▶ Кӯдакро пас аз [delay] бо fade нишон медиҳад.
class _DelayedFade extends StatefulWidget {
  final Duration delay;
  final Widget child;
  const _DelayedFade({super.key, required this.delay, required this.child});

  @override
  State<_DelayedFade> createState() => _DelayedFadeState();
}

class _DelayedFadeState extends State<_DelayedFade> {
  bool _show = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) setState(() => _show = true);
    });
  }

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    duration: const Duration(milliseconds: 400),
    opacity: _show ? 1 : 0,
    child: AnimatedSlide(
      duration: const Duration(milliseconds: 400),
      offset: _show ? Offset.zero : const Offset(0, 0.08),
      child: widget.child,
    ),
  );
}

// ▶ БОРОНИ EMOJI: реаксияҳо аз поён ба боло парвоз мекунанд ва хира мешаванд.
class _EmojiRain extends StatefulWidget {
  final List<String> emojis;
  const _EmojiRain({super.key, required this.emojis});

  @override
  State<_EmojiRain> createState() => _EmojiRainState();
}

class _EmojiRainState extends State<_EmojiRain>
    with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..forward();

  // Ҳар зарра: emoji, x (0..1), таъхир, андоза, лағжиш, суръат.
  late final List<(String, double, double, double, double, double)> _p = () {
    final rnd = math.Random();
    final n = (widget.emojis.length * 10).clamp(18, 40);
    return [
      for (var i = 0; i < n; i++)
        (
          widget.emojis[i % widget.emojis.length],
          rnd.nextDouble(),
          rnd.nextDouble() * 0.45,
          22 + rnd.nextDouble() * 20,
          (rnd.nextDouble() - 0.5) * 0.15,
          0.9 + rnd.nextDouble() * 0.5,
        ),
    ];
  }();

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, box) => AnimatedBuilder(
        animation: _a,
        builder: (_, _) {
          final t = _a.value;
          return Stack(
            children: [
              for (final p in _p)
                if (t > p.$3)
                  () {
                    final k = ((t - p.$3) / (1 - p.$3) * p.$6).clamp(0.0, 1.0);
                    final y = box.maxHeight * (1.05 - k * 1.15);
                    final x =
                        box.maxWidth *
                        (p.$2 + p.$5 * math.sin(k * math.pi * 2)).clamp(
                          0.0,
                          0.95,
                        );
                    final o = k < 0.75 ? 1.0 : (1 - k) / 0.25;
                    return Positioned(
                      left: x,
                      top: y,
                      child: Opacity(
                        opacity: o.clamp(0.0, 1.0),
                        child: Transform.rotate(
                          angle: p.$5 * 4 * math.sin(k * math.pi),
                          child: Text(p.$1, style: TextStyle(fontSize: p.$4)),
                        ),
                      ),
                    );
                  }(),
            ],
          );
        },
      ),
    );
  }
}
