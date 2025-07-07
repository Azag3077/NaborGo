import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/enums.dart';

class PendingActionSeenStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String keyPrefix = 'seen_pending_order_';

  static Future<bool> hasSeen(String orderId, RegularOrderStatus status) async {
    final key = '$keyPrefix${orderId}_$status';
    final value = await _storage.read(key: key);
    //return value == 'true';
    // TODO: Remove when logic is determined.
    return false;
  }

  static Future<void> markSeen(
      String orderId, RegularOrderStatus status) async {
    final key = '$keyPrefix${orderId}_$status';
    await _storage.write(key: key, value: 'true');
  }
}
