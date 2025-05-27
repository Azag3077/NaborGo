import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/review.dart';
import '../../../data/network/api_response.dart';
import '../../../data/network/api_services/services.dart';
import '../../../providers/pagination.dart';
import '../../../routers/app_routes.dart';
import '../page.dart';

final vendorReviewsFutureNotifierProvider = AsyncNotifierProviderFamily<_AsyncNotifier,
    PaginatedResponse<Review>, String>(_AsyncNotifier.new);

class _AsyncNotifier
    extends PaginatedFamilyAsyncNotifier<Review, String> {
  final _pageSize = 20;

  @override
  Future<PaginatedResponse<Review>> fetchData({
    required int page,
    required String search,
    required CancelToken cancelToken,
  }) async {
    return await ServicesController.getVendorReviews(
      id: arg,
      // searchTerm: searchTerm,
      pageNumber: page,
      pageSize: _pageSize,
    );
  }

  void onService(BuildContext context, String id) =>
      pushNamed(context, VendorProfilePage.routeName, arguments: id);
}
