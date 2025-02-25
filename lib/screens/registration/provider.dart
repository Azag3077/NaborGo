import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions/string.dart';

final registrationScreenProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.index = 0,
    this.email = '',
    this.code = '',
    this.phone = '',
    this.password = '',
  });

  final int index;
  final String email;
  final String code;
  final String phone;
  final String password;

  _State copyWith({
    int? index,
    String? email,
    String? code,
    String? phone,
    String? password,
  }) {
    return _State(
      index: index ?? this.index,
      email: email ?? this.email,
      code: code ?? this.code,
      phone: phone ?? this.phone,
      password: password ?? this.password,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  @override
  _State build() => const _State();

  void onEmailChanged(String value) => state = state.copyWith(email: value);

  void onCodeChanged(String value) => state = state.copyWith(code: value);

  void onPhoneChanged(String value) => state = state.copyWith(phone: value);

  void onPassChanged(String value) => state = state.copyWith(password: value);

  void onPageChanged(int index) =>
      state = state.copyWith(index: state.index + index);

  bool canDisable(bool cond) {
    if (cond) {
      if (state.index == 0) return state.email.isNotEmail;
      if (state.index == 1) return state.code.length != 4;
      // if (state.index == 2) return state.code.isEmpty;
      if (state.index == 3) return state.phone.isEmpty;
      if (state.index == 4) return state.code.length != 4;
      if (state.index == 5) return state.password.isEmpty;
    } else {
      if (state.index == 0) return state.phone.isEmpty;
      if (state.index == 1) return state.code.length != 4;
      if (state.index == 2) return state.password.isEmpty;
    }
    return false;
  }

  void onActionButton(BuildContext context, bool cond) {
    onPageChanged(1);
    // if(cond) {
    //   if (state.index == 0) {
    //
    //   }
    //
    // }
  }
}
