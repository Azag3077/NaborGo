import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  StickyHeaderDelegate({
    required this.child,
    this.showShadow = false,
  });

  final Widget child;
  final bool showShadow;

  @override
  double get minExtent => 0;

  @override
  double get maxExtent => 300;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(
      height: maxExtent,
      child: OverflowBox(
        minHeight: 0,
        maxHeight: double.infinity,
        alignment: Alignment.topCenter,
        child: Container(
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
      ),
    );
  }

  @override
  bool shouldRebuild(covariant StickyHeaderDelegate oldDelegate) {
    return child != oldDelegate.child || showShadow != oldDelegate.showShadow;
  }
}
