// Адаптер: «username ⌄» дар чат → аккаунтҳои воридшуда (TokenStorage) +
// «Илова кардани аккаунт».
import 'package:team3/shared/design/chat_colors.dart';
import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/shared/token/token_storage.dart';
import 'package:team3/shared/i18n/app_language.dart';

Future<void> showAccountSwitcher(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final a in TokenStorage.accounts)
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(a.userName.isEmpty ? a.userId : a.userName),
              trailing: a.token == TokenStorage.token
                  ? const Icon(Icons.check_circle, color: ChatColors.blue)
                  : null,
              onTap: () async {
                if (a.token == TokenStorage.token) {
                  Navigator.pop(sheet);
                  return;
                }
                await TokenStorage.switchTo(a.token);
                if (!context.mounted) return;
                Navigator.of(context)
                    .pushNamedAndRemoveUntil(AppRoutes.shell, (_) => false);
              },
            ),
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.add)),
            title: Text(tr('Add account', 'Добавить аккаунт')),
            onTap: () {
              Navigator.pop(sheet);
              Navigator.of(context).pushNamed(AppRoutes.login);
            },
          ),
        ],
      ),
    ),
  );
}
