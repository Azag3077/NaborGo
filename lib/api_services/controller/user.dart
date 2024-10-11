import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class UserController {
  final Dio dio;
  final FlutterSecureStorage _storage;

  UserController(this.dio, this._storage);

  Future<void> logout() async => await _storage.deleteAll();
}
