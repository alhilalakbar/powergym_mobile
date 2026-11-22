import 'package:flutter/material.dart';

import 'package:powergym_mobile/widgets/async_states.dart';

class AsyncStateView<T> extends StatelessWidget {
  const AsyncStateView({
    required this.loading,
    required this.data,
    required this.error,
    required this.builder,
    super.key,
    this.onRetry,
    this.empty = false,
  });

  final bool loading;
  final T? data;
  final Object? error;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;
  final bool empty;

  @override
  Widget build(BuildContext context) {
    if (loading) return const LoadingState();
    if (error != null)
      return ErrorState(message: error.toString(), onRetry: onRetry);
    if (data == null || empty) return const EmptyState();
    return builder(data as T);
  }
}
