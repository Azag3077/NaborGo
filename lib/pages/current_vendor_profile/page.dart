import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/network_error_widget.dart';
import '../../screens/chat/components/profile_image.dart';
import '../../utils/providers.dart';
import 'components/service_card.dart';
import 'provider.dart';

class CurrentVendorProfilePage extends ConsumerWidget {
  const CurrentVendorProfilePage({super.key});

  static const routeName = 'current-vendor-profile';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider)!;
    final provider = currentVendorProfilePageProvider;
    final async = ref.watch(provider);
    final notifier = ref.read(provider.notifier);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Profile'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => notifier.onAccount(context),
          ),
        ],
      ),
      body: async.when(
        loading: () => Center(
          child: CircularProgressIndicator(
            strokeCap: StrokeCap.round,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          ),
        ),
        error: (error, stackTrace) {
          return NetworkErrorWidget(
            error: error,
            stackTrace: stackTrace,
            actionCallback: () => ref.refresh(provider.future),
          );
        },
        data: (data) {
          return RefreshIndicator(
            onRefresh: () => ref.refresh(provider.future),
            child: CustomScrollView(
              slivers: <Widget>[
                // Profile Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16.0.w, 0, 16.0.w, 16.0.h),
                    child: Row(
                      spacing: 14.0.w,
                      children: <Widget>[
                        ProfileImage(
                          imageUrl: userProfile.photoFileUri,
                          dimension: 48.0.r,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              userProfile.fullName,
                              style: TextStyle(
                                fontSize: 20.0.spMin,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Row(
                              children: <Widget>[
                                Icon(
                                  Icons.star,
                                  color: Colors.orange,
                                  size: 18.0.spMin,
                                ),
                                4.0.horizontalSpace,
                                Text(
                                  '${data.averageRating} '
                                  '(${data.totalReviews})',
                                ),
                                12.0.horizontalSpace,
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8.0.w,
                                    vertical: 4.0.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade100,
                                    borderRadius: BorderRadius.circular(8.0.r),
                                  ),
                                  child: Text(
                                    'Visibility Score: ${data.visibilityScore.label}',
                                    style: TextStyle(
                                      fontSize: 12.0.spMin,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    childCount: data.vendorServices.length,
                    (context, index) {
                      final service = data.vendorServices.elementAt(index);
                      return ServiceCard(
                        title: service.name,
                        description: service.description,
                        isActive: service.isActive,
                        onEdit: () =>
                            notifier.editServiceDescription(context, service),
                        onToggle: () => notifier.toggleAvailability(service.id),
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Performance',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16.0.spMin,
                          ),
                        ),
                        12.0.verticalSpace,

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            _Azag(
                              count: '${data.ordersCompleted}',
                              label: 'Orders\nCompleted',
                            ),
                            _Azag(
                              count: '${data.completionRate}%',
                              label: 'Completion\nRate',
                            ),
                            _Azag(
                              count: '${data.cancellationRate}%',
                              label: 'Cancellation\nCompleted',
                            ),
                          ],
                        ),
                        24.0.verticalSpace,

                        // Warning
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(10.0.w),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            border: Border.all(color: Colors.orange.shade200),
                            borderRadius: BorderRadius.circular(8.0.r),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Icon(
                                Icons.warning,
                                color: Colors.orange,
                              ),
                              8.0.horizontalSpace,
                              Expanded(
                                child: Text(
                                  'Your trust score has dropped due to '
                                  'suspected offline transaction encouragement.',
                                  style: TextStyle(
                                    fontSize: 14.0.spMin,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Azag extends StatelessWidget {
  const _Azag({
    required this.count,
    required this.label,
  });

  final String count;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          count,
          style: TextStyle(
            fontSize: 18.0.spMin,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15.0.spMin,
            color: Colors.grey.shade700,
          ),
        )
      ],
    );
  }
}
