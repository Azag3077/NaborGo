import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/network_error_widget.dart';
import '../../constants/color_constants.dart';
import '../../data/models/vendor_service.dart';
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
          return Column(
            children: <Widget>[
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => ref.refresh(provider.future),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        // Profile Header
                        Container(
                          margin: EdgeInsets.fromLTRB(
                              16.0.w, 8.0.h, 16.0.w, 12.0.h),
                          padding: EdgeInsets.all(14.0.w),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                epicBlue.withValues(alpha: 0.05),
                                epicBlue.withValues(alpha: 0.02),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20.0.r),
                            border: Border.all(
                              color: epicBlue.withValues(alpha: 0.1),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              ProfileImage(
                                imageUrl: userProfile.photoFileUri,
                                dimension: 60.0.r,
                              ),
                              12.0.horizontalSpace,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      userProfile.fullName,
                                      style: TextStyle(
                                        fontSize: 18.0.spMin,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF0E0E0E),
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    4.0.verticalSpace,
                                    Row(
                                      children: <Widget>[
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 6.0.w,
                                            vertical: 3.0.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.orange
                                                .withValues(alpha: 0.15),
                                            borderRadius:
                                                BorderRadius.circular(5.0.r),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              Icon(
                                                Icons.star_rounded,
                                                color: Colors.orange.shade700,
                                                size: 13.0.sp,
                                              ),
                                              3.0.horizontalSpace,
                                              Text(
                                                '${data.averageRating}',
                                                style: TextStyle(
                                                  fontSize: 12.0.spMin,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.orange.shade700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        6.0.horizontalSpace,
                                        Text(
                                          '${data.totalReviews} reviews',
                                          style: TextStyle(
                                            fontSize: 12.0.spMin,
                                            color: const Color(0xFF6B7280),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              8.0.horizontalSpace,
                              Builder(
                                builder: (context) {
                                  final trustScore =
                                      VisibilityScore.parse(data.trustLevel);
                                  return Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.0.w,
                                      vertical: 5.0.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: trustScore.bgColor,
                                      borderRadius:
                                          BorderRadius.circular(8.0.r),
                                      border: Border.all(
                                        color: trustScore.fgColor
                                            .withValues(alpha: 0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Icon(
                                          Icons.verified_rounded,
                                          color: trustScore.fgColor,
                                          size: 14.0.sp,
                                        ),
                                        2.0.verticalSpace,
                                        Text(
                                          trustScore.label,
                                          style: TextStyle(
                                            fontSize: 10.0.spMin,
                                            fontWeight: FontWeight.w700,
                                            color: trustScore.fgColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        // Trust Score Alert Banner (Only shown for Low trust level)
                        if (data.trustLevel.toLowerCase() == 'low' &&
                            data.trustMessage != null)
                          Container(
                            width: double.infinity,
                            margin:
                                EdgeInsets.fromLTRB(16.0.w, 0, 16.0.w, 16.0.h),
                            padding: EdgeInsets.all(12.0.w),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.red.shade50,
                                  Colors.red.shade50.withValues(alpha: 0.3),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              border: Border.all(
                                color: Colors.red.shade200,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(12.0.r),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Container(
                                  padding: EdgeInsets.all(6.0.w),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade100,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.warning_rounded,
                                    color: Colors.red.shade700,
                                    size: 18.0.sp,
                                  ),
                                ),
                                10.0.horizontalSpace,
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Text(
                                        'Trust Score Alert',
                                        style: TextStyle(
                                          fontSize: 13.0.spMin,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.red.shade900,
                                        ),
                                      ),
                                      3.0.verticalSpace,
                                      Text(
                                        data.trustMessage!,
                                        style: TextStyle(
                                          fontSize: 12.0.spMin,
                                          color: Colors.red.shade800,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        // My Services Section
                        Padding(
                          padding:
                              EdgeInsets.fromLTRB(16.0.w, 0, 16.0.w, 8.0.h),
                          child: Text(
                            'My Services',
                            style: TextStyle(
                              fontSize: 16.0.spMin,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0E0E0E),
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        // Services List
                        ...List.generate(data.vendorServices.length, (index) {
                          final service = data.vendorServices[index];
                          return ServiceCard(
                            title: service.name,
                            description: service.description,
                            isActive: service.isActive,
                            vendorServiceId: service.id,
                            onEdit: () => notifier.editServiceDescription(
                                context, service),
                            onEditMedia: () =>
                                notifier.editServiceMedia(context, service),
                            onToggle: () =>
                                notifier.toggleAvailability(service.id),
                            onEditPricing: () =>
                                notifier.editServicePricing(context, service),
                          );
                        }),
                        // Performance Metrics Section
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                              16.0.w, 12.0.h, 16.0.w, 40.0.h),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Performance Metrics',
                                style: TextStyle(
                                  fontSize: 16.0.spMin,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0E0E0E),
                                  letterSpacing: -0.2,
                                ),
                              ),
                              12.0.verticalSpace,
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: _MetricCard(
                                      count: '${data.ordersCompleted}',
                                      label: 'Orders\nCompleted',
                                      icon: Icons.check_circle_rounded,
                                      color: const Color(0xFF10B981),
                                    ),
                                  ),
                                  12.0.horizontalSpace,
                                  Expanded(
                                    child: _MetricCard(
                                      count: '${data.completionRate}%',
                                      label: 'Completion\nRate',
                                      icon: Icons.trending_up_rounded,
                                      color: epicBlue,
                                    ),
                                  ),
                                ],
                              ),
                              10.0.verticalSpace,
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: _MetricCard(
                                      count: '${data.cancellationRate}%',
                                      label: 'Cancellation\nRate',
                                      icon: Icons.cancel_rounded,
                                      color: const Color(0xFFEF4444),
                                    ),
                                  ),
                                  12.0.horizontalSpace,
                                  Expanded(
                                    child: _MetricCard(
                                      count: data.trustLevel,
                                      label: 'Trust\nLevel',
                                      icon: Icons.shield_rounded,
                                      color: Colors.purple,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.count,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String count;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.0.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.0.r),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: EdgeInsets.all(6.0.w),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.0.r),
            ),
            child: Icon(
              icon,
              color: color,
              size: 18.0.sp,
            ),
          ),
          8.0.verticalSpace,
          Text(
            count,
            style: TextStyle(
              fontSize: 20.0.spMin,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0E0E0E),
              letterSpacing: -0.5,
              height: 1,
            ),
          ),
          4.0.verticalSpace,
          Text(
            label,
            style: TextStyle(
              fontSize: 11.0.spMin,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF6B7280),
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
