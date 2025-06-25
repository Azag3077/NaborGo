import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/text.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../screens/chat/components/profile_image.dart';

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

class ScrollableClippedText extends StatelessWidget {
  const ScrollableClippedText({
    super.key,
    required this.title,
    this.content,
    this.imageUrl,
    this.extra,
  });

  final String title;
  final String? content;
  final String? imageUrl;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return Container(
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
                    title,
                    style: TextStyle(
                      fontSize: 16.0.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (content != null)
                    ReadMoreText(
                      content!,
                      style: TextStyle(
                        fontSize: 14.0.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                ],
              ),
            ),
            if (extra != null)
              extra!
            else
              ProfileImage(
                imageUrl: imageUrl,
                dimension: 40.0.w,
              ),
          ],
        ),
      ),
    );
  }
}
