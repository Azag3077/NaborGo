import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../components/spinner.dart';
import '../../../components/webview.dart';
import '../../../core/extensions/num_duration.dart';
import '../../../data/enums.dart';
import '../../../data/models/customer_orders.dart';
import '../../../data/network/api_response.dart';
import '../../../data/network/api_services/orders.dart';
import '../../../pages/booking_summary/page.dart';
import '../../../providers/pagination.dart';
import '../../../routers/app_routes.dart';
import '../../../utils/toast.dart';
import '../../navigation_bar_screen/provider.dart';

final customerOrdersPageProvider = AsyncNotifierProviderFamily<_Notifier,
    PaginatedResponse<CustomerOrder>, String?>(_Notifier.new);

class _Notifier extends PaginatedFamilyAsyncNotifier<CustomerOrder, String?> {
  final _sizePerPage = 20;

  @override
  Future<PaginatedResponse<CustomerOrder>> fetchData({
    required int page,
    required String search,
    required CancelToken cancelToken,
  }) async {
    const total = 36;
    final reminder = total - (page == 1 ? 0 : state.value?.data.length ?? 0);
    final len = min(_sizePerPage, reminder);

    final data = List.generate(len, (i) {
      final index = (i + 1) + (page - 1) * _sizePerPage;
      final name = 'Plumbing service' ' $index';

      return CustomerOrder(
        id: 'id $i',
        vendorName: name,
        photoFileUri: '',
        createdOn: DateTime.now(),
        acceptedDate: DateTime.now(),
      );
    });

    await Future.delayed(2.seconds);

    return PaginatedResponse<CustomerOrder>(totalCount: total, data: data);

    return await OrdersController.getCustomerOrders(
      status: arg ?? 'All',
      pageSize: _sizePerPage,
      pageNumber: page,
    );
  }

  Future<void> onPressed(
    BuildContext context,
    String orderId,
    OrderStatus status,
  ) async {
    if (status != OrderStatus.completed) {
      return pushNamed(context, BookingSummaryPage.routeName).ignore();
    }

    showSpinnerDialog(context, canPop: false);
    final result = await OrdersController.generatePaymentLink(orderId);

    if (!context.mounted) return;
    pop(context);

    if (result.hasError) return showToast(result.error!.message);

    // final _ = await Navigator.push(context, MaterialPageRoute(builder: (_) {
    //   return WebView(
    //     url: result.data!,
    //     onExit: (status) => showToast(status),
    //   );
    // }));
  }

  void onRequestVendor(BuildContext context) =>
      ref.read(navigationScreenProvider.notifier).updatePageIndex(context, 0);
}
