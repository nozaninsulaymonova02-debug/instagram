import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: CircularProgressIndicator(
      strokeWidth: 2,
      color: AppColors.textSecondary,
    ),
  );
}
