import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final rateVendorPageProvider =
    AutoDisposeNotifierProvider<_Notifier, int>(_Notifier.new);

class _Notifier extends AutoDisposeNotifier<int> {
  String _text = '';

  @override
  int build() => 0;

  void updateState(int value) => state = value;
  void onReviewChanged(String text) => _text = text;

  void onDone(BuildContext context, GlobalKey<FormState> formKey) {
    if (!formKey.currentState!.validate()) return;
  }
}
