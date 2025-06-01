import '../../models/message.dart';
import '../api_response.dart';
import '../constants.dart';
import '../dio_client.dart';

abstract class OrderMessagesController {
  static Future<PaginatedResponse<MessageData>> getByOrderId({
    required String orderId,
    DateTime? after,
    int? pageNumber,
    int? pageSize}) async {
    try {
      final response = await DioClient.dio.get(
        vendorOrderMessagesEndpoint,
        queryParameters: {
          'orderId': orderId,
          'after': after,
          'PageNumber': pageNumber ?? 0,
          'PageSize': pageSize ?? 40,
        },
      );

      var paginatedResponse = PaginatedResponse.fromJson(response.data, MessageData.fromJson);

      await Future.wait(paginatedResponse.data.map((message) => message.processFileUri()));

      return paginatedResponse;
    } catch (e) {
      return Future.error(e);
    }
  }
}