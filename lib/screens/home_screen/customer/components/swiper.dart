import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/page_indicator.dart';
import '../../../../main.dart';

// class SwiperView extends StatefulWidget {
//   const SwiperView({
//     super.key,
//     required this.children,
//   });
//
//   final List<Widget> children;
//
//   @override
//   State<SwiperView> createState() => _SwiperViewState();
// }
//
// class _SwiperViewState extends State<SwiperView> {
//   late final PageController _controller;
//
//   final _pageValueNotifier = ValueNotifier<int>(0);
//
//   @override
//   void initState() {
//     super.initState();
//     final page = widget.children.length * 1000;
//     _controller = PageController(initialPage: page);
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   void _onPageChanged(int index) => _pageValueNotifier.value = index;
//
//   @override
//   Widget build(BuildContext context) {
//     return SliverToBoxAdapter(
//       child: Column(
//         spacing: 8.0.h,
//         children: <Widget>[
//           SizedBox(
//             height: 90.0.h,
//             child: PageView.builder(
//               controller: _controller,
//               onPageChanged: _onPageChanged,
//               itemBuilder: (BuildContext context, int i) {
//                 final index = (i + 1) % widget.children.length;
//                 return Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 16.0.w),
//                   child: widget.children.elementAt(index),
//                 );
//               },
//             ),
//           ),
//           Center(
//             child: ValueListenableBuilder<int>(
//               valueListenable: _pageValueNotifier,
//               builder: (context, index, _) {
//                 final length = widget.children.length;
//
//                 return PageIndicator(
//                   currentIndex: (index + 1) % length,
//                   length: length,
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
///

class SwiperView extends StatefulWidget {
  const SwiperView({
    super.key,
    required this.children,
  });

  final List<Widget> children;

  @override
  State<SwiperView> createState() => _SwiperViewState();
}

class _SwiperViewState extends State<SwiperView> with RouteAware {
  int _index = 0;
  late Timer _timer;
  late final PageController _controller;
  final _indexValueNotifier = ValueNotifier<int>(0);
  final _pageSnappingValueNotifier = ValueNotifier<bool>(false);
  final _swipeDuration = const Duration(seconds: 5);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void didPushNext() => _timer.cancel();

  @override
  void didPopNext() => _startAutoScroll();

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller.dispose();
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  void _initialize() {
    _index = widget.children.length * 1000;
    _controller = PageController(viewportFraction: .88, initialPage: _index);
    _startAutoScroll();
  }

  void _onPageChanged(int index) =>
      _indexValueNotifier.value = index % widget.children.length;

  void _startAutoScroll() => _timer = Timer.periodic(_swipeDuration, _callback);

  void _callback(_) {
    _index++;
    _controller.animateToPage(
      _index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeIn,
    );
  }

  void _updatePageSnapping(bool value) {
    if (value) {
      _startAutoScroll();
    } else {
      _timer.cancel();
    }
    _pageSnappingValueNotifier.value = value;
  }

  void _updateControllerPosition(DragUpdateDetails details) =>
      _controller.position.moveTo(_controller.offset - details.primaryDelta!);

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Column(
        spacing: 8.0.h,
        children: <Widget>[
          SizedBox(
            height: 140.0.h,
            child: GestureDetector(
              onPanDown: (_) => _updatePageSnapping(false),
              onPanCancel: () => _updatePageSnapping(true),
              onHorizontalDragUpdate: _updateControllerPosition,
              onHorizontalDragStart: (details) => _updatePageSnapping(false),
              onHorizontalDragEnd: (details) => _updatePageSnapping(true),
              child: ValueListenableBuilder<bool>(
                  valueListenable: _pageSnappingValueNotifier,
                  builder: (context, pageSnapping, _) {
                    return PageView.builder(
                      controller: _controller,
                      onPageChanged: _onPageChanged,
                      pageSnapping: pageSnapping,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (BuildContext context, int i) {
                        final index = i % widget.children.length;
                        return Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                          child: widget.children.elementAt(index),
                        );
                      },
                    );
                  }),
            ),
          ),
          ValueListenableBuilder<int>(
            valueListenable: _indexValueNotifier,
            builder: (context, currentIndex, _) {
              return PageIndicator(
                currentIndex: currentIndex,
                length: widget.children.length,
              );
            },
          ),
        ],
      ),
    );
  }
}
