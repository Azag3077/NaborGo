import 'package:flutter/material.dart';
import r'package:top_snackbar_flutter/custom_snack_bar.dart';
import r'package:top_snackbar_flutter/top_snack_bar.dart';

import '../main.dart';

enum SnackBarType { info, success, error }

void showSnackBar(
  String message, [
  SnackBarType type = SnackBarType.info,
]) {
  final overlay = navigatorKey.currentState?.overlay;

  if (overlay == null || !overlay.mounted) return;

  late final Widget child;

  switch (type) {
    case SnackBarType.info:
      child = CustomSnackBar.info(message: message);
    case SnackBarType.success:
      child = CustomSnackBar.success(message: message);
    case SnackBarType.error:
      child = CustomSnackBar.error(message: message);
  }

  showTopSnackBar(
    overlay,
    child,
    snackBarPosition: SnackBarPosition.bottom,
  );
}
