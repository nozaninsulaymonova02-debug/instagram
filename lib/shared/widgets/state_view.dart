import 'package:flutter/material.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/widgets/empty_view.dart';
import 'package:team3/shared/widgets/error_view.dart';
import 'package:team3/shared/widgets/loading_view.dart';

/// Loading / хато / холӣ / маълумот — ҳар чор ҳолат дар як ҷо.
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.viewModel,
    required this.isEmpty,
    required this.child,
    this.onRetry,
    this.emptyText,
  });

  final BaseViewModel viewModel;
  final bool isEmpty;
  final Widget child;
  final VoidCallback? onRetry;
  final String? emptyText;

  @override
  Widget build(BuildContext context) {
    if (!isEmpty) return child;
    if (viewModel.isLoading) return const LoadingView();
    final error = viewModel.error;
    if (error != null) return ErrorView(message: error, onRetry: onRetry);
    return EmptyView(text: emptyText);
  }
}
