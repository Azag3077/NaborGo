import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/app_routes.dart';
import '../../screens/select_user_type_screen/screen.dart';

final onboardingPageProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.index = 0,
    this.page = 0,
  });

  final int index;
  final double page;

  _State copyWith({
    int? index,
    double? page,
  }) {
    return _State(
      index: index ?? this.index,
      page: page ?? this.page,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  late final PageController _controller;
  final _duration = const Duration(milliseconds: 500);
  final _curve = Curves.ease;

  @override
  _State build() => const _State();

  void initialize(PageController controller) {
    _controller = controller;
    _controller.addListener(_updatePage);
    ref.onDispose(() => _controller.removeListener(_updatePage));
  }

  void onPageChanged(int index) => state = state.copyWith(index: index);

  void _updatePage() => state = state.copyWith(page: _controller.page ?? 0);

  void onNext(context) {
    if (state.index == 2) {
      onSkip(context);
    } else {
      _controller.nextPage(duration: _duration, curve: _curve);
    }
  }

  void onPrevious() =>
      _controller.previousPage(duration: _duration, curve: _curve);

  void onSkip(BuildContext context) =>
      pushNamed(context, SelectUserTypeScreen.routeName);
}
