import 'dio_client.dart';

class ApiServices {
  final dio = DioClient().dio;

  Future<List<dynamic>> fetchUsers() async {
    final response = await dio.get('/users');
    return response.data; // Return a list of users
  }
}