import 'package:flutter/material.dart';
import 'package:starter_toolkit/data/exceptions/app_exception.dart';
import 'package:starter_toolkit/utils/bloc/bloc_load_state.dart';
import 'package:starter_toolkit/utils/bloc/paginated_data.dart';
import 'package:starter_uikit/widgets/status/custom_circular_progress_indicator.dart';
import 'package:starter_uikit/widgets/status/failure_widget.dart';

/// List of paginated [data] that calls [onLoadMore] as the end comes into view.
/// The trailing slot follows [status]: a spinner while loading, and on failure
/// [errorWidget] or a [FailureWidget.small] that retries.
class PaginatedListView<T> extends StatelessWidget {
  const PaginatedListView({
    required this.data,
    required this.status,
    required this.itemBuilder,
    required this.onLoadMore,
    this.shrinkWrap = false,
    this.loadingIndicator,
    this.errorWidget,
    this.exception,
    this.controller,
    this.padding,
    this.physics,
    this.separator,
    super.key,
  });

  final PaginatedData<T> data;
  final BlocLoadState status;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final VoidCallback onLoadMore;
  final Widget? loadingIndicator;
  final Widget? errorWidget;
  final AppException? exception;
  final ScrollController? controller;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final Widget? separator;

  @override
  Widget build(BuildContext context) {
    final itemCount = data.length + (data.canLoadMore ? 1 : 0);
    final trailing = _LoadMoreIndicator(
      status: status,
      onLoadMore: onLoadMore,
      loadingIndicator: loadingIndicator,
      errorWidget: errorWidget,
      exception: exception,
    );

    Widget itemAt(BuildContext context, int index) => _PaginatedItem(
      data: data,
      index: index,
      itemBuilder: itemBuilder,
      trailing: trailing,
    );

    if (separator != null) {
      return ListView.separated(
        controller: controller,
        padding: padding,
        shrinkWrap: shrinkWrap,
        physics: physics,
        itemCount: itemCount,
        separatorBuilder: (context, index) =>
            data.canLoadMore && index == data.length - 1
            ? const SizedBox.shrink()
            : separator!,
        itemBuilder: itemAt,
      );
    }

    return ListView.builder(
      controller: controller,
      padding: padding,
      shrinkWrap: shrinkWrap,
      physics: physics,
      itemCount: itemCount,
      itemBuilder: itemAt,
    );
  }
}

/// Sliver variant of [PaginatedListView] for use inside a [CustomScrollView].
class SliverPaginatedListView<T> extends StatelessWidget {
  const SliverPaginatedListView({
    required this.data,
    required this.status,
    required this.itemBuilder,
    required this.onLoadMore,
    this.loadingIndicator,
    this.errorWidget,
    this.exception,
    super.key,
  });

  final PaginatedData<T> data;
  final BlocLoadState status;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final VoidCallback onLoadMore;
  final Widget? loadingIndicator;
  final Widget? errorWidget;
  final AppException? exception;

  @override
  Widget build(BuildContext context) {
    final itemCount = data.length + (data.canLoadMore ? 1 : 0);

    final trailing = _LoadMoreIndicator(
      status: status,
      onLoadMore: onLoadMore,
      loadingIndicator: loadingIndicator,
      errorWidget: errorWidget,
      exception: exception,
    );

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) => _PaginatedItem(
          data: data,
          index: index,
          itemBuilder: itemBuilder,
          trailing: trailing,
        ),
        childCount: itemCount,
      ),
    );
  }
}

// The item at index, or trailing in the slot after the last item.
class _PaginatedItem<T> extends StatelessWidget {
  const _PaginatedItem({
    required this.data,
    required this.index,
    required this.itemBuilder,
    required this.trailing,
  });

  final PaginatedData<T> data;
  final int index;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return index < data.length
        ? itemBuilder(context, data.items[index], index)
        : trailing;
  }
}

// Requests the next page once on entering the tree (or when its status settles); else shows loading or error.
class _LoadMoreIndicator extends StatefulWidget {
  const _LoadMoreIndicator({
    required this.status,
    required this.onLoadMore,
    this.loadingIndicator,
    this.errorWidget,
    this.exception,
  });

  final BlocLoadState status;
  final VoidCallback onLoadMore;
  final Widget? loadingIndicator;
  final Widget? errorWidget;
  final AppException? exception;

  @override
  State<_LoadMoreIndicator> createState() => _LoadMoreIndicatorState();
}

class _LoadMoreIndicatorState extends State<_LoadMoreIndicator> {
  @override
  void initState() {
    super.initState();
    _maybeRequestNextPage();
  }

  @override
  void didUpdateWidget(_LoadMoreIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status != oldWidget.status) {
      _maybeRequestNextPage();
    }
  }

  void _maybeRequestNextPage() {
    if (widget.status == BlocLoadState.initial ||
        widget.status == BlocLoadState.loaded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onLoadMore();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return switch (widget.status) {
      BlocLoadState.loading =>
        widget.loadingIndicator ?? const _DefaultLoadingIndicator(),
      BlocLoadState.failure =>
        widget.errorWidget ??
            switch (widget.exception) {
              final exception? => FailureWidget.small(
                exception: exception,
                onRetry: widget.onLoadMore,
              ),
              null => const SizedBox.shrink(),
            },
      BlocLoadState.initial || BlocLoadState.loaded => const SizedBox.shrink(),
    };
  }
}

class _DefaultLoadingIndicator extends StatelessWidget {
  const _DefaultLoadingIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: CustomCircularProgressIndicator.adaptive(),
    );
  }
}
