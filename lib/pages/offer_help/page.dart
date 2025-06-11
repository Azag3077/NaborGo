import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/picked_image_container.dart';
import '../../components/text_fields.dart';
import '../../constants/color_constants.dart';
import '../../data/models/feed.dart';
import '../../utils/validators.dart';
import '../post_order_details/components/scrollable_clipped_text.dart';
import 'provider.dart';

class OfferHelpPage extends ConsumerWidget {
  const OfferHelpPage({super.key});

  static const routeName = 'offer-help';

  static final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(offerHelpPageProvider);
    final notifier = ref.read(offerHelpPageProvider.notifier);

    final feed = ModalRoute.of(context)!.settings.arguments as PostDetails;

    return PopScope<bool>(
      canPop: state.canPop,
      onPopInvokedWithResult: (didPop, result) =>
          notifier.onPopInvokedWithResult(context, didPop, result),
      child: Scaffold(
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
                      ScrollableClippedText(
                        title: feed.title,
                        content: feed.content,
                        imageUrl: feed.customerPhotoFileUri,
                      ),
                      16.0.verticalSpace,
                      DescriptionTextField(
                        labelText: 'Note to requester (Optional)',
                        hintText: 'Describe what you need',
                        onChanged: notifier.updateDescription,
                        textCapitalization: TextCapitalization.sentences,
                        maxLength: 400,
                        length: state.description.length,
                        onAttachment: notifier.openFilePicker,
                        onCamera: notifier.takePicture,
                      ),
                      16.0.verticalSpace,
                      CustomTextFormField(
                        label: 'Price',
                        hintText: 'Enter your price',
                        prefixIconConstraints: BoxConstraints(maxWidth: 40.0.w),
                        prefixIcon: const Center(child: Text('₦')),
                        keyboardType: TextInputType.number,
                        inputFormatters: [NumberInputFormatter()],
                        validator: Validator.validateName,
                        onChanged: notifier.updatePrice,
                      ),
                      ...state.filePaths.map((path) {
                        return FileDetailsContainer(
                          image: path,
                          onRemoveImage: (img) => notifier.removeImage(img),
                        );
                      }),
                      32.0.verticalSpace,
                      FilledButton(
                        onPressed: !state.canPost
                            ? null
                            : () =>
                                notifier.onPostRequest(context, _formKey, feed),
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
      ),
    );
  }
}
