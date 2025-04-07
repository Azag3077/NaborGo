import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/text_fields.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../data/models/post.dart';
import '../../screens/chat/components/profile_image.dart';
import '../../utils/validators.dart';
import 'provider.dart';

class OfferHelpPage extends ConsumerWidget {
  const OfferHelpPage({super.key});

  static const routeName = 'offer-help';

  static final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(offerHelpPageProvider);

    final post = ModalRoute.of(context)!.settings.arguments as Post;

    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        title: const Text('Offer help'),
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.0.w,
                  vertical: 8.0.h,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: <Widget>[
                    16.0.verticalSpace,
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.0.w,
                        vertical: 4.0.h,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.0.r),
                        border: Border.all(color: textFieldBorderColor),
                      ),
                      child: Row(
                        spacing: 8.0.w,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: EdgeInsets.only(top: 4.0.h),
                            child: Image.asset(ImageAssetNames.share),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  post.title,
                                  style: TextStyle(
                                    fontSize: 16.0.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (post.content != null)
                                  Text(
                                    post.content!,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14.0.sp,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          ProfileImage(
                            imageUrl: post.customerPhotoFileUri,
                            dimension: 40.0.w,
                          ),
                        ],
                      ),
                    ),
                    16.0.verticalSpace,
                    DescriptionTextField(
                      labelText: 'Addition description (Optional)',
                      hintText: 'Describe what you need',
                      onChanged: notifier.updateDescription2,
                      maxLength: 400,
                      onAttachment: () {},
                      onCamera: () {},
                    ),
                    16.0.verticalSpace,
                    CustomTextFormField(
                      prefixIcon: Image.asset(ImageAssetNames.navigator),
                      label: 'Your location',
                      hintText: 'Your current location',
                      validator: Validator.validateName,
                      onChanged: notifier.updateLocation,
                    ),
                    CustomTextFormField(
                      label: 'Price',
                      hintText: 'Enter your price',
                      prefixIcon: Icon(
                        CupertinoIcons.money_dollar,
                        color: textFieldBorderColor,
                        size: 32.0.sp,
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [NumberInputFormatter()],
                      validator: Validator.validateName,
                      onChanged: notifier.updatePrice,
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
                      child: const Text('Offer help'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
