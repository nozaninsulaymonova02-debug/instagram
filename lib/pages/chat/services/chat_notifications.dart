// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ОГОҲИИ СИСТЕМАВӢ дар телефон (Android / iOS) — мисли Instagram:
//  «ibrohim · салом» дар панели огоҳиҳо, вақте барнома дар пасзамина аст.
//  Пахш → ҳамон чат кушода мешавад (taps → chatId).
// Сервер push надорад: паёмҳо бо polling меоянд, бинобар ин огоҳӣ танҳо
// то вақте меояд, ки барнома (ҳатто дар пасзамина) зинда аст.
// Дар web — WebNotifier (огоҳии браузер).
// ==========================================================
import 'dart:async';
import 'package:team3/shared/i18n/app_language.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class ChatNotifications {
  ChatNotifications._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  /// Пахш ба огоҳӣ → chatId.
  static final taps = StreamController<int>.broadcast();

  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  // ▶ Як бор: танзим + иҷозат (Android 13+ мепурсад).
  static Future<void> init() async {
    if (_ready || !supported) return;
    _ready = true;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
        onDidReceiveNotificationResponse: (r) {
          final id = int.tryParse(r.payload ?? '');
          if (id != null) taps.add(id);
        },
      );
      // Барнома пӯшида буд ва аз огоҳӣ кушода шуд → ҳамон чат.
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        final id = int.tryParse(launch?.notificationResponse?.payload ?? '');
        if (id != null) taps.add(id);
      }
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } catch (_) {
      _ready = false;
    }
  }

  // ▶ ОГОҲӢ: сарлавҳа — ном, матн — паём. Як огоҳӣ барои ҳар чат (нав иваз мекунад).
  static Future<void> show(int chatId, String title, String body) async {
    if (!supported) return;
    await init();
    try {
      await _plugin.show(
        id: chatId,
        title: title,
        body: body,
        payload: '$chatId',
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'chat_messages',
            tr('Messages', 'Сообщения'),
            channelDescription: tr('New chat messages', 'Новые сообщения в чате'),
            importance: Importance.high,
            priority: Priority.high,
            category: AndroidNotificationCategory.message,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
    } catch (_) {}
  }

  // ▶ Чат кушода шуд → огоҳии он аз панел нест мешавад.
  static Future<void> clear(int chatId) async {
    if (!supported || !_ready) return;
    try {
      await _plugin.cancel(id: chatId);
    } catch (_) {}
  }
}
