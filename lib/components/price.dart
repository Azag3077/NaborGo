import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/color_constants.dart'; // adjust path to where epicBlue is defined

/// Inline price pill widget – matches the OrderCard price pill style,
/// just scaled for inline usage inside text.
class PricePillInline extends StatelessWidget {
  const PricePillInline({super.key, required this.text});

  final String text;

  @override
  Widget build(final BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.0.w, vertical: 4.0.h),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(999.r),
        border: Border.all(
          color: epicBlue.withValues(alpha: 0.30),
          width: 1.0,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: epicBlue.withValues(alpha: 0.12),
            blurRadius: 10.0,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        text,
        style: TextStyle(
          color: epicBlue,
          fontSize: 12.0.spMin,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
          height: 1.1,
        ),
      ),
    );
  }
}

/// WidgetSpan wrapper for inserting the pill directly into Text.rich content.
class PricePillSpan extends WidgetSpan {
  PricePillSpan(final String priceText)
      : super(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.0),
            child: PricePillInline(text: priceText),
          ),
        );
}
