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
    return Scaffold(
      body: IndexedStack(index: _tab, children: tabs),
      // Менюи ҳамвор мисли Instagram — саҳифаро намепӯшонад.
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.divider, width: 0.5)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 52,
            child: Row(
              children: [
                for (var i = 0; i < tabs.length; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _select(i),
                      child: Center(child: _button(i, selected: i == _tab)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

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
