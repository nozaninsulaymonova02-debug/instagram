// Адаптер: чати day17 аз AuthService танҳо id ва номи корбари ҳозираро мегирад.
// Дар ин лоиҳа онҳо дар TokenStorage (JWT) ҳастанд.
import 'package:team3/shared/token/token_storage.dart';

class AuthService {
  Future<String?> currentUserId() async {
    final id = TokenStorage.userId;
    return id.isEmpty ? null : id;
  }

  Future<String?> currentUserName() async {
    final name = TokenStorage.userName;
    return name.isEmpty ? null : name;
  }
}
