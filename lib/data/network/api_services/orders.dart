import 'package:dio/dio.dart';

import '../../../pages/order_details/regular/customer/provider.dart';
import '../../../screens/chat/chat_screen_args.dart';
import '../../models/customer_orders.dart';
import '../../models/order_pending_action.dart';
import '../../models/vendor_orders.dart';
import '../api_response.dart';
import '../constants.dart';
import '../dio_client.dart';

abstract class OrdersController {
  static Future<ApiResponse<OrderDetails>> create({
    required String id,
    DateTime? scheduledDate,
    required String comment,
    required List<String> filePaths,
  }) async {
    final rawMap = {
      'VendorServiceId': id,
      if (scheduledDate != null) 'StartDate': scheduledDate.toIso8601String(),
      if (comment.isNotEmpty) 'RequestMessage': comment,
    };

    final formData = FormData.fromMap(rawMap);

    for (String path in filePaths) {
      final filename = path.split('/').last;
      final file = await MultipartFile.fromFile(path, filename: filename);
      formData.files.add(MapEntry('Files', file));
    }

    try {
      final result = await DioClient.dio.post(
        orderEndpoint,
        data: formData,
        options: Options(extra: {
          'rawMap': rawMap,
          'files': {
            'Files': filePaths,
          },
        }),
      );
      return ApiResponse(
          data: OrderDetails.fromJson(result.data, hasExtra: true));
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

  static Future<ApiResponse<bool>> completePostOrder(int id) async {
    try {
      await DioClient.dio.post('$orderEndpoint/$id/post-complete');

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

  static Future<PaginatedResponse<OrderDetails>> getCustomerOrders({
    String? status,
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

    return PaginatedResponse.fromJson(
        response.data, (json) => OrderDetails.fromJson(json, hasExtra: false));
  }

  static Future<PaginatedResponse<VendorOrder>> getVendorOrders({
    String? status,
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

  static Future<OrderExtraDetails> getCustomerOrderDetails(
      String id, bool hasValue) async {
    final data = {'hasValue': hasValue};
    final response =
        await DioClient.dio.get('$customerOrderEndpoint/$id', data: data);

    return OrderExtraDetails.fromJson(response.data);
  }

  static Future<OrderDetails> getFullOrderDetails(
      OrderDetailsRequest request) async {
    final id = request.id;
    final isPost = request.isPost;

    final response = await DioClient.dio
        .get('$customerOrderEndpoint/$id/full?isPost=$isPost');
    return OrderDetails.fromJson(response.data, hasExtra: true);
  }

  @Deprecated('To be removed.')
  static Future<ApiResponse<OrderPendingAction?>> getPendingActionOld() async {
    try {
      final response =
          await DioClient.dio.get('$customerOrderEndpoint/pending-action');

      if (response.data == null || response.data.toString().isEmpty) {
        return ApiResponse(data: null);
      }

      OrderPendingAction? data;
      try {
        data = OrderPendingAction.fromJson(response.data);
      } catch (e) {
        return ApiResponse();
      }
      return ApiResponse(data: data);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<OrderPendingAction?> getPendingAction() async {
    /// Gracefully avoid making the request by
    /// returning null if user is not authenticated.
    if (DioClient.tokens?.access == null) return null;

    const path = '$customerOrderEndpoint/pending-action';
    final response = await DioClient.dio.get(path);

    if (response.data == null) return null;
    if (response.data is! Map) return null;

    return OrderPendingAction.fromJson(response.data);
  }

  static Future<ChatScreenArgs> getParticipantNameByOrderId(String id) async {
    final response = await DioClient.dio
        .get('$orderEndpoint/$id/$orderMessagePath/participant');
    return ChatScreenArgs.fromJson(response.data);
  }

  static Future<ApiResponse<bool>> acceptOrderPrice(String id) async {
    try {
      await DioClient.dio.put('/orders/$id/agree-price');

      return ApiResponse<bool>(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<DateTime>> confirmOrderInProgress(
    String id,
    bool isStarted,
  ) async {
    final data = {'isStarted': isStarted};

    try {
      final response =
          await DioClient.dio.put('/orders/$id/confirm-start', data: data);

      final strDate = response.data['statusDateChanged'];
      final result = DateTime.parse(strDate).toUtc();
      return ApiResponse<DateTime>(data: result);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<bool>> setOrderPrice(
    String id,
    num amount,
  ) async {
    final data = {'amount': amount};
    try {
      await DioClient.dio.put('/invoices/$id/order/price', data: data);

      return ApiResponse<bool>(data: true);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<DateTime>> cancelOrderPrice(String id) async {
    try {
      final response = await DioClient.dio.put('/orders/$id/cancel');

      final strDate = response.data['statusDateChanged'];
      final result = DateTime.parse(strDate).toUtc();
      return ApiResponse<DateTime>(data: result);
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
      final filename = path.split('/').last;
      final file = await MultipartFile.fromFile(path, filename: filename);
      data.files.add(MapEntry('Files', file));
    }

    try {
      final response = await DioClient.dio.post('/order-disputes', data: data);
      return ApiResponse<String>(data: response.data);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<VendorOrderDetails> geCustomerOrderDetails(String id) async {
    final response = await DioClient.dio.get('$vendorOrderEndpoint/$id');

    return VendorOrderDetails.fromJson(response.data);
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

      return ApiResponse(data: response.data['paymentUri']);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<TxnResponse>> verifyTransactions({
    required String transactionId,
    required String uniqueReference,
  }) async {
    const path = '/transactions/status';
    final data = {
      'transactionId': transactionId,
      'uniqueReference': uniqueReference
    };

    try {
      final response = await DioClient.dio.post(path, data: data);

      return ApiResponse(data: TxnResponse.fromJson(response.data));
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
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
    return TxnStatus.values.singleWhere((e) => e.label == str);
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
        statusDateChanged: DateTime.parse(json['statusDateChanged']));
  }
}
