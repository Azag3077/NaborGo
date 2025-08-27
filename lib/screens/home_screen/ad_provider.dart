import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/ad.dart';
import '../../data/network/api_services/ads.dart';

final homeSwiperAdsProvider = FutureProvider<List<AdDto>>((final Ref ref) async {
  final List<AdDto> ads = await AdsController.getHomeSwiperAds();
  return ads;
});