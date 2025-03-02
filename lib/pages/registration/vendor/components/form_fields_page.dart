import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/layout.dart';
import '../../../../../components/text_fields.dart';
import '../../../../../constants/text_constants.dart';
import '../../../../../utils/validators.dart';
import '../provider_old.dart';

class FormFieldsPage extends ConsumerWidget {
  const FormFieldsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(vendorRegistrationNotifierProvider);
    final notifier = ref.read(vendorRegistrationNotifierProvider.notifier);

    return Form(
      child: Column(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.symmetric(vertical: 2.0.h),
            child: DottedBorderContainer(
              onTap: notifier.onProfilePicture,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 32.0.w,
                  vertical: 8.0.h,
                ),
                child: CircleAvatar(
                  radius: 72.0.r,
                  backgroundColor: Colors.grey.shade200,
                  foregroundImage: state.profileImage == null
                      ? null
                      : FileImage(File(state.profileImage!.path)),
                  child: Icon(
                    Icons.person,
                    size: 80.0.sp,
                    color: Colors.grey.shade400,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 16.0.h),
          CustomTextFormField(
            labelText: Work4MeText.businessName,
            hintText: Work4MeText.businessName,
            controller: notifier.businessNameController,
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
          ),
          ChevronButton(
            label: Work4MeText.typeOfService,
            text: state.services.isEmpty
                ? null
                : state.services.map((s) => s.name).join(', '),
            validator: Validator.validateName,
            onPressed: () => notifier.onTapServiceType(context),
          ),
          ChevronButton(
            label: Work4MeText.state,
            text: state.state,
            validator: Validator.validateName,
            onPressed: () => notifier.onTapState(context),
          ),
          ChevronButton(
            label: Work4MeText.localGovernment,
            text: state.localGov,
            validator: Validator.validateName,
            onPressed: () => notifier.onTapLocalGovernment(context),
          ),
          CustomTextFormField(
            labelText: Work4MeText.streetAddress,
            hintText: Work4MeText.streetAddress,
            controller: notifier.streetAddressController,
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.done,
            validator: Validator.validateAddress,
          ),
        ],
      ),
    );
    return SingleChildScrollView(
      child: Form(
        child: Column(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.symmetric(vertical: 2.0.h),
              child: DottedBorderContainer(
                onTap: notifier.onProfilePicture,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 32.0.w,
                    vertical: 8.0.h,
                  ),
                  child: CircleAvatar(
                    radius: 72.0.r,
                    backgroundColor: Colors.grey.shade200,
                    foregroundImage: state.profileImage == null
                        ? null
                        : FileImage(File(state.profileImage!.path)),
                    child: Icon(
                      Icons.person,
                      size: 80.0.sp,
                      color: Colors.grey.shade400,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.0.h),
            CustomTextFormField(
              labelText: Work4MeText.businessName,
              hintText: Work4MeText.businessName,
              controller: notifier.businessNameController,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
            ),
            ChevronButton(
              label: Work4MeText.typeOfService,
              text: state.services.isEmpty
                  ? null
                  : state.services.map((s) => s.name).join(', '),
              validator: Validator.validateName,
              onPressed: () => notifier.onTapServiceType(context),
            ),
            ChevronButton(
              label: Work4MeText.state,
              text: state.state,
              validator: Validator.validateName,
              onPressed: () => notifier.onTapState(context),
            ),
            ChevronButton(
              label: Work4MeText.localGovernment,
              text: state.localGov,
              validator: Validator.validateName,
              onPressed: () => notifier.onTapLocalGovernment(context),
            ),
            CustomTextFormField(
              labelText: Work4MeText.streetAddress,
              hintText: Work4MeText.streetAddress,
              controller: notifier.streetAddressController,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.done,
              validator: Validator.validateAddress,
            ),
          ],
        ),
      ),
    );
  }
}
