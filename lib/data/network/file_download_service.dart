import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

class FileDownloadService {
  final Dio _dio = Dio();

  // Download  and return its local path
  Future<String> downloadFile(String url) async {
    try {
      final directory = await getTemporaryDirectory();
      final fileName = url.split('/').last;
      final filePath = '${directory.path}/$fileName';

      final response = await _dio.download(url, filePath);

      if (response.statusCode == 200) {
        return filePath;
      } else {
        throw Exception('Failed to download file from $url');
      }
    } catch (e) {
      throw Exception('Error downloading file: $e');
    }
  }
}
