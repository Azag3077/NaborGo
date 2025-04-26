import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_view/photo_view.dart';

export 'package:flutter_riverpod/flutter_riverpod.dart';

class _State {
  _State({
    this.page = 0,
    this.pageIndex = 0,
    this.showAppBarAndControlLayout = true,
  });

  final double page;
  final int pageIndex;
  final bool showAppBarAndControlLayout;

  _State copyWith({
    double? page,
    int? pageIndex,
    bool? showAppBarAndControlLayout,
  }) {
    return _State(
      page: page ?? this.page,
      pageIndex: pageIndex ?? this.pageIndex,
      showAppBarAndControlLayout:
          showAppBarAndControlLayout ?? this.showAppBarAndControlLayout,
    );
  }
}

class ImageViewerPageNotifier extends StateNotifier<_State> {
  ImageViewerPageNotifier(
    this._initialPageIndex,
  ) : super(_State()) {
    _initState();
  }

  late final pageController = PageController();
  late final photoViewController = PhotoViewController();
  ScrollPhysics? pageViewScrollPhysics;
  bool _changePageFromButtonClick = false;
  final int _initialPageIndex;

  void _initState() {
    state = state.copyWith(pageIndex: _initialPageIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      pageController.jumpToPage(_initialPageIndex);
    });

    pageController.addListener(_pageControllerListener);
    // photoViewController.outputStateStream(() {});
  }

  void _pageControllerListener() =>
      state = state.copyWith(page: pageController.page);

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  void onPageChange(int index) {
    if (!_changePageFromButtonClick) {
      state = state.copyWith(pageIndex: index);
    }
  }

  Future<void> animateToPage(int index) async {
    _changePageFromButtonClick = true;
    const duration = Duration(milliseconds: 300);
    const curve = Curves.linear;
    state = state.copyWith(pageIndex: index);
    await pageController.animateToPage(index, duration: duration, curve: curve);
    _changePageFromButtonClick = false;
  }

  void onImageLayoutTap() => state = state.copyWith(
      showAppBarAndControlLayout: !state.showAppBarAndControlLayout);
}

final imageViewerPageNotifierProvider = StateNotifierProvider.autoDispose
    .family<ImageViewerPageNotifier, _State, int>(
        (_, initialPageIndex) => ImageViewerPageNotifier(initialPageIndex));
