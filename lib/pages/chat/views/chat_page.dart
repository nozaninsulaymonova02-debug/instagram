// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: САҲИФАИ АСОСИИ ЧАТ — рӯйхати чатҳо.
// Аз боло ба поён: сарлавҳа (username ⌄, ✎) → ҷустуҷӯ → заметкаҳо
// → "Паёмҳо / Дархостҳо" → рӯйхати чатҳо (ё тавсияҳо, агар чат набошад).
// Компютер (≥800px): чап — рӯйхат, рост — чати кушода. Телефон: чат дар саҳифаи нав.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Рӯйхати чатҳо: сарлавҳа (логин + ✎), ҷустуҷӯ, заметка, паёмҳо.
// Экрани васеъ (≥ 800px, масалан Chrome): рӯйхат дар чап, чат дар рост.
// Экрани хурд (телефон): чат дар саҳифаи алоҳида кушода мешавад.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:team3/pages/chat/widgets/account_switcher.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/views/chat_room_view.dart';
import 'package:team3/pages/chat/views/instant/instants_stack_button.dart';
import 'package:team3/pages/chat/widgets/chat_tile.dart';
import 'package:team3/pages/chat/widgets/recommendations_list.dart';
import 'package:team3/pages/chat/widgets/new_message_dialog.dart';
import 'package:team3/pages/chat/widgets/notes_row.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/pages/chat/widgets/chat_banner.dart';
import 'package:team3/pages/chat/views/call/call_page.dart';

// ▶ САҲИФАИ ЧАТ (таби ✈ дар bottom bar / sidebar).
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage>
    with IncomingCallListener, ChatBannerHost {
  static const _wideBreakpoint = 800.0;

  final _c = ChatController.instance;
  final _search = TextEditingController();
  ChatItem? _selected;
  bool _showRequests = false;
  // Категория (танҳо вақте аккаунт кушода аст).
  _ChatTab _tab = _ChatTab.all;
  void _selectTab(_ChatTab t) => setState(() => _tab = t);
  void _openRequests() => setState(() => _showRequests = true);

  @override
  void initState() {
    super.initState();
    _c.startPolling(interval: const Duration(seconds: 10));
  }

  @override
  void dispose() {
    _c.stopPolling();
    _search.dispose();
    super.dispose();
  }

  // ▶ Экрани калон (компютер) аст?
  bool _isWide(BuildContext context) =>
      MediaQuery.of(context).size.width >= _wideBreakpoint;

  // ▶ Пахш ба чат: компютер — дар тарафи рост, телефон — саҳифаи нав.
  void _open(ChatItem chat) {
    if (_isWide(context)) {
      setState(() => _selected = chat);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => Scaffold(
            body: SafeArea(child: ChatRoomView(chat: chat)),
          ),
        ),
      );
    }
  }

  // ▶ Тугмаи ✎ "Паёми нав": интихоби корбар → чат.
  Future<void> _newMessage() async {
    final chat = await showNewMessageDialog(context);
    if (chat != null && mounted) _open(chat);
  }

  // ▶ ТАҚСИМИ ЭКРАН: рӯйхат (чап) + чат (рост) дар компютер.
  @override
  Widget build(BuildContext context) {
    final wide = _isWide(context);
    // ⊞ "Аксҳои фаврӣ" дар поён-рост (мисли Instagram): ҳамаи аксҳои дӯстон
    // дар як ҷо + рақами нодидаҳо. Акси нав — аз дохили ҳамон саҳифа (телефон).
    return Scaffold(
      // Кортҳои каҷи аксҳои фаврӣ дар кунҷи поён-рост (мисли Instagram).
      // Менюи поёни шинокунанда (ҳаб) болои саҳифа аст — тугмаро аз он боло
      // мебарем (Flutter FAB-ро танҳо аз канори экран ҷой медиҳад).
      floatingActionButton: _showRequests
          ? null
          : Padding(
              padding: EdgeInsets.only(
                bottom: math.max(
                  0,
                  MediaQuery.paddingOf(context).bottom -
                      MediaQuery.viewPaddingOf(context).bottom,
                ),
              ),
              child: const InstantsStackButton(),
            ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _c,
          builder: (context, _) {
            // Агар чати интихобшуда нест шуда бошад.
            if (_selected != null && _c.chatById(_selected!.chatId) == null) {
              _selected = null;
            }
            final list = _buildList(wide);
            if (!wide) return list;
            return Row(
              children: [
                SizedBox(width: 400, child: list),
                VerticalDivider(width: 1, color: ChatColors.divider),
                Expanded(
                  child: _selected == null
                      ? _EmptyState(onNew: _newMessage)
                      : ChatRoomView(
                          key: ValueKey(_selected!.chatId),
                          chat: _selected!,
                          showBack: false,
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ▶ РӮЙХАТИ ЧАТҲО: сарлавҳа, ҷустуҷӯ, заметка, табҳо, чатҳо.
  Widget _buildList(bool wide) {
    final q = _search.text.trim().toLowerCase();
    final tabs = _c.publicAccount && !_showRequests;
    final source = _showRequests
        ? _c.requests
        : !tabs || _tab == _ChatTab.all
        ? _c.chats
        : _tab == _ChatTab.primary
        ? _c.primaryChats
        : _c.generalChats;
    final chats = source
        .where(
          (c) =>
              q.isEmpty ||
              c.other.userName.toLowerCase().contains(q) ||
              c.other.displayName.toLowerCase().contains(q),
        )
        .toList();

    return CustomScrollView(
      slivers: [
        // Сарлавҳа: ← логин        ✎
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
            child: Row(
              children: [
                if (_showRequests)
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => setState(() => _showRequests = false),
                  )
                else if (Navigator.of(context).canPop())
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.of(context).pop(),
                  )
                else
                  const SizedBox(width: 12),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      // username ⌄ → иваз кардани аккаунт
                      onTap: _showRequests
                          ? null
                          : () => showAccountSwitcher(context),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              _showRequests
                                  ? tr('Requests', 'Запросы')
                                  : _c.myUserName,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: ChatColors.textPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (!_showRequests)
                            Icon(
                              Icons.keyboard_arrow_down,
                              color: ChatColors.textPrimary,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: tr('New message', 'Новое сообщение'),
                  icon: const Icon(Icons.edit_square, size: 26),
                  onPressed: _newMessage,
                ),
              ],
            ),
          ),
        ),
        // Ҷустуҷӯ
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: ChatColors.textPrimary),
              decoration: InputDecoration(
                hintText: tr('Search', 'Поиск'),
                prefixIcon: Icon(Icons.search, color: ChatColors.hint),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: Icon(
                          Icons.close,
                          size: 18,
                          color: ChatColors.hint,
                        ),
                        onPressed: () => setState(_search.clear),
                      ),
                filled: true,
                fillColor: ChatColors.tonalButton,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
        // Заметка
        if (q.isEmpty && !_showRequests)
          const SliverToBoxAdapter(child: NotesRow()),
        // Аккаунти кушода: [Ҳама] [Асосӣ] [Умумӣ] [Дархостҳо >] (мисли Instagram).
        if (tabs)
          SliverToBoxAdapter(child: _categoryChips())
        // "Паёмҳо ······ Дархостҳо"
        else if (!_showRequests)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      tr('Messages', 'Сообщения'),
                      style: TextStyle(
                        color: ChatColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _showRequests = true),
                    child: Text(
                      _c.requestCount > 0
                          ? tr(
                              'Requests (${_c.requestCount})',
                              'Запросы (${_c.requestCount})',
                            )
                          : tr('Requests', 'Запросы'),
                      style: TextStyle(
                        color: ChatColors.link,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                tr(
                  "Messages from people you don't follow. They won't know you've seen it until you accept.",
                  'Сообщения от людей, на которых вы не подписаны. Они не узнают, что вы его видели, пока вы не примете запрос.',
                ),
                style: TextStyle(color: ChatColors.textSecondary, fontSize: 13),
              ),
            ),
          ),
        if (_c.loading && !_c.loadedOnce)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_c.error != null && chats.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                _c.error!,
                style: const TextStyle(color: ChatColors.error),
              ),
            ),
          )
        else if (chats.isEmpty && q.isEmpty && !_showRequests)
          // Чат нест → тавсияҳо: "Аккаунтҳо барои обуна"
          const SliverToBoxAdapter(child: RecommendationsList())
        else if (chats.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                q.isNotEmpty
                    ? tr('No results found', 'Ничего не найдено')
                    : (_showRequests
                          ? tr('No requests', 'Нет запросов')
                          : tr('No messages yet', 'Сообщений пока нет')),
                style: TextStyle(color: ChatColors.textSecondary),
              ),
            ),
          )
        else
          SliverList.builder(
            itemCount: chats.length,
            itemBuilder: (_, i) {
              final chat = chats[i];
              return ChatTile(
                chat: chat,
                selected: wide && _selected?.chatId == chat.chatId,
                onTap: () => _open(chat),
              );
            },
          ),
      ],
    );
  }
}

enum _ChatTab {
  all,
  primary,
  general;

  String get label => switch (this) {
    all => tr('All', 'Все'),
    primary => tr('Primary', 'Основные'),
    general => tr('General', 'Общие'),
  };
}

extension on _ChatPageState {
  // ▶ ТАБҲОИ КАТЕГОРИЯ: интихобшуда — кабуди мулоим, дигарҳо — хокистарӣ.
  Widget _categoryChips() {
    Widget chip(
      String text,
      bool active,
      VoidCallback onTap, {
      bool arrow = false,
    }) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: active
            ? ChatColors.primary.withValues(alpha: 0.18)
            : ChatColors.tonalButton,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  text,
                  style: TextStyle(
                    color: active ? ChatColors.link : ChatColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (arrow)
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: ChatColors.textPrimary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        children: [
          for (final t in _ChatTab.values)
            chip(t.label, t == _tab, () => _selectTab(t)),
          chip(
            _c.requestCount > 0
                ? tr('Requests (${_c.requestCount})', 'Запросы (${_c.requestCount})')
                : tr('Requests', 'Запросы'),
            false,
            _openRequests,
            arrow: true,
          ),
        ],
      ),
    );
  }
}

// ▶ Вақте чат интихоб нашудааст (тарафи рост дар компютер).
class _EmptyState extends StatelessWidget {
  final VoidCallback onNew;
  const _EmptyState({required this.onNew});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: ChatColors.textPrimary, width: 2),
            ),
            child: const Icon(Icons.send_outlined, size: 44),
          ),
          const SizedBox(height: 16),
          Text(
            tr('Your messages', 'Ваши сообщения'),
            style: TextStyle(
              color: ChatColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            tr(
              'Send private photos and messages to a friend',
              'Отправляйте личные фото и сообщения друзьям',
            ),
            style: TextStyle(color: ChatColors.textSecondary),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onNew,
            style: FilledButton.styleFrom(
              backgroundColor: ChatColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              tr('Send message', 'Отправить сообщение'),
              style: TextStyle(
                color: ChatColors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
