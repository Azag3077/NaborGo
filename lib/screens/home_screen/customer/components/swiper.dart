import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/page_indicator.dart';

class SwiperView extends StatefulWidget {
  const SwiperView({
    super.key,
    required this.children,
  });

  final List<Widget> children;

  @override
  State<SwiperView> createState() => _SwiperViewState();
}

class _SwiperViewState extends State<SwiperView> {
  late final PageController _controller;

  final _pageValueNotifier = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    final page = widget.children.length * 1000;
    _controller = PageController(initialPage: page);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) => _pageValueNotifier.value = index;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Column(
        spacing: 8.0.h,
        children: <Widget>[
          SizedBox(
            height: 90.0.h,
            child: PageView.builder(
              controller: _controller,
              onPageChanged: _onPageChanged,
              itemBuilder: (BuildContext context, int i) {
                final index = (i + 1) % widget.children.length;
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                  child: widget.children.elementAt(index),
                );
              },
            ),
          ),
          Center(
            child: ValueListenableBuilder<int>(
              valueListenable: _pageValueNotifier,
              builder: (context, index, _) {
                final length = widget.children.length;

                return PageIndicator(
                  currentIndex: (index + 1) % length,
                  length: length,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
