import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/i18n/app_language.dart';

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, this.text});

  /// null — матни умумӣ бо забони интихобшуда.
  final String? text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSizes.xl),
      child: Text(
        text ?? tr('Nothing here yet', 'Пока здесь ничего нет'),
        style: AppTextStyles.secondary,
        textAlign: TextAlign.center,
      ),
    ),
  );
}
