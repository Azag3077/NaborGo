import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/animated_widgets.dart';
import '../../../../components/error_widget.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/num.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/feed.dart';
import '../../../../screens/image_viewer/provider.dart';
import '../../components/details_layout.dart';
import '../../regular/components/profile_and_contact_row.dart';
import '../../state.dart';
import '../components/base_button.dart';
import 'main_page.dart';
import 'provider.dart';

final _isInitializedStateProvider =
    StateProvider.family<bool, int>((_, __) => false);

class Azag {
  const Azag({
    required this.profileImage,
    required this.username,
    required this.createdOn,
    required this.distance,
    required this.status,
    required this.title,
    required this.content,
    required this.address,
    required this.imageUrls,
    required this.price,
    required this.acceptedDate,
  });

  final String? profileImage;
  final String username;
  final DateTime createdOn;
  final String? distance; // Not in response
  final FeedResponseStatus? status;
  final String title;
  final String? content; // Not in order
  final String? address; // Not in community, response and order
  final String? imageUrls; // Not in response and order
  final num? price; // Not in community, response and order
  final DateTime? acceptedDate; // Not in community and response and order
}

class VendorPostOrderDetailsPage extends ConsumerStatefulWidget {
  const VendorPostOrderDetailsPage(this.pageArgs, {super.key});

  static const routeName = 'vendor-post-order-details';
  final AzagDart pageArgs;

  @override
  ConsumerState<VendorPostOrderDetailsPage> createState() =>
      _VendorPostOrderDetailsPageState();
}

class _VendorPostOrderDetailsPageState
    extends ConsumerState<VendorPostOrderDetailsPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = widget.pageArgs;
      // ref.read(vendorPostOrderDetailsPageArgsStateProvider.notifier).state =
      //     args;
      ref.read(_isInitializedStateProvider(args.postId).notifier).state = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isInitialized =
        ref.watch(_isInitializedStateProvider(widget.pageArgs.postId));

    if (!isInitialized) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: Center(
          child: CircularProgressIndicator(
            color: epicBlue,
            strokeCap: StrokeCap.round,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          ),
        ),
      );
    }
    return _Page(widget.pageArgs);
  }
}

class _Page extends ConsumerWidget {
  const _Page(this.pageArgs);
  final AzagDart pageArgs;

  Widget _buildTitleText(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.0.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 16.0.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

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
    // final pageArgs = ref.watch(vendorPostOrderDetailsPageArgsStateProvider)!;
    final id = pageArgs.postId;
    final asyncValue = ref.watch(vendorPostOrderDetailsFutureProvider(id));
    final notifier =
        ref.read(vendorPostOrderDetailsFutureProvider(id).notifier);

    final isSilentlyReloading = ref.watch(isSilentlyReloadingStateProvider(id));
    final state = ref.watch(azagTempStateProvider(id));

    return AzagPage(pageArgs);
    return Material(
      child: asyncValue.when(
        loading: () => _buildLoadingSpinner(context),
        error: (error, stackTrace) {
          if (asyncValue.isLoading) {
            return _buildLoadingSpinner(context);
          }

          return Padding(
            padding: EdgeInsets.only(top: 120.0.h),
            child: FutureErrorWidget(
              error: error,
              stackTrace: stackTrace,
              actionCallback: () =>
                  ref.invalidate(vendorPostOrderDetailsFutureProvider),
            ),
          );
        },
        data: (orderDetails) {
          final extraDetails = orderDetails.extraDetails;

          return Scaffold(
            appBar: AppBar(title: const Text('Task Details')),
            body: Column(
              children: <Widget>[
                CustomAnimatedSwitcher(
                  value: isSilentlyReloading,
                  child: LinearProgressIndicator(
                    color: epicBlue,
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                    minHeight: 2.0.h,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                    child: RefreshIndicator(
                      onRefresh: () => ref.refresh(
                          vendorPostOrderDetailsFutureProvider(id).future),
                      child: CustomScrollView(
                        slivers: <Widget>[
                          /// Poster Profile, Post Description, DateTime and Address
                          SliverList(
                            delegate: SliverChildListDelegate(
                              <Widget>[
                                if (!orderDetails.status.isAvailable &&
                                    !orderDetails.status.isPending)
                                  Row(
                                    spacing: 6.0.w,
                                    children: <Widget>[
                                      Text(
                                        'Service:',
                                        style: TextStyle(
                                          color: Colors.blueGrey.shade600,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14.0.sp,
                                        ),
                                      ),
                                      Text(
                                        'Post request',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15.0.sp,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        'Order ID:',
                                        style: TextStyle(
                                          color: Colors.blueGrey.shade600,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14.0.sp,
                                        ),
                                      ),
                                      Text(
                                        extraDetails!.reference
                                            .split('-')
                                            .first,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15.0.sp,
                                        ),
                                      ),
                                    ],
                                  ),

                                Divider(height: 14.0.h),

                                /// 📋 Profile & Contact Row
                                if (extraDetails != null)
                                  ProfileAndContactRow(
                                    userType: 'Helping Neighbor',
                                    imageUrl: extraDetails.customerPhotoFileUri,
                                    username: extraDetails.customerName,
                                    averageRating:
                                        extraDetails.customerAverageRating,
                                    // showStatus: !orderDetailsAsyncValue.isLoading,
                                    showStatus: true,
                                    status: extraDetails.status,
                                    // statusDateChanged:
                                    //     extraDetails.statusDateChanged!,
                                    statusDateChanged: extraDetails.createdOn,
                                    showContactIcons:
                                        extraDetails.dispute == null,
                                    onChatUser: () =>
                                        // notifier.onChatUser(context),
                                        {},
                                    onCallUser: () =>
                                        // notifier.onCallUser(context),
                                        {},
                                  ),
                                8.0.verticalSpace,
                                Divider(height: 18.0.h),

                                /// 📋 Request Details
                                PostDetailLayout(
                                  username: 'customerName',
                                  title: orderDetails.title,
                                  content: orderDetails.content,
                                  // address: address,
                                  address: 'address',
                                  createdOn: orderDetails.createdOn,
                                  fileUris: orderDetails.fileUris,
                                  isLoading: asyncValue.isLoading,
                                  isCustomer: false,
                                  status: orderDetails.status,
                                  // onEdit: (orderDetails.status.isPending ||
                                  //         orderDetails.status.isAvailable)
                                  //     ? () => notifier.onEdit(context)
                                  //     : null,
                                ),
                              ],
                            ),
                          ),

                          ///
                          if (asyncValue.hasValue &&
                              orderDetails.status.isPending)
                            Text('s')
                          else if (asyncValue.hasValue && extraDetails != null)
                            SliverToBoxAdapter(
                              child: Column(
                                children: <Widget>[
                                  8.0.verticalSpace,
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Text(
                                        'Total cost',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 16.0.sp,
                                          color: const Color(0xFF222222),
                                        ),
                                      ),
                                      Text(
                                        extraDetails.price!.toPrice(),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 16.0.sp,
                                          color: const Color(0xFF222222),
                                        ),
                                      ),
                                    ],
                                  ),
                                  8.0.verticalSpace,
                                  const Divider(),
                                  32.0.verticalSpace,
                                  if (orderDetails.status.isActive)
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.0.w,
                                        vertical: 8.0.h,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(12.0.r),
                                        color: tileColor,
                                      ),
                                      child: Row(
                                        spacing: 4.0.w,
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: <Widget>[
                                          Icon(
                                            CupertinoIcons
                                                .check_mark_circled_solid,
                                            color: epicBlue,
                                            size: 18.0,
                                          ),
                                          Flexible(
                                            child: Text(
                                              '${extraDetails.customerName} is currently helping you',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                color: Colors.grey.shade700,
                                                fontSize: 13.0.sp,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          SliverToBoxAdapter(child: 48.0.verticalSpace),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: ActionButton(
              isCustomer: false,
              status: orderDetails.status,
              onPostOffer: () => notifier.onPostOffer(context),
              onMarkAsComplete: () => notifier.onMarkAsComplete(context),
            ),
          );
        },
      ),
    );
  }
}
