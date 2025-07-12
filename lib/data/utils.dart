import 'package:dio/dio.dart';

Future<MultipartFile> multipartFile(String path) async =>
    await MultipartFile.fromFile(path, filename: path.split('/').last);
