import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _State {
  _State();

  _State copyWith() => _State();
}

class CustomerEditProfileNotifier extends StateNotifier<_State> {
  CustomerEditProfileNotifier() : super(_State());

  void onMyService(BuildContext context) {}

  void onBankAccountDetails(BuildContext context) {}

  void onEditProfile(BuildContext context) {}
}

final customerEditProfileNotifierProvider =
    StateNotifierProvider<CustomerEditProfileNotifier, _State>(
        (_) => CustomerEditProfileNotifier());
