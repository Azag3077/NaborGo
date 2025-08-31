import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/ad.dart';
import '../../data/network/api_services/ads.dart';

final homeSwiperAdsProvider = FutureProvider<List<AdDto>>(
    (_) async => await AdsController.getHomeSwiperAds());
