import 'package:video_thumbnail/video_thumbnail.dart';

Future<String?> generateThumbnail(String video) async =>
    await VideoThumbnail.thumbnailFile(video: video, quality: 100);
