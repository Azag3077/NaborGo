import '../network/api_services.dart';

class UserRepository {
  final ApiServices _apiServices = ApiServices();

  Future<List<dynamic>> getUsers() async {
    return await _apiServices.fetchUsers();
  }
}