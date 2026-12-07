import 'package:flutter/material.dart';
import 'package:team3/pages/chat/models/chat_user_model.dart';
import 'package:team3/pages/chat/view_models/chats_view_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Варақи «Паёми нав»: ҷустуҷӯи корбар → интихоб → корбар бармегардад.
Future<ChatUserModel?> showNewChatSheet(
  BuildContext context,
  ChatsViewModel vm,
) {
  vm.searchUsers('');
  return showModalBottomSheet<ChatUserModel>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusLarge),
      ),
    ),
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.85,
      child: ListenableBuilder(
        listenable: vm,
        builder: (context, _) => Column(
          children: [
            const SizedBox(height: AppSizes.m),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(AppSizes.m),
              child: Text('Паёми нав', style: AppTextStyles.title),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.l),
              child: TextField(
                autofocus: true,
                onChanged: vm.searchUsers,
                decoration: InputDecoration(
                  hintText: 'Ҷустуҷӯ',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: AppColors.inputFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radius),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.s),
            if (vm.searchingUsers) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: vm.users.isEmpty && !vm.searchingUsers
                  ? const Center(
                      child: Text(
                        'Корбар ёфт нашуд',
                        style: AppTextStyles.secondary,
                      ),
                    )
                  : ListView.builder(
                      itemCount: vm.users.length,
                      itemBuilder: (context, i) {
                        final u = vm.users[i];
                        return ListTile(
                          leading: AvatarView(image: u.image),
                          title: Text(
                            u.userName,
                            style: AppTextStyles.username,
                          ),
                          subtitle: u.fullName.isEmpty
                              ? null
                              : Text(
                                  u.fullName,
                                  style: AppTextStyles.secondary,
                                ),
                          onTap: () => Navigator.pop(context, u),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    ),
  );
}
