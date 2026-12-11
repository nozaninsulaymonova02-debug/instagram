import 'package:flutter/material.dart';
import 'package:team3/pages/settings/view_models/recent_searches_view_model.dart';
import 'package:team3/pages/settings/widgets/settings_tile.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// «Недавние поисковые запросы» — аз сервер, бо нест кардан.
class RecentSearchesView extends StatelessWidget {
  const RecentSearchesView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<RecentSearchesViewModel>(
      create: RecentSearchesViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        appBar: AppBar(
          title: const Text('Недавние поисковые запросы'),
          actions: [
            if (vm.items.isNotEmpty)
              TextButton(
                onPressed: () async {
                  final ok = await confirmAction(
                    context,
                    title: 'Очистить историю поиска?',
                    message: 'Это действие нельзя отменить.',
                    action: 'Очистить все',
                  );
                  if (ok) vm.clearAll();
                },
                child: const Text('Очистить все'),
              ),
          ],
        ),
        body: StateView(
          viewModel: vm,
          isEmpty: vm.items.isEmpty,
          onRetry: vm.load,
          emptyText: 'Нет недавних поисковых запросов.',
          child: ListView(
            children: [
              for (final item in vm.items)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.l,
                  ),
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.inputFill,
                    child: Icon(
                      item.isUser ? Icons.person_outline : Icons.search,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  title: Text(item.text, style: AppTextStyles.body),
                  trailing: IconButton(
                    icon: Icon(Icons.close, color: AppColors.textSecondary),
                    onPressed: () => vm.remove(item),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
