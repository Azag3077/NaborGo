import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/asset_path.dart';
import '../../data/models/chat_details.dart';
import '../../data/models/customer_orders.dart';
import '../../data/network/api_response.dart';
import '../../routers/app_routes.dart';
import '../../utils/paginated_provider.dart';
import '../rate_vendor/page.dart';

final bookingSummaryPage =
    AsyncNotifierProviderFamily<_AsyncNotifier, List<ChatDetails>, Null>(
        _AsyncNotifier.new);

class _AsyncNotifier extends PaginatedNotifier<ChatDetails, Null> {
  @override
  Future<PaginatedResponse<ChatDetails>> fetchData({
    required int pageNumber,
    required int pageSize,
  }) async {
    const datLen = 63;
    final lstLen = min(pageSize, datLen - (pageNumber * pageSize));

    final data = List.generate(lstLen, (index) {
      return ChatDetails(
        id: index.toString(),
        imageUrl: Work4MeAssetsPath.profile,
        username: '${r'Abiodun Taiwo'} ${index + 1 + pageNumber * pageSize}',
        message: 'Haven’t you gotten the money I sent?',
        datetime: DateTime.now(),
      );
    });

    await Future.delayed(const Duration(seconds: 2));
    return PaginatedResponse<ChatDetails>(totalCount: datLen, data: data);
  }

  void onTapChatDetails(BuildContext context, int index) {
    final notification = state.value!.elementAt(index);
    state.value![index] = notification.markAsRead();
    state = AsyncData(state.value!);

    final details = state.value!.elementAt(index);
    // final order = CustomerOrder(
    //   id: details.id,
    //   vendorName: details.username,
    //   photoFileUri: details.imageUrl!,
    //   createdOn: details.datetime,
    // );
    // pushNamed(context, AppRoutes.chat.routeName, arguments: order);
  }

  void rateVendor(BuildContext context) =>
      pushNamed(context, RateVendorPage.routeName);
}
