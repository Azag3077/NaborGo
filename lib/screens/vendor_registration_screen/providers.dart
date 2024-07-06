import 'package:flutter_riverpod/flutter_riverpod.dart';

final isValidatedProvider = StateProvider.autoDispose<bool>((ref) => false);
final checkboxValueProvider = StateProvider.autoDispose<bool>((ref) => false);
final password1ObscureTextProvider =
    StateProvider.autoDispose<bool>((ref) => true);
final password2ObscureTextProvider =
    StateProvider.autoDispose<bool>((ref) => true);
final disableActionButtonProvider =
    StateProvider.autoDispose<bool>((ref) => true);
