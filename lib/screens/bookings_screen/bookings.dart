import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import 'cancelled_bookings.dart';
import 'completed_bookings.dart';
import 'ongoing_bookings.dart';
import 'pending_bookings.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          leading: Padding(
            padding: EdgeInsets.only(left: 20.sp),
            child: Container(
              height: 32.h,
              width: 32.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: epicBlue,
              ),
            ),
          ),
          title: Text(Work4MeText.myBookings,style: Work4MeTextStyle.h6SemiBold.copyWith(color: blackText),),
          // leadingWidth: 50.w,
          bottom: TabBar(
            labelStyle: Work4MeTextStyle.h6SemiBold.copyWith(fontSize: 11.sp),
            labelColor: epicBlue,
            dividerColor: whiteText,
            unselectedLabelColor: caption1Regular,
            tabs: const [
              Tab(child: Text(Work4MeText.pending),),
              Tab(child: Text(Work4MeText.ongoing),),
              Tab(child: Text(Work4MeText.completed),),
              Tab(child: Text(Work4MeText.cancelled),),
            ],
            indicator: UnderlineTabIndicator(borderSide: BorderSide(color: epicBlue, width: 3.w, style: BorderStyle.solid),),
          ),
        ),
        body: const TabBarView(
          children: [
            PendingBookingsWidget(),
            OngoingBookingsWidget(),
            CompletedBookingsWidget(),
            CancelledBookingsWidget(),
          ],
        ),
      ),
    );
  }
}