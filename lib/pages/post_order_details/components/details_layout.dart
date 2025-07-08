import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/animated_widgets.dart';
import '../../../components/app_buttons.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../data/enums.dart';
import '../../../data/models/customer_orders.dart';
import '../../../screens/image_viewer/provider.dart';
import '../components/gallery.dart';
import '../regular/components/banner.dart';

class PostDetailLayout extends ConsumerWidget {
  const PostDetailLayout({
    super.key,
    required this.username,
    required this.title,
    this.content,
    required this.address,
    required this.createdOn,
    required this.fileUris,
    required this.isLoading,
    required this.isCustomer,
    required this.status,
    required this.onViewDisputeThread,
    this.dispute,
    this.onEdit,
    this.imageGridIsExpanded = true,
    this.toggleImageGridExpansion
  });

  final String username;
  final String title;
  final String? content;
  final String? address;
  final DateTime createdOn;
  final List<String> fileUris;
  final Dispute? dispute;
  final bool isLoading;
  final bool isCustomer;
  final RegularOrderStatus status;
  final VoidCallback? onEdit;
  final bool imageGridIsExpanded;
  final VoidCallback? toggleImageGridExpansion;
  final VoidCallback onViewDisputeThread;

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

  Widget _buildColumn({
    required String label,
    String? text,
  }) {
    return Column(
      spacing: 4.0.h,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          spacing: 8.0.w,
          children: <Widget>[
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16.0.sp,
                color: const Color(0xFF222222),
              ),
            ),
            if (text == null)
              Center(
                child: SizedBox.square(
                  dimension: 10.0.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.6.w,
                    color: epicBlue,
                    backgroundColor: epicBlueSecondary,
                  ),
                ),
              ),
          ],
        ),
        CustomAnimatedSwitcher(
          value: text != null,
          child: Text(
            text ?? '',
            style: TextStyle(
              fontWeight: FontWeight.normal,
              fontSize: 14.0.sp,
            ),
          ),
        ),
        2.verticalSpace,
      ],
    );
  }

  Widget _buildStatusHelperTextContainer(RegularOrderStatus status) {
    if (isCustomer) return const SizedBox.shrink();

    late final Color bgColor;
    late final Color fgColor;
    Color? borderColor;
    late final String text;

    switch (status) {
      case RegularOrderStatus.$Available:
        return const SizedBox.shrink();
      case RegularOrderStatus.$Pending:
        bgColor = Colors.grey.shade200;
        fgColor = Colors.black54;
        text = '$username '
            'is yet to accept your offer.';
      case RegularOrderStatus.$Accepted:
      case RegularOrderStatus.$Active:
        if (dispute != null){
          return _buildDisputeBanner();
        }
        bgColor = const Color(0xFFA9D5B2);
        fgColor = Colors.white;
        text = '$username '
            'accepted your offer! '
            'Go ahead and fulfill the request.';
      case RegularOrderStatus.$AwaitingPayment:
      if (dispute != null){
          return _buildDisputeBanner();
        }
        bgColor = const Color(0xFFFFE082);
        fgColor = Colors.black87;
        text = 'You’ve successfully completed the task. '
            'Payment is pending from $username '
            '— you’ll be notified once it’s received.';
      case RegularOrderStatus.$Completed:
        return const SizedBox.shrink();
      case RegularOrderStatus.$Lost:
        bgColor = Colors.red.withValues(alpha: .05);
        fgColor = Colors.black;
        borderColor = Colors.red;
        text = 'This offer has been lost. '
            'The customer has already gone with another person';

      default:
        throw Exception();
    }

    return Container(
      margin: EdgeInsets.only(bottom: 16.0.h),
      padding: EdgeInsets.symmetric(
        horizontal: 12.0.w,
        vertical: 12.0.h,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.0.r),
        color: bgColor,
        border: borderColor == null ? null : Border.all(color: borderColor),
      ),
      child: Row(
        spacing: 6.0.w,
        children: <Widget>[
          Icon(
            Icons.info_outline,
            color: borderColor ?? fgColor,
            size: 20.0.sp,
          ),
          Expanded(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13.0.sp,
                color: fgColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        /// Poster details
        _buildStatusHelperTextContainer(status),

        /// 📋 Request Details
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            _buildTitleText('Description'),
            if (onEdit != null)
              IconButton(
                onPressed: onEdit,
                style: IconButton.styleFrom(
                  backgroundColor: tileColor,
                  foregroundColor: epicBlue,
                  minimumSize: Size.zero,
                  iconSize: 16.0.sp,
                ),
                icon: const Icon(Icons.edit_outlined),
              )
            else
              35.0.verticalSpace,
          ],
        ),
        if (content != null)
          Text(
            title,
            style: TextStyle(
              fontSize: 14.0.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        4.0.verticalSpace,
        Text(
          content ?? title,
          style: TextStyle(
            fontSize: 14.0.sp,
            fontWeight: FontWeight.normal,
          ),
        ),

        8.0.verticalSpace,

        const Divider(),
        8.0.verticalSpace,

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            _buildColumn(
              label: 'Date',
              text: createdOn.fmtOnlyMonthDayYear,
            ),
            _buildColumn(
              label: 'Time',
              text: createdOn.fmtOnlyTime,
            ),
          ],
        ),

        const Divider(),
        8.0.verticalSpace,
        if (address != null || isLoading) ...[
          _buildColumn(
            label: 'My Location',
            text: address,
          ),
          const Divider(),
        ],
        if (fileUris.isNotEmpty) ...[
          InkWell(
            onTap: toggleImageGridExpansion,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                _buildTitleText('Attached Images'),
                IconButton(
                  onPressed: toggleImageGridExpansion,
                  style: IconButton.styleFrom(
                    backgroundColor: tileColor,
                    foregroundColor: epicBlue,
                    minimumSize: Size.zero,
                    iconSize: 20.0.sp,
                    padding: EdgeInsets.all(6.0.w),
                  ),
                  icon: AnimatedRotation(
                    turns: imageGridIsExpanded ? 0.0 : -.25,
                    duration: const Duration(milliseconds: 300),
                    child: const Icon(Icons.expand_more),
                  ),
                )
              ],
            ),
          ),
          CustomAnimatedSwitcher(
            value: imageGridIsExpanded,
            child: Padding(
              padding: EdgeInsets.only(bottom: 12.0.h),
              child: ImageGallery(fileUris),
            ),
          ),
          Divider(height: 14.0.h),
          SizedBox(height: 8.0.h),
        ],
        // if (fileUris.isNotEmpty)
        //   Azag(
        //     fileUris: fileUris,
        //     status: status,
        //   ),
      ],
    );
  }

  Widget _buildDisputeBanner() {
    const Color color = Colors.amber;
    const IconData icon = Icons.warning;

    const Widget body = Text.rich(
      TextSpan(
        children: <InlineSpan>[
          TextSpan(text: 'The job is on hold.', style: TextStyle(fontWeight: FontWeight.bold)),
          TextSpan(text: '\n\n', style: TextStyle(height: .3)),
          TextSpan(
            text: 'A problem was reported on this order '
                'and is awaiting resolution by an admin.',
          ),
        ],
      ),
    );

    final Widget base = AppButton.outlinedPrimary(
      onPressed: onViewDisputeThread,
      text: 'View Dispute Thread',
    );

    return Column(
      children: <Widget>[
        AnimatedAlertBanner(
          borderRadius: BorderRadius.circular(8.0.r),
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: 8.0.h,
              horizontal: 12.0.w,
            ),
            margin: EdgeInsets.symmetric(vertical: 6.0.h),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(8.0.r),
            ),
            child: Column(
              spacing: 8.0.h,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                2.0.verticalSpace,
                Row(
                  spacing: 8.0.w,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      icon,
                      size: 30.0.sp,
                      color: color,
                    ),
                    Expanded(
                      child: DefaultTextStyle(
                        style: TextStyle(
                          fontSize: 14.0.sp,
                          color: Colors.black.withValues(alpha: .7),
                          fontWeight: FontWeight.w500,
                        ),
                        child: body,
                      ),
                    ),
                  ],
                ),
                base,
              ],
            ),
          ),
        ),
        Divider(height: 14.0.h).animate(delay: 200.ms).fade(duration: 600.ms),
      ],
    );
  }
}
// final _imageGridIsExpandedStateProvider = StateProvider<bool>((_) => true);
//
// class Azag extends ConsumerStatefulWidget {
//   const Azag({
//     super.key,
//     required this.status,
//     required this.fileUris,
//   });
//
//   final RegularOrderStatus status;
//   final List<String> fileUris;
//
//   @override
//   ConsumerState<Azag> createState() => _AzagState();
// }
//
// class _AzagState extends ConsumerState<Azag> {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       ref.read
//     });
//   }
//   void _toggleImageGridExpansion() =>
//       ref.read(_imageGridIsExpandedStateProvider.notifier).update((value) => !value);
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: <Widget>[
//         InkWell(
//           onTap: _toggleImageGridExpansion,
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: <Widget>[
//               _buildTitleText('Attached Images'),
//               IconButton(
//                 onPressed: _toggleImageGridExpansion,
//                 style: IconButton.styleFrom(
//                   backgroundColor: tileColor,
//                   foregroundColor: epicBlue,
//                   minimumSize: Size.zero,
//                   iconSize: 20.0.sp,
//                   padding: EdgeInsets.all(6.0.w),
//                 ),
//                 icon: AnimatedRotation(
//                   turns: _imageGridIsExpanded ? 0.0 : -.25,
//                   duration: const Duration(milliseconds: 300),
//                   child: const Icon(Icons.expand_more),
//                 ),
//               )
//             ],
//           ),
//         ),
//         CustomAnimatedSwitcher(
//           value: _imageGridIsExpanded,
//           child: Padding(
//             padding: EdgeInsets.only(bottom: 12.0.h),
//             child: ImageGallery(widget.fileUris),
//           ),
//         ),
//         Divider(height: 14.0.h),
//         SizedBox(height: 8.0.h),
//       ],
//     );
//   }
// }