import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/text_fields.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../utils/validators.dart';
import 'provider.dart';

class PostRequestPage extends ConsumerWidget {
  const PostRequestPage({super.key});

  static const routeName = 'post-request';

  static final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(postRequestPageProvider);

    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        title: const Text('Post a request'),
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 16.0.w,
          vertical: 8.0.h,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: <Widget>[
                      16.0.verticalSpace,
                      CustomTextFormField(
                        label: 'Title',
                        hintText: 'What do you need the help for Azag?',
                        onChanged: notifier.updateDescription1,
                        validator: Validator.validateName,
                        maxLength: 12,
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text('${'12'}/23'),
                      ),
                      DescriptionTextField(
                        labelText: 'Addition description',
                        hintText: 'Describe what you need',
                        onChanged: notifier.updateDescription2,
                        validator: Validator.validateName,
                        onAttachment: () {},
                        onCamera: () {},
                      ),
                      16.0.verticalSpace,
                      CustomTextFormField(
                        radius: 6.0,
                        prefixIcon: Image.asset(ImageAssetNames.navigator),
                        label: 'Your location',
                        hintText: 'Your current location',
                        validator: Validator.validateName,
                        onChanged: notifier.updateLocation,
                      ),
                      16.0.verticalSpace,
                      CustomTextFormField(
                        label: 'Add contact details',
                        hintText: 'Your contact details',
                        onChanged: notifier.updateContact,
                        validator: Validator.validateName,
                      ),
                      32.0.verticalSpace,
                      FilledButton(
                        onPressed: () =>
                            notifier.onPostRequest(context, _formKey),
                        style: FilledButton.styleFrom(
                          minimumSize: Size(120.0.w, 40.0.h),
                          backgroundColor: epicBlue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4.0.r),
                          ),
                        ),
                        child: const Text('Post request'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
