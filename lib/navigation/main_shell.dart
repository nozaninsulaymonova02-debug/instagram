import 'package:flutter/material.dart';
import 'package:team3/pages/chat/views/chat_page.dart';
import 'package:team3/pages/explore/views/explore_view.dart';
import 'package:team3/pages/home_page/views/home_view.dart';
import 'package:team3/pages/profile/views/profile_view.dart';
import 'package:team3/pages/reels/views/reels_view.dart';
import 'package:team3/pages/stories/views/stories_bar_view.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/helpers/json_reader.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Менюи поёни ҳамвор мисли Instagram-и ҳозира: Home · Reels · Messages · Search · Profile.
/// «➕» (пости нав) дар AppBar-и Home аст.
/// Сатри stories ба Home ҳамчун `header` дода мешавад — Home stories-ро import намекунад.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.tabs, this.initialTab = 0});

  /// Таби аввал (барои тестҳо).
  final int initialTab;

  /// Барои тестҳо/скриншотҳо: 5 таб (Home, Reels, Messages, Search, Profile).
  final List<Widget>? tabs;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _tab = widget.initialTab;

  /// Расми профили ман — барои доираи таби Profile.
  String? _myImage;

  static const List<Widget> _tabs = [
    HomeView(header: StoriesBarView()),
    ReelsView(),
    ChatPage(),
    ExploreView(),
    ProfileView(),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.tabs == null) _loadMyImage();
  }

  Future<void> _loadMyImage() async {
    try {
      final data = await ApiClient.instance.get('/UserProfile/get-my-profile');
      final image = JsonReader.string(JsonReader.map(data), const [
        'image',
        'avatar',
        'userPhoto',
      ]);
      if (mounted && image != _myImage) setState(() => _myImage = image);
    } catch (_) {
      // Расм набошад — доираи холӣ мемонад.
    }
  }

  void _select(int i) {
    setState(() => _tab = i);
    // Баъд аз иваз кардани расм дар Profile — доира нав мешавад.
    if (i == 4 && widget.tabs == null) _loadMyImage();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = widget.tabs ?? _tabs;
    // Дар Reels — сатри ҳамвор (видео то меню); дар дигар табҳо —
    // ҳаби мудаввари шинокунанда мисли Instagram-и нав.
    final flat = _tab == 1;
    return Scaffold(
      // Ҳаб болои саҳифа «шино мекунад»; баландии он ба padding.bottom илова мешавад.
      extendBody: !flat,
      body: IndexedStack(index: _tab, children: tabs),
      bottomNavigationBar: flat ? _flatBar(tabs.length) : _pillBar(tabs.length),
    );
  }

  Row _items(int count) => Row(
    children: [
      for (var i = 0; i < count; i++)
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _select(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              // Таби интихобшуда дар ҳаб заминаи равшантар мегирад.
              decoration: BoxDecoration(
                color: i == _tab && _tab != 1
                    ? AppColors.inputFill
                    : AppColors.transparent,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Center(child: _button(i, selected: i == _tab)),
            ),
          ),
        ),
    ],
  );

  /// Reels: менюи ҳамвор, саҳифаро намепӯшонад.
  Widget _flatBar(int count) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.background,
      border: Border(top: BorderSide(color: AppColors.divider, width: 0.5)),
    ),
    child: SafeArea(
      top: false,
      child: SizedBox(height: 52, child: _items(count)),
    ),
  );

  /// Дигар табҳо: ҳаби мудаввари шинокунанда.
  Widget _pillBar(int count) => SafeArea(
    minimum: const EdgeInsets.only(bottom: AppSizes.m),
    child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        // Дар экрани васеъ (компютер) ҳаб дар марказ мемонад.
        constraints: const BoxConstraints(maxWidth: 520),
        child: Container(
          height: 62,
          // `top` — фосила байни охирин сатри саҳифа ва ҳаб (дар ҳамаи табҳо:
          // баландии ҳаб бо ин фосила ба padding.bottom-и саҳифа илова мешавад).
          margin: const EdgeInsets.fromLTRB(
            AppSizes.l,
            AppSizes.m,
            AppSizes.l,
            0,
          ),
          padding: const EdgeInsets.all(AppSizes.s - 2),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: AppColors.divider, width: 0.5),
            boxShadow: [BoxShadow(color: AppColors.overlay, blurRadius: 16)],
          ),
          child: _items(count),
        ),
      ),
    ),
  );

  Widget _button(int i, {required bool selected}) {
    if (i == 4) {
      // Profile — доираи расм, интихобшуда бо ҳалқаи сафед.
      return Container(
        padding: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.textPrimary : AppColors.transparent,
            width: 1.5,
          ),
        ),
        child: AvatarView(image: _myImage, size: 28),
      );
    }
    final icon = switch (i) {
      0 => selected ? AppIcons.homeActive : AppIcons.home,
      1 => selected ? AppIcons.reelsActive : AppIcons.reels,
      2 => selected ? AppIcons.messagesActive : AppIcons.messages,
      _ => selected ? AppIcons.searchActive : AppIcons.search,
    };
    return Icon(icon, size: AppSizes.icon + 3, color: AppColors.textPrimary);
  }
}
