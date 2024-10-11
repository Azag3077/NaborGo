import 'package:dio/dio.dart';

import '../constants.dart';
import '../models/service.dart';

class ServicesController {
  final Dio _dio;

  ServicesController(this._dio);

  Future<List<Service>?> getServices([String? searchTerm]) async {
    final response = await _dio.get(
      services,
      queryParameters: {
        'searchTerm': searchTerm,
      },
    );

    return response.data
        .map<Service>((json) => Service.fromJson(json))
        .toList();
  }
}
