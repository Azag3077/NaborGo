import '../../models/message.dart';
import '../api_response.dart';
import '../constants.dart';
import '../dio_client.dart';

abstract class OrderMessagesController {
  static Future<PaginatedResponse<MessageData>> getByVendorOrderId(
      {required String orderId,
      DateTime? after,
      int? pageNumber,
      int? pageSize}) {
    return _getMessages(
      endpoint: vendorOrderMessagesEndpoint,
      orderId: orderId,
      after: after,
      pageNumber: pageNumber,
      pageSize: pageSize,
    );
  }

  static Future<PaginatedResponse<MessageData>> getByPostOrderId(
      {required String orderId,
      DateTime? after,
      int? pageNumber,
      int? pageSize}) {
    return _getMessages(
      endpoint: postOrderMessagesEndpoint,
      orderId: orderId,
      after: after,
      pageNumber: pageNumber,
      pageSize: pageSize,
    );
  }

  static Future<PaginatedResponse<MessageData>> _getMessages({
    required String endpoint,
    required String orderId,
    DateTime? after,
    int? pageNumber,
    int? pageSize,
  }) async {
    try {
      final response = await DioClient.dio.get(
        endpoint,
        queryParameters: {
          'orderId': orderId,
          'after': after,
          'PageNumber': pageNumber ?? 0,
          'PageSize': pageSize ?? 40,
        },
      );

      var paginatedResponse =
          PaginatedResponse.fromJson(response.data, MessageData.fromJson);

      await Future.wait(
          paginatedResponse.data.map((message) => message.processFileUri()));

      return paginatedResponse;
    } catch (e) {
      return Future.error(e);
    }
  }
}
