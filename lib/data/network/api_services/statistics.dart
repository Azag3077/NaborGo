import '../../models/statistics.dart';
import '../dio_client.dart';

abstract class VendorStatisticsService {
  static Future<VendorStatistics> getVendorStatistics() async {
    final response = await DioClient.dio.get('/vendor/orders/me/statistics');
    return VendorStatistics.fromJson(response.data);
  }
}
