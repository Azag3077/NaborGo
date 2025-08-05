import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_buttons.dart';
import '../../components/picked_image_container.dart';
import '../../components/text_fields.dart';
import '../../constants/color_constants.dart';
import '../../core/extensions/animation.dart';
import '../../utils/validators.dart';
import '../vendor_profile/components/bottom_sheet.dart';
import '../vendor_profile/components/buttons.dart';
import 'provider.dart';

class OfferHelpPage extends ConsumerStatefulWidget {
  const OfferHelpPage({
    super.key,
    required this.postId,
    required this.pageIsActive,
    this.price = '',
    this.response = '',
    this.fileUris = const [],
  });

  final int postId;
  final String price;
  final String response;
  final bool pageIsActive;
  final List<String> fileUris;

  @override
  ConsumerState<OfferHelpPage> createState() => _OfferHelpPageState();
}

class _OfferHelpPageState extends ConsumerState<OfferHelpPage> {
  static final _formKey = GlobalKey<FormState>();
  final _priceController = TextEditingController();
  final _responseController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _priceController.text = widget.price;
      _responseController.text = widget.response;
      final notifier = ref.read(offerHelpPageProvider.notifier);
      notifier.addImages(widget.fileUris);

      _priceController.addListener(_controllerListener);
      _responseController.addListener(_controllerListener);
    });
  }

  @override
  void dispose() {
    _priceController.removeListener(_controllerListener);
    _responseController.removeListener(_controllerListener);
    _priceController.dispose();
    _responseController.dispose();
    super.dispose();
  }

  void _controllerListener() {
    // final notifier = ref.read(offerHelpPageProvider.notifier);
    //
    // final price = _priceController.text.trim();
    // final description = _responseController.text.trim();
    // final hasChanged = price != widget.price || description != widget.response;
    //
    // // notifier.updateIsEmpty(price.isEmpty);
    // // notifier.updateHasChanged(hasChanged);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(offerHelpPageProvider);
    final notifier = ref.read(offerHelpPageProvider.notifier);

    return SafeArea(
      child: PopScope<bool>(
        canPop: state.canPop,
        onPopInvokedWithResult: (didPop, result) =>
            notifier.onPopInvokedWithResult(context, didPop, result),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                '${widget.price.isEmpty ? '' : 'Edit '}Offer help',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 20.0.spMin,
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      children: <Widget>[
                        16.0.verticalSpace,
                        CustomTextFormField(
                          label: 'Price',
                          hintText: 'Enter your price',
                          prefixIcon: SizedBox(
                            width: 40.0.w,
                            child: const Center(
                              child: Text('₦'),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: const [NumberInputFormatter()],
                          validator: Validator.validateName,
                          onChanged: notifier.updatePrice,
                          controller: _priceController,
                        ),
                        CustomTextFormField(
                          labelText: 'Note to requester (Optional)',
                          hintText: 'Describe what you need',
                          onChanged: notifier.updateDescription,
                          textCapitalization: TextCapitalization.sentences,
                          maxLength: 400,
                          maxLines: 4,
                          controller: _responseController,
                        ),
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
                            if (mode.isCamera) {
                              return notifier.takePicture().ignore();
                            }
                            notifier.openFilePicker();
                          },
                        ),
                        ...state.filePaths.map((path) {
                          return FileDetailsContainer(
                            image: path,
                            onRemoveImage: (img) => notifier.removeImage(img),
                          );
                        }),
                        32.0.verticalSpace,
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 0),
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
                  onPressed: !state.canPost
                      ? null
                      : () => notifier.onPostRequest(context, _formKey,
                          widget.postId, widget.pageIsActive),
                  padding: EdgeInsets.symmetric(vertical: 14.0.h),
                  text: '${widget.price.isEmpty ? '' : 'Edit '}Offer help',
                ),
              ).animateBaseButton(),
            ],
          ),
        ),
      ),
    );
  }
}
