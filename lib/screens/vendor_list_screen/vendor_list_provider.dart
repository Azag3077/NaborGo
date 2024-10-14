import 'package:flutter_riverpod/flutter_riverpod.dart';

class _State {
  _State();

  _State copyWith() => _State();
}

class VendorListScreenNotifier extends StateNotifier<_State> {
  VendorListScreenNotifier() : super(_State());
}

final vendorListScreenNotifierProvider =
    StateNotifierProvider<VendorListScreenNotifier, _State>(
        (_) => VendorListScreenNotifier());
