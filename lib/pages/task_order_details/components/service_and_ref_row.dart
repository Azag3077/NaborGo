import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ServiceAndRefRow extends StatelessWidget {
  const ServiceAndRefRow({
    super.key,
    required this.service,
    required this.reference,
  });

  final String service;
  final String? reference;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        _BuildRow('Service', service),
        _BuildRow('Order ID', reference),
      ],
    );
  }
}

class _BuildRow extends StatelessWidget {
  const _BuildRow(this.label, this.text);

  final String label;
  final String? text;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 4.0.w,
      children: <Widget>[
        Text(
          '$label:',
          style: TextStyle(
            color: Colors.blueGrey.shade600,
            fontWeight: FontWeight.w600,
            fontSize: 14.0.sp,
            height: 1.0,
          ),
        ),
        if (text != null)
          Text(
            text!,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15.0.sp,
              height: 1.0,
            ),
          ),
      ],
    );
  }
}
