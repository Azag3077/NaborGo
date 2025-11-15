import 'dart:io';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as path;

class ImageCompressionHelper {
  /// Checks if a file is an image based on its MIME type
  static bool isImageFile(String filePath) {
    final mimeType = lookupMimeType(filePath);
    return mimeType?.startsWith('image/') ?? false;
  }

  /// Checks if a file is a video based on its MIME type
  static bool isVideoFile(String filePath) {
    final mimeType = lookupMimeType(filePath);
    return mimeType?.startsWith('video/') ?? false;
  }

  /// Compresses an image file if it exceeds the specified size threshold
  /// 
  /// Parameters:
  /// - [filePath]: Path to the image file
  /// - [maxSizeInMB]: Maximum file size in megabytes before compression (default: 1MB)
  /// - [quality]: Compression quality (0-100, default: 85)
  /// - [maxWidth]: Maximum width in pixels (default: 1920)
  /// - [maxHeight]: Maximum height in pixels (default: 1920)
  /// 
  /// Returns the path to the compressed image, or original path if compression fails
  static Future<String> compressImageIfNeeded(
    String filePath, {
    double maxSizeInMB = 1.0,
    int quality = 85,
    int maxWidth = 1920,
    int maxHeight = 1920,
  }) async {
    try {
      // Check if file exists
      final file = File(filePath);
      if (!await file.exists()) {
        return filePath;
      }

      // Check if it's an image
      if (!isImageFile(filePath)) {
        return filePath;
      }

      // Check file size
      final fileSizeInBytes = await file.length();
      final fileSizeInMB = fileSizeInBytes / (1024 * 1024);

      // If file is already small enough, return original
      if (fileSizeInMB <= maxSizeInMB) {
        return filePath;
      }

      // Generate output path
      final directory = await getTemporaryDirectory();
      final fileName = path.basenameWithoutExtension(filePath);
      final extension = path.extension(filePath).toLowerCase();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      
      // Use jpg for output to ensure better compression
      final targetExtension = (extension == '.png' || extension == '.jpg' || extension == '.jpeg') 
          ? '.jpg' 
          : extension;
      final targetPath = path.join(
        directory.path,
        'compressed_${fileName}_$timestamp$targetExtension',
      );

      // Compress the image
      final result = await FlutterImageCompress.compressAndGetFile(
        filePath,
        targetPath,
        quality: quality,
        minWidth: maxWidth,
        minHeight: maxHeight,
        format: CompressFormat.jpeg,
      );

      if (result == null) {
        return filePath;
      }

      // Verify the compressed file is actually smaller
      final compressedSize = await result.length();
      if (compressedSize >= fileSizeInBytes) {
        // Compressed file is larger, return original
        await File(result.path).delete();
        return filePath;
      }

      return result.path;
    } catch (e) {
      // If compression fails, return original path
      return filePath;
    }
  }

  /// Compresses an image with aggressive settings for very large files
  /// 
  /// This is useful for files larger than 5MB
  static Future<String> compressImageAggressive(
    String filePath, {
    int quality = 70,
    int maxWidth = 1280,
    int maxHeight = 1280,
  }) async {
    return compressImageIfNeeded(
      filePath,
      maxSizeInMB: 5.0,
      quality: quality,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
  }

  /// Compresses multiple images in parallel
  static Future<List<String>> compressMultipleImages(
    List<String> filePaths, {
    double maxSizeInMB = 1.0,
    int quality = 85,
  }) async {
    final futures = filePaths.map((filePath) {
      return compressImageIfNeeded(
        filePath,
        maxSizeInMB: maxSizeInMB,
        quality: quality,
      );
    });

    return await Future.wait(futures);
  }
}
