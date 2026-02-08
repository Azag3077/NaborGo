// data/network/api_services/ads.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../models/ad.dart';
import '../constants.dart';
import '../dio_client.dart';

/// Controller for Ads-related API calls.
abstract class AdsController {
  static Future<List<AdDto>> getHomeSwiperAds() async {
    final Response<dynamic> response = await DioClient.dio.get(adsEndpoint);

    final List<dynamic> list = response.data as List<dynamic>;
    final List<AdDto> ads = list
        .map((final dynamic e) => AdDto.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);

    return ads;
  }

  /// Generic placement fetch (when we expose /ads?placement=).
  static Future<List<AdDto>> getByPlacement(final int placement) async {
    final Response<dynamic> response = await DioClient.dio.get(
      adsEndpoint,
      queryParameters: <String, dynamic>{'placement': placement},
    );

    final List<dynamic> list = response.data as List<dynamic>;
    final List<AdDto> ads = list
        .map((final dynamic e) => AdDto.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);

    return ads;
  }

  /// Track ad impression when user sees an ad
  static Future<void> trackImpression(int adId) async {
    try {
      await DioClient.dio.post('/ads/$adId/impression');
    } catch (e) {
      // Silently fail - impression tracking shouldn't block the user
      debugPrint('Failed to track ad impression: $e');
    }
  }
}