// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ХОТИРАИ ДАСТГОҲ барои чизҳое, ки backend API надорад:
// хондашуда, pin, mute, блок, реаксия, лақаб, дархостҳои қабулшуда, дӯстони наздик,
// тавсияҳои пӯшида, таърихи аксҳои фаврӣ, заметка.
// Ҳар калид бо userId: "chat_<userId>_<ном>" — аккаунтҳо омехта намешаванд.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Backend "хондашуда", "pin", "mute" ва "заметка"-ро нигоҳ намедорад,
// бинобар ин онҳо дар худи дастгоҳ (SharedPreferences) сабт мешаванд.
// Калидҳо бо userId ҷудо шудаанд, то ду аккаунт дар як дастгоҳ омехта нашаванд.
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:team3/shared/token/token_storage.dart';

class ChatLocalStore {
  final String userId;
  ChatLocalStore(this.userId);

  String _k(String name) => 'chat_${userId}_$name';

  Future<SharedPreferences> get _p => SharedPreferences.getInstance();

  // --- охирин паёми дидашуда дар ҳар чат ---
  // ▶ ОХИРИН ПАЁМИ ДИДАШУДА дар ҳар чат (барои badge).
  Future<Map<int, int>> lastSeen() async {
    final raw = (await _p).getString(_k('last_seen'));
    if (raw == null) return {};
    final m = jsonDecode(raw) as Map<String, dynamic>;
    return m.map((k, v) => MapEntry(int.parse(k), v as int));
  }

  Future<void> saveLastSeen(Map<int, int> map) async => (await _p).setString(
    _k('last_seen'),
    jsonEncode(map.map((k, v) => MapEntry(k.toString(), v))),
  );

  // ▶ Оё бори аввал аст (бори аввал ҳама хондашуда ҳисоб мешавад).
  /// Бори аввал ҳамаи паёмҳои кӯҳна "хондашуда" ҳисоб мешаванд.
  Future<bool> isInitialized() async =>
      (await _p).getBool(_k('initialized')) ?? false;

  Future<void> setInitialized() async =>
      (await _p).setBool(_k('initialized'), true);

  // --- pin / mute ---
  // ▶ Ёрирасон: рӯйхати ID-ҳо.
  Future<Set<int>> _ids(String name) async =>
      ((await _p).getStringList(_k(name)) ?? []).map(int.parse).toSet();

  Future<void> _saveIds(String name, Set<int> ids) async =>
      (await _p).setStringList(_k(name), ids.map((e) => '$e').toList());

  // ▶ Чатҳои PIN-шуда.
  Future<Set<int>> pinned() => _ids('pinned');
  Future<void> savePinned(Set<int> ids) => _saveIds('pinned', ids);

  // ▶ Чатҳои MUTE-шуда.
  Future<Set<int>> muted() => _ids('muted');
  Future<void> saveMuted(Set<int> ids) => _saveIds('muted', ids);

  // ▶ Чатҳои БЛОК-шуда.
  Future<Set<int>> blocked() => _ids('blocked');
  Future<void> saveBlocked(Set<int> ids) => _saveIds('blocked', ids);

  // --- Map<int, String>: реаксияҳо (messageId → emoji), лақабҳо (chatId → ном),
  //     паёми pin-шуда (chatId → messageId) ---
  // ▶ Ёрирасон: ID → матн.
  Future<Map<int, String>> _map(String name) async {
    final raw = (await _p).getString(_k(name));
    if (raw == null) return {};
    final m = jsonDecode(raw) as Map<String, dynamic>;
    return m.map((k, v) => MapEntry(int.parse(k), v.toString()));
  }

  Future<void> _saveMap(String name, Map<int, String> map) async =>
      (await _p).setString(
        _k(name),
        jsonEncode(map.map((k, v) => MapEntry(k.toString(), v))),
      );

  // ▶ РЕАКСИЯҲО: messageId → emoji.
  Future<Map<int, String>> reactions() => _map('reactions');
  Future<void> saveReactions(Map<int, String> m) => _saveMap('reactions', m);

  // ▶ ЛАҚАБҲО: chatId → ном.
  Future<Map<int, String>> nicknames() => _map('nicknames');
  Future<void> saveNicknames(Map<int, String> m) => _saveMap('nicknames', m);

  // ▶ ПАЁМҲОИ PIN-ШУДА: chatId → messageId.
  Future<Map<int, String>> pinnedMessages() => _map('pinned_messages');
  Future<void> savePinnedMessages(Map<int, String> m) =>
      _saveMap('pinned_messages', m);

  // ▶ ЧАТҲОИ «УМУМӢ» (корбар аз «Асосӣ» гузаронид).
  Future<Set<int>> generalChats() => _ids('general');
  Future<void> saveGeneralChats(Set<int> ids) => _saveIds('general', ids);

  // ▶ Аккаунт кушода аст? (Танзимот → Конфиденсиалӣ → «Закрытый аккаунт»;
  //   ҳамон калиди SharedPreferences, ки саҳифаи settings менависад.)
  Future<bool> isPublicAccount() async =>
      !((await _p).getBool('settings.${TokenStorage.userId}.private_account') ??
          false);

  // --- Дархостҳо: чатҳое, ки корбар қабул кард ---
  // ▶ Дархостҳое, ки "Қабул" шудаанд.
  Future<Set<int>> acceptedRequests() => _ids('accepted_requests');
  Future<void> saveAcceptedRequests(Set<int> ids) =>
      _saveIds('accepted_requests', ids);

  // --- Дӯстони наздик (userId-ҳо) ---
  // ▶ ДӮСТОНИ НАЗДИК (userId-ҳо).
  Future<Set<String>> closeFriends() async =>
      ((await _p).getStringList(_k('close_friends')) ?? []).toSet();

  Future<void> saveCloseFriends(Set<String> ids) async =>
      (await _p).setStringList(_k('close_friends'), ids.toList());

  // --- Тавсияҳои пӯшидашуда (×) ---
  // ▶ Тавсияҳое, ки бо × пӯшида шудаанд.
  Future<Set<String>> dismissedRecs() async =>
      ((await _p).getStringList(_k('dismissed_recs')) ?? []).toSet();

  Future<void> saveDismissedRecs(Set<String> ids) async =>
      (await _p).setStringList(_k('dismissed_recs'), ids.toList());

  // --- Таърихи аксҳои фаврии ман ---
  // ▶ ТАЪРИХИ АКСҲОИ ФАВРӢ.
  Future<List<Map<String, dynamic>>> instantHistory() async {
    final raw = (await _p).getString(_k('instant_history'));
    if (raw == null) return [];
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  Future<void> addInstant(Map<String, dynamic> item) async {
    final list = await instantHistory();
    list.insert(0, item);
    (await _p).setString(
      _k('instant_history'),
      jsonEncode(list.take(200).toList()),
    );
  }

  // ▶ СТОРИСҲОИ ДИДАШУДА (ID-ҳо) — барои ҳалқаи хокистарӣ.
  Future<Set<int>> viewedStories() => _ids('viewed_stories');
  Future<void> saveViewedStories(Set<int> ids) =>
      _saveIds('viewed_stories', ids);

  // ▶ Аксҳои фаврии дидашуда (ID-и паём).
  Future<Set<int>> viewedInstants() => _ids('viewed_instants');
  Future<void> saveViewedInstants(Set<int> ids) =>
      _saveIds('viewed_instants', ids);

  // --- заметка ---
  // ▶ ЗАМЕТКА (JSON).
  Future<String?> note() async => (await _p).getString(_k('note'));

  Future<void> saveNote(String? text) async {
    final p = await _p;
    if (text == null || text.trim().isEmpty) {
      await p.remove(_k('note'));
    } else {
      await p.setString(_k('note'), text.trim());
    }
  }
}
