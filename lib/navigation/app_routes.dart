import 'package:flutter/material.dart';
import 'package:team3/navigation/main_shell.dart';
import 'package:team3/pages/chat/views/chat_page.dart';
import 'package:team3/pages/home_page/views/post_details_view.dart';
import 'package:team3/pages/login_register/views/login_view.dart';
import 'package:team3/pages/login_register/views/register_view.dart';
import 'package:team3/pages/profile/views/new_post_view.dart';
import 'package:team3/pages/profile/views/profile_view.dart';
import 'package:team3/pages/reels/views/reels_view.dart';
import 'package:team3/pages/settings/views/settings_view.dart';
import 'package:team3/pages/stories/views/story_viewer_view.dart';

/// ЯГОНА ҷое, ки саҳифаҳо ҳамдигарро мешиносанд.
/// Саҳифа ба саҳифаи дигар ТАНҲО бо `Navigator.pushNamed(context, AppRoutes.x, arguments: ...)` меравад.
/// Route-и нав лозим шуд — ба Team lead гӯед.
class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String shell = '/';
  static const String storyViewer = '/story'; // arguments: String userId
  static const String postDetails = '/post'; // arguments: int postId
  static const String chats = '/chats';
  static const String profile = '/profile'; // arguments: String userId
  static const String newPost = '/new-post';
  static const String reels = '/reels'; // arguments: int postId (аз Home)
  static const String settings = '/settings';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    final Widget page = switch (settings.name) {
      login => const LoginView(),
      register => const RegisterView(),
      shell => const MainShell(),
      storyViewer => StoryViewerView(userId: args as String),
      postDetails => PostDetailsView(postId: args as int),
      chats => const Scaffold(body: SafeArea(child: ChatPage())),
      profile => ProfileView(userId: args as String?),
      newPost => const NewPostView(),
      reels => ReelsView(initialPostId: args as int?),
      AppRoutes.settings => const SettingsView(),
      _ => const LoginView(),
    };
    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
