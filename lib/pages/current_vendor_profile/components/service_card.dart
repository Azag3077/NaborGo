import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/animated_widgets.dart';
import '../../../constants/color_constants.dart';

class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.title,
    required this.description,
    required this.isActive,
    required this.onEdit,
    required this.onToggle,
    this.onEditPricing,
    this.onEditMedia,
    this.vendorServiceId,
  });

  final String title;
  final String? description;
  final bool isActive;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback? onEditPricing;
  final VoidCallback? onEditMedia;
  final String? vendorServiceId;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.0.w, 0, 16.0.w, 16.0.h),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.0.r),
          border: Border.all(
            color: Colors.grey.shade300,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            12.0.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 16.0.spMin,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: onEdit,
                        icon: Icon(
                          Icons.drive_file_rename_outline,
                          size: 16.0.spMin,
                          color: epicBlue,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: tileColor,
                          minimumSize: Size.zero,
                          padding: EdgeInsets.all(8.0.w),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                      if (onEditMedia != null) ...[
                        8.0.horizontalSpace,
                        IconButton(
                          onPressed: onEditMedia,
                          icon: Icon(
                            Icons.photo_library_outlined,
                            size: 16.0.spMin,
                            color: epicBlue,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: tileColor,
                            minimumSize: Size.zero,
                            padding: EdgeInsets.all(8.0.w),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (description != null) ...[
                    4.0.verticalSpace,
                    Text(
                      description!,
                      style: TextStyle(
                        fontSize: 14.0.spMin,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 6.0.w, right: 16.0.w),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Transform.scale(
                    scale: .72,
                    child: Switch(
                      value: isActive,
                      onChanged: (value) => onToggle(),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'Availability',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        CustomAnimatedSwitcher(
                          value: !isActive,
                          child: Padding(
                            padding: EdgeInsets.only(top: 4.0.h),
                            child: Text(
                              'You won’t appear in customer searches while this service is unavailable.',
                              style: TextStyle(
                                fontSize: 12.0.spMin,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onEditPricing != null)
                    Padding(
                      padding: EdgeInsets.only(left: 8.0.w),
                      child: InkWell(
                        onTap: onEditPricing,
                        borderRadius: BorderRadius.circular(8.0.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 12.0.w, vertical: 8.0.h),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.0.r),
                            border: Border.all(
                              color: epicBlue.withValues(alpha: 0.5),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 16.0.spMin,
                                color: epicBlue,
                              ),
                              8.0.horizontalSpace,
                              Text(
                                'Manage Pricing',
                                style: TextStyle(
                                  fontSize: 13.0.spMin,
                                  fontWeight: FontWeight.w500,
                                  color: epicBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            12.0.verticalSpace,
          ],
        ),
      ),
    );
  }
}
