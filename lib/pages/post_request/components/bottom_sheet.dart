import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/buttons.dart';
import '../../../components/place_holders.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/duration.dart';
import '../../../data/models/vendor_service.dart';

final _showLeftIconButtonStateProvider =
    StateProvider.autoDispose<bool>((_) => false);

class SuggestedVendorsBottomSheetContent extends ConsumerStatefulWidget {
  const SuggestedVendorsBottomSheetContent({
    super.key,
    required this.suggestedVendors,
    required this.onSkip,
    required this.onVendor,
  });

  final SuggestedVendors suggestedVendors;
  final VoidCallback onSkip;
  final ValueChanged<VendorService> onVendor;

  @override
  ConsumerState createState() => _SuggestedVendorsBottomSheetContentState();
}

class _SuggestedVendorsBottomSheetContentState
    extends ConsumerState<SuggestedVendorsBottomSheetContent> {
  final _controller = ScrollController();
  final _width = 190.0;
  final _gap = 12.0;
  final _padding = EdgeInsets.symmetric(horizontal: 48.0.w);
  final _scrollPadding = const EdgeInsets.symmetric(horizontal: 18.0);

  @override
  void initState() {
    super.initState();
    _controller.addListener(_controllerListener);
  }

  @override
  void dispose() {
    _controller.removeListener(_controllerListener);
    _controller.dispose();
    super.dispose();
  }

  void _controllerListener() {
    final value = _controller.offset > _width / 2;
    ref.read(_showLeftIconButtonStateProvider.notifier).state = value;
  }

  void _scrollToNext() {
    final lPad = _scrollPadding.left;
    final initialWidth = lPad + _width;
    final width = _width + _gap;
    late final double offset;

    if (_controller.offset < initialWidth) {
      offset = initialWidth;
    } else {
      final remainder = (_controller.offset - initialWidth) % width;
      offset = _controller.offset + (width - remainder);
    }
    _controller.animateTo(
      offset,
      duration: 800.milliseconds,
      curve: Curves.ease,
    );
  }

  void _scrollToPrevious() {
    final lPad = _scrollPadding.left;
    final initialWidth = lPad + _width;
    final width = _width + _gap;
    late final double offset;

    if (_controller.offset <= initialWidth) {
      offset = 0;
    } else {
      final remainder = (_controller.offset - initialWidth) % width;
      offset = _controller.offset - (remainder == 0 ? width : remainder);
    }

    _controller.animateTo(
      offset,
      duration: 800.milliseconds,
      curve: Curves.ease,
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            epicBlue.withValues(alpha: 0.1),
            epicBlue.withValues(alpha: 0.05),
          ],
        ),
        border: Border.all(
          color: epicBlue.withValues(alpha: 0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: epicBlue.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        onPressed: onPressed,
        style: IconButton.styleFrom(
          foregroundColor: epicBlue,
          backgroundColor: Colors.transparent,
        ),
        icon: Icon(icon, size: 24.sp),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showLeftIconButton = ref.watch(_showLeftIconButtonStateProvider);
    final vendors = widget.suggestedVendors.vendors;
    final agentNoun = widget.suggestedVendors.agentNoun;
    final agentNounPlural = widget.suggestedVendors.agentNounPlural;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Gradient header background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  epicBlue.withValues(alpha: 0.08),
                  epicBlue.withValues(alpha: 0.02),
                ],
              ),
            ),
            child: Column(
              children: [
                12.0.verticalSpace,
                // Success checkmark icon
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        epicBlue,
                        epicBlue.withValues(alpha: 0.8),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: epicBlue.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: Colors.white,
                    size: 32.sp,
                  ),
                ),
                16.0.verticalSpace,
                Padding(
                  padding: _padding,
                  child: Text(
                    'We found ${vendors.length} trusted '
                    '${vendors.length == 1 ? agentNoun.toLowerCase() : agentNounPlural.toLowerCase()} near you',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 20.0.sp,
                      letterSpacing: -0.3,
                      height: 1.3,
                    ),
                  ),
                ),
                8.0.verticalSpace,
                Padding(
                  padding: _padding,
                  child: Text(
                    'Choose one to get instant help or skip to post publicly',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                      fontSize: 14.5.sp,
                      height: 1.4,
                    ),
                  ),
                ),
                20.0.verticalSpace,
              ],
            ),
          ),
          4.0.verticalSpace,

          ///
          if (vendors.length == 1) ...[
            VendorCard(
              vendor: vendors.first,
              width: _width + 50.0.w,
              onVendor: widget.onVendor,
            ),
            12.0.verticalSpace,
          ] else ...[
            SizedBox(
              height: 140.0.h,
              child: ListView(
                controller: _controller,
                padding: _scrollPadding,
                scrollDirection: Axis.horizontal,
                children: vendors.asMap().entries.map((entry) {
                  return Padding(
                    padding: EdgeInsets.only(
                      left: entry.key == 0 ? 0 : _gap,
                    ),
                    child: VendorCard(
                      vendor: entry.value,
                      width: _width,
                      onVendor: widget.onVendor,
                    ),
                  );
                }).toList(),
              ),
            ),
            4.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.0.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  if (showLeftIconButton)
                    _buildIconButton(
                      onPressed: _scrollToPrevious,
                      icon: Icons.chevron_left,
                    )
                        .animate(
                          onPlay: (controller) => controller.forward(from: 0),
                        )
                        .fadeIn(duration: 300.ms)
                        .slideY(begin: 0.2, end: 0, duration: 300.ms)
                  else
                    const Spacer(),
                  _buildIconButton(
                    onPressed: _scrollToNext,
                    icon: Icons.chevron_right,
                  ),
                ],
              ),
            ),
          ],
          20.0.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.0.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.public_rounded,
                  size: 18.sp,
                  color: epicBlue,
                ),
                8.0.horizontalSpace,
                Flexible(
                  child: Text(
                    'Or post publicly for everyone',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          12.0.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.0.w),
            child: SizedBox(
              width: 200.0.w,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  gradient: LinearGradient(
                    colors: [
                      Colors.grey.shade700,
                      Colors.grey.shade600,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: CustomFilledButton(
                  onPressed: widget.onSkip,
                  text: 'Skip & Post now',
                  backgroundColor: Colors.transparent,
                ),
              ),
            ),
          ),
          24.0.verticalSpace,
        ],
      ),
    );
  }
}

class VendorCard extends StatelessWidget {
  const VendorCard({
    super.key,
    required this.width,
    required this.vendor,
    required this.onVendor,
  });

  final VendorService vendor;
  final ValueChanged<VendorService> onVendor;
  final double width;

  @override
  Widget build(BuildContext context) {
    final rating = vendor.rating;
    final mta = vendor.minutesToArrive;
    final jobCount = vendor.completedJobCount;

    return GestureDetector(
      onTap: () => onVendor(vendor),
      child: Container(
        padding: EdgeInsets.all(10.0.sp),
        width: width,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              epicBlue.withValues(alpha: 0.03),
            ],
          ),
          borderRadius: BorderRadius.circular(16.0.r),
          border: Border.all(
            color: epicBlue.withValues(alpha: 0.15),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: epicBlue.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                // Gradient border around avatar
                Container(
                  padding: EdgeInsets.all(2.5.r),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        epicBlue,
                        epicBlue.withValues(alpha: 0.7),
                      ],
                    ),
                  ),
                  child: Container(
                    padding: EdgeInsets.all(2.r),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(50.0),
                      child: ImageLoader(
                        vendor.photoUri,
                        width: 42.0.w,
                        height: 42.0.w,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                8.0.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              vendor.name,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: TextStyle(
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5.sp,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          4.0.horizontalSpace,
                          Container(
                            padding: EdgeInsets.all(3.r),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  epicBlue,
                                  epicBlue.withValues(alpha: 0.8),
                                ],
                              ),
                            ),
                            child: Icon(
                              Icons.verified_rounded,
                              size: 12.sp,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      1.0.verticalSpace,
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.location_on_rounded,
                            size: 11.sp,
                            color: Colors.grey.shade600,
                          ),
                          2.0.horizontalSpace,
                          Flexible(
                            child: Text(
                              'Very close to you',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 10.5.sp,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            6.0.verticalSpace,
            Wrap(
              spacing: 6.w,
              runSpacing: 6.h,
              children: [
                // Rating badge
                if (rating != null)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFED360), Color(0xFFFFA940)],
                      ),
                      borderRadius: BorderRadius.circular(8.r),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFA940).withValues(alpha: 0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 13.sp,
                          color: Colors.white,
                        ),
                        3.0.horizontalSpace,
                        Text(
                          '$rating',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF34A852),
                          const Color(0xFF34A852).withValues(alpha: 0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.fiber_new_rounded,
                          size: 13.sp,
                          color: Colors.white,
                        ),
                        3.0.horizontalSpace,
                        Text(
                          'New',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                // ETA badge
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        epicBlue.withValues(alpha: 0.15),
                        epicBlue.withValues(alpha: 0.08),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: epicBlue.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 12.sp,
                        color: epicBlue,
                      ),
                      3.0.horizontalSpace,
                      Text(
                        mta!.toFormattedString(),
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                          color: epicBlue,
                        ),
                      ),
                    ],
                  ),
                ),
                // Jobs badge
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: Colors.grey.shade300,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 12.sp,
                        color: Colors.grey.shade700,
                      ),
                      3.0.horizontalSpace,
                      Text(
                        '$jobCount job${jobCount > 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
