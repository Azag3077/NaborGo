import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/animated_widgets.dart';
import '../../../../components/error_widget.dart';
import '../../../../constants/asset_path.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/num.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/feed.dart';
import '../../../../data/models/offer.dart';
import '../../components/card.dart';
import '../../components/details_layout.dart';
import '../../components/popup_menu_item.dart';
import '../../regular/components/profile_and_contact_row.dart';
import '../components/base_button.dart';
import 'provider.dart';

enum PostOrderDetailsRouteFrom {
  community,
  myPost,
  order,
  notification,
  id,
}

class PostOrderDetailsPageArgs {
  const PostOrderDetailsPageArgs({
    required this.postId,
    required this.routeFrom,
    this.tab,
    this.orderDetails,
  });

  final int postId;
  final PostOrderDetailsRouteFrom routeFrom;
  final OrderTab? tab;
  final PostOrderDetails? orderDetails;
}

final _isInitializedStateProvider =
    StateProvider.family<bool, int>((_, __) => false);

class CustomerPostOrderDetailsPage extends ConsumerStatefulWidget {
  const CustomerPostOrderDetailsPage(this.pageArgs, {super.key});

  static const routeName = 'customer-post-order-details';
  final PostOrderDetailsPageArgs pageArgs;

  @override
  ConsumerState<CustomerPostOrderDetailsPage> createState() =>
      _CustomerPostOrderDetailsPageState();
}

class _CustomerPostOrderDetailsPageState
    extends ConsumerState<CustomerPostOrderDetailsPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = widget.pageArgs;
      ref.read(postOrderDetailsPageArgsStateProvider.notifier).state = args;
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
    return const _Page();
  }
}

class _Page extends ConsumerWidget {
  const _Page();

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

  Widget _buildLoadingWidget(FeedResponseStatus status) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: _height,
        child: Column(
          children: <Widget>[
            50.0.verticalSpace,
            SizedBox.square(
              dimension: 24.0.h,
              child: CircularProgressIndicator(
                strokeWidth: 2.5.w,
                backgroundColor: epicBlueSecondary,
              ),
            ),
            8.0.verticalSpace,
            if (status.isPending)
              const Text(
                'Searching for available offers...',
                // style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pageArgs = ref.watch(postOrderDetailsPageArgsStateProvider)!;
    final id = pageArgs.postId;
    final asyncValue = ref.watch(customerPostOrderDetailsFutureProvider(id));
    final notifier =
        ref.read(customerPostOrderDetailsFutureProvider(id).notifier);
    final loadingState = ref.watch(loadingStateProvider);

    final isSilentlyReloading = ref.watch(isSilentlyReloadingStateProvider(id));

    final address = asyncValue.valueOrNull?.customerAddress;
    final offers = asyncValue.valueOrNull?.offers;
    final error = asyncValue.error;
    final stackTrace = asyncValue.stackTrace;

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
                  ref.invalidate(customerPostOrderDetailsFutureProvider),
            ),
          );
        },
        data: (orderDetails) {
          final extraDetails = orderDetails.extraDetails;

          return Scaffold(
            appBar: AppBar(
              title: Text(
                orderDetails.status.isPending || orderDetails.status.isAvailable
                    ? 'Post Request'
                    : 'Order Details',
              ),
              actions: <Widget>[
                if (orderDetails.status.isPending ||
                    orderDetails.status.isAvailable)
                  PopupMenuButton(
                    position: PopupMenuPosition.under,
                    offset: const Offset(0.0, 8.0),
                    itemBuilder: (BuildContext context) {
                      return <CustomPopupMenuItem>[
                        CustomPopupMenuItem(
                          text: 'Share post',
                          iconData: Icons.share_outlined,
                          onTap: () => notifier.onShare(context),
                        ),
                        if (orderDetails.status.isPending)
                          CustomPopupMenuItem(
                            text: 'Edit post',
                            iconData: Icons.drive_file_rename_outline,
                            onTap: () => notifier.onEdit(context),
                          ),
                        if (orderDetails.status.isPending)
                          CustomPopupMenuItem(
                            text: 'Delete post',
                            iconData: CupertinoIcons.delete,
                            iconColor: Theme.of(context).colorScheme.error,
                            textColor: Theme.of(context).colorScheme.error,
                            onTap: () => notifier.onDelete(context),
                          ),
                      ];
                    },
                  ),
                12.0.horizontalSpace,
              ],
            ),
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
                          customerPostOrderDetailsFutureProvider(id).future),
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
                                    userType: 'Helper',
                                    imageUrl: extraDetails.vendorPhotoFileUri,
                                    username: extraDetails.vendorName,
                                    averageRating:
                                        extraDetails.vendorAverageRating,
                                    // showStatus: !orderDetailsAsyncValue.isLoading,
                                    showStatus: true,
                                    status: extraDetails.status,
                                    statusDateChanged:
                                        extraDetails.statusDateChanged!,
                                    showContactIcons:
                                        extraDetails.dispute == null,
                                    onChatUser: () =>
                                        notifier.onChatUser(context),
                                    onCallUser: () =>
                                        notifier.onCallUser(context),
                                  ),
                                8.0.verticalSpace,
                                Divider(height: 18.0.h),

                                /// 📋 Request Details
                                PostDetailLayout(
                                  username: 'customerName',
                                  title: orderDetails.title,
                                  content: orderDetails.content,
                                  address: address,
                                  createdOn: orderDetails.createdOn,
                                  fileUris: orderDetails.fileUris,
                                  isLoading: asyncValue.isLoading,
                                  isCustomer: true,
                                  status: orderDetails.status,
                                  onEdit: (orderDetails.status.isPending ||
                                          orderDetails.status.isAvailable)
                                      ? () => notifier.onEdit(context)
                                      : null,
                                ),
                              ],
                            ),
                          ),

                          /// 'Interested helper' label
                          if (orderDetails.status.isPending)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: EdgeInsets.only(top: 8.0.h),
                                child: _buildTitleText(
                                  'Interested helpers ('
                                  '${offers?.length ?? '?'})',
                                ),
                              ),
                            ),

                          /// Error View
                          if (error != null && stackTrace != null)
                            if (asyncValue.isLoading)
                              _buildLoadingWidget(orderDetails.status)
                            else
                              SliverToBoxAdapter(
                                child: SizedBox(
                                  height: _height,
                                  child: FutureErrorWidget(
                                    error: error,
                                    stackTrace: stackTrace,
                                    actionCallback: () => ref.invalidate(
                                        customerPostOrderDetailsFutureProvider),
                                  ),
                                ),
                              )

                          /// Loading view
                          else if (asyncValue.isLoading && !asyncValue.hasValue)
                            _buildLoadingWidget(orderDetails.status)

                          ///
                          else if (asyncValue.hasValue &&
                              orderDetails.status.isPending)
                            if (offers!.isEmpty)
                              if (asyncValue.isLoading)
                                _buildLoadingWidget(orderDetails.status)
                              else
                                SliverToBoxAdapter(
                                  child: Container(
                                    height: _height,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 32.0.w),
                                    child: Column(
                                      spacing: 8.0.h,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: <Widget>[
                                        Image.asset(ImageAssetNames.emptyFeed)
                                            .animate()
                                            .fade(duration: 600.ms)
                                            .scale(
                                                duration: 600.ms,
                                                curve: Curves.elasticOut),
                                        Text(
                                          'No one has shown interest in offering help '
                                          'for your request, pls check back later.',
                                          textAlign: TextAlign.center,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        )
                                            .animate()
                                            .fadeIn(duration: 400.ms)
                                            .slideY(
                                                begin: 0.5, duration: 500.ms),
                                        8.0.verticalSpace,
                                        FilledButton(
                                          onPressed: () => ref.invalidate(
                                              customerPostOrderDetailsFutureProvider),
                                          style: FilledButton.styleFrom(
                                            backgroundColor: epicBlue,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(4.0.r),
                                            ),
                                          ),
                                          child: Row(
                                            spacing: 8.0.w,
                                            mainAxisSize: MainAxisSize.min,
                                            children: const <Widget>[
                                              Icon(Icons.refresh),
                                              Text('Refresh'),
                                            ],
                                          ),
                                        )
                                            .animate()
                                            .fadeIn(duration: 400.ms)
                                            .slideY(
                                                begin: 0.5, duration: 500.ms),
                                      ],
                                    ),
                                  ),
                                )
                            else
                              SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  childCount: offers.length,
                                  (BuildContext context, int index) {
                                    final customer = offers.elementAt(index);
                                    final ignoreIsLoading = loadingState
                                        .contains('Ignore${customer.id}');
                                    final acceptIsLoading = loadingState
                                        .contains('Accept${customer.id}');

                                    return Padding(
                                      padding: EdgeInsets.only(bottom: 12.0.h),
                                      child: RequestCard(
                                        username: customer.name,
                                        userImage: customer.photoFileUri,
                                        createdAt: customer.createdOn,
                                        address: customer.address,
                                        distance: customer.distanceAwayInMetres,
                                        price: customer.price,
                                        description: customer.response,
                                        ignoreIsLoading: ignoreIsLoading,
                                        acceptIsLoading: acceptIsLoading,
                                        onIgnore: () => notifier.onIgnore(
                                            context, customer.id),
                                        onAccept: () => notifier.onAccept(
                                            context, customer.id),
                                      ),
                                    );
                                  },
                                ),
                              )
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
                                              '${extraDetails.vendorName} is currently helping you',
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
              isCustomer: true,
              orderDetails: orderDetails,
              onMakePayment: () => notifier.onMakePayment(context),
              onReviewOrder: () => notifier.onReviewOrder(
                  context, orderDetails.extraDetails!.id),
            ),
          );
        },
      ),
    );
  }

  double get _height => 250.0.h;
}
