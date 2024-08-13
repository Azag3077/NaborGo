import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:flutter_riverpod/flutter_riverpod.dart';

class _State {
  _State({this.pageIndex = 0});

  final int pageIndex;

  _State copyWith({int? pageIndex}) =>
      _State(pageIndex: pageIndex ?? this.pageIndex);
}

class ImageViewerPageNotifier extends StateNotifier<_State> {
  ImageViewerPageNotifier(
    this._initialPageIndex,
  ) : super(_State()) {
    _initState();
  }

  late final pageController = PageController();
  bool _changePageFromButtonClick = false;
  final int _initialPageIndex;

  void _initState() {
    state = state.copyWith(pageIndex: _initialPageIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      pageController.jumpToPage(_initialPageIndex);
    });
  }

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
}

final imageViewerPageNotifierProviderAz = StateNotifierProvider.autoDispose
    .family<ImageViewerPageNotifier, _State, int>(
        (_, initialPageIndex) => ImageViewerPageNotifier(initialPageIndex));
