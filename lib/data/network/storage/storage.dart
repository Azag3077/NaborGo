import '../dio_client.dart';

class AppStorage {
  static Future<bool> getBool(String key, [bool fallback = false]) async =>
      bool.tryParse(await DioClient.readStorage(key) ?? '') ?? fallback;

  static Future<void> updateBool(String key, bool value) async =>
      DioClient.updateStorageKeys({key: value});
}
