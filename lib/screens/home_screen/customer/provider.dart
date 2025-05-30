import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../routers/app_routes.dart';
import '../../../data/models/service.dart';
import '../../../data/network/api_services/services.dart';
import '../../../pages/account/customer/page.dart';
import '../../../pages/help_feed/tabs/community/provider.dart';
import '../../../pages/notification/page.dart';
import '../../../pages/post_request/page.dart';
import '../../../pages/vendors/page.dart';
import '../../navigation_bar_screen/provider.dart';
import '../../search_screen/search_screen_provider.dart';

class _Provider {
  _Provider(this.ref);

  final Ref ref;

  Future<void> onQuickRequest(BuildContext context, Service service) async {
    pushNamed(context, VendorsPage.routeName, arguments: service);
    Future.delayed(const Duration(seconds: 1), () {
    ref.invalidate(customerHomeFutureProvider);
    ref.read(searchServicesFutureNotifierProvider.notifier).fetchInitial();
    });
  }

  Future<void> onSearchService() async {
    ref.read(navigationScreenProvider.notifier).updatePageIndex(1);
    await Future.delayed(const Duration(milliseconds: 700));
    ref.read(searchServicesFutureNotifierProvider.notifier).focusSearchField();
  }

  void onMoreQuickRequest() =>
      ref.read(navigationScreenProvider.notifier).updatePageIndex(1);

  void onCommunity() =>
      ref.read(navigationScreenProvider.notifier).updatePageIndex(3);

  Future<void> onRetry() async {
    ref.read(communityTabProvider.notifier).onRetry();
    ref.invalidate(customerHomeFutureProvider);
  }

  Future<void> refresh() async {
    return ref.refresh(customerHomeFutureProvider);
  }

  void onBellIcon(BuildContext context) =>
      pushNamed(context, NotificationPage.routeName);

  void onFirstname(BuildContext context) =>
      pushNamed(context, CustomerAccountScreen.routeName);

  void onPostFeed(BuildContext context) =>
      pushNamed(context, PostRequestPage.routeName);
}

final customerHomeFutureProvider1 = Provider((ref) => _Provider(ref));

final customerHomeFutureProvider = FutureProvider<ServicesData>(
    (ref) async => await ServicesController.getServices(pageSize: 20));
