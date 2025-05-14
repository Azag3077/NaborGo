import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/error_widget.dart';
import '../../../../constants/color_constants.dart';
import '../../../../data/models/feed.dart';
import '../../components/details_layout.dart';
import 'provider.dart';

class CustomerRegularOrderDetailsPage extends ConsumerWidget {
  const CustomerRegularOrderDetailsPage(this.id, {super.key});

  final String id;

  static const routeName = 'customer-regular-order-details';

  double get _height => 250.0.h;

  Widget _buildLoadingSpinner(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        color: epicBlue,
        strokeCap: StrokeCap.round,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsyncValue =
        ref.watch(customerRegularOrderDetailsPageProvider(id));
    final notifier =
        ref.watch(customerRegularOrderDetailsPageProvider(id).notifier);

    return Scaffold(
      body: stateAsyncValue.when(
        loading: () => _buildLoadingSpinner(context),
        error: (error, stackTrace) {
          if (stateAsyncValue.isLoading) return _buildLoadingSpinner(context);

          return Padding(
            padding: EdgeInsets.only(top: 120.0.h),
            child: FutureErrorWidget(
              error: error,
              stackTrace: stackTrace,
              actionCallback: () =>
                  ref.refresh(customerRegularOrderDetailsPageProvider(id)),
            ),
          );
        },
        data: (details) {
          return ListView(
            children: <Widget>[
              /// 📋 Request Details
              PostDetailLayout(
                username: 'customerName',
                title: 'details.vendorName',
                content: 'details.content',
                address: 'details.city',
                createdOn: DateTime.now(),
                fileUris: details.fileUris,
                isLoading: false,
                isCustomer: true,
                status: FeedResponseStatus.$Completed,
              ),
            ],
          );
        },
      ),
    );
  }
}
