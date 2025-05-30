import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_buttons.dart';
import '../../components/text_fields.dart';
import '../../constants/color_constants.dart';
import '../../core/extensions/string.dart';
import '../vendor_profile/components/bottom_sheet.dart';
import '../vendor_profile/components/buttons.dart';
import 'components/container.dart';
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
                    fontSize: 16.0.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF121A2C),
                  ),
                  TextSpan(text: 'Issue type ', children: <InlineSpan>[
                    TextSpan(
                      text: '(Required)',
                      style: TextStyle(
                        fontSize: 12.0.sp,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ]),
                ),
              ),
              SelectionOutlinedButton<IssueType>(
                hintText: 'Select an issue type',
                itemBuilder: (item) =>
                    Text(item.label.camelCaseToWords.toLowerCase().title),
                items: IssueType.values,
                selected: state.type,
                onSelected: notifier.updateType,
              ),
              16.0.verticalSpace,
              Padding(
                padding: EdgeInsets.only(left: 2.0.w, bottom: 4.0.h),
                child: Text(
                  'Description',
                  style: TextStyle(
                    fontSize: 16.0.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF121A2C),
                  ),
                ),
              ),
              CustomTextField(
                hintText: 'Select an issue type',
                radius: 12.0.r,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                onChanged: notifier.updateDescription,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.sp,
                  vertical: 14.0.sp,
                ),
              ),
              24.0.verticalSpace,
              SelectionOutlinedButton<AttachMode>(
                prefixIcon: const Icon(
                  Icons.attach_file,
                  color: Color(0XFF717171),
                ),
                hintText: 'Attach images (Optional)',
                itemBuilder: (item) {
                  return Row(
                    spacing: 8.0.w,
                    children: <Widget>[
                      Icon(
                        item.isCamera
                            ? Icons.camera_alt_outlined
                            : Icons.image_outlined,
                        color: Colors.blueGrey.shade600,
                      ),
                      Flexible(
                        child: Text(
                          item.text,
                          style: TextStyle(
                            color: Colors.blueGrey.shade600,
                          ),
                        ),
                      ),
                    ],
                  );
                },
                items: AttachMode.values,
                onSelected: (mode) {
                  if (mode.isCamera) return notifier.takePicture().ignore();
                  notifier.openFilePicker();
                },
              ),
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
}

enum IssueType {
  $ServiceNotDelivered,
  $PoorQuality,
  $Theft,
  $PhysicalAssault,
  $Harassment,
  $VerbalThreat,
  $PropertyDamage,
  $Others;

  String get label => name.replaceFirst('\$', '');
}
