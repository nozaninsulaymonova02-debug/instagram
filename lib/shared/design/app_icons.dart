import 'package:flutter/material.dart' show Icons, IconData;

/// Иконаҳои борик мисли Instagram (шрифти Phosphor, MIT — assets/fonts).
/// Дар саҳифаҳо ба ҷои `Icons.*` инҳоро истифода баред, то ҳама ҷо як хел бошад.
/// Икона лозим шуд — ба Team lead гӯед (codepoint аз phosphoricons.com).
class AppIcons {
  AppIcons._();

  static const String _regular = 'PhosphorRegular';
  static const String _fill = 'PhosphorFill';
  static const String _bold = 'PhosphorBold';

  // Менюи поён
  static const IconData home = IconData(0xe2c2, fontFamily: _regular);
  static const IconData homeActive = IconData(0xe2c2, fontFamily: _fill);
  static const IconData search = IconData(0xe30c, fontFamily: _regular);
  static const IconData searchActive = IconData(0xe30c, fontFamily: _bold);
  static const IconData add = IconData(0xed4a, fontFamily: _regular);
  // Reels — ▶ дар чоркунҷаи мудаввар (мисли Instagram).
  static const IconData reels = IconData(0xe4fc, fontFamily: _regular);
  static const IconData reelsActive = IconData(0xe4fc, fontFamily: _fill);
  static const IconData messages = IconData(0xe398, fontFamily: _regular);
  static const IconData messagesActive = IconData(0xe398, fontFamily: _fill);
  static const IconData profile = IconData(0xe4c4, fontFamily: _regular);
  static const IconData profileActive = IconData(0xe4c4, fontFamily: _fill);

  // Пост
  static const IconData like = IconData(0xe2a8, fontFamily: _regular);
  static const IconData liked = IconData(0xe2a8, fontFamily: _fill);
  static const IconData comment = IconData(0xe168, fontFamily: _regular);
  static const IconData share = IconData(0xe398, fontFamily: _regular);
  static const IconData save = IconData(0xe0ea, fontFamily: _regular);
  static const IconData saved = IconData(0xe0ea, fontFamily: _fill);
  static const IconData more = IconData(0xe1fe, fontFamily: _bold);

  // Умумӣ
  static const IconData messenger = IconData(0xe6d8, fontFamily: _regular);
  static const IconData chevronDown = IconData(0xe136, fontFamily: _bold);
  static const IconData back = IconData(0xe138, fontFamily: _regular);
  static const IconData close = IconData(0xe4f6, fontFamily: _regular);
  static const IconData delete = IconData(0xe4a6, fontFamily: _regular);
  static const IconData views = IconData(0xe220, fontFamily: _regular);
  static const IconData camera = IconData(0xe10e, fontFamily: _regular);
  static const IconData muted = IconData(0xe45a, fontFamily: _fill);
  static const IconData unmuted = IconData(0xe44a, fontFamily: _fill);
  static const IconData play = IconData(0xe3d0, fontFamily: _fill);
  static const IconData done = IconData(0xe184, fontFamily: _regular);

  // Саҳифаҳои дигар (Explore, Reels, Messages, Profile)
  static const IconData plus = IconData(0xe3d4, fontFamily: _regular);
  static const IconData filter = IconData(0xe434, fontFamily: _regular);
  static const IconData repost = IconData(0xe3f6, fontFamily: _regular);
  static const IconData newMessage = IconData(0xe34c, fontFamily: _regular);
  static const IconData menu = IconData(0xe2f0, fontFamily: _regular);
  static const IconData moreLines = IconData(0xe21c, fontFamily: _regular);
  static const IconData lock = IconData(0xe308, fontFamily: _regular);
  static const IconData threads = IconData(0xe0ac, fontFamily: _regular);
  static const IconData grid = Icons.grid_on;
  static const IconData tagged = IconData(0xe4d4, fontFamily: _regular);
  static const IconData addPerson = IconData(0xe4d0, fontFamily: _regular);
  static const IconData mic = IconData(0xe326, fontFamily: _regular);
  static const IconData image = IconData(0xe2ca, fontFamily: _regular);
  static const IconData phone = IconData(0xe3b8, fontFamily: _regular);
  static const IconData video = IconData(0xe4da, fontFamily: _regular);
  static const IconData music = IconData(0xe33e, fontFamily: _regular);
  static const IconData smile = IconData(0xe436, fontFamily: _regular);
  static const IconData plusCircle = IconData(0xe3d6, fontFamily: _regular);
  static const IconData settings = IconData(0xe270, fontFamily: _regular);
  static const IconData pause = IconData(0xe39e, fontFamily: _fill);
  static const IconData verified = IconData(0xe184, fontFamily: _fill);
}
