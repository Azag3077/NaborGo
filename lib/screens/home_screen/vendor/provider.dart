import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/documents.dart';
import '../../../data/models/statistics.dart';
import '../../../data/network/api_services/documents.dart';
import '../../../data/network/api_services/statistics.dart';
import '../../../pages/account/customer/page.dart';
import '../../../pages/help_feed/community/provider.dart';
import '../../../pages/kyc/page.dart';
import '../../../routers/app_routes.dart';
import '../../../utils/providers.dart';
import '../../navigation_bar_screen/provider.dart';

class _Provider {
  _Provider(this._ref);

  final Ref _ref;

  Future<void> refreshState([bool refreshFeeds = true]) async {
    _ref.invalidate(vendorDocumentFutureProvider);
    _ref.invalidate(vendorStatisticsFutureProvider);

    if (refreshFeeds) {
     return await _ref.read(communityTabProvider.notifier).onRetry();
    }
  }

  void onProfile(BuildContext context) =>
      pushNamed(context, CustomerAccountScreen.routeName);

  void onAnnouncement(BuildContext context, Document? doc) =>
      pushNamed(context, KycGetStartedPage.routeName, arguments: doc);

  void onCompleted() => _switchBottomNavTo(4);

  void onOngoing() => _switchBottomNavTo(4);

  void onPending() => _switchBottomNavTo(4);

  void onThisYear() => _switchBottomNavTo(3);

  void onThisMonth() => _switchBottomNavTo(3);

  void onThisWeek() => _switchBottomNavTo(3);

  void _switchBottomNavTo(int index) =>
      _ref.read(navigationScreenProvider.notifier).updatePageIndex(index);
}

final vendorHomePageProvider = Provider((ref) => _Provider(ref));

final vendorDocumentFutureProvider = FutureProvider<Document?>((ref) async {
  final userProfile = ref.watch(userProfileProvider);

  if (userProfile?.isDocumentVerified == true) return null;

  return await DocumentsService.getDocuments();
});

final vendorStatisticsFutureProvider = FutureProvider<VendorStatistics>(
    (_) async => await VendorStatisticsService.getVendorStatistics());
