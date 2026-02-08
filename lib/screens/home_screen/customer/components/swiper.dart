import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../constants/color_constants.dart';
import '../../../../data/models/ad.dart';
import '../../../../data/network/api_services/ads.dart';
import '../../../../main.dart';

class SwiperView extends StatefulWidget {
  const SwiperView({
    super.key,
    required this.children,
    this.ads,
  });

  final List<Widget> children;
  final List<AdDto>? ads;

  @override
  State<SwiperView> createState() => _SwiperViewState();
}

class _SwiperViewState extends State<SwiperView> with RouteAware {
  int _index = 0;
  late Timer _timer;
  late final PageController _controller;
  final _pageSnappingValueNotifier = ValueNotifier<bool>(false);
  final _swipeDuration = const Duration(seconds: 5);
  final Set<int> _trackedImpressions = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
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
    _controller = PageController(initialPage: _index);
    _startAutoScroll();
    
    // Track impression for the first ad
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _trackCurrentAdImpression();
    });
  }

  void _startAutoScroll() => _timer = Timer.periodic(_swipeDuration, _callback);

  void _callback(_) {
    if (!mounted) return;
    _index++;
    _controller.animateToPage(
      _index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeIn,
    );
    
    // Track impression when ad changes
    _trackCurrentAdImpression();
  }

  void _trackCurrentAdImpression() {
    if (widget.ads == null || widget.ads!.isEmpty) return;
    
    final currentIndex = _index % widget.children.length;
    final ad = widget.ads![currentIndex];
    
    // Only track each ad impression once per session
    if (!_trackedImpressions.contains(ad.id)) {
      _trackedImpressions.add(ad.id);
      AdsController.trackImpression(ad.id);
    }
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
      child: ColoredBox(
        color: sectionColor,
        child: SizedBox(
          height: 90.0.h,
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
              },
            ),
          ),
        ),
      ),
    );
  }
}