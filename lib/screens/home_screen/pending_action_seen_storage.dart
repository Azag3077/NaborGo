import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/enums.dart';

class PendingActionSeenStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String keyPrefix = 'seen_pending_order_';

  static Future<bool> hasSeen(String orderId, RegularOrderStatus status) async {
    final key = '$keyPrefix${orderId}_${status.name}';
    final value = await _storage.read(key: key);
    final result = value == 'true';
    print('🟡 Checking if seen - Key: $key, Value: $value, Result: $result');
    return result;
  }

  static Future<void> markSeen(
      String orderId, RegularOrderStatus status) async {
    final key = '$keyPrefix${orderId}_${status.name}';
    print('🟢 Marking as seen - Key: $key');
    await _storage.write(key: key, value: 'true');
    print('🟢 Written to storage');
  }
}
