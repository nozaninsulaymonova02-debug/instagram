// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: НИГОҲИ СТОРИС аз чат (пахш ба аватари ҳалқадор).
// Боло: хатҳои пешрафт, аватар, логин, вақт, X.
// Мобайн: сурат (5 сония) ё видео. Пахш дар рост → баъдӣ, дар чап → пештара.
// Ҳар сторис "дида" қайд мешавад (дастгоҳ + /Story/add-story-view).
// Эзоҳ: саҳифаи асосии Stories-ро Nozanin месозад; ин нигоҳи кӯтоҳ барои чат аст.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
import 'dart:async';

import 'package:flutter/material.dart';

import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/models/story_item.dart';
import 'package:team3/pages/chat/widgets/reel_player.dart';
import 'package:team3/pages/chat/widgets/time_ago.dart';
import 'package:team3/pages/chat/widgets/user_avatar.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/shared/design/dark_scope.dart';

// ▶ Сторисҳои корбарро мекушояд (аз аввалин нодида сар мешавад).
Future<void> openStories(BuildContext context, ChatUser user) {
  return Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => StoryViewerPage(user: user)));
}

class StoryViewerPage extends StatefulWidget {
  final ChatUser user;
  const StoryViewerPage({super.key, required this.user});

  @override
  State<StoryViewerPage> createState() => _StoryViewerPageState();
}

class _StoryViewerPageState extends State<StoryViewerPage>
    with SingleTickerProviderStateMixin {
  final _c = ChatController.instance;
  late final List<StoryItem> _items = _c.storiesOf(widget.user.id);
  late final _progress =
      AnimationController(vsync: this, duration: const Duration(seconds: 5))
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) _next();
        });
  int _i = 0;

  @override
  void initState() {
    super.initState();
    if (_items.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => Navigator.of(context).pop(),
      );
      return;
    }
    // Аз аввалин сториси нодида сар мекунем (агар ҳама дида — аз аввал).
    final first = _items.indexWhere((s) => !_c.isStoryViewed(s.id));
    _i = first < 0 ? 0 : first;
    _show();
  }

  // ▶ Сториси ҷориро нишон медиҳад ва "дида" қайд мекунад.
  void _show() {
    final s = _items[_i];
    unawaited(_c.markStoryViewed(s));
    _progress
      ..duration = Duration(seconds: s.isVideo ? 15 : 5)
      ..forward(from: 0);
    setState(() {});
  }

  // ▶ Ба сториси баъдӣ (ё пӯшидан дар охир).
  void _next() {
    if (_i + 1 < _items.length) {
      _i++;
      _show();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  // ▶ Ба сториси пештара.
  void _prev() {
    if (_i > 0) _i--;
    _show();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty)
      return const Scaffold(backgroundColor: ChatColors.black);
    final s = _items[_i];
    return DarkScope(
      child: Scaffold(
        backgroundColor: ChatColors.black,
        body: SafeArea(
          child: GestureDetector(
            // ▶ Пахш: чап → пештара, рост → баъдӣ. Пахши дароз → таваққуф.
            onTapUp: (d) {
              final w = MediaQuery.of(context).size.width;
              d.globalPosition.dx < w / 3 ? _prev() : _next();
            },
            onLongPressStart: (_) => _progress.stop(),
            onLongPressEnd: (_) => _progress.forward(),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Медиа
                Center(
                  child: s.isVideo
                      ? ReelPlayer(key: ValueKey(s.id), fileName: s.file)
                      : Image.network(
                          ApiEndpoints.file(s.file),
                          key: ValueKey(s.id),
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Text(
                            tr('Story unavailable', 'История недоступна'),
                            style: TextStyle(color: ChatColors.textSecondary),
                          ),
                        ),
                ),
                // Боло: хатҳои пешрафт + муаллиф
                Positioned(
                  left: 8,
                  right: 8,
                  top: 8,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          for (var k = 0; k < _items.length; k++)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
                                child: AnimatedBuilder(
                                  animation: _progress,
                                  builder: (_, _) => LinearProgressIndicator(
                                    minHeight: 2.5,
                                    borderRadius: BorderRadius.circular(2),
                                    value: k < _i
                                        ? 1
                                        : (k == _i ? _progress.value : 0),
                                    backgroundColor: ChatColors.white24,
                                    color: ChatColors.white,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          UserAvatar(image: widget.user.image, size: 32),
                          const SizedBox(width: 8),
                          Text(
                            widget.user.userName,
                            style: const TextStyle(
                              color: ChatColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            timeAgo(s.createdAt),
                            style: const TextStyle(color: ChatColors.white70),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: ChatColors.white,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
