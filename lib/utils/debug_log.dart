import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';

void debugLog(Object? message) {
  if (!kDebugMode) return;

  late final String msg;
  try {
    msg = const JsonEncoder.withIndent('  ').convert(message);
  } catch (_) {
    msg = message.toString();
  }
  log(msg, name: 'debugLog');
}
