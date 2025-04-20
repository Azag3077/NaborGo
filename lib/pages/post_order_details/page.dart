import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/text.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../core/extensions/datetime.dart';
import '../../core/extensions/num.dart';
import '../../data/models/feed.dart';
import '../../screens/chat/components/profile_image.dart';
import 'provider.dart';

// class NestedScrollFix extends StatefulWidget {
//   const NestedScrollFix({super.key});
//
//   @override
//   State<NestedScrollFix> createState() => _NestedScrollFixState();
// }
//
// class _NestedScrollFixState extends State<NestedScrollFix> {
//   final ScrollController outerController = ScrollController();
//   final ScrollController innerController = ScrollController();
//   bool innerAtMaxExtent = false;
//
//   @override
//   void dispose() {
//     outerController.dispose();
//     innerController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Nested Scroll Fix')),
//       body: NotificationListener<ScrollNotification>(
//         onNotification: (notification) {
//           if (innerAtMaxExtent) return false;
//           if (notification is ScrollUpdateNotification &&
//               notification.metrics.axis == Axis.vertical) {
//             final maxScroll = notification.metrics.maxScrollExtent;
//             final currentScroll = notification.metrics.pixels;
//
//             final ScrollMetrics a = notification.metrics;
//             final ScrollPosition b = innerController.position;
//             // print([a, b, a == b]);
//             // print(a);
//             // print(innerController.position.atEdge);
//             // Detect if inner scroll has reached the end
//             if (innerController.position.atEdge) {
//               WidgetsBinding.instance.addPostFrameCallback((_) {
//                 Future.delayed(const Duration(seconds: 1), () {
//                   if (mounted) {
//                     setState(() => innerAtMaxExtent = true);
//                   }
//                 });
//               });
//               print([innerAtMaxExtent]);
//             }
//           }
//           return false;
//         },
//         child: SingleChildScrollView(
//           controller: outerController,
//           child: Column(
//             children: [
//               Container(
//                 height: 300,
//                 color: Colors.amber,
//                 child: const Center(child: Text('Outer Scrollable Area')),
//               ),
//               SizedBox(
//                 height: 300, // set a max height so the inner scroll can scroll
//                 child: ListView.builder(
//                   controller: innerController,
//                   physics: innerAtMaxExtent
//                       ? const NeverScrollableScrollPhysics()
//                       : const ClampingScrollPhysics(),
//                   itemCount: 12,
//                   itemBuilder: (_, i) => ListTile(title: Text('Item $i')),
//                 ),
//               ),
//               Container(
//                 height: 500,
//                 color: Colors.teal,
//                 child: const Center(child: Text('More Outer Content')),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class PlayApp extends StatelessWidget {
//   const PlayApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Play App')),
//       body: const CoordinatedScrollView(),
//     );
//   }
// }
//
// class CoordinatedScrollView extends StatefulWidget {
//   const CoordinatedScrollView({super.key});
//
//   @override
//   State<CoordinatedScrollView> createState() => _CoordinatedScrollViewState();
// }
//
// class _CoordinatedScrollViewState extends State<CoordinatedScrollView> {
//   final ScrollController _mainScrollController = ScrollController();
//   final ScrollController _middleScrollController = ScrollController();
//
//   ScrollPhysics _middleScrollPhysics = const ClampingScrollPhysics();
//
//   @override
//   void initState() {
//     super.initState();
//     _mainScrollController.addListener(_mainScrollControllerListener);
//     _middleScrollController.addListener(_middleScrollControllerListener);
//   }
//
//   void _mainScrollControllerListener() {
//     if (_middleScrollPhysics is NeverScrollableScrollPhysics) {
//       _updateMiddleScrollPhysics(const ClampingScrollPhysics());
//       // SchedulerBinding.instance.addPostFrameCallback((_) {
//       //   setState(() {
//       //     _middleScrollPhysics = const ClampingScrollPhysics();
//       //   });
//       // });
//     }
//   }
//
//   void _middleScrollControllerListener() {
//     if (_middleScrollController.position.atEdge) {
//       _updateMiddleScrollPhysics(const NeverScrollableScrollPhysics());
//       // WidgetsBinding.instance.addPostFrameCallback((_) {
//       // SchedulerBinding.instance.addPostFrameCallback((_) {
//       //   setState(() {
//       //     _middleScrollPhysics = const NeverScrollableScrollPhysics();
//       //   });
//       // });
//     }
//   }
//
//   void _updateMiddleScrollPhysics(ScrollPhysics physics) {
//     // if (!mounted) return;
//
//     // Future.delayed(const Duration(seconds: 1), () {
//     if (mounted) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         setState(() {
//           _middleScrollPhysics = physics;
//         });
//         // SchedulerBinding.instance.addPostFrameCallback((_) {
//         // });
//       });
//     }
//     // });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return CustomScrollView(
//       controller: _mainScrollController,
//       slivers: [
//         // Header section
//         SliverList.list(
//           children: [
//             Container(
//               height: 200,
//               color: Colors.red,
//               child: const Center(
//                 child: Text(
//                   'Header',
//                   style: TextStyle(color: Colors.white, fontSize: 24),
//                 ),
//               ),
//             ),
//           ],
//         ),
//         // Middle scrollable section
//         SliverToBoxAdapter(
//           child: SizedBox(
//             height: 400, // Fixed height for the middle list
//             child: ListView.builder(
//               padding: EdgeInsets.zero,
//               controller: _middleScrollController,
//               physics: _middleScrollPhysics,
//               itemCount: 20,
//               itemBuilder: (context, index) {
//                 return Container(
//                   height: 100,
//                   color: Colors.black,
//                   child: Center(
//                     child: Text(
//                       'Item $index',
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 24,
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//         ),
//         // Bottom section
//         SliverToBoxAdapter(
//           child: Container(
//             height: 400,
//             color: Colors.green,
//             child: const Center(
//               child: Text(
//                 'Bottom',
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 24,
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   @override
//   void dispose() {
//     _mainScrollController.dispose();
//     _middleScrollController.dispose();
//     super.dispose();
//   }
// }

class PostOrderDetailPage extends ConsumerWidget {
  const PostOrderDetailPage({super.key});

  static const routeName = 'feed-order-details';

  Widget _buildColumn({
    required String label,
    required String text,
  }) {
    return Column(
      spacing: 4.0,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 16.0.sp,
            color: const Color(0xFF222222),
          ),
        ),
        Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.normal,
            fontSize: 14.0.sp,
          ),
        ),
        2.verticalSpace,
      ],
    );
  }

  Widget _buildFilledButton({
    required VoidCallback onPressed,
    required String text,
    required Color fgColor,
    required Color bgColor,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.0.h),
      child: Center(
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: bgColor,
            foregroundColor: fgColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4.0.r),
            ),
          ),
          child: Text(text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(postOrderDetailPageProvider);

    final feed = ModalRoute.of(context)!.settings.arguments as Feed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order'),
        surfaceTintColor: Colors.transparent,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.0.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: EdgeInsets.all(12.0.sp),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.grey.shade100,
                      blurRadius: 3.0,
                      spreadRadius: 1.0,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  spacing: 8.0,
                  children: <Widget>[
                    Container(
                      padding: EdgeInsets.all(14.0.sp),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: dividerColor,
                      ),
                      child: const Icon(CupertinoIcons.question_circle),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Help Offer',
                            style: TextStyle(
                              fontSize: 18.0.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF0E0E0E),
                            ),
                          ),
                          Text(
                            feed.createdOn.toDateAndTime,
                            style: TextStyle(
                              fontSize: 12.0.sp,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF848484),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10.0,
                        vertical: 4.0,
                      ),
                      decoration: BoxDecoration(
                        color: tileIconBgColor,
                        borderRadius: BorderRadius.circular(23.0),
                      ),
                      child: Text(
                        'Active',
                        style: TextStyle(
                          color: epicBlue,
                          fontWeight: FontWeight.w400,
                          fontSize: 12.0.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              24.verticalSpace,
              Text(
                'Description',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.0.sp,
                  color: const Color(0xFF222222),
                ),
              ),
              8.verticalSpace,
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 8.0.w,
                  vertical: 4.0.h,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0.r),
                  border: Border.all(color: textFieldBorderColor),
                ),
                constraints: BoxConstraints(maxHeight: 300.0.h),
                child: SingleChildScrollView(
                  child: Row(
                    spacing: 8.0.w,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: EdgeInsets.only(top: 4.0.h),
                        child: Image.asset(ImageAssetNames.share),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              feed.title,
                              style: TextStyle(
                                fontSize: 16.0.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (feed.content != null)
                              ReadMoreText(
                                feed.content!,
                                style: TextStyle(
                                  fontSize: 14.0.sp,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                          ],
                        ),
                      ),
                      ProfileImage(
                        imageUrl: feed.customerPhotoFileUri,
                        dimension: 40.0.w,
                      ),
                    ],
                  ),
                ),
              ),
              24.verticalSpace,
              const Divider(height: 0),
              16.verticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _buildColumn(
                    label: 'Date',
                    text: feed.createdOn.fmtOnlyMonthDayYear,
                  ),
                  _buildColumn(
                    label: 'Time',
                    text: feed.createdOn.fmtOnlyTime,
                  ),
                ],
              ),
              _buildColumn(
                label: 'My Location',
                text: r'Adepate Abebi Close, Mokola, Ibadan.',
              ),
              _buildColumn(
                label: 'Total Cost',
                text: '₦20,000',
              ),
              10.verticalSpace,
              const Divider(height: 0),
              16.verticalSpace,
              Text(
                'Helper',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.0.sp,
                  color: const Color(0xFF222222),
                ),
              ),
              16.verticalSpace,
              Row(
                spacing: 8.0,
                children: <Widget>[
                  ProfileImage(
                    imageUrl: feed.customerPhotoFileUri,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          feed.customerName,
                          style: TextStyle(
                            color: const Color(0xFF0E0E0E),
                            fontWeight: FontWeight.w500,
                            fontSize: 15.0.sp,
                          ),
                        ),
                        Text(
                          'Customer',
                          style: TextStyle(
                            color: const Color(0xFF848484),
                            fontWeight: FontWeight.w400,
                            fontSize: 12.0.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(feed.distanceAwayInMetres!.formatDistance()),
                      Row(
                        spacing: 2.0,
                        children: List.generate(5, (_) {
                          return Icon(
                            Icons.star,
                            size: 12,
                            color: starColor,
                          );
                        }),
                      ),
                    ],
                  ),
                ],
              ),
              32.verticalSpace,
              _buildFilledButton(
                text: 'Mark as done',
                onPressed: () => notifier.onMarkAsDone(context),
                bgColor: epicBlue,
                fgColor: Colors.white,
              ),
              _buildFilledButton(
                text: 'Cancel request',
                onPressed: () {},
                bgColor: secRed,
                fgColor: pryRed,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
