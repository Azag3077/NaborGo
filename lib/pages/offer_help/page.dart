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
    this.fileUris = const <String>[],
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
  static final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _responseController = TextEditingController();

  // simple presets; tune values to your market
  static const List<int> _pricePresets = <int>[2000, 5000, 10000];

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
    // Reserved for future “hasChanged” tracking
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(offerHelpPageProvider);
    final notifier = ref.read(offerHelpPageProvider.notifier);

    // Softer canvas for the sheet content
    final Color surface = Colors.white;
    final Color surfaceVariant = const Color(0xFFF7F8FA);

    return SafeArea(
      child: PopScope<bool>(
        canPop: state.canPop,
        onPopInvokedWithResult: (didPop, result) =>
            notifier.onPopInvokedWithResult(context, didPop, result),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: surfaceVariant,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.0.r),
                topRight: Radius.circular(20.0.r),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Extra top padding since handle is gone
                SizedBox(height: 16.0.h),

                // Header
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0.w),
                  child: Column(
                    children: <Widget>[
                      Text(
                        '${widget.price.isEmpty ? '' : 'Edit '}Offer help',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 20.0.spMin,
                        ),
                      ),
                      4.0.verticalSpace,
                      Text(
                        'Propose a fair price and add a short note.',
                        style: TextStyle(
                          color: Colors.blueGrey.shade600,
                          fontSize: 12.5.sp,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      4.0.verticalSpace,
                    ],
                  ),
                ),

                // Content card
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(16.0.w, 0, 16.0.w, 8.0.h),
                    child: Form(
                      key: _formKey,
                      child: Container(
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(16.0.r),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 12.0,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: EdgeInsets.fromLTRB(
                          12.0.w,
                          12.0.h,
                          12.0.w,
                          12.0.h,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            // Media summary (if any)
                            if (state.filePaths.isNotEmpty) ...<Widget>[
                              const _SectionTitle(
                                icon: Icons.photo_library_outlined,
                                title: 'Attachments',
                              ),
                              6.0.verticalSpace,
                              Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.attach_file,
                                    size: 18.0.sp,
                                    color: Colors.blueGrey.shade600,
                                  ),
                                  6.0.horizontalSpace,
                                  Text(
                                    '${state.filePaths.length} image${state.filePaths.length == 1 ? '' : 's'} attached',
                                    style: TextStyle(
                                      color: Colors.blueGrey.shade700,
                                      fontSize: 12.5.sp,
                                    ),
                                  ),
                                ],
                              ),
                              10.0.verticalSpace,
                            ],

                            // Price
                            const _SectionTitle(
                              icon: Icons.sell_outlined,
                              title: 'Price',
                            ),
                            8.0.verticalSpace,
                            CustomTextFormField(
                              hintText: 'Enter your price',
                              prefixIcon: SizedBox(
                                width: 40.0.w,
                                child: const Center(child: Text('₦')),
                              ),
                              keyboardType: TextInputType.number,
                              inputFormatters: const <NumberInputFormatter>[
                                NumberInputFormatter()
                              ],
                              validator: Validator.validateName,
                              onChanged: notifier.updatePrice,
                              controller: _priceController,
                            ),
                            _PricePresetChips(
                              presets: _pricePresets,
                              onSelected: (int value) {
                                _priceController.text = value.toString();
                                notifier.updatePrice(value.toString());
                              },
                            ),

                            16.0.verticalSpace,

                            // Note
                            const _SectionTitle(
                              icon: Icons.sticky_note_2_outlined,
                              title: 'Note to requester (Optional)',
                            ),
                            8.0.verticalSpace,
                            CustomTextFormField(
                              labelText: 'Message',
                              hintText:
                                  'Describe what you can do or any requirements',
                              onChanged: notifier.updateDescription,
                              textCapitalization:
                                  TextCapitalization.sentences,
                              maxLength: 400,
                              maxLines: 4,
                              controller: _responseController,
                            ),

                            // Attach
                            const _SectionTitle(
                              icon: Icons.attach_file,
                              title: 'Attachments (Optional)',
                            ),
                            8.0.verticalSpace,
                            SelectionOutlinedButton<AttachMode>(
                              prefixIcon: const Icon(
                                Icons.attach_file,
                                color: Color(0XFF717171),
                              ),
                              hintText: 'Attach images',
                              itemBuilder: (AttachMode item) {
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
                              onSelected: (AttachMode mode) {
                                if (mode.isCamera) {
                                  return notifier.takePicture().ignore();
                                }
                                notifier.openFilePicker();
                              },
                            ),

                            ...state.filePaths.map((String path) {
                              return FileDetailsContainer(
                                image: path,
                                onRemoveImage: (String img) =>
                                    notifier.removeImage(img),
                              );
                            }),

                            8.0.verticalSpace,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Bottom action with elongated CTA
                Container(
                  width: double.infinity,
                  padding:
                      EdgeInsets.fromLTRB(16.0.w, 10.0.h, 16.0.w, 16.0.h),
                  child: SafeArea(
                    top: false,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: 400.w,
                          minWidth: 280.w,
                        ),
                        child: Material(
                          elevation: 2,
                          borderRadius: BorderRadius.circular(40.0),
                          clipBehavior: Clip.antiAlias,
                          child: AppButton.filled(
                            onPressed: !state.canPost
                                ? null
                                : () => notifier.onPostRequest(
                                      context,
                                      _formKey,
                                      widget.postId,
                                      widget.pageIsActive,
                                    ),
                            padding: EdgeInsets.symmetric(
                              vertical: 18.0.h,
                              horizontal: 48.0.w,
                            ),
                            text:
                                '${widget.price.isEmpty ? '' : 'Edit '}Offer help',
                          ),
                        ),
                      ),
                    ),
                  ),
                ).animateBaseButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 18.0.sp, color: Colors.blueGrey.shade700),
        6.0.horizontalSpace,
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.blueGrey.shade800,
            fontSize: 13.5.sp,
          ),
        ),
      ],
    );
  }
}

class _PricePresetChips extends StatefulWidget {
  const _PricePresetChips({
    required this.presets,
    required this.onSelected,
  });

  final List<int> presets;
  final void Function(int value) onSelected;

  @override
  State<_PricePresetChips> createState() => _PricePresetChipsState();
}

class _PricePresetChipsState extends State<_PricePresetChips> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.0.w,
      runSpacing: 6.0.h,
      children: widget.presets.map((int v) {
        final bool isSelected = _selected == v;
        return ChoiceChip(
          label: Text('₦$v'),
          selected: isSelected,
          onSelected: (bool sel) {
            setState(() => _selected = sel ? v : null);
            if (sel) {
              widget.onSelected(v);
            }
          },
          labelStyle: TextStyle(
            fontWeight: FontWeight.w600,
            color: isSelected
                ? Colors.white
                : Colors.blueGrey.shade800,
          ),
          selectedColor:
              const Color(0xFF2E7D32), // primary-ish when selected
          backgroundColor: const Color(0xFFEFF3F7),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        );
      }).toList(),
    );
  }
}
