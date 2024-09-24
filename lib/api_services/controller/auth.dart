import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants.dart';
import '../models/user.dart';
import '../utils.dart';

class AuthController {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  AuthController(this._dio, this._storage);

  Future<ApiResponse<UserProfile>> customerRegistration({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        customers,
        data: json.encode({
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'phoneNumber': phoneNumber,
          'password': password,
        }),
      );

      response.data['firstName'] = firstName;
      response.data['lastName'] = lastName;
      response.data['email'] = email;
      response.data['phoneNumber'] = phoneNumber;

      return ApiResponse(
        status: ResponseStatus.success,
        message: response.data['Message'] ?? 'SUCCESSFUL',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      final title = e.response?.data['title'];
      final msg = e.response?.data['Message'];
      final message = title ?? msg;
      if (e.response != null) {
        return ApiResponse(
          status: ResponseStatus.failed,
          message: message,
          statusCode: e.response?.statusCode,
        );
      }
      return ApiResponse(
        status: ResponseStatus.unknown,
        message: 'An unknown error occurred.',
        statusCode: e.response?.statusCode,
      );
    }
    return ApiResponse(
      status: ResponseStatus.failed,
      message: 'An unknown error occurred.',
    );
  }

  Future<ApiResponse<UserProfile?>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        authenticate,
        data: json.encode({
          'username': username,
          'password': password,
        }),
      );

      await _storage.write(
        key: accessToken,
        value: response.data['accessToken'],
      );
      await _storage.write(
        key: refreshToken,
        value: response.data['refreshToken'],
      );
      await _storage.write(
        key: accessTokenExpirationDate,
        value: response.data['accessTokenExpirationDate'],
      );

      await _storage.write(
        key: user,
        value: jsonEncode(response.data['user']),
      );

      final az = const JsonEncoder.withIndent('  ').convert(response.data);
      log(az);

      return ApiResponse<UserProfile>(
        status: ResponseStatus.success,
        message: response.data['Message'] ?? 'SUCCESSFUL',
        statusCode: response.statusCode,
        data: UserProfile.fromJson(response.data['user']),
      );
    } on DioException catch (e) {
      final title = e.response?.data['title'];
      final msg = e.response?.data['Message'];
      final message = title ?? msg;
      if (e.response != null) {
        return ApiResponse(
          status: ResponseStatus.failed,
          message: message,
          statusCode: e.response?.statusCode,
        );
      }
      return ApiResponse(
        status: ResponseStatus.unknown,
        message: 'An unknown error occurred.',
        statusCode: e.response?.statusCode,
      );
    }
    return ApiResponse(
      status: ResponseStatus.failed,
      message: 'An unknown error occurred.',
    );
  }
}
