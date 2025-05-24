
import 'package:geolocator/geolocator.dart';

import '../../../../data/models/feed.dart';
import '../../../../data/network/api_services/feed.dart';
import '../../../../screens/image_viewer/provider.dart';

final postByIdProvider =
    FutureProvider.family<PostDetails, int>((ref, postId) async {
  var pos = await Geolocator.getLastKnownPosition()
         ?? await Geolocator.getCurrentPosition();
  final result = await FeedController.getById(
    id: postId,
    latitude: pos.latitude,
    longitude: pos.longitude
  );
  if (result.hasError) throw result.error!;
  return result.data!;
});