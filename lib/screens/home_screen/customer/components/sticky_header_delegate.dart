import 'package:flutter/material.dart';

class StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  StickyHeaderDelegate({
    required this.child,
    this.showShadow = false,
  });

  final Widget child;
  final bool showShadow;

  final _key = GlobalKey();

  double _childHeight = 0;

  @override
  double get minExtent => _childHeight;

  @override
  double get maxExtent => _childHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final renderBox = _key.currentContext?.findRenderObject() as RenderBox?;
      final height = renderBox?.size.height;

      if (height != null && _childHeight != height) {
        _childHeight = height;
        if (context is Element) context.markNeedsBuild();
      }
    });

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          key: _key,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            boxShadow: <BoxShadow>[
              if (showShadow && overlapsContent)
                BoxShadow(
                  offset: const Offset(0, 1.0),
                  blurRadius: 3.0,
                  spreadRadius: 1.0,
                  color: Colors.grey.shade300,
                ),
            ],
          ),
          child: child,
        ),
      ],
    );
  }

  @override
  bool shouldRebuild(covariant StickyHeaderDelegate oldDelegate) {
    _childHeight = oldDelegate._childHeight;
    return _childHeight == 0;
  }
}
