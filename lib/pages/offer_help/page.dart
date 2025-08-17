import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_buttons.dart';
import '../../components/picked_image_container.dart';
import '../../components/text_fields.dart';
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
    // Rebuild so chips reflect typed value as a dynamic suggestion
    if (mounted) {
      setState(() {});
    }
  }

  int? _parseAmount(String input) {
    final String digitsOnly = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) {
      return null;
    }
    return int.tryParse(digitsOnly);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(offerHelpPageProvider);
    final notifier = ref.read(offerHelpPageProvider.notifier);

    const Color surface = Colors.white;
    const Color surfaceVariant = Color(0xFFF7F8FA);

    final TextStyle helperStyle = TextStyle(
      color: Colors.blueGrey.shade600,
      fontSize: 11.5.sp,
      height: 1.2,
    );

    final int? typedAmount = _parseAmount(_priceController.text);

    return SafeArea(
      child: PopScope<bool>(
        canPop: state.canPop,
        onPopInvokedWithResult: (didPop, result) =>
            notifier.onPopInvokedWithResult(context, didPop, result),
        child: Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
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
              SizedBox(height: 16.0.h),
              Padding(
                padding: EdgeInsets.fromLTRB(16.0.w, 0.0.w, 16.0.w, 2.0.w),
                child: Column(
                  children: <Widget>[
                    Text(
                      '${widget.price.isEmpty ? '' : 'Edit '}Offer help',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 20.0.spMin,
                      ),
                    ),
                    Text(
                      'Propose a fair price',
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

              Flexible(
                child: Container(
                  margin: EdgeInsets.fromLTRB(16.0.w, 0, 16.0.w, 8.0.h),
                  padding: EdgeInsets.fromLTRB(12.0.w, 12.0.h, 12.0.w, 12.0.h),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(16.0.r),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .03),
                        blurRadius: 12.0,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Form(
                      key: _formKey,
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
                                Icon(Icons.attach_file,
                                    size: 18.0.sp,
                                    color: Colors.blueGrey.shade600),
                                6.0.horizontalSpace,
                                Text(
                                  '${state.filePaths.length} image${state.filePaths.length == 1 ? '' : 's'} attached',
                                  style: TextStyle(
                                      color: Colors.blueGrey.shade700,
                                      fontSize: 12.5.sp),
                                ),
                              ],
                            ),
                            10.0.verticalSpace,
                          ],

                          // Amount
                          const _SectionTitle(
                            icon: Icons.payments_outlined,
                            title: 'Amount',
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
                          // Helper text under the amount input
                          Text('Tap a suggestion or enter any amount.',
                              style: helperStyle),

                          14.0.verticalSpace,

                          const _SectionTitle(
                              icon: Icons.sell_outlined,
                              title: 'Suggested prices'),
                          8.0.verticalSpace,
                          _PricePresetChips(
                            presets: _pricePresets,
                            currentValue: typedAmount,
                            onSelected: (int value) {
                              _priceController.text = value.toString();
                              notifier.updatePrice(value.toString());
                              setState(() {}); // reflect selection immediately
                            },
                          ),

                          16.0.verticalSpace,

                          // Note (Optional)
                          const _SectionTitle(
                            icon: Icons.sticky_note_2_outlined,
                            title: 'Note to requester (Optional)',
                          ),
                          8.0.verticalSpace,
                          CustomTextFormField(
                            labelText: 'Short note (Optional)',
                            hintText:
                                'Describe how you can help or any requirements',
                            onChanged: notifier.updateDescription,
                            textCapitalization: TextCapitalization.sentences,
                            maxLength: 400,
                            maxLines: 3,
                            controller: _responseController,
                          ),
                          Text('Leave blank if you have nothing to add.',
                              style: helperStyle),

                          12.0.verticalSpace,

                          // Attach
                          const _SectionTitle(
                              icon: Icons.attach_file,
                              title: 'Attachments (Optional)'),
                          8.0.verticalSpace,
                          SelectionOutlinedButton<AttachMode>(
                            prefixIcon: const Icon(Icons.attach_file,
                                color: Color(0XFF717171)),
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
                                          color: Colors.blueGrey.shade600),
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
                padding: EdgeInsets.fromLTRB(16.0.w, 10.0.h, 16.0.w, 16.0.h),
                child: SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: 400.w, // elongated on larger devices
                        minWidth: 280.w, // still elongated on small devices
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

class _PricePresetChips extends StatelessWidget {
  const _PricePresetChips({
    required this.presets,
    required this.currentValue,
    required this.onSelected,
  });

  final List<int> presets;
  final int? currentValue;
  final void Function(int value) onSelected;

  @override
  Widget build(BuildContext context) {
    final Set<int> values = <int>{...presets};
    if (currentValue != null && currentValue! > 0) {
      values.add(currentValue!);
    }

    final List<int> display = values.toList()..sort();

    return Wrap(
      spacing: 8.0.w,
      runSpacing: 6.0.h,
      children: display.map((int v) {
        final bool isSelected = currentValue == v;
        return ChoiceChip(
          label: Text('₦$v'),
          selected: isSelected,
          onSelected: (_) => onSelected(v),
          labelStyle: TextStyle(
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : Colors.blueGrey.shade800,
          ),
          backgroundColor: Colors.transparent,
          selectedColor: Colors.blueGrey.shade800,
          side: BorderSide(
            color: isSelected
                ? Colors.blueGrey.shade800
                : Colors.blueGrey.shade200,
            width: 1,
          ),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        );
      }).toList(),
    );
  }
}
