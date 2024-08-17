import 'package:flutter_riverpod/flutter_riverpod.dart';

class _State {
  _State();

  _State copyWith() => _State();
}

class MyServicesNotifier extends StateNotifier<_State> {
  MyServicesNotifier() : super(_State());
}

final myServicesNotifierProvider =
    StateNotifierProvider<MyServicesNotifier, _State>(
        (_) => MyServicesNotifier());
