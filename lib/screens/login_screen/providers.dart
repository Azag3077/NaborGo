import 'package:flutter_riverpod/flutter_riverpod.dart';

final isValidatedProvider = StateProvider.autoDispose<bool>((ref) => false);
final passwordObscureTextProvider =
    StateProvider.autoDispose<bool>((ref) => true);
final disableActionButtonProvider =
    StateProvider.autoDispose<bool>((ref) => true);
