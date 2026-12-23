import 'package:flutter/material.dart';

/// Reusable pull-to-refresh + infinite-scroll listener wrapper.
class PaginatedScrollView extends StatelessWidget {
  const PaginatedScrollView({
    super.key,
    required this.onRefresh,
    required this.onLoadMore,
    required this.child,
    this.loadMoreThreshold = 200,
  });

  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final Widget child;
  final double loadMoreThreshold;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollUpdateNotification ||
            notification is OverscrollNotification) {
          final metrics = notification.metrics;
          if (metrics.maxScrollExtent > 0 &&
              metrics.pixels >= metrics.maxScrollExtent - loadMoreThreshold) {
            onLoadMore();
          }
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: onRefresh,
        child: child,
      ),
    );
  }
}
