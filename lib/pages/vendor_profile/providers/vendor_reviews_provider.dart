import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../constants/asset_path.dart';
import '../../../data/models/review.dart';
import '../../../data/network/api_services/services.dart';
import '../../../routers/app_routes.dart';
import '../page.dart';

class _AsyncReviewsNotifier extends FamilyAsyncNotifier<List<Review>, String> {
  int _totalCount = 0;
  int _pageNumber = 0;
  final int _pageSize = 20;
  final int _threshold = 200;

  @override
  Future<List<Review>> build(String arg) async {
    // TODO: TO BE REMOVED
    await Future.delayed(const Duration(seconds: 2));

    final data = List.generate(10, (index) {
      return Review(
        firstname: 'Shalom',
        lastname: 'Grace',
        profilePic: Work4MeAssetsPath.johnDoe,
        comment:
            'He is an outstanding artisan with speed in delivery of his quality service. Kind and hardworking man.',
        rating: 3.5,
      );
    });

    return data;

    final result = await ServicesController.getVendorReviews(
      id: arg,
      // searchTerm: searchTerm,
      pageNumber: _pageNumber,
      pageSize: _pageSize,
    );

    _pageNumber++;
    _totalCount = result.totalCount;
    return [...state.value ?? [], ...result.reviews];
  }

  bool onNotification(ScrollNotification scrollNotification) {
    final limit = scrollNotification.metrics.maxScrollExtent - _threshold;
    if (scrollNotification.metrics.pixels >= limit &&
        state.value!.length != _totalCount &&
        !state.isRefreshing) {
      ref.invalidate(vendorReviewsFutureNotifierProvider);
    }
    return true;
  }

  void refresh() {
    _totalCount = 0;
    _pageNumber = 0;
    state = const AsyncLoading();
    ref.invalidate(vendorReviewsFutureNotifierProvider);
  }

  Future<void> onService(BuildContext context, String id) async {
    pushNamed(
      context,
      VendorProfilePage.routeName,
      arguments: id,
    );
  }
}

final vendorReviewsFutureNotifierProvider =
    AsyncNotifierProviderFamily<_AsyncReviewsNotifier, List<Review>, String>(
        _AsyncReviewsNotifier.new);
