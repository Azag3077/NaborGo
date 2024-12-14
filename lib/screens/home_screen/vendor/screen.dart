import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/buttons.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../data/models/vendor_orders.dart';
import '../../../utils/providers.dart';
import '../../orders_screen/vendor/tab_view_page.dart';
import '../components/app_bar.dart';
import 'components/appointment_card.dart';
import 'provider.dart';

class VendorHomeScreen extends ConsumerWidget {
  const VendorHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider)!;
    final state = ref.watch(homeScreenNotifierProvider);
    final notifier = ref.read(homeScreenNotifierProvider.notifier);

    return Scaffold(
      appBar: HomeAppBar(
        profileName: userProfile.fullname,
        profileImageUrl: userProfile.photoFileUri,
        onBellIcon: () => notifier.onBellIcon(context),
      ),
      body: Column(
        children: <Widget>[
          if (state.profileIsInComplete)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 16.0.w,
                vertical: 8.0.w,
              ),
              child: MaterialButton(
                onPressed: () => notifier.onUpdateProfile(context),
                elevation: 0,
                color: announcementBGColor,
                padding: EdgeInsets.symmetric(
                  horizontal: 12.0.w,
                  vertical: 8.0.h,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0.r),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            Work4MeText.announcement,
                            style: Work4MeTextStyle.body2SemiBold,
                          ),
                          Text(
                            Work4MeText.announcementSubText,
                            style: Work4MeTextStyle.caption2Regular,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.0.w),
                    Container(
                      padding: EdgeInsets.all(6.0.sp),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: epicBlue,
                      ),
                      child: Icon(
                        Icons.arrow_forward,
                        color: Colors.white,
                        size: 20.0.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
              child: state.appointments.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0).dg,
                        child: Column(
                          children: <Widget>[
                            Image.asset(Work4MeAssetsPath.noAppointments),
                            SizedBox(height: 10.0.h),
                            Text(
                              Work4MeText.noOrder,
                              style: Work4MeTextStyle.subHeadLine,
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 32.0.w,
                                vertical: 8.0.h,
                              ),
                              child: Text(
                                Work4MeText.noOrderSubText,
                                textAlign: TextAlign.center,
                                style: Work4MeTextStyle.body2Regular,
                              ),
                            ),
                            SizedBox(height: 12.0.h),
                            CustomFilledButton(
                              text: Work4MeText.updateProfile,
                              onPressed: () =>
                                  notifier.onUpdateProfile(context),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: <Widget>[
                        AppointmentCard(
                          appointment: state.appointments.first,
                          onPressed: () {},
                          isExpanded: notifier.appointmentCardIsExpanded(0),
                          onExpand: () => notifier.onExpandAppointmentCard(0),
                          onCall: () => notifier.onContact(
                              context, state.appointments.first),
                          onChat: () => notifier.onChat(
                              context, state.appointments.first.userId),
                          onAccept: () => notifier.onAccept(context),
                          onCancel: () => notifier.onCancel(context),
                        ),
                        Expanded(
                          child: const VendorOrderTabBarView(
                              VendorOrderStatus.pending),
                        ),
                      ],
                    )
              // : ListView.separated(
              //     itemCount: state.appointments.length,
              //     padding: EdgeInsets.all(16.0.sp),
              //     separatorBuilder: (_, __) => SizedBox(height: 12.0.h),
              //     itemBuilder: (BuildContext context, int index) {
              //       final appointment = state.appointments.elementAt(index);
              //       return AppointmentCard(
              //         appointment: appointment,
              //         onPressed: () {},
              //         isExpanded: notifier.appointmentCardIsExpanded(index),
              //         onExpand: () => notifier.onExpandAppointmentCard(index),
              //         onCall: () => notifier.onContact(context, appointment),
              //         onChat: () =>
              //             notifier.onChat(context, appointment.userId),
              //         onAccept: () => notifier.onAccept(context),
              //         onCancel: () => notifier.onCancel(context),
              //       );
              //     },
              //   ),
              ),
        ],
      ),
    );
  }
}
