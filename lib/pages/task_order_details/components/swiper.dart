import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/page_indicator.dart';
import '../../../components/place_holders.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/duration.dart';
import '../../../core/extensions/int.dart';
import '../../../data/models/vendor_service.dart';

class SwiperView<T> extends ConsumerStatefulWidget {
  const SwiperView({
    super.key,
    required this.contents,
    required this.onViewProfile,
    required this.onPost,
  });

  final List<T> contents;
  final ValueChanged<T> onViewProfile;
  final ValueChanged<T> onPost;

  @override
  ConsumerState<SwiperView> createState() => _SwiperViewState();
}

class _SwiperViewState extends ConsumerState<SwiperView> {
  late final PageController _controller;
  late final List<GlobalKey> _keys;

  final _indexValueNotifier = ValueNotifier<int>(0);

  void _onPageChanged(int index) => _indexValueNotifier.value = index;

  double _height = 0;

  double get _spacing => 16.0.w;

  double get _marginSpacing => 16.0.w;

  double get _getViewportFraction {
    if (widget.contents.length == 1) return 1;

    final width = MediaQuery.of(context).size.width;
    final rWidth = width - _spacing * 2;
    return rWidth / width;
  }

  @override
  void initState() {
    super.initState();
    _keys = List.generate(widget.contents.length, (_) => GlobalKey());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller = PageController(viewportFraction: _getViewportFraction);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _getHeight(BuildContext ctx, int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final keyCtx = _keys[index].currentContext;
      final renderBox = keyCtx?.findRenderObject() as RenderBox?;
      final height = renderBox?.size.height;

      if (height != null && _height != height) {
        _height = height;

        if (ctx is Element) ctx.markNeedsBuild();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 10.0.h,
      children: <Widget>[
        SizedBox(
          height: _height,
          child: PageView.builder(
            controller: PageController(viewportFraction: _getViewportFraction),
            itemCount: widget.contents.length,
            onPageChanged: _onPageChanged,
            itemBuilder: (_, int index) {
              _getHeight(context, index);
              final vendor = widget.contents.elementAt(index);

              return Column(
                // It is very important to wrap child with column.
                // Otherwise the height will not be retrieved.
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.only(
                      right: _marginSpacing,
                      left: widget.contents.length == 1 ? _marginSpacing : 0,
                    ),
                    child: SizedBox(
                      key: _keys[index],
                      child: widget.contents[index],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        ValueListenableBuilder<int>(
          valueListenable: _indexValueNotifier,
          builder: (context, index, _) {
            return PageIndicator(
              currentIndex: index,
              length: widget.contents.length,
            );
          },
        ),
      ],
    );
  }
}

class SwiperContainer extends StatelessWidget {
  const SwiperContainer({
    super.key,
    required this.vendor,
    required this.onViewProfile,
    required this.onPost,
  });

  final VendorService vendor;
  final VoidCallback onViewProfile;
  final VoidCallback onPost;

  @override
  Widget build(BuildContext context) {
    final height = 64.0.w;
    final rating = vendor.rating;
    final mta = vendor.minutesToArrive;
    final review = vendor.totalReviewCount;
    final jobCount = vendor.completedJobCount;

    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: BorderRadius.circular(12.0.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadiusDirectional.circular(8.0),
                child: ImageLoader(
                  vendor.photoUri,
                  width: height,
                  height: height,
                  fit: BoxFit.cover,
                ),
              ),
              8.0.horizontalSpace,
              Expanded(
                child: SizedBox(
                  height: height,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        vendor.name,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                        style: const TextStyle(
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          fontSize: 16.0,
                        ),
                      ),
                      Row(
                        spacing: 2.0.w,
                        children: <Widget>[
                          Icon(
                            Icons.location_on,
                            size: 15.0.sp,
                            color: Colors.grey.shade600,
                          ),
                          Flexible(
                            child: Text(
                              '${'vendor'} '
                              '${mta == null ? '' : '| ${mta.toFormattedString()}'}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w400,
                                fontSize: 12.0,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const Spacer(),

                      ///
                      Row(
                        children: <Widget>[
                          Text(
                            '$jobCount '
                            'job${jobCount > 1 ? '1' : ''} '
                            'completed',
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 11.0,
                            ),
                          ),
                          if (rating != null) ...[
                            const Spacer(),
                            Icon(
                              Icons.star,
                              // color: Colors.amber.shade700,
                              color: const Color(0xFFFED360),
                              size: 20.0.sp,
                            ),
                            Text(
                              '$rating (${review.toAbbrStr()})',
                              style: const TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                      4.0.verticalSpace,
                    ],
                  ),
                ),
              ),
            ],
          ),
          4.0.verticalSpace,
          const Divider(height: 24.0),

          ///
          Row(
            children: <Widget>[
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: 'Responded 2h ago: ',
                    style: TextStyle(
                      fontSize: 14.0.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    children: <InlineSpan>[
                      TextSpan(
                        text: 'I can do this',
                        style: TextStyle(
                          fontSize: 13.0.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          /// Base Buttons (View profile & Post)
          Row(
            spacing: 12.0.w,
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: onViewProfile,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: epicBlue,
                    side: BorderSide(color: epicBlue),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0.r),
                    ),
                  ),
                  child: const Center(
                    child: FittedBox(
                      child: Text('View profile'),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: onPost,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: epicBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0.r),
                    ),
                  ),
                  child: const Center(
                    child: FittedBox(
                      child: Text('Post here'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
