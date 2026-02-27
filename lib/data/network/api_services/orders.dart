import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';

import '../../../core/extensions/string.dart';
import '../../../pages/order_details/regular/customer/provider.dart';
import '../../../screens/chat/chat_screen_args.dart';
import '../../models/order_pending_action.dart';
import '../../models/orders.dart';
import '../../models/orders/cancel_order.dart';
import '../../utils.dart';
import '../api_response.dart';
import '../constants.dart';
import '../dio_client.dart';
import '../../../utils/date_time_utils.dart';

abstract class OrdersController {
  static Future<ApiResponse<String?>> checkExistingOrder(
      String serviceId) async {
    try {
      final response = await DioClient.dio.get('/orders/$serviceId/existing');
      final existingOrderId = response.data['existingOrderId'] as String?;
      return ApiResponse(data: existingOrderId);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<(String, RegularOrder)>> create({
    required String id,
    DateTime? scheduledDate,
    required String? comment,
    required double? latitude,
    required double? longitude,
    required List<String> filePaths,
    List<Map<String, dynamic>>?
        priceItems, // Order items with optional negotiable amounts per item
    double? negotiableAmount, // Deprecated - kept for backward compatibility
  }) async {
    final rawMap = {
      'VendorServiceId': id,
      if (latitude != null) 'Latitude': latitude,
      if (longitude != null) 'Longitude': longitude,
      if (scheduledDate != null) 'StartDate': scheduledDate.toIso8601String(),
      if (comment?.isNotEmpty ?? false) 'RequestMessage': comment,
    };

    final formData = FormData.fromMap(rawMap);

    // Add price items if provided (now includes per-item negotiable amounts)
    if (priceItems != null && priceItems.isNotEmpty) {
      for (var i = 0; i < priceItems.length; i++) {
        formData.fields.add(MapEntry('PriceItems[$i].VendorServicePriceItemId',
            priceItems[i]['VendorServicePriceItemId'].toString()));
        formData.fields.add(MapEntry(
            'PriceItems[$i].Quantity', priceItems[i]['Quantity'].toString()));
        // Add negotiable amount for this specific item if provided
        if (priceItems[i].containsKey('NegotiableAmount')) {
          formData.fields.add(MapEntry('PriceItems[$i].Amount',
              priceItems[i]['NegotiableAmount'].toString()));
        }
      }
    }

    for (String path in filePaths) {
      final file = await multipartFile(path);
      formData.files.add(MapEntry('Files', file));
    }

    try {
      final response = await DioClient.dio.post(
        orderEndpoint,
        data: formData,
        options: Options(extra: {
          'rawMap': rawMap,
          'files': {'Files': filePaths},
        }),
      );
      final reference = response.data['reference'] as String;
      final details = RegularOrder.fromPartialJson(response.data);
      final result = (reference, details);
      return ApiResponse(data: result);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse> updateOrder({
    required String id,
    String? comment,
    DateTime? scheduledDate,
    List<String>? filePaths,
    List<Map<String, dynamic>>? priceItems,
  }) async {
    final rawMap = {
      'Id': id,
      if (scheduledDate != null) 'StartDate': scheduledDate.toIso8601String(),
      if (comment?.isNotEmpty ?? false) 'RequestMessage': comment,
    };
    final formData = FormData.fromMap(rawMap);

    for (String path in filePaths ?? []) {
      if (path.isUrl) {
        formData.fields.add(MapEntry('CurrentFileUris', path));
      } else {
        final file = await multipartFile(path);
        formData.files.add(MapEntry('NewFiles', file));
      }
    }

    // Add price items with IDs for update/delete logic
    if (priceItems != null && priceItems.isNotEmpty) {
      for (var i = 0; i < priceItems.length; i++) {
        if (priceItems[i].containsKey('Id')) {
          formData.fields.add(
              MapEntry('PriceItems[$i].Id', priceItems[i]['Id'].toString()));
        }
        formData.fields.add(MapEntry('PriceItems[$i].VendorServicePriceItemId',
            priceItems[i]['VendorServicePriceItemId'].toString()));
        formData.fields.add(MapEntry(
            'PriceItems[$i].Quantity', priceItems[i]['Quantity'].toString()));
        if (priceItems[i].containsKey('NegotiableAmount')) {
          formData.fields.add(MapEntry('PriceItems[$i].Amount',
              priceItems[i]['NegotiableAmount'].toString()));
        }
      }
    }

    try {
      await DioClient.dio.put(
        orderEndpoint,
        data: formData,
        options: Options(extra: {
          'rawMap': rawMap,
          'files': {'Files': filePaths},
        }),
      );

      return ApiResponse();
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<DateTime>> acceptOrder(String id, {bool? requireMaterialCost}) async {
    try {
      final position = await Geolocator.getCurrentPosition();
      final data = {
        'latitude': position.latitude,
        'longitude': position.longitude,
        if (requireMaterialCost != null) 'requireMaterialCost': requireMaterialCost,
      };
      final path = '$orderEndpoint/$id/accept';
      final response = await DioClient.dio.put(path, data: data);

      final strDate = response.data['statusDateChanged'];
      final result = parseUtcSafe(strDate);
      return ApiResponse<DateTime>(data: result);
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

  static Future<ApiResponse<bool>> rejectOrder(String id) async {
    try {
      await DioClient.dio.put('$orderEndpoint/$id/reject');

      return ApiResponse(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<DateTime>> completeOrder(
    String id,
    bool isPost,
  ) async {
    final key = isPost ? 'post' : 'vendor';
    final path = '$orderEndpoint/$id/$key-complete';

    try {
      final response = await DioClient.dio.post(path);

      final strDate = response.data['statusDateChanged'];
      final result = parseUtcSafe(strDate);

      return ApiResponse<DateTime>(data: result);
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

  static Future<PaginatedResponse<RegularOrder>> getCustomerOrders(
      {String? searchTerm,
      int? pageNumber,
      int? pageSize,
      int? sortMode}) async {
    final response = await DioClient.dio.get(
      customerOrderEndpoint,
      queryParameters: {
        'SortMode': sortMode,
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );

    return PaginatedResponse.fromJson(response.data, RegularOrder.fromJson);
  }

  static Future<PaginatedResponse<RegularOrder>> getVendorOrders({
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
    int? sortMode,
  }) async {
    final response = await DioClient.dio.get(
      vendorOrderEndpoint,
      queryParameters: {
        'SortMode': sortMode,
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );

    return PaginatedResponse.fromJson(response.data, RegularOrder.fromJson);
  }

  static Future<CustomerOrderDetails> getCustomerOrderDetails(
    String id,
    bool fetchFull,
    bool isPost,
  ) async {
    var path = '$customerOrderEndpoint/$id';
    if (fetchFull) path = '$path/full?isPost=$isPost';
    final response = await DioClient.dio.get(path);
    return CustomerOrderDetails.fromJson(response.data, fetchFull);
  }

  static Future<VendorOrderDetails> getVendorOrderDetails(
    String id,
    bool fetchFull,
  ) async {
    var path = '$vendorOrderEndpoint/$id';
    if (fetchFull) path = '$path/full';
    final response = await DioClient.dio.get(path);

    return VendorOrderDetails.fromJson(response.data, fetchFull);
  }

  static Future<RegularOrder> getFullOrderDetails(
    OrderDetailsRequest request,
  ) async {
    final id = request.id;
    final isPost = request.isPost;

    final response = await DioClient.dio
        .get('$customerOrderEndpoint/$id/full?isPost=$isPost');
    return RegularOrder.fromJson(response.data);
  }

  static Future<OrderPendingAction?> getPendingAction() async {
    /// Gracefully avoid making the request by
    /// returning null if user is not authenticated.
    if (DioClient.tokens?.access == null) return null;

    const path = '$orderEndpoint/me/pending-action';
    final response = await DioClient.dio.get(path);

    if (response.data is! Map) return null;

    return OrderPendingAction.fromJson(response.data);
  }

  static Future<ApiResponse<bool>> markPendingActionSeen(String orderId) async {
    try {
      await DioClient.dio
          .put('$orderEndpoint/$orderId/mark-pending-action-seen');
      return ApiResponse<bool>(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ChatScreenArgs> getParticipantNameByOrderId(String id) async {
    final response = await DioClient.dio
        .get('$orderEndpoint/$id/$orderMessagePath/participant');
    return ChatScreenArgs.fromJson(response.data);
  }

  static Future<ApiResponse<bool>> acceptOrderPrice(String id, {bool? requireMaterialCost}) async {
    try {
      await DioClient.dio.put('/orders/$id/agree-price', data: {
        if (requireMaterialCost != null) 'requireMaterialCost': requireMaterialCost,
      });

      return ApiResponse<bool>(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<bool>> markOrderAsInProgress(String id) async {
    try {
      await DioClient.dio.put('/orders/$id/request-start');

      return ApiResponse<bool>(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<DateTime>> confirmOrderInProgress(
    String id,
    bool isStarted,
  ) async {
    final path = '/orders/$id/confirm-start';
    final data = {'isStarted': isStarted};

    try {
      final response = await DioClient.dio.put(path, data: data);

      final strDate = response.data['statusDateChanged'];
      final result = parseUtcSafe(strDate);

      return ApiResponse<DateTime>(data: result);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<bool>> setOrderPrice(String id, num amount, {bool? requireMaterialCost}) async {
    final data = {
      'amount': amount,
      if (requireMaterialCost != null) 'requireMaterialCost': requireMaterialCost,
    };
    try {
      await DioClient.dio.put('/invoices/$id/order/price', data: data);

      return ApiResponse<bool>(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<bool>> negotiatePriceItems({
    required String orderId,
    required List<Map<String, dynamic>> priceItems,
    bool? requireMaterialCost,
  }) async {
    // Build JSON body with price items
    final data = {
      'priceItems': priceItems.map((item) {
        return {
          if (item['Id'] != null) 'id': item['Id'],
          'vendorServicePriceItemId': item['VendorServicePriceItemId'],
          'quantity': item['Quantity'],
          'amount': item['NegotiableAmount']
        };
      }).toList(),
      if (requireMaterialCost != null) 'requireMaterialCost': requireMaterialCost,
    };

    try {
      await DioClient.dio.put('/orders/$orderId/order-price-items', data: data);
      return ApiResponse<bool>(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<bool>> requestMaterialCost({
    required String orderId,
    required num amount,
  }) async {
    final data = {
      'orderId': orderId,
      'amount': amount,
    };

    try {
      await DioClient.dio.put('/orders/$orderId/material-cost/request', data: data);
      return ApiResponse<bool>(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<MaterialCostDisbursementResponse>> disburseMaterialCost({
    required String orderId,
  }) async {
    try {
      final response = await DioClient.dio.post('/orders/$orderId/material-cost/disburse');
      
      // Check if response has ErrorType field (payment already exists)
      if (response.data is Map && response.data['ErrorType'] != null) {
        return ApiResponse(
          error: ApiError(
            title: 'Already Processed',
            message: response.data['Message'] ?? 'This action has already been completed',
            type: DioExceptionType.badResponse,
            errorType: response.data['ErrorType'],
          ),
        );
      }
      
      return ApiResponse<MaterialCostDisbursementResponse>(
        data: MaterialCostDisbursementResponse.fromJson(response.data),
      );
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<OrderStatusDateArgs>> cancelOrderPrice(
      String id) async {
    try {
      final response = await DioClient.dio.put('/orders/$id/cancel');

      final service = OrderStatusDateArgs.fromJson(response.data);
      return ApiResponse<OrderStatusDateArgs>(data: service);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<String>> reportIssue({
    required String orderId,
    required bool isPost,
    required String type,
    required String description,
    required double longitude,
    required double latitude,
    List<String> filePaths = const [],
  }) async {
    final data = FormData.fromMap({
      'Type': type,
      'OrderId': orderId,
      'Latitude': latitude,
      'Longitude': longitude,
      'IsPost': isPost
    });

    if (description.isNotEmpty) {
      data.fields.add(MapEntry('Description', description));
    }

    for (String path in filePaths) {
      final file = await multipartFile(path);
      data.files.add(MapEntry('Files', file));
    }

    try {
      final response = await DioClient.dio.post('/order-disputes', data: data);
      return ApiResponse<String>(data: response.data);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<(String, int)> trackVendor(String id) async {
    final response = await DioClient.dio.put('/orders/$id/track-vendor');

    final String address = response.data['address'];
    final int lastSeen = response.data['lastSeen'];
    return (address, lastSeen);
  }

  static Future<ApiResponse<String>> generatePostOrderPaymentLink(
      postId) async {
    final path = '/invoices/$postId/post/payment-link';
    try {
      final response = await DioClient.dio.post(path);

      // Check if response has ErrorType field (payment already exists)
      if (response.data is Map && response.data['ErrorType'] != null) {
        return ApiResponse(
          error: ApiError(
            title: 'Already Processed',
            message: response.data['Message'] ?? 'This action has already been completed',
            type: DioExceptionType.badResponse,
            errorType: response.data['ErrorType'],
          ),
        );
      }

      return ApiResponse(data: response.data['paymentUri']);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<String>> generateRegularOrderPaymentLink(
      orderId) async {
    final path = '/invoices/$orderId/vendor-service/payment-link';
    try {
      final response = await DioClient.dio.post(path);

      // Check if response has ErrorType field (payment already exists)
      if (response.data is Map && response.data['ErrorType'] != null) {
        return ApiResponse(
          error: ApiError(
            title: 'Already Processed',
            message: response.data['Message'] ?? 'This action has already been completed',
            type: DioExceptionType.badResponse,
            errorType: response.data['ErrorType'],
          ),
        );
      }

      return ApiResponse(data: response.data['paymentUri']);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<TxnResponse>> verifyTransactions({
    required String uniqueReference,
  }) async {
    const path = '/transactions/status';
    const pollInterval = Duration(seconds: 5);
    const maxPollingDuration = Duration(minutes: 1);

    Future<ApiResponse<TxnResponse>> fetchStatus() async {
      final data = {
        'uniqueReference': uniqueReference,
      };

      try {
        final response = await DioClient.dio.post(path, data: data);
        return ApiResponse(data: TxnResponse.fromJson(response.data));
      } on DioException catch (e) {
        return ApiResponse(error: e.error as ApiError);
      }
    }

    var lastResult = await fetchStatus();
    if (lastResult.hasError || lastResult.data?.status.isSuccessful == true) {
      return lastResult;
    }

    final stopwatch = Stopwatch()..start();
    while (stopwatch.elapsed < maxPollingDuration) {
      await Future.delayed(pollInterval);

      final response = await fetchStatus();
      if (response.hasError) continue;

      lastResult = response;
      if (response.data?.status.isSuccessful == true) {
        break;
      }
    }

    return lastResult;
  }
}

enum TxnStatus {
  $Pending,
  $Successful,
  $Failed;

  bool get isPending => this == $Pending;

  bool get isSuccessful => this == $Successful;

  bool get isFailed => this == $Failed;

  String get label => name.replaceAll(r'$', '');

  static TxnStatus parse(String str) {
    return TxnStatus.values.singleWhere((e) => e.label.toLowerCase() == str.toLowerCase());
  }
}

class TxnResponse {
  const TxnResponse({
    required this.status,
    required this.statusDateChanged,
  });

  final TxnStatus status;
  final DateTime statusDateChanged;

  factory TxnResponse.fromJson(Map<String, dynamic> json) {
    return TxnResponse(
        status: TxnStatus.parse(json['status']),
        statusDateChanged: parseUtcSafe(json['statusDateChanged']));
  }
}

class MaterialCostDisbursementResponse {
  const MaterialCostDisbursementResponse({
    required this.materialCostAmount,
    required this.remainingBalance,
    required this.paymentLink,
  });

  final num materialCostAmount;
  final num remainingBalance;
  final String paymentLink;

  factory MaterialCostDisbursementResponse.fromJson(Map<String, dynamic> json) {
    return MaterialCostDisbursementResponse(
      materialCostAmount: json['materialCostAmount'],
      remainingBalance: json['remainingBalance'],
      paymentLink: json['paymentLink'],
    );
  }
}
