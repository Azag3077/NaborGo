import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/animated_widgets.dart';
import '../../../constants/color_constants.dart';

class ServiceAndReferenceLayout extends StatelessWidget {
  const ServiceAndReferenceLayout({
    super.key,
    required this.service,
    required this.reference,
  });

  final String service;
  final String? reference;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: _BuildRow('Service', service, true)),
            _BuildRow('Order ID', reference?.split('-').first, false)
          ],
        ),
        Divider(height: 14.0.h),
      ],
    );
  }
}

class _BuildRow extends StatelessWidget {
  const _BuildRow(this.label, this.text, this.useFlexible);

  final String label;
  final String? text;
  final bool useFlexible;

  @override
  Widget build(BuildContext context) {
    final child = CustomAnimatedSwitcher(
      axis: Axis.horizontal,
      value: text != null,
      borderRadius: BorderRadius.circular(5.0.r),
      placeholder: Center(
        child: SizedBox.square(
          dimension: 10.0.w,
          child: CircularProgressIndicator(
            strokeWidth: 1.6.w,
            color: epicBlue,
            backgroundColor: epicBlueSecondary,
          ),
        ),
      ),
      child: Text(
        text ?? '',
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15.0.spMin,
          height: 1.0,
        ),
      ),
    );
    return Row(
      spacing: 4.0.w,
      children: <Widget>[
        Text(
          '$label:',
          style: TextStyle(
            color: Colors.blueGrey.shade600,
            fontWeight: FontWeight.w600,
            fontSize: 14.0.spMin,
            height: 1.0,
          ),
        ),
        if (useFlexible) Flexible(child: child) else child,
      ],
    );
  }
}
