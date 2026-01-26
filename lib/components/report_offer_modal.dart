import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../data/enums.dart';
import '../routers/app_routes.dart';

/// Modal bottom sheet for reporting offers from interested helpers
class ReportOfferModal extends StatefulWidget {
  const ReportOfferModal({
    super.key,
    required this.helperName,
  });

  final String helperName;

  @override
  State<ReportOfferModal> createState() => _ReportOfferModalState();
}

class _ReportOfferModalState extends State<ReportOfferModal> {
  OfferReportType? selectedReportType;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 32.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Header
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.flag_rounded,
                  color: Colors.red.shade700,
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Report Offer',
                      style: TextStyle(
                        fontSize: 18.spMin,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      'From ${widget.helperName}',
                      style: TextStyle(
                        fontSize: 13.spMin,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => pop(context),
                icon: Icon(Icons.close_rounded, size: 24.sp),
                style: IconButton.styleFrom(
                  foregroundColor: Colors.grey.shade700,
                ),
              ),
            ],
          ),

          SizedBox(height: 24.h),

          Text(
            'Why are you reporting this offer?',
            style: TextStyle(
              fontSize: 14.spMin,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),

          SizedBox(height: 12.h),

          /// Report type options
          ...OfferReportType.values.map((type) {
            return InkWell(
              onTap: () => setState(() => selectedReportType = type),
              borderRadius: BorderRadius.circular(12.r),
              child: Container(
                margin: EdgeInsets.only(bottom: 8.h),
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: selectedReportType == type
                      ? Colors.red.shade50
                      : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: selectedReportType == type
                        ? Colors.red.shade300
                        : Colors.grey.shade200,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      selectedReportType == type
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: selectedReportType == type
                          ? Colors.red.shade700
                          : Colors.grey.shade400,
                      size: 22.sp,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        type.label,
                        style: TextStyle(
                          fontSize: 14.spMin,
                          fontWeight: selectedReportType == type
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: selectedReportType == type
                              ? Colors.black87
                              : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          SizedBox(height: 20.h),

          /// Submit button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: selectedReportType == null
                  ? null
                  : () => pop(context, selectedReportType),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade300,
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: selectedReportType != null ? 2 : 0,
              ),
              child: Text(
                'Submit Report',
                style: TextStyle(
                  fontSize: 15.spMin,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          SizedBox(height: 12.h),

          Text(
            'Your report will be reviewed by our team. False reports may result in account restrictions.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.spMin,
              color: Colors.grey.shade600,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
