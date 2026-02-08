import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../components/in_app_web_view.dart';
import '../../constants/color_constants.dart';
import '../../data/enums.dart';
import '../../data/network/api_services/terms.dart';
import '../../data/network/constants.dart';
import '../../routers/router.dart';

class TermsAcceptanceScreen extends StatefulWidget {
  const TermsAcceptanceScreen({
    super.key,
    required this.termsStatus,
    required this.userRole,
  });

  final TermsStatus termsStatus;
  final Role userRole;

  @override
  State<TermsAcceptanceScreen> createState() => _TermsAcceptanceScreenState();
}

class _TermsAcceptanceScreenState extends State<TermsAcceptanceScreen> {
  bool _isAccepting = false;

  Future<void> _acceptTerms() async {
    setState(() => _isAccepting = true);

    final response = widget.userRole.isVendor
        ? await TermsController.acceptVendorTerms()
        : await TermsController.acceptCustomerTerms();

    if (!mounted) return;

    if (response.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.error?.message ?? 'Failed to accept terms'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() => _isAccepting = false);
      return;
    }

    // Success - return true
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final effectiveDateFormatted = DateFormat('MMMM dd, yyyy')
        .format(widget.termsStatus.effectiveDate);
    final mustAcceptNow = widget.termsStatus.mustUpdateNow;

    return PopScope(
      canPop: !mustAcceptNow, // Block back button if must accept now
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: mustAcceptNow
            ? null // No app bar if mandatory
            : AppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.close, color: Colors.black),
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(24.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Warning Icon
                      Container(
                        width: 60.w,
                        height: 60.h,
                        decoration: BoxDecoration(
                          color: mustAcceptNow
                              ? Colors.red.shade50
                              : Colors.orange.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          mustAcceptNow
                              ? Icons.error_outline
                              : Icons.info_outline,
                          size: 32.sp,
                          color: mustAcceptNow ? Colors.red : Colors.orange,
                        ),
                      ),

                      SizedBox(height: 24.h),

                      // Title
                      Text(
                        mustAcceptNow
                            ? 'Action Required'
                            : 'Terms & Conditions Updated',
                        style: TextStyle(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),

                      SizedBox(height: 12.h),

                      // Description
                      Text(
                        mustAcceptNow
                            ? 'Our Terms & Conditions have been updated. You must accept the new terms to continue using the app.'
                            : 'We\'ve updated our Terms & Conditions. Please review and accept the changes to continue.',
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: Colors.grey.shade700,
                          height: 1.5,
                        ),
                      ),

                      SizedBox(height: 32.h),

                      // Version Info
                      _buildInfoCard(
                        'Current Version',
                        widget.termsStatus.currentVersion,
                        Icons.new_releases,
                        epicBlue,
                      ),

                      SizedBox(height: 16.h),

                      _buildInfoCard(
                        'Your Accepted Version',
                        widget.termsStatus.acceptedVersion.isEmpty
                            ? 'None'
                            : widget.termsStatus.acceptedVersion,
                        Icons.history,
                        Colors.grey.shade600,
                      ),

                      SizedBox(height: 16.h),

                      _buildInfoCard(
                        'Effective Date',
                        effectiveDateFormatted,
                        Icons.calendar_today,
                        mustAcceptNow ? Colors.red : Colors.orange,
                      ),

                      if (mustAcceptNow) ...[
                        SizedBox(height: 24.h),
                        Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: Colors.red.shade200,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                color: Colors.red,
                                size: 24.sp,
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Text(
                                  'The effective date has passed. You cannot proceed without accepting the new terms.',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: Colors.red.shade900,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      SizedBox(height: 32.h),

                      // View Terms Link
                      InkWell(
                        onTap: () {
                          pushNamed(
                            context,
                            InAppWebViewPage.routeName,
                            arguments: InAppWebViewPageArgs(
                              url: widget.userRole.isVendor 
                                  ? vendorTermsUrl 
                                  : customerTermsUrl,
                              title: 'Terms & Conditions',
                            ),
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: epicBlue),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.description_outlined,
                                color: epicBlue,
                                size: 20.sp,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                'Read Terms & Conditions',
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600,
                                  color: epicBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Action Buttons
              Container(
                padding: EdgeInsets.all(24.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Accept Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isAccepting ? null : _acceptTerms,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: epicBlue,
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          elevation: 0,
                        ),
                        child: _isAccepting
                            ? SizedBox(
                                width: 20.w,
                                height: 20.h,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              )
                            : Text(
                                'Accept Terms & Continue',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),

                    // Cancel Button (only if not mandatory)
                    if (!mustAcceptNow) ...[
                      SizedBox(height: 12.h),
                      TextButton(
                        onPressed: _isAccepting
                            ? null
                            : () => Navigator.of(context).pop(false),
                        child: Text(
                          'Maybe Later',
                          style: TextStyle(
                            fontSize: 15.sp,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(icon, color: color, size: 20.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
