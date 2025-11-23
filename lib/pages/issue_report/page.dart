import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/picked_image_container.dart';
import '../../components/text_fields.dart';
import '../../constants/color_constants.dart';
import '../../core/extensions/string.dart';
import '../../data/network/api_services/dispute.dart';
import '../vendor_profile/components/buttons.dart';
import 'provider.dart';

class IssueReportPage extends ConsumerWidget {
  const IssueReportPage({super.key});

  static const routeName = 'issue-report';

  static final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(issueReportPageProvider);
    final notifier = ref.read(issueReportPageProvider.notifier);

    return PopScope<bool>(
      canPop: state.canPop,
      onPopInvokedWithResult: (didPop, result) =>
          notifier.onPopInvokedWithResult(context, didPop, result),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          title: const Text('Report a Problem'),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 16.0.w),
            children: <Widget>[
              16.0.verticalSpace,
              Text(
                'Please choose a type and provide details below.',
                style: TextStyle(
                  fontSize: 14.spMin,
                  color: Colors.black.withValues(alpha: 0.7),
                  height: 1.3,
                ),
              ),
              24.0.verticalSpace,
              Padding(
                padding: EdgeInsets.only(left: 2.0.w, bottom: 4.0.h),
                child: Text.rich(
                  style: TextStyle(
                    fontSize: 16.0.spMin,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF121A2C),
                  ),
                  TextSpan(text: 'Issue type ', children: <InlineSpan>[
                    TextSpan(
                      text: '(Required)',
                      style: TextStyle(
                        fontSize: 12.0.spMin,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14.0.r),
                  border: Border.all(
                    color: const Color(0xFFE5E7EB),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      offset: Offset(0, 2.h),
                      blurRadius: 4.r,
                    ),
                  ],
                ),
                child: SelectionOutlinedButton<DisputeType>(
                  showBorder: false,
                  hintText: 'Select an issue type',
                  itemBuilder: (item) =>
                      Text(item.label.camelCaseToWords.toLowerCase().title),
                  items: DisputeType.values,
                  selected: state.type,
                  onSelected: notifier.updateType,
                ),
              ),
              16.0.verticalSpace,
              CustomTextFormField(
                label: 'Description',
                hintText: 'Select an issue type',
                radius: 12.0.r,
                maxLines: 4,
                maxLength: 250,
                textCapitalization: TextCapitalization.sentences,
                onChanged: notifier.updateDescription,
              ),
              8.0.verticalSpace,
              InkWell(
                onTap: () => _showAttachmentOptionsDialog(context, notifier),
                borderRadius: BorderRadius.circular(14.0.r),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 16.0.h, horizontal: 18.0.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color: const Color(0xFFE5E7EB),
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(14.0.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        offset: Offset(0, 2.h),
                        blurRadius: 4.r,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10.0.sp),
                        decoration: BoxDecoration(
                          color: epicBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8.0.r),
                        ),
                        child: Icon(
                          state.filePaths.isEmpty 
                              ? Icons.add_photo_alternate_outlined 
                              : Icons.image_outlined,
                          size: 22.0.sp,
                          color: epicBlue,
                        ),
                      ),
                      16.0.horizontalSpace,
                      Expanded(
                        child: Text(
                          state.filePaths.isEmpty 
                              ? 'Attach images (Optional)' 
                              : '${state.filePaths.length} image${state.filePaths.length > 1 ? 's' : ''} attached',
                          style: TextStyle(
                            fontSize: 15.0.spMin,
                            fontWeight: FontWeight.w500,
                            color: state.filePaths.isEmpty 
                                ? Colors.black.withValues(alpha: 0.65) 
                                : Colors.black.withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16.0.sp,
                        color: Colors.grey.shade400,
                      ),
                    ],
                  ),
                ),
              ),
              8.0.verticalSpace,
              ...state.filePaths.map((path) {
                return FileDetailsContainer(
                  image: path,
                  onRemoveImage: (img) => notifier.removeImage(img),
                );
              }),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(16.0.sp),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  gradient: LinearGradient(
                    colors: [epicBlue, const Color(0xFF0B5AB8)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: epicBlue.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => notifier.onSubmit(context, _formKey),
                    borderRadius: BorderRadius.circular(12.r),
                    child: Container(
                      height: 56.h,
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Submit Report',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 20.sp,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAttachmentOptionsDialog(BuildContext context, dynamic notifier) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0.r)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.symmetric(horizontal: 20.0.w, vertical: 28.0.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(bottom: 20.h),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            Text(
              'Add Attachment',
              style: TextStyle(
                fontSize: 18.0.spMin,
                fontWeight: FontWeight.w600,
                color: Colors.black.withValues(alpha: 0.9),
              ),
            ),
            24.0.verticalSpace,
            _buildOptionTile(
              context: context,
              icon: Icons.camera_alt_outlined,
              title: 'Take a Photo',
              subtitle: 'Open camera',
              onTap: () {
                Navigator.pop(context);
                notifier.takePicture().ignore();
              },
            ),
            12.0.verticalSpace,
            _buildOptionTile(
              context: context,
              icon: Icons.image_outlined,
              title: 'Choose from Gallery',
              subtitle: 'Select existing photos',
              onTap: () {
                Navigator.pop(context);
                notifier.openFilePicker();
              },
            ),
            24.0.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.0.r),
      child: Container(
        padding: EdgeInsets.all(16.0.sp),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: const Color(0xFFE5E7EB),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(14.0.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              offset: Offset(0, 2.h),
              blurRadius: 4.r,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.0.sp),
              decoration: BoxDecoration(
                color: epicBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10.0.r),
              ),
              child: Icon(icon, size: 24.0.sp, color: epicBlue),
            ),
            16.0.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.5.spMin,
                      fontWeight: FontWeight.w600,
                      color: Colors.black.withValues(alpha: 0.9),
                    ),
                  ),
                  4.0.verticalSpace,
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13.5.spMin,
                      color: Colors.black.withValues(alpha: 0.6),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16.0.sp,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
}
