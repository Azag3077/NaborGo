import '../../../core/extensions/string.dart';

class Media {
  Media({
    required this.path,
    required this.title,
  });

  final String path;
  final String title;

  bool get isUrl => path.isUrl;

  bool get isImage => path.isImageFile;

  bool get isAsset => path.pathIsAsset;
}
