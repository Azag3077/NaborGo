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
          return Scaffold(
            appBar: AppBar(title: const Text('Order Details')),
            body: ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.0.w),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text('Service:'),
                    Text('House Cleaning'),
                    Text('Order ID 214214'),
                  ],
                ),

                Container(
                  padding: EdgeInsets.symmetric(
                    vertical: 16.0.h,
                    horizontal: 8.0.w,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.0),
                    color: tileColor,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.info,
                            size: 26.0.sp,
                            color: Color(0xFF3D96F0),
                          ),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                children: <InlineSpan>[
                                  TextSpan(
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold),
                                    text: 'Username',
                                  ),
                                  TextSpan(
                                    text: ' accepted your request. '
                                        'They\'ll set a price after reviewing your location.',
                                  )
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: epicBlue),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6.0.r),
                          ),
                        ),
                        child: Text('Chat with some username'),
                      ),
                    ],
                  ),
                ),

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
            ),
          );
        },
      ),
    );
  }
}
