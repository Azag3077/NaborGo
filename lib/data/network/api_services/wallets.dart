import 'package:dio/dio.dart';

import '../../models/wallet.dart';
import '../api_response.dart';
import '../dio_client.dart';

abstract class WalletsService {
  static Future<PaginatedResponse<TransactionItem>> getWallets({
    String? searchTerm,
    int? pageNumber,
    int? pageSize,
  }) async {
    final response = await DioClient.dio.get(
      '/transactions',
      queryParameters: {
        'SearchTerm': searchTerm,
        'PageNumber': pageNumber ?? 0,
        'PageSize': pageSize,
      },
    );

    return PaginatedResponse.fromJson(response.data, TransactionItem.fromJson);
  }

  static Future<ApiResponse> transfer(String orderId, bool toWallet) async {
    final key = toWallet ? 'wallet' : 'bank-account';
    final path = '/wallets/transfer-to-$key';
    final data = {'orderId': orderId};

    try {
      await DioClient.dio.post(path, data: data);
      return ApiResponse(data: true);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }

  static Future<ApiResponse> withdraw(num amount) async {
    const path = '/wallets/me/withdraw';
    final data = {'amount': amount};
    try {
      await DioClient.dio.post(path, data: data);
      return ApiResponse(data: true);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }
}
