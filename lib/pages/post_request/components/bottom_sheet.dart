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
    return IconButton(
      onPressed: onPressed,
      style: IconButton.styleFrom(
        foregroundColor: epicBlue,
        backgroundColor: epicBlue.withValues(alpha: .06),
      ),
      icon: Icon(icon),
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
          Padding(
            padding: _padding,
            child: Text(
              'We found ${vendors.length} trusted '
              '${vendors.length == 1 ? agentNoun.toLowerCase() : agentNounPlural.toLowerCase()} very close to you',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 20.0,
              ),
            ),
          ),
          6.0.verticalSpace,
          Padding(
            padding: _padding,
            child: Text(
              'Choose one or skip and post your '
              'request directly for neighbors to help',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.blueGrey.shade600,
                fontSize: 15.0.spMin,
              ),
            ),
          ),
          24.0.verticalSpace,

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
              height: 120.0.h,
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
          24.0.verticalSpace,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.0.w),
            child: SizedBox(
              width: 200.0.w,
              child: CustomFilledButton(
                // onPressed: () => pop(context, true),
                onPressed: widget.onSkip,
                text: 'Skip & Post now',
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
      // onTap: () => pop(context, vendor),
      onTap: () => onVendor(vendor),
      child: Container(
        padding: EdgeInsets.all(8.0.sp),
        width: width,
        decoration: BoxDecoration(
          color: tileColor.withValues(alpha: .7),
          borderRadius: BorderRadius.circular(10.0.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              spacing: 8.0.w,
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(50.0),
                  child: ImageLoader(
                    vendor.photoUri,
                    width: 52.0.w,
                    height: 52.0.w,
                    fit: BoxFit.cover,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        vendor.name,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                        style: TextStyle(
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          fontSize: 16.0.spMin,
                        ),
                      ),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.location_on,
                            size: 15.0.sp,
                            color: Colors.grey.shade600,
                          ),
                          Flexible(
                            child: Text(
                              vendor.name,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w400,
                                fontSize: 12.0.spMin,
                              ),
                            ),
                          ),
                          2.0.horizontalSpace,
                          Icon(
                            Icons.verified,
                            size: 15.0.sp,
                            color: epicBlue,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            8.0.verticalSpace,
            Row(
              children: <Widget>[
                if (rating != null) ...[
                  Icon(
                    size: 20.0.sp,
                    Icons.star,
                    color: const Color(0xFFFED360),
                  ),
                  Text(
                    '$rating | ',
                    style: TextStyle(
                      fontSize: 13.0.spMin,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ] else
                  Text(
                    'New | ',
                    style: TextStyle(
                      fontSize: 13.0.spMin,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                Text(
                  mta!.toFormattedString(),
                  style: TextStyle(
                    fontSize: 13.0.spMin,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            4.0.verticalSpace,
            Text(
              '$jobCount '
              'job${jobCount > 1 ? 's' : ''} '
              'completed',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 11.0.spMin,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
