import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PaginatedScrollView<T> extends StatelessWidget {
  const PaginatedScrollView({
    super.key,
    this.controller,
    required this.totalCount,
    required this.itemBuilder,
    this.separatorBuilder,
    this.fetching,
    this.separatorGap,
    required this.onFetch,
    required this.onRefresh,
    required this.data,
    this.slivers,
    this.threshold = 200.0,
    this.padding,
  });

  final ScrollController? controller;
  final int totalCount;
  final IndexedWidgetBuilder itemBuilder;
  final IndexedWidgetBuilder? separatorBuilder;
  final Widget? fetching;
  final double? separatorGap;
  final RefreshCallback onFetch;
  final RefreshCallback onRefresh;
  final List<T> data;
  final List<Widget>? slivers;
  final double threshold;
  final EdgeInsets? padding;

  EdgeInsets get _padding => padding ?? EdgeInsets.all(16.0.sp);

  bool get _fetchComplete => data.length >= totalCount;

  int get _itemCount => data.length + (_fetchComplete ? 0 : 1);

  bool _onNotificationPredicate(ScrollNotification notification) {
    final pixels = notification.metrics.pixels;
    final limit = notification.metrics.maxScrollExtent - threshold;

    if (pixels >= limit && !_fetchComplete) onFetch();

    return true;
  }

  Widget _buildSpinner(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: fetching ??
            SizedBox.square(
              dimension: 24.0,
              child: CircularProgressIndicator(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                strokeWidth: 2.4,
              ),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      notificationPredicate: _onNotificationPredicate,
      child: slivers == null
          ? ListView.separated(
              controller: controller,
              itemCount: _itemCount,
              padding: _padding,
              separatorBuilder: separatorBuilder ??
                  (_, __) => SizedBox(height: separatorGap ?? 12.0.h),
              itemBuilder: (BuildContext context, int index) {
                if (!_fetchComplete && index >= data.length) {
                  return _buildSpinner(context);
                }

                return itemBuilder(context, index);
              },
            )
          : CustomScrollView(
              controller: controller,
              slivers: <Widget>[
                ...slivers!,
                SliverPadding(
                  padding: _padding,
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      childCount: _itemCount,
                      (context, index) {
                        if (!_fetchComplete && index >= data.length) {
                          return _buildSpinner(context);
                        }

                        return Column(
                          children: <Widget>[
                            if (index != 0)
                              separatorBuilder?.call(context, index) ??
                                  SizedBox(height: separatorGap),
                            itemBuilder(context, index),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
