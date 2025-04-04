import 'dart:developer';

import 'package:dio/dio.dart';

import '../../models/customer_orders.dart';
import '../../models/vendor_orders.dart';
import '../api_response.dart';
import '../constants.dart';
import '../dio_client.dart';

abstract class OrdersController {
  static Future<ApiResponse<String>> orderVendor({
    required String id,
    DateTime? scheduledDate,
    String? comment,
  }) async {
    try {
      final formData = FormData.fromMap({
        'VendorServiceId': id,
        'ScheduledDate': scheduledDate,
        'AdditionalComment': comment,
      });
      final result = await DioClient.dio.post(orderEndpoint, data: formData);

      return ApiResponse(data: result.data);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<bool>> acceptOrder(String id) async {
    try {
      await DioClient.dio.put('$orderEndpoint/$id/accept', data: {});

      return ApiResponse(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<bool>> cancelOrder(String id) async {
    try {
      await DioClient.dio.put('$orderEndpoint/$id/cancel', data: {});

      return ApiResponse(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<bool>> rejectOrder({
    required String id,
    required String comment,
  }) async {
    try {
      final data = {
        'id': id,
        'args': {'comment': comment}
      };
      await DioClient.dio.put('$orderEndpoint/$id/reject', data: data);

      return ApiResponse(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<bool>> completeOrder({
    required String id,
    required num amount,
  }) async {
    try {
      await DioClient.dio.put(
        '$orderEndpoint/$id/complete',
        data: {'amount': amount, 'args': ''},
      );

      return ApiResponse(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<bool>> confirmCashPayment(String id) async {
    try {
      await DioClient.dio.put('$orderEndpoint/$id/confirm-cash-payment');

      return ApiResponse(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<PaginatedResponse<CustomerOrder>> getCustomerOrders({
    required String status,
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
  }) async {
    final response = await DioClient.dio.get(
      customerOrderEndpoint,
      queryParameters: {
        'OrderStatus': status,
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );

    return PaginatedResponse.fromJson(response.data, CustomerOrder.fromJson);
  }

  static Future<CustomerOrderDetails> getCustomerOrderDetails(String id) async {
    final response = await DioClient.dio.get('$customerOrderEndpoint/$id');

    return CustomerOrderDetails.fromJson(response.data);
  }

  static Future<PaginatedResponse<VendorOrder>> getVendorOrders({
    required String status,
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
  }) async {
    final response = await DioClient.dio.get(
      vendorOrderEndpoint,
      queryParameters: {
        'OrderStatus': status,
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );

    return PaginatedResponse.fromJson(response.data, VendorOrder.fromJson);
  }

  static Future<VendorOrderDetails> getVendorOrderDetails(String id) async {
    final response = await DioClient.dio.get('$vendorOrderEndpoint/$id');

    return VendorOrderDetails.fromJson(response.data);
  }

  static Future<VendorOrder> getMessages({
    required String status,
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
  }) async {
    final response = await DioClient.dio.get(
      vendorOrderEndpoint,
      queryParameters: {
        'OrderStatus': status,
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );

    return VendorOrder.fromJson(response.data);
  }

  static Future<VendorOrder> sendMessage({
    String? orderId,
    String? message,
    String? filePath,
  }) async {
    final formData = FormData.fromMap({
      // 'file': await MultipartFile.fromFile(
      //   'file',
      //   filename: filePath!.split('/').last,
      // ),
      'OrderId': orderId,
      'Message': message,
    });

    if (filePath != null) {
      formData.files.add(
        MapEntry(
          'file',
          await MultipartFile.fromFile(filePath),
        ),
      );
    }

    final response = await DioClient.dio.post(
      orderMessagesEndpoint,
      data: formData,
    );

    return VendorOrder.fromJson(response.data);
  }

  static Future<ApiResponse<String>> generatePaymentLink(String orderId) async {
    try {
      final response = await DioClient.dio.post(
        generatePaymentLinkEndpoint,
        data: {'orderId': orderId},
      );

      return ApiResponse(data: response.data['paymentUri']);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }
}
