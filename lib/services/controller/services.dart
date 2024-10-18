import 'package:dio/dio.dart';

import '../constants.dart';
import '../models/service.dart';

class ServicesController {
  ServicesController(this._dio);

  final Dio _dio;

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
