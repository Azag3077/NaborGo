import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_buttons.dart';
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
          elevation: 1,
          surfaceTintColor: Colors.transparent,
          title: const Text('Report a Problem'),
          shadowColor: Colors.black.withValues(alpha: .4),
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
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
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
              SelectionOutlinedButton<DisputeType>(
                hintText: 'Select an issue type',
                itemBuilder: (item) =>
                    Text(item.label.camelCaseToWords.toLowerCase().title),
                items: DisputeType.values,
                selected: state.type,
                onSelected: notifier.updateType,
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
                borderRadius: BorderRadius.circular(12.0.r),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 14.0.h, horizontal: 16.0.w),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12.0.r),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10.0.sp),
                        decoration: BoxDecoration(
                          color: epicBlue.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.attach_file,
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
                                ? Colors.grey.shade600 
                                : Colors.black87,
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
        bottomNavigationBar: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: borderColor,
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                padding: EdgeInsets.fromLTRB(16.0.w, 12.0.h, 16.0.w, 16.0.h),
                child: AppButton.filled(
                  onPressed: () => notifier.onSubmit(context, _formKey),
                  padding: EdgeInsets.symmetric(vertical: 14.0.h),
                  mainAxisSize: MainAxisSize.max,
                  text: 'Submit',
                )
                    .animate()
                    .fadeIn(duration: 500.ms, curve: Curves.easeOut)
                    .slideY(
                      begin: 0.3,
                      end: 0.0,
                      duration: 500.ms,
                      curve: Curves.easeOut,
                    )
                    .then()
                    .slideY(
                      begin: 0.0,
                      end: -0.02,
                      duration: 200.ms,
                      curve: Curves.easeOut,
                    )
                    .slideY(
                      begin: -0.02,
                      end: 0.0,
                      duration: 150.ms,
                      curve: Curves.easeIn,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAttachmentOptionsDialog(BuildContext context, dynamic notifier) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0.r)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 24.0.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Add Attachment',
              style: TextStyle(
                fontSize: 18.0.spMin,
                fontWeight: FontWeight.w600,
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
      borderRadius: BorderRadius.circular(12.0.r),
      child: Container(
        padding: EdgeInsets.all(16.0.sp),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12.0.r),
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
                      fontSize: 15.0.spMin,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  4.0.verticalSpace,
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13.0.spMin,
                      color: Colors.grey.shade600,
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
