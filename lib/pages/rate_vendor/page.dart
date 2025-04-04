import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/color_constants.dart';
import 'provider.dart';

class RateVendorPage extends ConsumerWidget {
  RateVendorPage({super.key});

  static const routeName = 'rate-vendor';

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rating = ref.watch(rateVendorPageProvider);
    final notifier = ref.read(rateVendorPageProvider.notifier);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        title: const Text('Rate Vendor'),
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 24.0.w,
          vertical: 48.0.h,
        ),
        child: Column(
          children: <Widget>[
            Expanded(
              flex: 1,
              child: AnimatedStarRating(
                rating: rating,
                onTap: notifier.updateState,
              ),
            ),
            Expanded(
              flex: 4,
              child: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    16.0.verticalSpace,
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Leave a review'),
                    ),
                    8.0.verticalSpace,
                    Form(
                      key: _formKey,
                      child: TextField(
                        maxLines: 4,
                        onTapOutside: (_) =>
                            FocusManager.instance.primaryFocus?.unfocus(),
                        onChanged: notifier.onReviewChanged,
                        decoration: InputDecoration(
                          hintText: 'Write a review for the vendor',
                          border: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: epicBlue,
                            ),
                          ),
                          enabledBorder: const OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Color(0xFFBDBCBF),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: epicBlue,
                              width: 1.4.w,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            FilledButton(
              onPressed: () => notifier.onDone(context, _formKey),
              style: FilledButton.styleFrom(
                backgroundColor: epicBlue,
                minimumSize: Size(180.0.w, 40.0.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4.0),
                ),
              ),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}

class AnimatedStarRating extends StatelessWidget {
  const AnimatedStarRating({
    super.key,
    required this.rating,
    required this.onTap,
  });
  final int rating;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8.0.w,
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final isSelected = index < rating;

        return GestureDetector(
          onTap: () => onTap(index + 1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            transform: index < rating
                ? Matrix4.identity().scaled(1.2, 1.2)
                : Matrix4.identity(),
            child: Icon(
              isSelected ? Icons.star : Icons.star_border,
              color: isSelected ? epicBlue : Colors.grey.shade600,
              size: 40.0.sp,
            ),
          ),
        );
      }),
    );
  }
}
