import 'package:dio/dio.dart';
import 'network/image_compression_helper.dart';

/// Creates a MultipartFile from a file path with automatic image compression
/// 
/// Images larger than 1MB will be automatically compressed before upload
/// to reduce upload time and bandwidth usage.
Future<MultipartFile> multipartFile(String path) async {
  // Compress image if it's an image file and larger than 1MB
  final processedPath = await ImageCompressionHelper.compressImageIfNeeded(path);
  
  return await MultipartFile.fromFile(
    processedPath,
    filename: path.split('/').last,
  );
}
